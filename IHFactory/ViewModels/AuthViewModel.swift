import Foundation
import Combine
import FirebaseFirestore

// MARK: - AuthViewModel

@MainActor
class AuthViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var mustChangePassword = false

    private var authHandle: AuthStateDidChangeListenerHandle?
    private let auth = AuthService.shared
    private let db   = FirestoreService.shared

    // MARK: - Auth State Listener

    func listenAuthState() {
        authHandle = auth.addStateListener { [weak self] firebaseUser in
            guard let self = self else { return }
            if let uid = firebaseUser?.uid {
                Task {
                    await self.loadUserProfile(uid: uid)
                }
            } else {
                self.currentUser = nil
                self.isAuthenticated = false
            }
        }
    }

    private func loadUserProfile(uid: String) async {
        guard let data = try? await db.getDocument(collection: FirestoreCollection.users, id: uid) else {
            return
        }
        if let user = User.fromDict(data, id: uid) {
            currentUser       = user
            isAuthenticated   = true
            mustChangePassword = user.mustChangePassword
        }
    }

    // MARK: - Login

    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let _ = try await auth.login(email: email, password: password)
            // loadUserProfile will be called by the state listener
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Logout

    func logout() {
        try? auth.logout()
        currentUser = nil
        isAuthenticated = false
    }

    // MARK: - Password Reset

    func sendPasswordReset(email: String) async -> Bool {
        isLoading = true
        do {
            try await auth.sendPasswordReset(to: email)
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }

    // MARK: - Change Password

    func changePassword(to newPassword: String) async -> Bool {
        isLoading = true
        do {
            try await auth.changePassword(to: newPassword)
            // Mark mustChangePassword = false
            if let uid = currentUser?.id {
                try? await db.update(
                    collection: FirestoreCollection.users,
                    id: uid,
                    data: ["mustChangePassword": false]
                )
                currentUser?.mustChangePassword = false
                mustChangePassword = false
            }
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }

    // MARK: Helpers

    var isAdmin: Bool    { currentUser?.role == .admin }
    var isOperator: Bool { currentUser?.role == .operatorRole }
    var isClient: Bool   { currentUser?.role == .client }
    var companyId: String { currentUser?.companyId ?? "" }
}
