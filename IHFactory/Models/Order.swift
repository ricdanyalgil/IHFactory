import Foundation

// MARK: - Order

struct Order: Identifiable, Codable {
    let id: String
    var orderNumber: String
    var companyId: String
    var createdByUserId: String
    var createdByName: String
    var createdAt: Date
    var updatedAt: Date
    var items: [OrderItem]
    var subtotal: Double
    var discount: Double
    var freight: Double
    var total: Double
    var paymentRuleId: String
    var paymentRuleName: String
    var orderStatus: OrderStatus
    var financialStatus: FinancialStatus
    var estimatedDeliveryDate: Date?
    var actualDeliveryDate: Date?
    var visibleNote: String            // Nota visível ao cliente
    var internalNote: String           // Nota interna da fábrica
    var timelineEvents: [OrderEvent]
    var payments: [PaymentRecord]
    var attachmentURLs: [String]       // Firebase Storage URLs

    var totalPaid: Double {
        payments.filter { $0.isConfirmed }.reduce(0) { $0 + $1.amount }
    }

    var remainingBalance: Double {
        max(0, total - totalPaid)
    }

    static func fromDict(_ dict: [String: Any], id: String) -> Order? {
        guard
            let orderNumber    = dict["orderNumber"] as? String,
            let companyId      = dict["companyId"] as? String,
            let createdByUser  = dict["createdByUserId"] as? String,
            let orderStatusRaw = dict["orderStatus"] as? String,
            let orderStatus    = OrderStatus(rawValue: orderStatusRaw),
            let finStatusRaw   = dict["financialStatus"] as? String,
            let finStatus      = FinancialStatus(rawValue: finStatusRaw)
        else { return nil }

        let itemsRaw    = dict["items"] as? [[String: Any]] ?? []
        let eventsRaw   = dict["timelineEvents"] as? [[String: Any]] ?? []
        let paymentsRaw = dict["payments"] as? [[String: Any]] ?? []

        return Order(
            id: id,
            orderNumber: orderNumber,
            companyId: companyId,
            createdByUserId: createdByUser,
            createdByName: dict["createdByName"] as? String ?? "",
            createdAt: (dict["createdAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date(),
            updatedAt: (dict["updatedAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date(),
            items: itemsRaw.compactMap { OrderItem.fromDict($0) },
            subtotal: dict["subtotal"] as? Double ?? 0,
            discount: dict["discount"] as? Double ?? 0,
            freight:  dict["freight"] as? Double ?? 0,
            total:    dict["total"] as? Double ?? 0,
            paymentRuleId:   dict["paymentRuleId"] as? String ?? "",
            paymentRuleName: dict["paymentRuleName"] as? String ?? "",
            orderStatus: orderStatus,
            financialStatus: finStatus,
            estimatedDeliveryDate: (dict["estimatedDeliveryDate"] as? Double).map { Date(timeIntervalSince1970: $0) },
            actualDeliveryDate:    (dict["actualDeliveryDate"] as? Double).map { Date(timeIntervalSince1970: $0) },
            visibleNote:  dict["visibleNote"] as? String ?? "",
            internalNote: dict["internalNote"] as? String ?? "",
            timelineEvents: eventsRaw.compactMap { OrderEvent.fromDict($0) },
            payments:       paymentsRaw.compactMap { PaymentRecord.fromDict($0) },
            attachmentURLs: dict["attachmentURLs"] as? [String] ?? []
        )
    }

    func toDict() -> [String: Any] {
        var d: [String: Any] = [
            "orderNumber":    orderNumber,
            "companyId":      companyId,
            "createdByUserId": createdByUserId,
            "createdByName":  createdByName,
            "createdAt":      createdAt.timeIntervalSince1970,
            "updatedAt":      Date().timeIntervalSince1970,
            "items":          items.map { $0.toDict() },
            "subtotal":       subtotal,
            "discount":       discount,
            "freight":        freight,
            "total":          total,
            "paymentRuleId":  paymentRuleId,
            "paymentRuleName": paymentRuleName,
            "orderStatus":    orderStatus.rawValue,
            "financialStatus": financialStatus.rawValue,
            "visibleNote":    visibleNote,
            "internalNote":   internalNote,
            "timelineEvents": timelineEvents.map { $0.toDict() },
            "payments":       payments.map { $0.toDict() },
            "attachmentURLs": attachmentURLs
        ]
        if let eta = estimatedDeliveryDate { d["estimatedDeliveryDate"] = eta.timeIntervalSince1970 }
        if let acd = actualDeliveryDate    { d["actualDeliveryDate"]    = acd.timeIntervalSince1970 }
        return d
    }
}

// MARK: - OrderItem

struct OrderItem: Identifiable, Codable {
    let id: String
    var productId: String
    var productName: String
    var productCode: String
    var quantity: Int
    var unitPrice: Double
    var discount: Double
    var totalPrice: Double
    var estimatedLeadDays: Int

    static func fromDict(_ dict: [String: Any]) -> OrderItem? {
        guard
            let id          = dict["id"] as? String,
            let productId   = dict["productId"] as? String,
            let productName = dict["productName"] as? String,
            let quantity    = dict["quantity"] as? Int,
            let unitPrice   = dict["unitPrice"] as? Double,
            let totalPrice  = dict["totalPrice"] as? Double
        else { return nil }
        return OrderItem(
            id: id, productId: productId, productName: productName,
            productCode: dict["productCode"] as? String ?? "",
            quantity: quantity, unitPrice: unitPrice,
            discount: dict["discount"] as? Double ?? 0,
            totalPrice: totalPrice,
            estimatedLeadDays: dict["estimatedLeadDays"] as? Int ?? 30
        )
    }

    func toDict() -> [String: Any] {
        ["id": id, "productId": productId, "productName": productName,
         "productCode": productCode, "quantity": quantity,
         "unitPrice": unitPrice, "discount": discount,
         "totalPrice": totalPrice, "estimatedLeadDays": estimatedLeadDays]
    }
}

// MARK: - OrderEvent (timeline)

struct OrderEvent: Identifiable, Codable {
    let id: String
    var date: Date
    var title: String
    var eventDescription: String
    var createdBy: String
    var isVisibleToClient: Bool

    static func fromDict(_ dict: [String: Any]) -> OrderEvent? {
        guard
            let id    = dict["id"] as? String,
            let title = dict["title"] as? String
        else { return nil }
        return OrderEvent(
            id: id,
            date: (dict["date"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date(),
            title: title,
            eventDescription: dict["eventDescription"] as? String ?? "",
            createdBy: dict["createdBy"] as? String ?? "",
            isVisibleToClient: dict["isVisibleToClient"] as? Bool ?? true
        )
    }

    func toDict() -> [String: Any] {
        ["id": id, "date": date.timeIntervalSince1970, "title": title,
         "eventDescription": eventDescription, "createdBy": createdBy,
         "isVisibleToClient": isVisibleToClient]
    }
}

// MARK: - PaymentRecord (lançamento financeiro manual)

struct PaymentRecord: Identifiable, Codable {
    let id: String
    var orderId: String
    var amount: Double
    var paymentDate: Date
    var paymentMethod: PaymentMethod
    var stage: String               // "entrada", "saldo", "parcela_1", etc.
    var notes: String
    var receiptURL: String?         // Comprovante no Storage
    var registeredBy: String
    var registeredAt: Date
    var isConfirmed: Bool

    static func fromDict(_ dict: [String: Any]) -> PaymentRecord? {
        guard
            let id      = dict["id"] as? String,
            let orderId = dict["orderId"] as? String,
            let amount  = dict["amount"] as? Double,
            let methodRaw = dict["paymentMethod"] as? String,
            let method  = PaymentMethod(rawValue: methodRaw)
        else { return nil }
        return PaymentRecord(
            id: id, orderId: orderId, amount: amount,
            paymentDate: (dict["paymentDate"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date(),
            paymentMethod: method,
            stage: dict["stage"] as? String ?? "entrada",
            notes: dict["notes"] as? String ?? "",
            receiptURL: dict["receiptURL"] as? String,
            registeredBy: dict["registeredBy"] as? String ?? "",
            registeredAt: (dict["registeredAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date(),
            isConfirmed: dict["isConfirmed"] as? Bool ?? true
        )
    }

    func toDict() -> [String: Any] {
        var d: [String: Any] = [
            "id": id, "orderId": orderId, "amount": amount,
            "paymentDate": paymentDate.timeIntervalSince1970,
            "paymentMethod": paymentMethod.rawValue,
            "stage": stage, "notes": notes,
            "registeredBy": registeredBy,
            "registeredAt": registeredAt.timeIntervalSince1970,
            "isConfirmed": isConfirmed
        ]
        if let url = receiptURL { d["receiptURL"] = url }
        return d
    }
}

// MARK: - CartItem (in-memory only)

struct CartItem: Identifiable {
    let id: String
    var product: Product
    var quantity: Int
    var unitPrice: Double
    var totalPrice: Double
}
