import SwiftUI

struct ActiveWorkoutView: View {
    @ObservedObject private var repository = TreinorIARepository.shared
    @State private var feelingSelection: String = "Excelente 🔥"
    @State private var workoutNotes: String = ""
    @State private var isSavingWorkout: Bool = false
    @State private var isAskingCoachIa: Bool = false
    @State private var showFinishSuccessAlert: Bool = false

    private var formattedElapsed: String {
        let mins = repository.activeElapsedSeconds / 60
        let secs = repository.activeElapsedSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TreinorIATheme.backgroundPrimary.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // 1. Barra Superior do Treino & Cronômetro
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(repository.activePlan?.name ?? "Treino Ativo")
                                    .font(.system(size: 20, weight: .black))
                                    .foregroundColor(TreinorIATheme.textPrimary)
                                Text("Cadência: \(repository.selectedCadence.label)")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(TreinorIATheme.emeraldPrimary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(formattedElapsed)
                                    .font(.system(size: 22, weight: .black, design: .monospaced))
                                    .foregroundColor(TreinorIATheme.emeraldPrimary)
                                Text("Tempo Ativo")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(TreinorIATheme.textSecondary)
                            }
                        }
                        .athleteCard()

                        // 2. Timer de Descanso Automático
                        if repository.activeRestSecondsRemaining > 0 {
                            HStack {
                                Image(systemName: "timer")
                                    .foregroundColor(TreinorIATheme.amberWarning)
                                Text("Descanso em andamento: \(repository.activeRestSecondsRemaining)s")
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(TreinorIATheme.amberWarning)
                                Spacer()
                                Button {
                                    repository.activeRestSecondsRemaining = 0
                                } label: {
                                    Text("Pular")
                                        .font(.system(size: 12, weight: .bold))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(TreinorIATheme.amberWarning.opacity(0.2))
                                        .foregroundColor(TreinorIATheme.amberWarning)
                                        .cornerRadius(8)
                                }
                            }
                            .padding(14)
                            .background(TreinorIATheme.amberWarning.opacity(0.12))
                            .cornerRadius(14)
                        }

                        // 3. Seletor de Cadência Biomecânica & Coach IA
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label("METRÔNOMO DE CADÊNCIA & COACH IA", systemImage: "waveform.path.ecg")
                                    .font(.system(size: 11, weight: .black))
                                    .foregroundColor(TreinorIATheme.cyanAccent)
                                Spacer()
                                Button {
                                    Task {
                                        isAskingCoachIa = true
                                        let planName = repository.activePlan?.name ?? "Hipertrofia"
                                        let tip = await SupabaseService.shared.askAiCoach(
                                            prompt: "Dê 2 dicas biomecânicas curtas para o treino de hoje: \(planName)"
                                        )
                                        repository.aiPreWorkoutTip = tip
                                        isAskingCoachIa = false
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        if isAskingCoachIa {
                                            ProgressView().scaleEffect(0.7)
                                        } else {
                                            Image(systemName: "sparkles")
                                        }
                                        Text("Dica Coach IA")
                                    }
                                    .font(.system(size: 11, weight: .bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(TreinorIATheme.violetPro.opacity(0.2))
                                    .foregroundColor(TreinorIATheme.violetPro)
                                    .cornerRadius(8)
                                }
                            }

                            Picker("Cadência", selection: $repository.selectedCadence) {
                                ForEach(CadencePreset.presets) { preset in
                                    Text(preset.id).tag(preset)
                                }
                            }
                            .pickerStyle(.segmented)

                            if let tip = repository.aiPreWorkoutTip {
                                Text(tip)
                                    .font(.system(size: 12))
                                    .foregroundColor(TreinorIATheme.textPrimary)
                                    .padding(10)
                                    .background(TreinorIATheme.backgroundPrimary)
                                    .cornerRadius(10)
                            }
                        }
                        .athleteCard()

                        // 4. Lista de Séries Editáveis
                        if repository.activeSets.isEmpty {
                            VStack(spacing: 10) {
                                Text("Nenhuma série carregada.")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(TreinorIATheme.textPrimary)
                                Text("Selecione uma ficha na aba Início para começar a marcar suas séries.")
                                    .font(.system(size: 12))
                                    .foregroundColor(TreinorIATheme.textSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .athleteCard()
                        } else {
                            let groupedByExercise = Dictionary(grouping: repository.activeSets, by: { $0.exerciseName })
                            ForEach(groupedByExercise.keys.sorted(), id: \.self) { exName in
                                if let sets = groupedByExercise[exName] {
                                    VStack(alignment: .leading, spacing: 10) {
                                        HStack {
                                            Text(exName)
                                                .font(.system(size: 16, weight: .black))
                                                .foregroundColor(TreinorIATheme.textPrimary)
                                            Spacer()
                                            Text(sets.first?.muscleGroup ?? "Geral")
                                                .font(.system(size: 11, weight: .bold))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 3)
                                                .background(TreinorIATheme.emeraldPrimary.opacity(0.18))
                                                .foregroundColor(TreinorIATheme.emeraldPrimary)
                                                .cornerRadius(6)
                                        }

                                        ForEach(sets) { setItem in
                                            HStack(spacing: 10) {
                                                Text("#\(setItem.setNumber)")
                                                    .font(.system(size: 12, weight: .black, design: .monospaced))
                                                    .foregroundColor(TreinorIATheme.textSecondary)
                                                    .frame(width: 28, alignment: .leading)

                                                // Controle Carga (kg)
                                                HStack(spacing: 6) {
                                                    Button {
                                                        repository.updateSetWeight(setId: setItem.id, delta: -2.5)
                                                    } label: {
                                                        Image(systemName: "minus.circle.fill")
                                                            .foregroundColor(TreinorIATheme.textSecondary)
                                                    }
                                                    Text(String(format: "%.1f kg", setItem.weightKg))
                                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                                        .foregroundColor(TreinorIATheme.textPrimary)
                                                    Button {
                                                        repository.updateSetWeight(setId: setItem.id, delta: 2.5)
                                                    } label: {
                                                        Image(systemName: "plus.circle.fill")
                                                            .foregroundColor(TreinorIATheme.emeraldPrimary)
                                                    }
                                                }

                                                Spacer()

                                                // Controle Reps
                                                HStack(spacing: 6) {
                                                    Button {
                                                        repository.updateSetReps(setId: setItem.id, delta: -1)
                                                    } label: {
                                                        Image(systemName: "minus.circle")
                                                            .foregroundColor(TreinorIATheme.textSecondary)
                                                    }
                                                    Text("\(setItem.reps) reps")
                                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                                        .foregroundColor(TreinorIATheme.textPrimary)
                                                    Button {
                                                        repository.updateSetReps(setId: setItem.id, delta: 1)
                                                    } label: {
                                                        Image(systemName: "plus.circle")
                                                            .foregroundColor(TreinorIATheme.cyanAccent)
                                                    }
                                                }

                                                Button {
                                                    repository.toggleSetCompletion(setId: setItem.id)
                                                } label: {
                                                    Image(systemName: setItem.isCompleted ? "checkmark.circle.fill" : "circle")
                                                        .font(.system(size: 22))
                                                        .foregroundColor(setItem.isCompleted ? TreinorIATheme.emeraldPrimary : TreinorIATheme.textSecondary)
                                                }
                                            }
                                            .padding(10)
                                            .background(setItem.isCompleted ? TreinorIATheme.emeraldPrimary.opacity(0.12) : TreinorIATheme.backgroundPrimary)
                                            .cornerRadius(10)
                                        }
                                    }
                                    .athleteCard()
                                }
                            }

                            // 5. Finalizar e Salvar Sessão
                            Button {
                                Task {
                                    isSavingWorkout = true
                                    let ok = await repository.finishAndSaveActiveWorkout(
                                        feeling: feelingSelection,
                                        notes: workoutNotes
                                    )
                                    isSavingWorkout = false
                                    if ok {
                                        showFinishSuccessAlert = true
                                    }
                                }
                            } label: {
                                HStack {
                                    if isSavingWorkout {
                                        ProgressView().tint(.black)
                                    } else {
                                        Image(systemName: "flag.checkered")
                                    }
                                    Text("Concluir e Salvar Treino no Histórico")
                                        .font(.system(size: 15, weight: .black))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(TreinorIATheme.emeraldPrimary)
                                .foregroundColor(.black)
                                .cornerRadius(14)
                            }
                        }
                    }
                    .padding(18)
                }
            }
            .alert("Treino Salvo! 🏆", isPresented: $showFinishSuccessAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Sua sessão foi registrada com sucesso no histórico e contabilizada no volume semanal.")
            }
        }
    }
}
