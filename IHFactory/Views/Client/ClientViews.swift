import SwiftUI

// MARK: - Main Router

struct MainRouter: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        Group {
            if authVM.mustChangePassword {
                ChangePasswordView()
                    .environmentObject(authVM)
            } else if let user = authVM.currentUser {
                switch user.role {
                case .admin:        AdminTabView()
                case .operatorRole: OperatorTabView()
                case .client:       ClientTabView()
                }
            }
        }
    }
}

// MARK: - Cart Manager

class CartManager: ObservableObject {
    @Published var items: [CartItem] = []

    var totalItems: Int  { items.reduce(0) { $0 + $1.quantity } }
    var totalPrice: Double { items.reduce(0) { $0 + $1.totalPrice } }

    func addItem(product: Product, quantity: Int, unitPrice: Double) {
        if let idx = items.firstIndex(where: { $0.product.id == product.id }) {
            let newQty = items[idx].quantity + quantity
            items[idx].quantity   = newQty
            items[idx].totalPrice = Double(newQty) * items[idx].unitPrice
        } else {
            items.append(CartItem(id: UUID().uuidString, product: product,
                                  quantity: quantity, unitPrice: unitPrice,
                                  totalPrice: Double(quantity) * unitPrice))
        }
    }

    func removeItem(_ id: String) { items.removeAll { $0.id == id } }

    func updateQuantity(_ id: String, quantity: Int) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].quantity   = quantity
        items[idx].totalPrice = Double(quantity) * items[idx].unitPrice
    }

    func clear() { items.removeAll() }
}

// MARK: - Client Tab View

struct ClientTabView: View {
    @StateObject private var cartManager = CartManager()
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var dataService: DataService

    var body: some View {
        TabView {
            ClientDashboard()
                .tabItem { Label("Início", systemImage: "house.fill") }
            ClientProductList()
                .tabItem { Label("Produto", systemImage: "shippingbox.fill") }
            ClientCartView()
                .tabItem {
                    Label {
                        Text("Carrinho")
                    } icon: {
                        Image(systemName: cartManager.totalItems > 0 ? "cart.badge.plus" : "cart.fill")
                    }
                }
            ClientOrderList()
                .tabItem { Label("Pedidos", systemImage: "list.clipboard.fill") }
            ClientProfileView()
                .tabItem { Label("Perfil", systemImage: "person.fill") }
        }
        .tint(AppColors.accent)
        .environmentObject(cartManager)
    }
}

// MARK: - Client Dashboard

struct ClientDashboard: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var dataService: DataService
    @State private var show3DForFeatured = false

    var companyId: String  { authVM.companyId }
    var companyName: String { dataService.companyName(for: companyId) }
    var orders: [Order]    { dataService.ordersForCompany(companyId) }
    var openOrders: [Order]    { orders.filter { $0.orderStatus != .finished && $0.orderStatus != .cancelled } }
    var finishedOrders: [Order]{ orders.filter { $0.orderStatus == .finished || $0.orderStatus == .delivered } }
    var pendingAction: [Order] { orders.filter { $0.orderStatus == .awaitingEntryPayment || $0.financialStatus == .awaitingEntry } }
    var featuredProduct: Product? { dataService.productsForCompany(companyId).first }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {

                    // Greeting
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Olá, \(authVM.currentUser?.fullName.components(separatedBy: " ").first ?? "") 👋")
                            .font(.title2.bold())
                            .foregroundStyle(AppColors.primary)
                        Text(companyName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // 3D hero card
                    if let featured = featuredProduct {
                        Button { show3DForFeatured = true } label: {
                            ProductHero3DCard(
                                product: featured,
                                price: BRL.format(dataService.priceForProduct(featured.id, companyId: companyId))
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // KPI grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        SummaryCard(title: "Em Aberto",   value: "\(openOrders.count)",    icon: "clock.fill",               color: .orange)
                        SummaryCard(title: "Finalizados", value: "\(finishedOrders.count)", icon: "checkmark.circle.fill",    color: .green)
                        SummaryCard(title: "Ação Urgente",value: "\(pendingAction.count)",  icon: "exclamationmark.triangle.fill", color: .red)
                        SummaryCard(title: "Total",       value: "\(orders.count)",         icon: "list.clipboard.fill",      color: AppColors.accent)
                    }

                    // New order button
                    NavigationLink { ClientProductList() } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Fazer Novo Pedido").fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.accent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    // Recent orders
                    if !orders.isEmpty {
                        SectionHeader(title: "Últimos Pedidos")
                        ForEach(orders.prefix(3)) { order in
                            NavigationLink { OrderDetailView(order: order) } label: {
                                OrderRowCard(order: order)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Financial summary
                    let totalOpen = openOrders.reduce(0) { $0 + $1.remainingBalance }
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Resumo Financeiro")
                        HStack {
                            Label("Saldo pendente", systemImage: "banknote")
                                .font(.subheadline).foregroundStyle(.secondary)
                            Spacer()
                            Text(BRL.format(totalOpen))
                                .font(.subheadline.bold())
                                .foregroundStyle(totalOpen > 0 ? .orange : .green)
                        }
                        .padding()
                        .background(AppColors.cardBg)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .fullScreenCover(isPresented: $show3DForFeatured) {
                if let featured = featuredProduct {
                    ZStack(alignment: .topTrailing) {
                        Product3DViewer(product: featured)
                        Button { show3DForFeatured = false } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2).foregroundStyle(.white.opacity(0.7)).padding()
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Client Product List

struct ClientProductList: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var dataService: DataService
    @State private var searchText     = ""
    @State private var selectedCategory: String? = nil

    var companyId: String { authVM.companyId }
    var allowed: [Product] { dataService.productsForCompany(companyId) }

    var filtered: [Product] {
        var list = allowed
        if let cat = selectedCategory { list = list.filter { $0.categoryId == cat } }
        if !searchText.isEmpty {
            list = list.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.code.localizedCaseInsensitiveContains(searchText)
            }
        }
        return list
    }

    var usedCategories: [ProductCategory] {
        let usedIds = Set(allowed.map { $0.categoryId })
        return dataService.categories.filter { usedIds.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "Todos", isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        ForEach(usedCategories) { cat in
                            FilterChip(title: cat.name, isSelected: selectedCategory == cat.id) {
                                selectedCategory = selectedCategory == cat.id ? nil : cat.id
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
                .background(AppColors.cardBg)

                ScrollView {
                    LazyVStack(spacing: 12) {
                        if filtered.isEmpty {
                            EmptyStateView(icon: "shippingbox",
                                           title: "Nenhum produto",
                                           subtitle: "Não há produtos disponíveis para sua empresa.")
                        } else {
                            ForEach(filtered) { product in
                                NavigationLink { ProductDetailView(product: product) } label: {
                                    ProductRowCard(product: product, companyId: companyId)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding()
                }
            }
            .background(AppColors.background)
            .navigationTitle("Catálogo")
            .searchable(text: $searchText, prompt: "Buscar por nome ou código...")
        }
    }
}

// MARK: - Product Row Card

struct ProductRowCard: View {
    let product: Product
    let companyId: String
    @EnvironmentObject var dataService: DataService
    @State private var show3D = false

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: product.effectiveImageName)
                .font(.title2)
                .foregroundStyle(AppColors.accent)
                .frame(width: 52, height: 52)
                .background(AppColors.accent.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 13))

            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.subheadline.bold())
                    .foregroundStyle(AppColors.primary)
                    .lineLimit(2)
                HStack(spacing: 8) {
                    Text(product.code)
                        .font(.caption).foregroundStyle(.secondary)
                    StatusBadge(text: product.stockStatus.rawValue,
                                color: product.stockStatus == .available ? .green : .orange)
                    Button {
                        show3D = true
                    } label: {
                        HStack(spacing: 2) {
                            Image(systemName: "cube.fill")
                            Text("3D")
                        }
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(AppColors.accent)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(AppColors.accent.opacity(0.10))
                        .clipShape(Capsule())
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(BRL.format(dataService.priceForProduct(product.id, companyId: companyId)))
                    .font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                Text("/\(product.unit)")
                    .font(.caption2).foregroundStyle(.tertiary)
            }
        }
        .padding()
        .background(AppColors.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6)
        .fullScreenCover(isPresented: $show3D) {
            ZStack(alignment: .topTrailing) {
                Product3DViewer(product: product)
                Button { show3D = false } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2).foregroundStyle(.white.opacity(0.7)).padding()
                }
            }
        }
    }
}

// MARK: - Product Detail View

struct ProductDetailView: View {
    let product: Product
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var dataService: DataService
    @EnvironmentObject var cartManager: CartManager
    @State private var quantity      = 1
    @State private var addedToCart   = false
    @State private var show3DViewer  = false

    var companyId: String  { authVM.companyId }
    var unitPrice: Double  { dataService.priceForProduct(product.id, companyId: companyId) }
    var categoryName: String { dataService.categoryName(for: product.categoryId) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Hero image
                ZStack(alignment: .bottomTrailing) {
                    HStack {
                        Spacer()
                        Image(systemName: product.effectiveImageName)
                            .font(.system(size: 80))
                            .foregroundStyle(AppColors.accent)
                            .frame(height: 160)
                        Spacer()
                    }
                    .background(AppColors.accent.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    Button { show3DViewer = true } label: {
                        Label("Ver 3D", systemImage: "cube.fill")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(AppColors.primary.opacity(0.85))
                            .clipShape(Capsule())
                    }
                    .padding(12)
                }

                // Info
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        StatusBadge(text: categoryName, color: AppColors.accent)
                        StatusBadge(text: product.stockStatus.rawValue,
                                    color: product.stockStatus == .available ? .green : .orange)
                    }
                    Text(product.name)
                        .font(.title2.bold()).foregroundStyle(AppColors.primary)
                    Text(product.code)
                        .font(.caption).foregroundStyle(.secondary)
                }

                Text(product.shortDescription)
                    .font(.body).foregroundStyle(.secondary)

                if !product.technicalDescription.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Especificações Técnicas").font(.caption.bold()).foregroundStyle(.secondary)
                        Text(product.technicalDescription).font(.caption).foregroundStyle(AppColors.primary)
                    }
                    .padding()
                    .background(AppColors.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Divider()

                // Price + unit
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Preço unitário").font(.caption).foregroundStyle(.secondary)
                        Text(BRL.format(unitPrice)).font(.title3.bold()).foregroundStyle(AppColors.primary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Unidade").font(.caption).foregroundStyle(.secondary)
                        Text(product.unit).font(.subheadline).foregroundStyle(AppColors.primary)
                    }
                }

                HStack(spacing: 16) {
                    Label("Mín. \(product.minimumQuantity) \(product.unit)", systemImage: "cube.fill")
                    if product.manufacturingLeadDays > 0 {
                        Label("\(product.manufacturingLeadDays) dias prazo", systemImage: "calendar.badge.clock")
                    }
                }
                .font(.caption).foregroundStyle(.secondary)

                Divider()

                // Add to cart
                if authVM.isClient {
                    VStack(spacing: 14) {
                        HStack {
                            Text("Quantidade:").foregroundStyle(.secondary)
                            Spacer()
                            HStack(spacing: 18) {
                                Button {
                                    if quantity > product.minimumQuantity { quantity -= 1 }
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .font(.title2).foregroundStyle(AppColors.accent)
                                }
                                Text("\(quantity)")
                                    .font(.title3.bold()).frame(minWidth: 44)
                                Button { quantity += 1 } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2).foregroundStyle(AppColors.accent)
                                }
                            }
                        }

                        HStack {
                            Text("Total:").foregroundStyle(.secondary)
                            Spacer()
                            Text(BRL.format(Double(quantity) * unitPrice))
                                .font(.title3.bold()).foregroundStyle(AppColors.accent)
                        }

                        Button {
                            cartManager.addItem(product: product, quantity: quantity, unitPrice: unitPrice)
                            withAnimation { addedToCart = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                                withAnimation { addedToCart = false }
                            }
                        } label: {
                            HStack {
                                Image(systemName: addedToCart ? "checkmark.circle.fill" : "cart.badge.plus")
                                Text(addedToCart ? "Adicionado ao Carrinho!" : "Adicionar ao Carrinho")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(addedToCart ? AppColors.success : AppColors.accent)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
            }
            .padding()
        }
        .background(AppColors.background)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { quantity = product.minimumQuantity }
        .fullScreenCover(isPresented: $show3DViewer) {
            ZStack(alignment: .topTrailing) {
                Product3DViewer(product: product)
                Button { show3DViewer = false } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2).foregroundStyle(.white.opacity(0.7)).padding()
                }
            }
        }
    }
}

// MARK: - Client Cart View

struct ClientCartView: View {
    @EnvironmentObject var cartManager: CartManager
    @EnvironmentObject var dataService: DataService
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showCheckout = false

    var body: some View {
        NavigationStack {
            Group {
                if cartManager.items.isEmpty {
                    EmptyStateView(icon: "cart",
                                   title: "Carrinho vazio",
                                   subtitle: "Adicione produtos do catálogo para montar seu pedido.")
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(cartManager.items) { item in
                                CartItemRow(item: item)
                            }
                            Divider().padding(.vertical, 4)

                            HStack {
                                Text("Subtotal").font(.headline).foregroundStyle(AppColors.primary)
                                Spacer()
                                Text(BRL.format(cartManager.totalPrice))
                                    .font(.title3.bold()).foregroundStyle(AppColors.accent)
                            }

                            PrimaryButton(title: "Fechar Pedido", icon: "bag.fill") {
                                showCheckout = true
                            }

                            Button { cartManager.clear() } label: {
                                Text("Limpar Carrinho").font(.subheadline).foregroundStyle(.red)
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(AppColors.background)
            .navigationTitle("Carrinho (\(cartManager.totalItems))")
            .sheet(isPresented: $showCheckout) { CheckoutView() }
        }
    }
}

struct CartItemRow: View {
    let item: CartItem
    @EnvironmentObject var cartManager: CartManager

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.product.effectiveImageName)
                .font(.title3).foregroundStyle(AppColors.accent)
                .frame(width: 46, height: 46)
                .background(AppColors.accent.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 11))

            VStack(alignment: .leading, spacing: 2) {
                Text(item.product.name)
                    .font(.subheadline.bold()).foregroundStyle(AppColors.primary).lineLimit(1)
                Text("\(item.quantity) × \(BRL.format(item.unitPrice))")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(BRL.format(item.totalPrice))
                    .font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                Button { cartManager.removeItem(item.id) } label: {
                    Image(systemName: "trash").font(.caption).foregroundStyle(.red)
                }
            }
        }
        .padding()
        .background(AppColors.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Checkout View

struct CheckoutView: View {
    @EnvironmentObject var cartManager: CartManager
    @EnvironmentObject var dataService: DataService
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss
    @State private var note             = ""
    @State private var orderPlaced      = false
    @State private var placedOrderNumber = ""
    @State private var isSubmitting     = false

    var companyId: String { authVM.companyId }
    var paymentRule: PaymentRule? {
        let ruleId = dataService.companies.first(where: { $0.id == companyId })?.paymentRuleId ?? ""
        return dataService.paymentRule(for: ruleId)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if orderPlaced {
                    VStack(spacing: 24) {
                        Spacer().frame(height: 40)
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 72)).foregroundStyle(.green)
                        Text("Pedido Enviado!").font(.title2.bold()).foregroundStyle(AppColors.primary)
                        Text(placedOrderNumber).font(.title3).foregroundStyle(.secondary)
                        Text("Seu pedido foi recebido.\nAcompanhe o andamento na aba Pedidos.")
                            .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        PrimaryButton(title: "Fechar", icon: "xmark.circle") { dismiss() }
                            .padding(.horizontal)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 20) {
                        SectionHeader(title: "Resumo do Pedido")
                        ForEach(cartManager.items) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.product.name).font(.subheadline).foregroundStyle(AppColors.primary)
                                    Text(item.product.code).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("\(item.quantity)×").font(.caption).foregroundStyle(.secondary)
                                Text(BRL.format(item.totalPrice)).font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                            }
                        }

                        Divider()

                        HStack {
                            Text("Total do Pedido").font(.headline).foregroundStyle(AppColors.primary)
                            Spacer()
                            Text(BRL.format(cartManager.totalPrice)).font(.headline).foregroundStyle(AppColors.accent)
                        }

                        if let rule = paymentRule {
                            VStack(alignment: .leading, spacing: 8) {
                                SectionHeader(title: "Condição de Pagamento")
                                HStack {
                                    Image(systemName: "creditcard.fill").foregroundStyle(AppColors.accent)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(rule.name).font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                                        Text(rule.ruleDescription).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                                if rule.requiresEntryBeforeProduction {
                                    Label("Entrada obrigatória antes da produção iniciar",
                                          systemImage: "exclamationmark.triangle.fill")
                                        .font(.caption).foregroundStyle(.orange)
                                }
                            }
                            .padding()
                            .background(AppColors.cardBg)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Observações (opcional)").font(.caption).foregroundStyle(.secondary)
                            TextField("Ex: entrega no canteiro, referência do projeto...", text: $note, axis: .vertical)
                                .lineLimit(3...5)
                                .padding()
                                .background(Color(UIColor.tertiarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Button {
                            Task {
                                isSubmitting = true
                                let num = dataService.generateOrderNumber()
                                let _ = try? await dataService.placeOrder(
                                    companyId: companyId,
                                    userId: authVM.currentUser?.id ?? "",
                                    userName: authVM.currentUser?.fullName ?? "",
                                    items: cartManager.items,
                                    note: note
                                )
                                placedOrderNumber = num
                                cartManager.clear()
                                isSubmitting = false
                                withAnimation { orderPlaced = true }
                            }
                        } label: {
                            HStack {
                                if isSubmitting { ProgressView().tint(.white) }
                                else { Image(systemName: "paperplane.fill") }
                                Text("Confirmar Pedido").fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.secondaryAccent)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(isSubmitting)
                    }
                    .padding()
                }
            }
            .background(AppColors.background)
            .navigationTitle("Finalizar Pedido")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !orderPlaced {
                    ToolbarItem(placement: .topBarTrailing) { Button("Cancelar") { dismiss() } }
                }
            }
        }
    }
}

// MARK: - Client Order List

struct ClientOrderList: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var dataService: DataService
    @State private var filterStatus: OrderStatus? = nil

    var orders: [Order] { dataService.ordersForCompany(authVM.companyId) }
    var filtered: [Order] {
        if let f = filterStatus { return orders.filter { $0.orderStatus == f } }
        return orders
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "Todos", isSelected: filterStatus == nil) { filterStatus = nil }
                        ForEach([OrderStatus.sent, .inProduction, .delivered, .finished, .awaitingEntryPayment, .cancelled], id: \.self) { s in
                            FilterChip(title: s.rawValue, isSelected: filterStatus == s) {
                                filterStatus = filterStatus == s ? nil : s
                            }
                        }
                    }
                    .padding(.horizontal).padding(.vertical, 8)
                }
                .background(AppColors.cardBg)

                ScrollView {
                    if filtered.isEmpty {
                        EmptyStateView(icon: "list.clipboard", title: "Sem pedidos",
                                       subtitle: "Você ainda não tem pedidos neste status.")
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(filtered) { order in
                                NavigationLink { OrderDetailView(order: order) } label: {
                                    OrderRowCard(order: order)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(AppColors.background)
            .navigationTitle("Meus Pedidos")
        }
    }
}

// MARK: - Order Detail View

struct OrderDetailView: View {
    let order: Order
    @EnvironmentObject var dataService: DataService

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {

                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(order.orderNumber).font(.title3.bold()).foregroundStyle(AppColors.primary)
                        Spacer()
                        StatusBadge(text: order.orderStatus.rawValue, color: order.orderStatus.color)
                    }
                    Text(dataService.companyName(for: order.companyId))
                        .font(.subheadline).foregroundStyle(.secondary)
                    Text(order.createdAt.brFormattedLong)
                        .font(.caption).foregroundStyle(.tertiary)
                }
                .padding()
                .background(AppColors.cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Items
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Itens do Pedido")
                    ForEach(order.items) { item in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.productName).font(.subheadline).foregroundStyle(AppColors.primary)
                                Text("\(item.quantity) × \(BRL.format(item.unitPrice))").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(BRL.format(item.totalPrice)).font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                        }
                        .padding(.vertical, 4)
                        Divider()
                    }
                    VStack(spacing: 6) {
                        HStack {
                            Text("Subtotal").foregroundStyle(.secondary)
                            Spacer()
                            Text(BRL.format(order.subtotal))
                        }
                        if order.discount > 0 {
                            HStack {
                                Text("Desconto").foregroundStyle(.secondary)
                                Spacer()
                                Text("- \(BRL.format(order.discount))").foregroundStyle(.green)
                            }
                        }
                        if order.freight > 0 {
                            HStack {
                                Text("Frete").foregroundStyle(.secondary)
                                Spacer()
                                Text(BRL.format(order.freight))
                            }
                        }
                        Divider()
                        HStack {
                            Text("Total").font(.headline).foregroundStyle(AppColors.primary)
                            Spacer()
                            Text(BRL.format(order.total)).font(.headline).foregroundStyle(AppColors.accent)
                        }
                    }
                    .font(.subheadline)
                }
                .padding()
                .background(AppColors.cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Payment & Delivery
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Pagamento")
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Condição").font(.caption).foregroundStyle(.secondary)
                            Text(order.paymentRuleName).font(.subheadline).foregroundStyle(AppColors.primary)
                        }
                        Spacer()
                        StatusBadge(text: order.financialStatus.rawValue, color: order.financialStatus.color)
                    }
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Pago até agora").font(.caption).foregroundStyle(.secondary)
                            Text(BRL.format(order.totalPaid)).font(.subheadline.bold()).foregroundStyle(.green)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Saldo restante").font(.caption).foregroundStyle(.secondary)
                            Text(BRL.format(order.remainingBalance))
                                .font(.subheadline.bold())
                                .foregroundStyle(order.remainingBalance > 0 ? .orange : .green)
                        }
                    }
                    if let eta = order.estimatedDeliveryDate {
                        HStack(spacing: 8) {
                            Image(systemName: "calendar").foregroundStyle(AppColors.accent)
                            Text("Entrega prevista: \(eta.brFormatted)").font(.subheadline).foregroundStyle(AppColors.primary)
                        }
                    }
                }
                .padding()
                .background(AppColors.cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Client note
                if !order.visibleNote.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Observações").font(.caption).foregroundStyle(.secondary)
                        Text(order.visibleNote).font(.subheadline).foregroundStyle(AppColors.primary)
                    }
                    .padding()
                    .background(AppColors.cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                // Timeline
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Timeline do Pedido")
                    TimelineView(events: order.timelineEvents.filter { $0.isVisibleToClient })
                }
                .padding()
                .background(AppColors.cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding()
        }
        .background(AppColors.background)
        .navigationTitle(order.orderNumber)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Client Profile View

struct ClientProfileView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var dataService: DataService
    @State private var showChangePassword = false

    var user: User?    { authVM.currentUser }
    var company: ClientCompany? {
        guard let cid = user?.companyId else { return nil }
        return dataService.companies.first(where: { $0.id == cid })
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Avatar
                    VStack(spacing: 12) {
                        ZStack {
                            Circle().fill(AppColors.accent.opacity(0.12)).frame(width: 88, height: 88)
                            Image(systemName: "person.fill")
                                .font(.system(size: 40)).foregroundStyle(AppColors.accent)
                        }
                        Text(user?.fullName ?? "—")
                            .font(.title3.bold()).foregroundStyle(AppColors.primary)
                        Text(user?.role.rawValue ?? "")
                            .font(.subheadline).foregroundStyle(.secondary)
                        if let co = company {
                            Text(co.tradeName).font(.caption).foregroundStyle(.tertiary)
                        }
                    }
                    .padding(.top, 20)

                    // Info
                    VStack(spacing: 1) {
                        ProfileRow(icon: "envelope.fill",   title: "E-mail",  value: user?.email ?? "—")
                        if let co = company {
                            ProfileRow(icon: "building.2.fill",  title: "Empresa", value: co.tradeName)
                            ProfileRow(icon: "doc.text.fill",    title: "CNPJ",    value: co.cnpj)
                            ProfileRow(icon: "phone.fill",       title: "Telefone", value: co.phone)
                            ProfileRow(icon: "mappin.circle.fill",title: "Cidade",  value: "\(co.address.city) - \(co.address.state)")
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                    // Actions
                    VStack(spacing: 12) {
                        PrimaryButton(title: "Alterar Senha", icon: "lock.rotation",
                                      color: AppColors.accent) { showChangePassword = true }
                        PrimaryButton(title: "Sair da Conta", icon: "rectangle.portrait.and.arrow.right",
                                      color: .red.opacity(0.85)) { authVM.logout() }
                    }

                    Text("\(AppConstants.appName) v\(AppConstants.appVersion) • MVP")
                        .font(.caption2).foregroundStyle(.tertiary).padding(.top, 12)
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Perfil")
            .sheet(isPresented: $showChangePassword) { ChangePasswordView() }
        }
    }
}

struct ProfileRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).foregroundStyle(AppColors.accent).frame(width: 28)
            Text(title).font(.subheadline).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.subheadline).foregroundStyle(AppColors.primary)
        }
        .padding()
        .background(AppColors.cardBg)
    }
}
