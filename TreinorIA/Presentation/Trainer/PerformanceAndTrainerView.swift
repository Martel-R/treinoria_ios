import SwiftUI

struct PerformanceAndTrainerView: View {
    @ObservedObject private var sessionManager = SessionManager.shared
    @ObservedObject private var repository = TreinorIARepository.shared

    var isTrainerOrAdmin: Bool {
        let role = (repository.profile?.accountRole ?? sessionManager.currentAccountRole).lowercased()
        return ["trainer", "gym", "admin"].contains(role)
    }

    var totalVolumeLoadedKg: Double {
        repository.recentSessions.reduce(0.0) { $0 + $1.totalVolumeKg }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TreinorIATheme.backgroundPrimary.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text(isTrainerOrAdmin ? "Studio Personal & Desempenho" : "Desempenho & Histórico")
                            .font(.system(size: 22, weight: .black))
                            .foregroundColor(TreinorIATheme.textPrimary)

                        // 1. KPIs de Performance
                        HStack(spacing: 12) {
                            kpiCard(
                                title: "Treinos Concluídos",
                                value: "\(repository.recentSessions.count)",
                                subtitle: "Sessões registradas",
                                color: TreinorIATheme.emeraldPrimary
                            )
                            kpiCard(
                                title: "Volume Acumulado",
                                value: String(format: "%.0f kg", totalVolumeLoadedKg),
                                subtitle: "Tonelagem movida",
                                color: TreinorIATheme.cyanAccent
                            )
                        }

                        // 2. Carteira de Alunos do Personal Trainer (quando logado como Trainer / Admin)
                        if isTrainerOrAdmin {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Label("CARTEIRA DE ALUNOS (\(repository.trainerStudents.count))", systemImage: "person.2.badge.gearshape.fill")
                                        .font(.system(size: 11, weight: .black))
                                        .foregroundColor(TreinorIATheme.emeraldPrimary)
                                    Spacer()
                                }

                                if repository.trainerStudents.isEmpty {
                                    Text("Nenhum aluno vinculado ainda na sua carteira.")
                                        .font(.system(size: 13))
                                        .foregroundColor(TreinorIATheme.textSecondary)
                                } else {
                                    ForEach(repository.trainerStudents) { student in
                                        HStack {
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(student.studentName)
                                                    .font(.system(size: 14, weight: .bold))
                                                    .foregroundColor(TreinorIATheme.textPrimary)
                                                Text("Objetivo: \(student.studentGoal) • \(student.studentEmail ?? "Ativo")")
                                                    .font(.system(size: 11))
                                                    .foregroundColor(TreinorIATheme.textSecondary)
                                            }
                                            Spacer()
                                            Text(student.status.uppercased())
                                                .font(.system(size: 10, weight: .black))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(TreinorIATheme.emeraldPrimary.opacity(0.2))
                                                .foregroundColor(TreinorIATheme.emeraldPrimary)
                                                .cornerRadius(6)
                                        }
                                        .padding(12)
                                        .background(TreinorIATheme.backgroundPrimary)
                                        .cornerRadius(10)
                                    }
                                }
                            }
                            .athleteCard()
                        }

                        // 3. Histórico de Sessões de Treino
                        VStack(alignment: .leading, spacing: 12) {
                            Label("HISTÓRICO DE SESSÕES CONCLUÍDAS", systemImage: "clock.arrow.circlepath")
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(TreinorIATheme.amberWarning)

                            if repository.recentSessions.isEmpty {
                                Text("Nenhuma sessão registrada ainda. Conclua seu primeiro treino na aba Treino!")
                                    .font(.system(size: 13))
                                    .foregroundColor(TreinorIATheme.textSecondary)
                            } else {
                                ForEach(repository.recentSessions) { session in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(session.title)
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(TreinorIATheme.textPrimary)
                                            Text("\(String(session.startedAt.prefix(10))) • \(session.durationMinutes ?? 45) min • \(session.feeling ?? "Ótimo")")
                                                .font(.system(size: 11))
                                                .foregroundColor(TreinorIATheme.textSecondary)
                                        }
                                        Spacer()
                                        Text(String(format: "%.0f kg", session.totalVolumeKg))
                                            .font(.system(size: 13, weight: .black, design: .monospaced))
                                            .foregroundColor(TreinorIATheme.emeraldPrimary)
                                    }
                                    .padding(12)
                                    .background(TreinorIATheme.backgroundPrimary)
                                    .cornerRadius(10)
                                }
                            }
                        }
                        .athleteCard()
                    }
                    .padding(18)
                }
            }
        }
    }

    private func kpiCard(title: String, value: String, subtitle: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(TreinorIATheme.textSecondary)
            Text(value)
                .font(.system(size: 22, weight: .black, design: .monospaced))
                .foregroundColor(color)
            Text(subtitle)
                .font(.system(size: 10))
                .foregroundColor(TreinorIATheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .athleteCard()
    }
}
