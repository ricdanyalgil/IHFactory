import Foundation
import Combine
import FirebaseFirestore

// MARK: - DataService
// Central data hub with real-time Firestore listeners

@MainActor
class DataService: ObservableObject {
    @Published var users: [User]           = []
    @Published var companies: [ClientCompany] = []
    @Published var products: [Product]     = []
    @Published var categories: [ProductCategory] = []
    @Published var paymentRules: [PaymentRule]   = []
    @Published var orders: [Order]         = []
    @Published var customPrices: [CustomPrice]   = []
    @Published var isLoading = false

    private let db = FirestoreService.shared
    private var listeners: [ListenerRegistration] = []

    init() {
        // Start with demo data while Firebase loads
        loadMockData()
        // Then attach Firestore listeners
        attachListeners()
    }

    deinit {
        listeners.forEach { $0.remove() }
    }

    // MARK: - Mock data fallback (used until real data arrives)

    private func loadMockData() {
        users        = MockData.users
        companies    = MockData.companies
        products     = MockData.products
        categories   = MockData.categories
        paymentRules = MockData.paymentRules
        orders       = MockData.makeOrders()
        customPrices = MockData.customPrices
    }

    // MARK: - Firestore Listeners

    private func attachListeners() {
        // Orders
        let ordersListener = db.listen(collection: FirestoreCollection.orders) { [weak self] docs in
            let parsed = docs.compactMap { Order.fromDict($0.data, id: $0.id) }
            if !parsed.isEmpty { self?.orders = parsed.sorted { $0.createdAt > $1.createdAt } }
        }
        // Companies
        let companiesListener = db.listen(collection: FirestoreCollection.companies) { [weak self] docs in
            let parsed = docs.compactMap { ClientCompany.fromDict($0.data, id: $0.id) }
            if !parsed.isEmpty { self?.companies = parsed }
        }
        // Products
        let productsListener = db.listen(collection: FirestoreCollection.products) { [weak self] docs in
            let parsed = docs.compactMap { Product.fromDict($0.data, id: $0.id) }
            if !parsed.isEmpty { self?.products = parsed }
        }

        listeners = [ordersListener, companiesListener, productsListener]
    }

    // MARK: - Query Helpers

    func productsForCompany(_ companyId: String) -> [Product] {
        guard let company = companies.first(where: { $0.id == companyId }) else { return [] }
        return products.filter {
            $0.isActive && (company.allowedProductIds.contains($0.id) ||
                            company.allowedCategoryIds.contains($0.categoryId))
        }
    }

    func priceForProduct(_ productId: String, companyId: String) -> Double {
        if let cp = customPrices.first(where: { $0.companyId == companyId && $0.productId == productId }) {
            return cp.customPrice
        }
        return products.first(where: { $0.id == productId })?.basePrice ?? 0
    }

    func ordersForCompany(_ companyId: String) -> [Order] {
        orders.filter { $0.companyId == companyId }
    }

    func companyName(for id: String) -> String {
        companies.first(where: { $0.id == id })?.tradeName ?? "—"
    }

    func categoryName(for id: String) -> String {
        categories.first(where: { $0.id == id })?.name ?? "—"
    }

    func paymentRule(for id: String) -> PaymentRule? {
        paymentRules.first(where: { $0.id == id })
    }

    func generateOrderNumber() -> String {
        let year = Calendar.current.component(.year, from: Date())
        let next  = (orders.count) + 1
        return String(format: "IH-%d-%04d", year, next)
    }

    // MARK: - Order Actions

    func placeOrder(companyId: String, userId: String, userName: String,
                    items: [CartItem], note: String) async throws -> String {
        let company     = companies.first(where: { $0.id == companyId })
        let rule        = paymentRules.first(where: { $0.id == (company?.paymentRuleId ?? "") })
        let orderNumber = generateOrderNumber()

        let orderItems  = items.map { ci in
            OrderItem(id: UUID().uuidString, productId: ci.product.id,
                      productName: ci.product.name, productCode: ci.product.code,
                      quantity: ci.quantity, unitPrice: ci.unitPrice,
                      discount: 0, totalPrice: ci.totalPrice,
                      estimatedLeadDays: ci.product.manufacturingLeadDays)
        }
        let subtotal = items.reduce(0) { $0 + $1.totalPrice }
        let discount  = subtotal * ((company?.discountPercentage ?? 0) / 100)
        let total     = subtotal - discount

        let event = OrderEvent(
            id: UUID().uuidString, date: Date(),
            title: "Pedido criado",
            eventDescription: "Pedido gerado pelo cliente via app",
            createdBy: userName, isVisibleToClient: true
        )

        var order = Order(
            id: UUID().uuidString, orderNumber: orderNumber,
            companyId: companyId, createdByUserId: userId,
            createdByName: userName, createdAt: Date(), updatedAt: Date(),
            items: orderItems, subtotal: subtotal, discount: discount,
            freight: 0, total: total,
            paymentRuleId: rule?.id ?? "",
            paymentRuleName: rule?.name ?? "Padrão",
            orderStatus: .sent,
            financialStatus: rule?.requiresEntryBeforeProduction == true ? .awaitingEntry : .balancePending,
            estimatedDeliveryDate: nil, actualDeliveryDate: nil,
            visibleNote: note, internalNote: "",
            timelineEvents: [event], payments: [], attachmentURLs: []
        )

        let id = try await db.save(collection: FirestoreCollection.orders, data: order.toDict())
        order = Order(id: id, orderNumber: order.orderNumber, companyId: order.companyId,
                      createdByUserId: order.createdByUserId, createdByName: order.createdByName,
                      createdAt: order.createdAt, updatedAt: order.updatedAt,
                      items: order.items, subtotal: order.subtotal, discount: order.discount,
                      freight: order.freight, total: order.total,
                      paymentRuleId: order.paymentRuleId, paymentRuleName: order.paymentRuleName,
                      orderStatus: order.orderStatus, financialStatus: order.financialStatus,
                      estimatedDeliveryDate: order.estimatedDeliveryDate,
                      actualDeliveryDate: order.actualDeliveryDate,
                      visibleNote: order.visibleNote, internalNote: order.internalNote,
                      timelineEvents: order.timelineEvents, payments: order.payments,
                      attachmentURLs: order.attachmentURLs)
        orders.insert(order, at: 0)
        return id
    }

    func updateOrderStatus(_ orderId: String, newStatus: OrderStatus, by userName: String) async throws {
        guard let idx = orders.firstIndex(where: { $0.id == orderId }) else { return }

        let event = OrderEvent(id: UUID().uuidString, date: Date(),
                               title: newStatus.rawValue,
                               eventDescription: "Status atualizado para: \(newStatus.rawValue)",
                               createdBy: userName, isVisibleToClient: true)

        orders[idx].orderStatus = newStatus
        orders[idx].timelineEvents.append(event)

        let data: [String: Any] = [
            "orderStatus": newStatus.rawValue,
            "updatedAt": Date().timeIntervalSince1970,
            "timelineEvents": orders[idx].timelineEvents.map { $0.toDict() }
        ]
        try await db.update(collection: FirestoreCollection.orders, id: orderId, data: data)
    }

    func updateFinancialStatus(_ orderId: String, newStatus: FinancialStatus, by userName: String) async throws {
        guard let idx = orders.firstIndex(where: { $0.id == orderId }) else { return }

        let event = OrderEvent(id: UUID().uuidString, date: Date(),
                               title: "Financeiro: \(newStatus.rawValue)",
                               eventDescription: "Status financeiro atualizado",
                               createdBy: userName, isVisibleToClient: true)

        orders[idx].financialStatus = newStatus
        orders[idx].timelineEvents.append(event)

        let data: [String: Any] = [
            "financialStatus": newStatus.rawValue,
            "updatedAt": Date().timeIntervalSince1970,
            "timelineEvents": orders[idx].timelineEvents.map { $0.toDict() }
        ]
        try await db.update(collection: FirestoreCollection.orders, id: orderId, data: data)
    }

    func logPayment(_ payment: PaymentRecord, for orderId: String) async throws {
        guard let idx = orders.firstIndex(where: { $0.id == orderId }) else { return }
        orders[idx].payments.append(payment)

        let event = OrderEvent(id: UUID().uuidString, date: Date(),
                               title: "Pagamento registrado",
                               eventDescription: "\(BRL.format(payment.amount)) via \(payment.paymentMethod.rawValue)",
                               createdBy: payment.registeredBy, isVisibleToClient: true)
        orders[idx].timelineEvents.append(event)

        let data: [String: Any] = [
            "payments": orders[idx].payments.map { $0.toDict() },
            "timelineEvents": orders[idx].timelineEvents.map { $0.toDict() },
            "updatedAt": Date().timeIntervalSince1970
        ]
        try await db.update(collection: FirestoreCollection.orders, id: orderId, data: data)
    }

    func setEstimatedDelivery(orderId: String, date: Date, by userName: String) async throws {
        guard let idx = orders.firstIndex(where: { $0.id == orderId }) else { return }
        orders[idx].estimatedDeliveryDate = date

        let event = OrderEvent(id: UUID().uuidString, date: Date(),
                               title: "Previsão de entrega definida",
                               eventDescription: "Entrega prevista para \(date.formatted(date: .abbreviated, time: .omitted))",
                               createdBy: userName, isVisibleToClient: true)
        orders[idx].timelineEvents.append(event)

        let data: [String: Any] = [
            "estimatedDeliveryDate": date.timeIntervalSince1970,
            "timelineEvents": orders[idx].timelineEvents.map { $0.toDict() },
            "updatedAt": Date().timeIntervalSince1970
        ]
        try await db.update(collection: FirestoreCollection.orders, id: orderId, data: data)
    }
}
