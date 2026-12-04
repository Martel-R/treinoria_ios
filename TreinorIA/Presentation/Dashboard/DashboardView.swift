import SwiftUI

struct DashboardView: View {
    @ObservedObject private var sessionManager = SessionManager.shared
    @ObservedObject private var repository = TreinorIARepository.shared
    var onStartWorkoutTab: () -> Void

    var displayName: String {
        repository.profile?.name ?? sessionManager.currentUserName
    }

    var gymBadgeLabel: String {
        if let brand = repository.profile?.gymBrandName, !brand.isEmpty {
            return brand
        }
        return "TreinorIA PRO • Acesso Ativo"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TreinorIATheme.backgroundPrimary.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        // 1. Header do Atleta
                        HStack(alignment: .center, spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(TreinorIATheme.emeraldPrimary.opacity(0.2))
                                    .frame(width: 52, height: 52)
                                Text(String(displayName.prefix(1)).uppercased())
                                    .font(.system(size: 22, weight: .black))
                                    .foregroundColor(TreinorIATheme.emeraldPrimary)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Olá, \(displayName)")
                                    .font(.system(size: 20, weight: .black))
                                    .foregroundColor(TreinorIATheme.textPrimary)
                                HStack(spacing: 6) {
                                    Text(gymBadgeLabel)
                                        .font(.system(size: 11, weight: .bold))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(TreinorIATheme.emeraldPrimary.opacity(0.18))
                                        .foregroundColor(TreinorIATheme.emeraldPrimary)
                                        .cornerRadius(8)
                                    Text("Foco: \(repository.profile?.goal ?? "Hipertrofia")")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(TreinorIATheme.textSecondary)
                                }
                            }

                            Spacer()

                            Button {
                                sessionManager.clearSession()
                            } label: {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(TreinorIATheme.textSecondary)
                                    .padding(10)
                                    .background(TreinorIATheme.surfaceCard)
                                    .cornerRadius(12)
                            }
                        }

                        // 2. Card do Treino do Dia / WOD
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Label("TREINO DO DIA", systemImage: "flame.fill")
                                    .font(.system(size: 11, weight: .black))
                                    .foregroundColor(TreinorIATheme.emeraldPrimary)
                                Spacer()
                                if let day = repository.activePlan?.dayOfWeek {
                                    Text(day)
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(TreinorIATheme.textSecondary)
                                }
                            }

                            if let plan = repository.activePlan ?? repository.workoutPlans.first {
                                Text(plan.name)
                                    .font(.system(size: 19, weight: .black))
                                    .foregroundColor(TreinorIATheme.textPrimary)

                                if let desc = plan.description, !desc.isEmpty {
                                    Text(desc)
                                        .font(.system(size: 12))
                                        .foregroundColor(TreinorIATheme.textSecondary)
                                }

                                HStack(spacing: 14) {
                                    Label("\(plan.items.count) exercícios", systemImage: "list.bullet.clipboard")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(TreinorIATheme.textSecondary)
                                    if let by = plan.prescribedByName, !by.isEmpty {
                                        Label(by, systemImage: "person.badge.shield.checkmark")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(TreinorIATheme.cyanAccent)
                                    }
                                }

                                Button {
                                    repository.prepareActiveWorkout(plan: plan, autoStartTimer: true)
                                    onStartWorkoutTab()
                                } label: {
                                    HStack {
                                        Image(systemName: "play.fill")
                                        Text("Iniciar Treino Agora")
                                            .font(.system(size: 14, weight: .black))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .background(TreinorIATheme.emeraldPrimary)
                                    .foregroundColor(.black)
                                    .cornerRadius(12)
                                }
                            } else {
                                Text("Nenhuma ficha prescrita ainda. Acesse a aba Treino para iniciar ou escolha uma ficha.")
                                    .font(.system(size: 13))
                                    .foregroundColor(TreinorIATheme.textSecondary)
                            }
                        }
                        .athleteCard()

                        // 3. Seletor Rápido de Fichas Prescritas
                        if repository.workoutPlans.count > 1 {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("MINHAS FICHAS & PERIODIZAÇÃO (\(repository.workoutPlans.count))")
                                    .font(.system(size: 11, weight: .black))
                                    .foregroundColor(TreinorIATheme.textSecondary)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(repository.workoutPlans) { plan in
                                            let isCurrent = repository.activePlan?.id == plan.id
                                            Button {
                                                repository.prepareActiveWorkout(plan: plan, autoStartTimer: false)
                                            } label: {
                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(plan.name)
                                                        .font(.system(size: 13, weight: .bold))
                                                        .foregroundColor(isCurrent ? .black : TreinorIATheme.textPrimary)
                                                    Text("\(plan.items.count) exercícios • \(plan.dayOfWeek ?? "Livre")")
                                                        .font(.system(size: 11))
                                                        .foregroundColor(isCurrent ? .black.opacity(0.75) : TreinorIATheme.textSecondary)
                                                }
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 10)
                                                .background(isCurrent ? TreinorIATheme.emeraldPrimary : TreinorIATheme.surfaceCard)
                                                .cornerRadius(12)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // 4. Hábitos Diários (Hidratação & Creatina)
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Label("HÁBITOS DIÁRIOS & RECUPERAÇÃO", systemImage: "drop.fill")
                                    .font(.system(size: 11, weight: .black))
                                    .foregroundColor(TreinorIATheme.cyanAccent)
                                Spacer()
                                Text("\(repository.todayHabit?.waterMl ?? 0) / \(repository.todayHabit?.waterGoalMl ?? 3000) ml")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(TreinorIATheme.textPrimary)
                            }

                            ProgressView(
                                value: Double(repository.todayHabit?.waterMl ?? 0),
                                total: Double(max(1, repository.todayHabit?.waterGoalMl ?? 3000))
                            )
                            .tint(TreinorIATheme.cyanAccent)

                            HStack(spacing: 10) {
                                Button {
                                    Task { await repository.addWater(ml: 250) }
                                } label: {
                                    Text("+250ml Água")
                                        .font(.system(size: 12, weight: .bold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(TreinorIATheme.cyanAccent.opacity(0.18))
                                        .foregroundColor(TreinorIATheme.cyanAccent)
                                        .cornerRadius(10)
                                }

                                Button {
                                    Task { await repository.addWater(ml: 500) }
                                } label: {
                                    Text("+500ml Garrafa")
                                        .font(.system(size: 12, weight: .bold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(TreinorIATheme.cyanAccent.opacity(0.18))
                                        .foregroundColor(TreinorIATheme.cyanAccent)
                                        .cornerRadius(10)
                                }

                                Button {
                                    Task { await repository.toggleCreatine() }
                                } label: {
                                    let taken = repository.todayHabit?.creatineTaken ?? false
                                    HStack(spacing: 4) {
                                        Image(systemName: taken ? "checkmark.circle.fill" : "circle")
                                        Text("Creatina 5g")
                                    }
                                    .font(.system(size: 12, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(taken ? TreinorIATheme.emeraldPrimary.opacity(0.22) : TreinorIATheme.backgroundPrimary)
                                    .foregroundColor(taken ? TreinorIATheme.emeraldPrimary : TreinorIATheme.textSecondary)
                                    .cornerRadius(10)
                                }
                            }
                        }
                        .athleteCard()

                        // 5. Grade Coletiva / Aulas & CrossFit WODs da Academia
                        if !repository.gymServices.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("AULAS COLETIVAS & CROSSFIT WOD DA UNIDADE", systemImage: "calendar.badge.clock")
                                    .font(.system(size: 11, weight: .black))
                                    .foregroundColor(TreinorIATheme.amberWarning)

                                ForEach(repository.gymServices.prefix(4)) { service in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(service.name)
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(TreinorIATheme.textPrimary)
                                            Text("\(service.instructorName ?? "Coach CREF") • \(service.roomOrSpace ?? "Arena")")
                                                .font(.system(size: 11))
                                                .foregroundColor(TreinorIATheme.textSecondary)
                                        }
                                        Spacer()
                                        Text(service.timeSlots.first ?? "18:00")
                                            .font(.system(size: 12, weight: .black))
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(TreinorIATheme.amberWarning.opacity(0.18))
                                            .foregroundColor(TreinorIATheme.amberWarning)
                                            .cornerRadius(8)
                                    }
                                    .padding(12)
                                    .background(TreinorIATheme.backgroundPrimary)
                                    .cornerRadius(12)
                                }
                            }
                            .athleteCard()
                        }
                    }
                    .padding(18)
                }
                .refreshable {
                    await repository.loadAllUserData()
                }
            }
        }
    }
}
