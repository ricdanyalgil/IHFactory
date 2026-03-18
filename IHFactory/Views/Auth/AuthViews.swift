import SwiftUI

// MARK: - Splash Screen

struct SplashScreen: View {
    @Binding var showSplash: Bool
    @State private var scale: Double  = 0.7
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            AppColors.gradientPrimary.ignoresSafeArea()
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(AppColors.accent.opacity(0.15))
                        .frame(width: 120, height: 120)
                        .blur(radius: 20)
                    Image(systemName: "building.2.fill")
                        .font(.system(size: 58))
                        .foregroundStyle(AppColors.accent)
                }
                VStack(spacing: 6) {
                    Text("IH-Factory")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Portal B2B de Pedidos")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                    Text("by Fintih")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.4))
                }
            }
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.75)) {
                scale = 1.0; opacity = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                withAnimation(.easeInOut(duration: 0.4)) { showSplash = false }
            }
        }
    }
}

// MARK: - Login Screen

struct LoginScreen: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var dataService: DataService
    @State private var email    = ""
    @State private var password = ""
    @State private var showRecovery  = false
    @State private var showDevPicker = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    Spacer().frame(height: 30)

                    // Logo
                    VStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(AppColors.accent.opacity(0.10))
                                .frame(width: 90, height: 90)
                            Image(systemName: "building.2.fill")
                                .font(.system(size: 42))
                                .foregroundStyle(AppColors.accent)
                        }
                        Text("IH-Factory")
                            .font(.title.bold())
                            .foregroundStyle(AppColors.primary)
                        Text("Faça login para continuar")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // Form
                    VStack(spacing: 16) {
                        FormField(label: "E-mail", placeholder: "seu@email.com",
                                  text: $email, keyboardType: .emailAddress,
                                  autocapitalization: .never)
                        FormField(label: "Senha", placeholder: "••••••",
                                  text: $password, isSecure: true)
                    }
                    .padding(.horizontal)

                    if let err = authVM.errorMessage {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.circle.fill")
                            Text(err)
                        }
                        .font(.caption)
                        .foregroundStyle(.red)
                        .padding(.horizontal)
                    }

                    VStack(spacing: 12) {
                        Button {
                            Task { await authVM.login(email: email, password: password) }
                        } label: {
                            HStack {
                                if authVM.isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Image(systemName: "arrow.right.circle.fill")
                                }
                                Text("Entrar")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.accent)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(authVM.isLoading || email.isEmpty || password.isEmpty)
                        .padding(.horizontal)

                        Button("Esqueceu a senha?") { showRecovery = true }
                            .font(.subheadline)
                            .foregroundStyle(AppColors.accent)
                    }

                    Divider().padding(.horizontal, 40)

                    // Dev quick-picker
                    Button {
                        showDevPicker = true
                    } label: {
                        Label("Acesso Rápido (Demonstração)", systemImage: "person.crop.circle.badge.questionmark")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.bottom, 40)
                }
            }
            .background(AppColors.background)
            .sheet(isPresented: $showRecovery) { PasswordRecoverySheet() }
            .sheet(isPresented: $showDevPicker) { DevProfilePicker() }
        }
    }
}

// MARK: - Password Recovery Sheet

struct PasswordRecoverySheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authVM: AuthViewModel
    @State private var email = ""
    @State private var sent  = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    Spacer().frame(height: 24)
                    Image(systemName: "envelope.badge.shield.half.filled")
                        .font(.system(size: 52))
                        .foregroundStyle(AppColors.accent)

                    VStack(spacing: 8) {
                        Text("Recuperar Senha")
                            .font(.title2.bold())
                        Text("Informe seu e-mail para receber as instruções de redefinição de senha.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    if sent {
                        Label("Instruções enviadas para \(email)", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.subheadline)
                            .padding(.horizontal)
                    } else {
                        FormField(label: "E-mail cadastrado", placeholder: "seu@email.com",
                                  text: $email, keyboardType: .emailAddress, autocapitalization: .never)
                            .padding(.horizontal)

                        Button {
                            Task {
                                let ok = await authVM.sendPasswordReset(email: email)
                                if ok { withAnimation { sent = true } }
                            }
                        } label: {
                            HStack {
                                if authVM.isLoading { ProgressView().tint(.white) }
                                else { Image(systemName: "envelope.fill") }
                                Text("Enviar instruções").fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.accent)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(email.isEmpty || !email.isValidEmail || authVM.isLoading)
                        .padding(.horizontal)
                    }
                }
            }
            .background(AppColors.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Fechar") { dismiss() } } }
        }
    }
}

// MARK: - Change Password View (first login)

struct ChangePasswordView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var newPassword     = ""
    @State private var confirmPassword = ""
    @State private var showSuccess     = false

    private var isValid: Bool {
        newPassword.count >= 6 && newPassword == confirmPassword
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    Spacer().frame(height: 24)
                    Image(systemName: "lock.rotation.open")
                        .font(.system(size: 52))
                        .foregroundStyle(AppColors.accent)

                    VStack(spacing: 8) {
                        Text("Defina sua Nova Senha")
                            .font(.title2.bold())
                        Text("Por segurança, crie uma senha pessoal para o seu acesso.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    VStack(spacing: 16) {
                        FormField(label: "Nova senha (mín. 6 caracteres)",
                                  placeholder: "••••••", text: $newPassword, isSecure: true)
                        FormField(label: "Confirmar nova senha",
                                  placeholder: "••••••", text: $confirmPassword, isSecure: true)
                    }
                    .padding(.horizontal)

                    if !confirmPassword.isEmpty && newPassword != confirmPassword {
                        Label("As senhas não coincidem", systemImage: "xmark.circle.fill")
                            .font(.caption).foregroundStyle(.red)
                    }

                    if let err = authVM.errorMessage {
                        Label(err, systemImage: "exclamationmark.circle.fill")
                            .font(.caption).foregroundStyle(.red).padding(.horizontal)
                    }

                    Button {
                        Task {
                            let ok = await authVM.changePassword(to: newPassword)
                            if ok { showSuccess = true }
                        }
                    } label: {
                        HStack {
                            if authVM.isLoading { ProgressView().tint(.white) }
                            else { Image(systemName: "checkmark.shield.fill") }
                            Text("Salvar Senha").fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isValid ? AppColors.secondaryAccent : Color.gray)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(!isValid || authVM.isLoading)
                    .padding(.horizontal)
                }
            }
            .background(AppColors.background)
            .navigationTitle("Primeiro Acesso")
        }
    }
}

// MARK: - Dev Profile Picker

struct DevProfilePicker: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var dataService: DataService
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    Text("Selecione um perfil para acesso rápido sem senha")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()

                    ForEach(dataService.users) { user in
                        Button {
                            // Dev mode: bypass Firebase Auth and inject user directly
                            Task { @MainActor in
                                authVM.currentUser     = user
                                authVM.isAuthenticated = true
                                dismiss()
                            }
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: iconFor(user.role))
                                    .font(.title2)
                                    .foregroundStyle(colorFor(user.role))
                                    .frame(width: 44, height: 44)
                                    .background(colorFor(user.role).opacity(0.12))
                                    .clipShape(Circle())
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(user.fullName).font(.subheadline.bold()).foregroundStyle(AppColors.primary)
                                    Text(user.role.rawValue).font(.caption).foregroundStyle(.secondary)
                                    Text(user.email).font(.caption2).foregroundStyle(.tertiary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                            }
                            .padding()
                            .background(AppColors.cardBg)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Modo Demonstração")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Fechar") { dismiss() } } }
        }
    }

    func iconFor(_ role: UserRole) -> String {
        switch role { case .admin: return "shield.fill"; case .operatorRole: return "wrench.fill"; case .client: return "person.fill" }
    }
    func colorFor(_ role: UserRole) -> Color {
        switch role { case .admin: return .red; case .operatorRole: return .orange; case .client: return AppColors.accent }
    }
}
