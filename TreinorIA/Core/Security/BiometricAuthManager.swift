import Foundation
import LocalAuthentication

final class BiometricAuthManager {
    static let shared = BiometricAuthManager()

    private init() {}

    func canUseBiometrics() -> Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }

    func biometricTypeLabel() -> String {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return "Face ID / Código do iPhone"
        }
        switch context.biometryType {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        default:
            return "Biometria iOS"
        }
    }

    func authenticate(reason: String = "Desbloqueie o TreinorIA para acessar seus treinos e evolução") async -> (Bool, String?) {
        let context = LAContext()
        context.localizedCancelTitle = "Entrar com Senha"
        var authError: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) else {
            return (false, authError?.localizedDescription ?? "Biometria não disponível neste dispositivo.")
        }

        return await withCheckedContinuation { continuation in
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { success, error in
                if success {
                    continuation.resume(returning: (true, nil))
                } else {
                    continuation.resume(returning: (false, error?.localizedDescription ?? "Autenticação cancelada."))
                }
            }
        }
    }
}
