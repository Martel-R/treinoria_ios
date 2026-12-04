import SwiftUI

struct LoginView: View {
    @ObservedObject private var sessionManager = SessionManager.shared
    @ObservedObject private var repository = TreinorIARepository.shared

    @State private var isSignUpMode: Bool = false
    @State private var email: String = SessionManager.shared.currentEmail
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var fullName: String = ""
    @State private var cpf: String = ""
    @State private var whatsapp: String = ""
    @State private var city: String = "Macapá"
    @State private var stateUf: String = "AP"
    @State private var accountRole: String = "athlete"
    @State private var cref: String = ""

    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil

    var passwordsMatch: Bool {
        password.count >= 6 && password == confirmPassword
    }

    var body: some View {
        ZStack {
            TreinorIATheme.backgroundPrimary.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    // Header Logo
                    VStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 24)
                                .fill(TreinorIATheme.emeraldPrimary.opacity(0.18))
                                .frame(width: 76, height: 76)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(TreinorIATheme.emeraldPrimary.opacity(0.45), lineWidth: 1.5)
                                )
                            Image(systemName: "dumbbell.fill")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(TreinorIATheme.emeraldPrimary)
                        }
                        Text("TreinorIA PRO")
                            .font(.system(size: 28, weight: .black))
                            .foregroundColor(TreinorIATheme.textPrimary)
                        Text("Alta Performance, Biomecânica IA & CrossFit • iOS")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(TreinorIATheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 24)

                    // Seletor Entrar / Criar Conta
                    HStack(spacing: 8) {
                        Button {
                            withAnimation { isSignUpMode = false; errorMessage = nil }
                        } label: {
                            Text("Entrar na Conta")
                                .font(.system(size: 13, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(!isSignUpMode ? TreinorIATheme.emeraldPrimary : Color.clear)
                                .foregroundColor(!isSignUpMode ? Color.black : TreinorIATheme.textSecondary)
                                .cornerRadius(12)
                        }

                        Button {
                            withAnimation { isSignUpMode = true; errorMessage = nil }
                        } label: {
                            Text("Criar Conta")
                                .font(.system(size: 13, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(isSignUpMode ? TreinorIATheme.emeraldPrimary : Color.clear)
                                .foregroundColor(isSignUpMode ? Color.black : TreinorIATheme.textSecondary)
                                .cornerRadius(12)
                        }
                    }
                    .padding(4)
                    .background(TreinorIATheme.surfaceCard)
                    .cornerRadius(14)

                    // Card do Formulário
                    VStack(alignment: .leading, spacing: 14) {
                        if isSignUpMode {
                            Text("Tipo de Perfil")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(TreinorIATheme.textSecondary)

                            HStack(spacing: 10) {
                                roleChoiceButton(title: "Atleta / Aluno", role: "athlete", icon: "figure.strengthtraining.traditional")
                                roleChoiceButton(title: "Personal / Coach", role: "trainer", icon: "person.badge.shield.checkmark.fill")
                            }

                            customTextField(title: "Nome Completo *", placeholder: "Ex: Gabriel Nascimento", text: $fullName)
                            customTextField(title: "CPF (11 dígitos) *", placeholder: "000.000.000-00", text: $cpf, keyboard: .numberPad)
                            customTextField(title: "WhatsApp com DDD *", placeholder: "96981167568", text: $whatsapp, keyboard: .phonePad)

                            HStack(spacing: 10) {
                                customTextField(title: "Cidade", placeholder: "Macapá", text: $city)
                                customTextField(title: "UF", placeholder: "AP", text: $stateUf)
                                    .frame(width: 80)
                            }

                            if accountRole == "trainer" {
                                customTextField(title: "Registro CREF", placeholder: "000000-G/AP", text: $cref)
                            }
                        }

                        customTextField(
                            title: "Seu E-mail *",
                            placeholder: "voce@email.com",
                            text: $email,
                            keyboard: .emailAddress,
                            autocapitalization: .never
                        )

                        VStack(alignment: .leading, spacing: 6) {
                            Text(isSignUpMode ? "Crie sua Senha (mín. 6 caracteres) *" : "Sua Senha *")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(TreinorIATheme.textSecondary)
                            SecureField("••••••••", text: $password)
                                .padding(13)
                                .background(TreinorIATheme.backgroundPrimary)
                                .foregroundColor(TreinorIATheme.textPrimary)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(TreinorIATheme.borderSubtle, lineWidth: 1)
                                )
                        }

                        if isSignUpMode {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Confirme sua Senha *")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(TreinorIATheme.textSecondary)
                                SecureField("••••••••", text: $confirmPassword)
                                    .padding(13)
                                    .background(TreinorIATheme.backgroundPrimary)
                                    .foregroundColor(TreinorIATheme.textPrimary)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(
                                                confirmPassword.isEmpty
                                                    ? TreinorIATheme.borderSubtle
                                                    : (passwordsMatch ? TreinorIATheme.emeraldPrimary : TreinorIATheme.roseAlert),
                                                lineWidth: 1
                                            )
                                    )
                                if !confirmPassword.isEmpty {
                                    Text(passwordsMatch ? "✓ Senhas conferem!" : "As senhas não conferem (mín. 6 caracteres)")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(passwordsMatch ? TreinorIATheme.emeraldPrimary : TreinorIATheme.roseAlert)
                                }
                            }
                        }

                        if let err = errorMessage {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(TreinorIATheme.roseAlert)
                                Text(err)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(TreinorIATheme.roseAlert)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(TreinorIATheme.roseAlert.opacity(0.12))
                            .cornerRadius(12)
                        }

                        Button {
                            Task {
                                await submitAuth()
                            }
                        } label: {
                            HStack(spacing: 8) {
                                if isLoading {
                                    ProgressView()
                                        .tint(.black)
                                }
                                Text(isSignUpMode ? "Criar Conta e Entrar" : "Entrar no TreinorIA")
                                    .font(.system(size: 15, weight: .black))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(TreinorIATheme.emeraldPrimary)
                            .foregroundColor(.black)
                            .cornerRadius(14)
                        }
                        .disabled(isLoading || (isSignUpMode && !passwordsMatch))
                        .opacity((isLoading || (isSignUpMode && !passwordsMatch)) ? 0.6 : 1.0)
                        .padding(.top, 6)
                    }
                    .athleteCard()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
    }

    private func roleChoiceButton(title: String, role: String, icon: String) -> some View {
        let selected = accountRole == role
        return Button {
            accountRole = role
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .bold))
                Text(title)
                    .font(.system(size: 12, weight: .bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(selected ? TreinorIATheme.emeraldPrimary.opacity(0.2) : TreinorIATheme.backgroundPrimary)
            .foregroundColor(selected ? TreinorIATheme.emeraldPrimary : TreinorIATheme.textSecondary)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(selected ? TreinorIATheme.emeraldPrimary : TreinorIATheme.borderSubtle, lineWidth: 1)
            )
        }
    }

    private func customTextField(
        title: String,
        placeholder: String,
        text: Binding<String>,
        keyboard: UIKeyboardType = .default,
        autocapitalization: TextInputAutocapitalization = .words
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(TreinorIATheme.textSecondary)
            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(autocapitalization)
                .autocorrectionDisabled(true)
                .padding(13)
                .background(TreinorIATheme.backgroundPrimary)
                .foregroundColor(TreinorIATheme.textPrimary)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(TreinorIATheme.borderSubtle, lineWidth: 1)
                )
        }
    }

    private func submitAuth() async {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Informe seu e-mail e sua senha."
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let result: GymUsersAuthResult
            if isSignUpMode {
                let cleanCpf = cpf.filter { $0.isNumber }
                guard !fullName.trimmingCharacters(in: .whitespaces).isEmpty else {
                    errorMessage = "Informe seu nome completo."
                    return
                }
                guard cleanCpf.count == 11 else {
                    errorMessage = "Informe um CPF válido com 11 dígitos."
                    return
                }
                result = try await SupabaseService.shared.registerInGymUsersTable(
                    email: cleanEmail,
                    password: password,
                    name: fullName,
                    accountRole: accountRole,
                    cpf: cleanCpf,
                    whatsapp: whatsapp,
                    city: city,
                    state: stateUf,
                    cref: cref
                )
            } else {
                result = try await SupabaseService.shared.authenticateInGymUsersTable(
                    email: cleanEmail,
                    password: password
                )
            }

            if result.ok, let user = result.user, let token = result.accessToken, !token.isEmpty {
                sessionManager.saveGymUsersSession(
                    userId: user.id,
                    accessToken: token,
                    email: user.email,
                    name: user.name ?? "Atleta",
                    role: user.accountRole ?? "athlete",
                    unlockImmediately: true
                )
                await repository.loadAllUserData()
            } else {
                errorMessage = result.error ?? result.message ?? "E-mail ou senha incorretos."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
