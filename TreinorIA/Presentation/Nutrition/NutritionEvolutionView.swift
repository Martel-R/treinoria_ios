import SwiftUI

struct NutritionEvolutionView: View {
    @ObservedObject private var repository = TreinorIARepository.shared

    @State private var mealType: String = "Almoço / Pós-Treino"
    @State private var dishName: String = ""
    @State private var caloriesText: String = "580"
    @State private var proteinText: String = "42"
    @State private var carbsText: String = "64"
    @State private var fatText: String = "14"
    @State private var isAnalyzingIa: Bool = false

    @State private var weightText: String = ""
    @State private var bodyFatText: String = ""
    @State private var waistText: String = ""
    @State private var armsText: String = ""

    private var todayCalories: Int {
        repository.meals.prefix(5).reduce(0) { $0 + $1.caloriesKcal }
    }

    private var todayProtein: Double {
        repository.meals.prefix(5).reduce(0.0) { $0 + $1.proteinG }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TreinorIATheme.backgroundPrimary.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Nutrição IA & Bioimpedância")
                            .font(.system(size: 22, weight: .black))
                            .foregroundColor(TreinorIATheme.textPrimary)

                        // 1. Resumo de Macros
                        HStack(spacing: 12) {
                            macroSummaryBox(title: "Calorias", value: "\(todayCalories) kcal", color: TreinorIATheme.amberWarning)
                            macroSummaryBox(title: "Proteínas", value: String(format: "%.0fg", todayProtein), color: TreinorIATheme.emeraldPrimary)
                            macroSummaryBox(title: "Peso Atual", value: String(format: "%.1f kg", repository.measurements.first?.weightKg ?? repository.profile?.weightKg ?? 75.0), color: TreinorIATheme.cyanAccent)
                        }

                        // 2. Registrar Refeição + Estimativa por Coach IA
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Label("DIÁRIO NUTRICIONAL & SCANNER IA", systemImage: "camera.viewfinder")
                                    .font(.system(size: 11, weight: .black))
                                    .foregroundColor(TreinorIATheme.emeraldPrimary)
                                Spacer()
                                Button {
                                    Task {
                                        guard !dishName.isEmpty else { return }
                                        isAnalyzingIa = true
                                        let feedback = await SupabaseService.shared.askAiCoach(
                                            prompt: "Estime brevemente em 1 frase a qualidade nutricional do prato: \(dishName)"
                                        )
                                        await repository.logMeal(
                                            mealType: mealType,
                                            dishName: dishName,
                                            calories: Int(caloriesText) ?? 520,
                                            protein: Double(proteinText) ?? 38,
                                            carbs: Double(carbsText) ?? 55,
                                            fat: Double(fatText) ?? 12,
                                            aiFeedback: feedback
                                        )
                                        dishName = ""
                                        isAnalyzingIa = false
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        if isAnalyzingIa {
                                            ProgressView().scaleEffect(0.7)
                                        } else {
                                            Image(systemName: "sparkles")
                                        }
                                        Text("Analisar & Salvar c/ IA")
                                    }
                                    .font(.system(size: 11, weight: .bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(TreinorIATheme.emeraldPrimary.opacity(0.2))
                                    .foregroundColor(TreinorIATheme.emeraldPrimary)
                                    .cornerRadius(8)
                                }
                            }

                            TextField("Descreva o prato (ex: 200g Frango grelhado + Arroz + Ovos)", text: $dishName)
                                .padding(12)
                                .background(TreinorIATheme.backgroundPrimary)
                                .foregroundColor(TreinorIATheme.textPrimary)
                                .cornerRadius(10)

                            HStack(spacing: 8) {
                                smallInput(label: "Kcal", text: $caloriesText)
                                smallInput(label: "Prot (g)", text: $proteinText)
                                smallInput(label: "Carb (g)", text: $carbsText)
                                smallInput(label: "Gord (g)", text: $fatText)
                            }
                        }
                        .athleteCard()

                        // 3. Últimas Refeições Registradas
                        if !repository.meals.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("ÚLTIMAS REFEIÇÕES REGISTRADAS")
                                    .font(.system(size: 11, weight: .black))
                                    .foregroundColor(TreinorIATheme.textSecondary)

                                ForEach(repository.meals.prefix(5)) { meal in
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(meal.dishName)
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(TreinorIATheme.textPrimary)
                                            Spacer()
                                            Text("\(meal.caloriesKcal) kcal")
                                                .font(.system(size: 12, weight: .black, design: .monospaced))
                                                .foregroundColor(TreinorIATheme.emeraldPrimary)
                                        }
                                        Text("P: \(Int(meal.proteinG))g • C: \(Int(meal.carbsG))g • G: \(Int(meal.fatG))g")
                                            .font(.system(size: 11))
                                            .foregroundColor(TreinorIATheme.textSecondary)
                                        if let fb = meal.aiFeedback, !fb.isEmpty {
                                            Text("🤖 \(fb)")
                                                .font(.system(size: 11))
                                                .foregroundColor(TreinorIATheme.cyanAccent)
                                        }
                                    }
                                    .padding(12)
                                    .background(TreinorIATheme.backgroundPrimary)
                                    .cornerRadius(10)
                                }
                            }
                            .athleteCard()
                        }

                        // 4. Registro de Medidas Corporais & Bioimpedância
                        VStack(alignment: .leading, spacing: 12) {
                            Label("ATUALIZAR BIOIMPEDÂNCIA & MEDIDAS", systemImage: "scalemass.fill")
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(TreinorIATheme.cyanAccent)

                            HStack(spacing: 8) {
                                smallInput(label: "Peso (kg)", text: $weightText)
                                smallInput(label: "% Gordura", text: $bodyFatText)
                                smallInput(label: "Cintura (cm)", text: $waistText)
                                smallInput(label: "Braço (cm)", text: $armsText)
                            }

                            Button {
                                Task {
                                    guard let w = Double(weightText.replacingOccurrences(of: ",", with: ".")) else { return }
                                    await repository.logBodyMeasurement(
                                        weightKg: w,
                                        bodyFatPct: Double(bodyFatText.replacingOccurrences(of: ",", with: ".")),
                                        waistCm: Double(waistText.replacingOccurrences(of: ",", with: ".")),
                                        armsCm: Double(armsText.replacingOccurrences(of: ",", with: "."))
                                    )
                                    weightText = ""
                                }
                            } label: {
                                Text("Salvar Medidas Corporais")
                                    .font(.system(size: 13, weight: .black))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(TreinorIATheme.cyanAccent)
                                    .foregroundColor(.black)
                                    .cornerRadius(10)
                            }
                        }
                        .athleteCard()
                    }
                    .padding(18)
                }
            }
        }
    }

    private func macroSummaryBox(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(TreinorIATheme.textSecondary)
            Text(value)
                .font(.system(size: 16, weight: .black, design: .monospaced))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .athleteCard()
    }

    private func smallInput(label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(TreinorIATheme.textSecondary)
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .padding(10)
                .background(TreinorIATheme.backgroundPrimary)
                .foregroundColor(TreinorIATheme.textPrimary)
                .cornerRadius(8)
        }
    }
}
