import Foundation

final class SessionManager: ObservableObject {
    static let shared = SessionManager()

    private let defaults = UserDefaults.standard
    private let keyUserId = "treinoria_ios_user_id"
    private let keyAccessToken = "treinoria_ios_access_token"
    private let keyUserEmail = "treinoria_ios_user_email"
    private let keyUserName = "treinoria_ios_user_name"
    private let keyAccountRole = "treinoria_ios_account_role"
    private let keyBiometricUnlocked = "treinoria_ios_biometric_unlocked"

    @Published var isAuthenticated: Bool = false
    @Published var isBiometricUnlocked: Bool = false
    @Published var currentUserId: String? = nil
    @Published var currentEmail: String = ""
    @Published var currentUserName: String = "Atleta"
    @Published var currentAccountRole: String = "athlete"

    private init() {
        loadSavedSession()
    }

    func loadSavedSession() {
        let uid = defaults.string(forKey: keyUserId)
        let token = defaults.string(forKey: keyAccessToken)
        currentUserId = uid
        currentEmail = defaults.string(forKey: keyUserEmail) ?? ""
        currentUserName = defaults.string(forKey: keyUserName) ?? "Atleta"
        currentAccountRole = defaults.string(forKey: keyAccountRole) ?? "athlete"
        if let uid = uid, !uid.isEmpty, let token = token, !token.isEmpty {
            isAuthenticated = true
            isBiometricUnlocked = false
        } else {
            isAuthenticated = false
            isBiometricUnlocked = false
        }
    }

    var accessToken: String? {
        defaults.string(forKey: keyAccessToken)
    }

    func saveGymUsersSession(
        userId: String,
        accessToken: String,
        email: String,
        name: String,
        role: String,
        unlockImmediately: Bool = true
    ) {
        defaults.set(userId, forKey: keyUserId)
        defaults.set(accessToken, forKey: keyAccessToken)
        defaults.set(email.lowercased().trimmingCharacters(in: .whitespacesAndNewlines), forKey: keyUserEmail)
        defaults.set(name.isEmpty ? "Atleta" : name, forKey: keyUserName)
        defaults.set(role.isEmpty ? "athlete" : role, forKey: keyAccountRole)

        DispatchQueue.main.async {
            self.currentUserId = userId
            self.currentEmail = email
            self.currentUserName = name.isEmpty ? "Atleta" : name
            self.currentAccountRole = role.isEmpty ? "athlete" : role
            self.isAuthenticated = true
            if unlockImmediately {
                self.isBiometricUnlocked = true
            }
        }
    }

    func unlockBiometricSession() {
        DispatchQueue.main.async {
            self.isBiometricUnlocked = true
        }
    }

    func clearSession() {
        defaults.removeObject(forKey: keyUserId)
        defaults.removeObject(forKey: keyAccessToken)
        defaults.removeObject(forKey: keyUserName)
        defaults.removeObject(forKey: keyAccountRole)
        defaults.removeObject(forKey: keyBiometricUnlocked)

        DispatchQueue.main.async {
            self.currentUserId = nil
            self.currentUserName = "Atleta"
            self.currentAccountRole = "athlete"
            self.isAuthenticated = false
            self.isBiometricUnlocked = false
        }
    }
}
