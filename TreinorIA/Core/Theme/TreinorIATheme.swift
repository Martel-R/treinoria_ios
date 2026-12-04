import SwiftUI

enum TreinorIATheme {
    static let backgroundPrimary = Color(red: 0.039, green: 0.059, blue: 0.110)   // #0A0F1C
    static let surfaceCard = Color(red: 0.067, green: 0.094, blue: 0.153)         // #111827
    static let surfaceElevated = Color(red: 0.118, green: 0.161, blue: 0.231)     // #1E293B
    static let emeraldPrimary = Color(red: 0.063, green: 0.725, blue: 0.506)      // #10B981
    static let cyanAccent = Color(red: 0.024, green: 0.714, blue: 0.831)          // #06B6D4
    static let amberWarning = Color(red: 0.961, green: 0.620, blue: 0.043)        // #F59E0B
    static let roseAlert = Color(red: 0.957, green: 0.247, blue: 0.369)           // #F43F5E
    static let violetPro = Color(red: 0.545, green: 0.361, blue: 0.965)           // #8B5CF6
    static let textPrimary = Color(red: 0.973, green: 0.980, blue: 0.988)         // #F8FAFC
    static let textSecondary = Color(red: 0.580, green: 0.639, blue: 0.722)       // #94A3B8
    static let borderSubtle = Color.white.opacity(0.08)
}

struct AthleteCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(TreinorIATheme.surfaceCard)
            .cornerRadius(18)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(TreinorIATheme.borderSubtle, lineWidth: 1)
            )
    }
}

extension View {
    func athleteCard() -> some View {
        modifier(AthleteCardModifier())
    }
}
