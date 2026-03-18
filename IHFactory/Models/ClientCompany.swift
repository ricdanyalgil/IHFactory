import Foundation

// MARK: - ClientCompany

struct ClientCompany: Identifiable, Codable {
    let id: String
    var corporateName: String          // Razão social
    var tradeName: String              // Nome fantasia
    var cnpj: String
    var stateRegistration: String      // Inscrição estadual
    var segment: String
    var contactName: String
    var contactEmail: String
    var phone: String
    var address: Address
    var status: ClientStatus
    var allowedProductIds: [String]
    var allowedCategoryIds: [String]
    var paymentRuleId: String
    var creditLimit: Double?           // Limite de crédito (opcional)
    var internalNotes: String
    var discountPercentage: Double     // Desconto geral do cliente
    var createdAt: Date
    var updatedAt: Date
    var createdByUserId: String

    static func fromDict(_ dict: [String: Any], id: String) -> ClientCompany? {
        guard
            let corporateName = dict["corporateName"] as? String,
            let tradeName     = dict["tradeName"] as? String,
            let cnpj          = dict["cnpj"] as? String,
            let contactName   = dict["contactName"] as? String,
            let contactEmail  = dict["contactEmail"] as? String,
            let phone         = dict["phone"] as? String,
            let statusRaw     = dict["status"] as? String,
            let status        = ClientStatus(rawValue: statusRaw),
            let paymentRuleId = dict["paymentRuleId"] as? String
        else { return nil }

        let addrDict  = dict["address"] as? [String: Any] ?? [:]
        let address   = Address(
            street:       addrDict["street"] as? String ?? "",
            number:       addrDict["number"] as? String ?? "",
            complement:   addrDict["complement"] as? String ?? "",
            neighborhood: addrDict["neighborhood"] as? String ?? "",
            city:         addrDict["city"] as? String ?? "",
            state:        addrDict["state"] as? String ?? "",
            zipCode:      addrDict["zipCode"] as? String ?? ""
        )

        return ClientCompany(
            id: id,
            corporateName: corporateName,
            tradeName: tradeName,
            cnpj: cnpj,
            stateRegistration: dict["stateRegistration"] as? String ?? "",
            segment: dict["segment"] as? String ?? "",
            contactName: contactName,
            contactEmail: contactEmail,
            phone: phone,
            address: address,
            status: status,
            allowedProductIds: dict["allowedProductIds"] as? [String] ?? [],
            allowedCategoryIds: dict["allowedCategoryIds"] as? [String] ?? [],
            paymentRuleId: paymentRuleId,
            creditLimit: dict["creditLimit"] as? Double,
            internalNotes: dict["internalNotes"] as? String ?? "",
            discountPercentage: dict["discountPercentage"] as? Double ?? 0,
            createdAt: (dict["createdAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date(),
            updatedAt: (dict["updatedAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date(),
            createdByUserId: dict["createdByUserId"] as? String ?? ""
        )
    }

    func toDict() -> [String: Any] {
        var d: [String: Any] = [
            "corporateName":      corporateName,
            "tradeName":          tradeName,
            "cnpj":               cnpj,
            "stateRegistration":  stateRegistration,
            "segment":            segment,
            "contactName":        contactName,
            "contactEmail":       contactEmail,
            "phone":              phone,
            "address":            address.toDict(),
            "status":             status.rawValue,
            "allowedProductIds":  allowedProductIds,
            "allowedCategoryIds": allowedCategoryIds,
            "paymentRuleId":      paymentRuleId,
            "internalNotes":      internalNotes,
            "discountPercentage": discountPercentage,
            "createdAt":          createdAt.timeIntervalSince1970,
            "updatedAt":          Date().timeIntervalSince1970,
            "createdByUserId":    createdByUserId
        ]
        if let cl = creditLimit { d["creditLimit"] = cl }
        return d
    }
}

// MARK: - Address

struct Address: Codable {
    var street: String
    var number: String
    var complement: String
    var neighborhood: String
    var city: String
    var state: String
    var zipCode: String

    var formatted: String {
        "\(street), \(number)\(complement.isEmpty ? "" : " \(complement)") — \(neighborhood), \(city) - \(state), \(zipCode)"
    }

    func toDict() -> [String: Any] {
        ["street": street, "number": number, "complement": complement,
         "neighborhood": neighborhood, "city": city, "state": state, "zipCode": zipCode]
    }
}

// MARK: - CustomPrice (tabela de preços por cliente)

struct CustomPrice: Codable, Identifiable {
    var id: String { "\(companyId)_\(productId)" }
    var companyId: String
    var productId: String
    var customPrice: Double

    func toDict() -> [String: Any] {
        ["companyId": companyId, "productId": productId, "customPrice": customPrice]
    }
}
