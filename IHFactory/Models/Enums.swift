import SwiftUI
import Foundation

// MARK: - Enums

enum UserRole: String, Codable, CaseIterable {
    case admin        = "Administrador"
    case operatorRole = "Operador"
    case client       = "Cliente"
}

enum OrderStatus: String, Codable, CaseIterable {
    case draft                 = "Rascunho"
    case sent                  = "Enviado"
    case received              = "Recebido"
    case awaitingEntryPayment  = "Aguardando Entrada"
    case entryConfirmed        = "Entrada Confirmada"
    case inCommercialAnalysis  = "Em Análise Comercial"
    case inProduction          = "Em Produção"
    case inSeparation          = "Em Separação"
    case invoiced              = "Faturado"
    case readyForDelivery      = "Pronto para Entrega"
    case inTransit             = "Em Transporte"
    case delivered             = "Entregue"
    case finished              = "Finalizado"
    case cancelled             = "Cancelado"
    case blockedFinancial      = "Bloqueado por Pendência"

    var color: Color {
        switch self {
        case .draft:                return .gray
        case .sent, .received:      return .blue
        case .awaitingEntryPayment: return .orange
        case .entryConfirmed:       return .teal
        case .inCommercialAnalysis: return .cyan
        case .inProduction:         return .indigo
        case .inSeparation:         return Color(red: 0.40, green: 0.20, blue: 0.70)
        case .invoiced:             return .purple
        case .readyForDelivery:     return Color(red: 0.10, green: 0.55, blue: 0.55)
        case .inTransit:            return .cyan
        case .delivered, .finished: return .green
        case .cancelled:            return .red
        case .blockedFinancial:     return .red
        }
    }

    var icon: String {
        switch self {
        case .draft:                return "doc"
        case .sent:                 return "paperplane.fill"
        case .received:             return "tray.and.arrow.down.fill"
        case .awaitingEntryPayment: return "clock.fill"
        case .entryConfirmed:       return "checkmark.seal.fill"
        case .inCommercialAnalysis: return "person.badge.clock.fill"
        case .inProduction:         return "hammer.fill"
        case .inSeparation:         return "shippingbox.fill"
        case .invoiced:             return "doc.text.fill"
        case .readyForDelivery:     return "archivebox.fill"
        case .inTransit:            return "truck.box.fill"
        case .delivered:            return "hand.thumbsup.fill"
        case .finished:             return "flag.checkered"
        case .cancelled:            return "xmark.circle.fill"
        case .blockedFinancial:     return "lock.fill"
        }
    }

    /// True if the factory can move the order to production
    var allowsProduction: Bool {
        switch self {
        case .entryConfirmed, .inCommercialAnalysis, .received: return true
        default: return false
        }
    }
}

enum FinancialStatus: String, Codable, CaseIterable {
    case awaitingEntry       = "Aguardando Entrada"
    case entryPartiallyPaid  = "Entrada Parcial"
    case entryPaid           = "Entrada Paga"
    case balancePending      = "Saldo Pendente"
    case finalPending        = "Pagamento Final Pendente"
    case finalReceived       = "Pagamento Final Recebido"
    case fullyPaid           = "Quitado"
    case overdue             = "Inadimplente"
    case invoicedInInstall   = "Faturado a Prazo"
    case cancelled           = "Cancelado"

    var color: Color {
        switch self {
        case .awaitingEntry, .balancePending, .finalPending: return .orange
        case .entryPartiallyPaid:  return .yellow
        case .entryPaid:           return .teal
        case .finalReceived:       return Color(red: 0.20, green: 0.65, blue: 0.50)
        case .fullyPaid:           return .green
        case .overdue:             return .red
        case .invoicedInInstall:   return .blue
        case .cancelled:           return .gray
        }
    }
}

enum ClientStatus: String, Codable, CaseIterable {
    case active   = "Ativo"
    case inactive = "Inativo"
    case blocked  = "Bloqueado"

    var color: Color {
        switch self {
        case .active:   return .green
        case .inactive: return .gray
        case .blocked:  return .red
        }
    }
}

enum PaymentMethod: String, Codable, CaseIterable {
    case pix         = "Pix"
    case ted         = "TED"
    case boleto      = "Boleto"
    case bankCheck   = "Cheque"
    case cash        = "Dinheiro"
    case creditCard  = "Cartão de Crédito"
    case other       = "Outro"
}
