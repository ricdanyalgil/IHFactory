import Foundation

// MARK: - PaymentRule

struct PaymentRule: Identifiable, Codable {
    let id: String
    var name: String
    var ruleDescription: String
    var entryPercentage: Double          // % na entrada
    var intermediatePercentage: Double   // % em etapa intermediária (opcional)
    var deliveryPercentage: Double       // % na entrega
    var otherStages: [PaymentStage]      // Etapas extras parametrizáveis
    var numberOfInstallments: Int        // N° de parcelas (se prazo)
    var requiresEntryBeforeProduction: Bool
    var requiresManualConfirmation: Bool
    var allowsPostDeliveryBilling: Bool  // Faturado após entrega
    var notes: String
    var createdAt: Date

    var isValid: Bool {
        let total = entryPercentage + intermediatePercentage + deliveryPercentage
            + otherStages.reduce(0) { $0 + $1.percentage }
        return abs(total - 100.0) < 0.01
    }

    static func fromDict(_ dict: [String: Any], id: String) -> PaymentRule? {
        guard let name = dict["name"] as? String else { return nil }
        let stagesRaw = dict["otherStages"] as? [[String: Any]] ?? []
        let stages = stagesRaw.compactMap { PaymentStage.fromDict($0) }
        return PaymentRule(
            id: id,
            name: name,
            ruleDescription: dict["ruleDescription"] as? String ?? "",
            entryPercentage: dict["entryPercentage"] as? Double ?? 0,
            intermediatePercentage: dict["intermediatePercentage"] as? Double ?? 0,
            deliveryPercentage: dict["deliveryPercentage"] as? Double ?? 0,
            otherStages: stages,
            numberOfInstallments: dict["numberOfInstallments"] as? Int ?? 1,
            requiresEntryBeforeProduction: dict["requiresEntryBeforeProduction"] as? Bool ?? false,
            requiresManualConfirmation: dict["requiresManualConfirmation"] as? Bool ?? false,
            allowsPostDeliveryBilling: dict["allowsPostDeliveryBilling"] as? Bool ?? false,
            notes: dict["notes"] as? String ?? "",
            createdAt: (dict["createdAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date()
        )
    }

    func toDict() -> [String: Any] {
        [
            "name": name,
            "ruleDescription": ruleDescription,
            "entryPercentage": entryPercentage,
            "intermediatePercentage": intermediatePercentage,
            "deliveryPercentage": deliveryPercentage,
            "otherStages": otherStages.map { $0.toDict() },
            "numberOfInstallments": numberOfInstallments,
            "requiresEntryBeforeProduction": requiresEntryBeforeProduction,
            "requiresManualConfirmation": requiresManualConfirmation,
            "allowsPostDeliveryBilling": allowsPostDeliveryBilling,
            "notes": notes,
            "createdAt": createdAt.timeIntervalSince1970
        ]
    }
}

// MARK: - PaymentStage

struct PaymentStage: Codable, Identifiable {
    let id: String
    var label: String
    var percentage: Double
    var daysAfterOrder: Int?   // Dias após emissão do pedido

    static func fromDict(_ dict: [String: Any]) -> PaymentStage? {
        guard
            let id         = dict["id"] as? String,
            let label      = dict["label"] as? String,
            let percentage = dict["percentage"] as? Double
        else { return nil }
        return PaymentStage(
            id: id, label: label, percentage: percentage,
            daysAfterOrder: dict["daysAfterOrder"] as? Int
        )
    }

    func toDict() -> [String: Any] {
        var d: [String: Any] = ["id": id, "label": label, "percentage": percentage]
        if let d2 = daysAfterOrder { d["daysAfterOrder"] = d2 }
        return d
    }
}
