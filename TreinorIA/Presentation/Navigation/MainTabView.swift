import SwiftUI

struct MainTabView: View {
    @ObservedObject private var sessionManager = SessionManager.shared
    @ObservedObject private var repository = TreinorIARepository.shared
    @State private var selectedTab: Int = 0

    var isTrainerOrAdmin: Bool {
        let role = (repository.profile?.accountRole ?? sessionManager.currentAccountRole).lowercased()
        return ["trainer", "gym", "admin"].contains(role)
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(onStartWorkoutTab: {
                selectedTab = 1
            })
            .tabItem {
                Label("Início", systemImage: "house.fill")
            }
            .tag(0)

            ActiveWorkoutView()
                .tabItem {
                    Label("Treino", systemImage: "dumbbell.fill")
                }
                .tag(1)

            NutritionEvolutionView()
                .tabItem {
                    Label("Nutri & Corpo", systemImage: "fork.knife")
                }
                .tag(2)

            PerformanceAndTrainerView()
                .tabItem {
                    Label(
                        isTrainerOrAdmin ? "Personal" : "Desempenho",
                        systemImage: isTrainerOrAdmin ? "person.2.fill" : "chart.bar.xaxis"
                    )
                }
                .tag(3)
        }
        .tint(TreinorIATheme.emeraldPrimary)
        .preferredColorScheme(.dark)
        .task {
            await repository.loadAllUserData()
        }
    }
}
