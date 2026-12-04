import SwiftUI

struct BiometricLockView: View {
    @ObservedObject private var sessionManager = SessionManager.shared
    @State private var errorMessage: String? = nil

    var body: some View {
        ZStack {
            TreinorIATheme.backgroundPrimary.ignoresSafeArea()

            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(TreinorIATheme.emeraldPrimary.opacity(0.15))
                        .frame(width: 96, height: 96)
                    Image(systemName: "faceid")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(TreinorIATheme.emeraldPrimary)
                }

                VStack(spacing: 8) {
                    Text("Olá, \(sessionManager.currentUserName)!")
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(TreinorIATheme.textPrimary)
                    Text("Desbloqueie com \(BiometricAuthManager.shared.biometricTypeLabel()) para acessar seus treinos")
                        .font(.system(size: 13))
                        .foregroundColor(TreinorIATheme.textSecondary)
                        .multilineTextAlignment(.center)
                }

                if let err = errorMessage {
                    Text(err)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(TreinorIATheme.amberWarning)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 12) {
                    Button {
                        Task { await triggerBiometrics() }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "faceid")
                            Text("Desbloquear com \(BiometricAuthManager.shared.biometricTypeLabel())")
                                .font(.system(size: 15, weight: .black))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(TreinorIATheme.emeraldPrimary)
                        .foregroundColor(.black)
                        .cornerRadius(14)
                    }

                    Button {
                        sessionManager.clearSession()
                    } label: {
                        Text("Entrar com outro E-mail e Senha")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(TreinorIATheme.textSecondary)
                            .padding(.vertical, 10)
                    }
                }
                .padding(.horizontal, 28)
            }
            .padding(24)
            .onAppear {
                Task { await triggerBiometrics() }
            }
        }
    }

    private func triggerBiometrics() async {
        guard BiometricAuthManager.shared.canUseBiometrics() else {
            sessionManager.unlockBiometricSession()
            return
        }
        let (success, err) = await BiometricAuthManager.shared.authenticate()
        if success {
            sessionManager.unlockBiometricSession()
        } else {
            errorMessage = err
        }
    }
}
