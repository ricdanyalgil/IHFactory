import Foundation

// MARK: - User

struct User: Identifiable, Codable {
    let id: String
    var fullName: String
    var email: String
    var role: UserRole
    var companyId: String?
    var isActive: Bool
    var mustChangePassword: Bool
    var createdAt: Date
    var updatedAt: Date

    // Firestore document key → same as id
    static func fromDict(_ dict: [String: Any], id: String) -> User? {
        guard
            let fullName = dict["fullName"] as? String,
            let email    = dict["email"] as? String,
            let roleRaw  = dict["role"] as? String,
            let role     = UserRole(rawValue: roleRaw),
            let isActive = dict["isActive"] as? Bool
        else { return nil }

        return User(
            id: id,
            fullName: fullName,
            email: email,
            role: role,
            companyId: dict["companyId"] as? String,
            isActive: isActive,
            mustChangePassword: dict["mustChangePassword"] as? Bool ?? false,
            createdAt: (dict["createdAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date(),
            updatedAt: (dict["updatedAt"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? Date()
        )
    }

    func toDict() -> [String: Any] {
        var d: [String: Any] = [
            "fullName": fullName,
            "email": email,
            "role": role.rawValue,
            "isActive": isActive,
            "mustChangePassword": mustChangePassword,
            "createdAt": createdAt.timeIntervalSince1970,
            "updatedAt": Date().timeIntervalSince1970
        ]
        if let cid = companyId { d["companyId"] = cid }
        return d
    }
}

// MARK: - Internal Operator Permission

struct OperatorPermission: Identifiable, Codable {
    let id: String
    var userId: String
    var canEditClients: Bool
    var canEditProducts: Bool
    var canUpdateOrderStatus: Bool
    var canLogPayments: Bool
    var canViewReports: Bool
    var canManageUsers: Bool
}
