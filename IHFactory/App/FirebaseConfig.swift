import Foundation

// MARK: - Firestore Collection Names
enum FirestoreCollection {
    static let users         = "users"
    static let companies     = "companies"
    static let products      = "products"
    static let categories    = "categories"
    static let paymentRules  = "paymentRules"
    static let orders        = "orders"
    static let orderItems    = "orderItems"
    static let orderEvents   = "orderEvents"
    static let customPrices  = "customPrices"
    static let payments      = "payments"
    static let notifications = "notifications"
    static let auditLogs     = "auditLogs"
    static let permissions   = "permissions"
}

// MARK: - App Constants
enum AppConstants {
    static let appName       = "IH-Factory"
    static let bundleId      = "com.fintih.ihfactory"
    static let supportEmail  = "suporte@ihfactory.com"
    static let appVersion    = "1.0.0"
}

// MARK: - UserDefaults Keys
enum UDKeys {
    static let hasSeenOnboarding = "hasSeenOnboarding"
    static let mustChangePassword = "mustChangePassword"
}
