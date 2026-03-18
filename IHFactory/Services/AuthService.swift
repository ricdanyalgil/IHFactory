import Foundation
import Firebase
import FirebaseAuth

// MARK: - AuthService

class AuthService {

    static let shared = AuthService()
    private init() {}

    // MARK: Login

    func login(email: String, password: String) async throws -> FirebaseAuth.User {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        return result.user
    }

    // MARK: Logout

    func logout() throws {
        try Auth.auth().signOut()
    }

    // MARK: Send Password Reset

    func sendPasswordReset(to email: String) async throws {
        try await Auth.auth().sendPasswordReset(withEmail: email)
    }

    // MARK: Create User (called from admin panel)

    func createUser(email: String, password: String) async throws -> String {
        // Uses secondary app instance so admin stays logged in
        let secondaryApp: FirebaseApp
        if let existing = FirebaseApp.app(name: "secondary") {
            secondaryApp = existing
        } else {
            let opts = FirebaseApp.app()!.options
            FirebaseApp.configure(name: "secondary", options: opts)
            secondaryApp = FirebaseApp.app(name: "secondary")!
        }
        let secondAuth = Auth.auth(app: secondaryApp)
        let result = try await secondAuth.createUser(withEmail: email, password: password)
        return result.user.uid
    }

    // MARK: Change Password

    func changePassword(to newPassword: String) async throws {
        guard let user = Auth.auth().currentUser else {
            throw AppError.notAuthenticated
        }
        try await user.updatePassword(to: newPassword)
    }

    // MARK: Auth State Listener

    func addStateListener(_ handler: @escaping (FirebaseAuth.User?) -> Void) -> AuthStateDidChangeListenerHandle {
        Auth.auth().addStateDidChangeListener { _, user in
            handler(user)
        }
    }

    func removeListener(_ handle: AuthStateDidChangeListenerHandle) {
        Auth.auth().removeStateDidChangeListener(handle)
    }

    var currentFirebaseUID: String? {
        Auth.auth().currentUser?.uid
    }
}

// MARK: - AppError

enum AppError: LocalizedError {
    case notAuthenticated
    case documentNotFound
    case permissionDenied
    case invalidData(String)
    case networkError(String)

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:      return "Sessão expirada. Faça login novamente."
        case .documentNotFound:      return "Registro não encontrado."
        case .permissionDenied:      return "Acesso negado."
        case .invalidData(let msg):  return "Dados inválidos: \(msg)"
        case .networkError(let msg): return "Erro de rede: \(msg)"
        }
    }
}
