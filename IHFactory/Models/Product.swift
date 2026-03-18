import Foundation

// MARK: - ProductCategory

struct ProductCategory: Identifiable, Codable {
    let id: String
    var name: String
    var isActive: Bool
    var createdAt: Date

    static func fromDict(_ dict: [String: Any], id: String) -> ProductCategory? {
        guard let name = dict["name"] as? String else { return nil }
        return ProductCategory(
            id: id,
            name: name,
            isActive: dict["isActive"] as? Bool ?? true,
            createdAt: (dict["createdAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date()
        )
    }

    func toDict() -> [String: Any] {
        ["name": name, "isActive": isActive, "createdAt": createdAt.timeIntervalSince1970]
    }
}

// MARK: - Product

struct Product: Identifiable, Codable {
    let id: String
    var code: String
    var name: String
    var shortDescription: String
    var technicalDescription: String
    var categoryId: String
    var segment: String
    var unit: String                    // ex: "un", "kg", "bobina"
    var basePrice: Double
    var minimumQuantity: Int
    var saleMultiple: Int               // Múltiplo de venda (ex: 5 = apenas múltiplos de 5)
    var manufacturingLeadDays: Int      // Prazo base de fabricação
    var imageName: String               // SF Symbol para demo; URL no Firebase Storage em prod
    var imageURL: String?               // URL real no Firebase Storage
    var isActive: Bool
    var stockStatus: StockStatus
    var commercialNotes: String
    var createdAt: Date
    var updatedAt: Date

    var effectiveImageName: String {
        // Prefer SF symbol for demo, fallback image URL otherwise
        imageName.isEmpty ? "shippingbox.fill" : imageName
    }

    static func fromDict(_ dict: [String: Any], id: String) -> Product? {
        guard
            let code             = dict["code"] as? String,
            let name             = dict["name"] as? String,
            let shortDescription = dict["shortDescription"] as? String,
            let categoryId       = dict["categoryId"] as? String,
            let unit             = dict["unit"] as? String,
            let basePrice        = dict["basePrice"] as? Double,
            let minimumQuantity  = dict["minimumQuantity"] as? Int,
            let isActive         = dict["isActive"] as? Bool
        else { return nil }

        let stockRaw = dict["stockStatus"] as? String ?? StockStatus.madeToOrder.rawValue

        return Product(
            id: id,
            code: code,
            name: name,
            shortDescription: shortDescription,
            technicalDescription: dict["technicalDescription"] as? String ?? "",
            categoryId: categoryId,
            segment: dict["segment"] as? String ?? "",
            unit: unit,
            basePrice: basePrice,
            minimumQuantity: minimumQuantity,
            saleMultiple: dict["saleMultiple"] as? Int ?? 1,
            manufacturingLeadDays: dict["manufacturingLeadDays"] as? Int ?? 30,
            imageName: dict["imageName"] as? String ?? "shippingbox.fill",
            imageURL: dict["imageURL"] as? String,
            isActive: isActive,
            stockStatus: StockStatus(rawValue: stockRaw) ?? .madeToOrder,
            commercialNotes: dict["commercialNotes"] as? String ?? "",
            createdAt: (dict["createdAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date(),
            updatedAt: (dict["updatedAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date()
        )
    }

    func toDict() -> [String: Any] {
        var d: [String: Any] = [
            "code":                  code,
            "name":                  name,
            "shortDescription":      shortDescription,
            "technicalDescription":  technicalDescription,
            "categoryId":            categoryId,
            "segment":               segment,
            "unit":                  unit,
            "basePrice":             basePrice,
            "minimumQuantity":       minimumQuantity,
            "saleMultiple":          saleMultiple,
            "manufacturingLeadDays": manufacturingLeadDays,
            "imageName":             imageName,
            "isActive":              isActive,
            "stockStatus":           stockStatus.rawValue,
            "commercialNotes":       commercialNotes,
            "updatedAt":             Date().timeIntervalSince1970,
            "createdAt":             createdAt.timeIntervalSince1970
        ]
        if let url = imageURL { d["imageURL"] = url }
        return d
    }
}

// MARK: - StockStatus

enum StockStatus: String, Codable, CaseIterable {
    case available    = "Em Estoque"
    case madeToOrder  = "Sob Encomenda"
    case unavailable  = "Indisponível"

    var icon: String {
        switch self {
        case .available:   return "checkmark.circle.fill"
        case .madeToOrder: return "clock.badge.fill"
        case .unavailable: return "xmark.circle.fill"
        }
    }
}
