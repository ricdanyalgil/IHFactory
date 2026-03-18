import SwiftUI
import Firebase

@main
struct IHFactoryApp: App {
    @StateObject private var authVM = AuthViewModel()
    @StateObject private var dataService = DataService()
    @State private var showSplash = true

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashScreen(showSplash: $showSplash)
                        .transition(.opacity)
                } else if authVM.isAuthenticated {
                    MainRouter()
                        .environmentObject(authVM)
                        .environmentObject(dataService)
                        .transition(.opacity)
                } else {
                    LoginScreen()
                        .environmentObject(authVM)
                        .environmentObject(dataService)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.35), value: showSplash)
            .animation(.easeInOut(duration: 0.35), value: authVM.isAuthenticated)
            .onAppear {
                authVM.listenAuthState()
            }
        }
    }
}
