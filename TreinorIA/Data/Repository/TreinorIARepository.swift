import Foundation
import SwiftUI

struct CadencePreset: Identifiable, Hashable {
    let id: String
    let label: String
    let eccentric: Int
    let pause: Int
    let concentric: Int

    static let presets: [CadencePreset] = [
        CadencePreset(id: "3-1-1", label: "Hipertrofia Clássica (3-1-1)", eccentric: 3, pause: 1, concentric: 1),
        CadencePreset(id: "4-1-1", label: "Tempo Sob Tensão Máximo (4-1-1)", eccentric: 4, pause: 1, concentric: 1),
        CadencePreset(id: "2-0-2", label: "Ritmo Constante & Fluido (2-0-2)", eccentric: 2, pause: 0, concentric: 2)
    ]
}

@MainActor
final class TreinorIARepository: ObservableObject {
    static let shared = TreinorIARepository()

    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    @Published var profile: PerfilDto? = nil
    @Published var exercises: [ExercicioDto] = []
    @Published var workoutPlans: [FichaTreinoDto] = []
    @Published var recentSessions: [SessaoTreinoDto] = []
    @Published var todayHabit: HabitoDiarioDto? = nil
    @Published var meals: [RefeicaoLogDto] = []
    @Published var measurements: [MedidaCorporalDto] = []
    @Published var trainerStudents: [VinculoAlunoPersonalDto] = []
    @Published var gymServices: [ServicoAcademiaDto] = []

    // Estado Persistente do Treino Ativo
    @Published var activePlan: FichaTreinoDto? = nil
    @Published var activeSets: [SerieEditavel] = []
    @Published var activeElapsedSeconds: Int = 0
    @Published var activeRestSecondsRemaining: Int = 0
    @Published var selectedCadence: CadencePreset = CadencePreset.presets[0]
    @Published var aiPreWorkoutTip: String? = nil

    private var workoutTimer: Timer? = nil
    private var restTimer: Timer? = nil

    private init() {}

    var todayIsoDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    var effectiveGymId: String? {
        if let gid = profile?.assignedGymId, !gid.isEmpty { return gid }
        if let tid = profile?.assignedTrainerId, !tid.isEmpty { return tid }
        return SessionManager.shared.currentUserId
    }

    func loadAllUserData() async {
        guard let uid = SessionManager.shared.currentUserId, !uid.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }

        // 1. Renova token da tabela gym.users em background
        if let refreshed = try? await SupabaseService.shared.refreshGymUserSession(userId: uid),
           refreshed.ok,
           let token = refreshed.accessToken,
           let user = refreshed.user {
            SessionManager.shared.saveGymUsersSession(
                userId: user.id,
                accessToken: token,
                email: user.email,
                name: user.name ?? SessionManager.shared.currentUserName,
                role: user.accountRole ?? SessionManager.shared.currentAccountRole,
                unlockImmediately: SessionManager.shared.isBiometricUnlocked
            )
        }

        // 2. Perfil (gym.profiles)
        if let list: [PerfilDto] = try? await SupabaseService.shared.fetchList(
            path: "/rest/v1/profiles?id=eq.\(uid)&select=*"
        ), let p = list.first {
            self.profile = p
        }

        // 3. Catálogo de Exercícios (Musculação & CrossFit)
        if let exList: [ExercicioDto] = try? await SupabaseService.shared.fetchList(
            path: "/rest/v1/exercises?select=*&order=name.asc&limit=150"
        ) {
            self.exercises = exList
        }

        // 4. Fichas de Treino + Itens + Exercícios
        if let plans: [FichaTreinoDto] = try? await SupabaseService.shared.fetchList(
            path: "/rest/v1/workout_plans?user_id=eq.\(uid)&select=*,items:workout_plan_items(*,exercise:exercises(*))&order=created_at.asc"
        ) {
            self.workoutPlans = plans
            if self.activePlan == nil, let first = selectWorkoutOfTheDay(plans: plans) {
                prepareActiveWorkout(plan: first, autoStartTimer: false)
            }
        }

        // 5. Sessões Recentes
        if let sessions: [SessaoTreinoDto] = try? await SupabaseService.shared.fetchList(
            path: "/rest/v1/workout_sessions?user_id=eq.\(uid)&select=*&order=started_at.desc&limit=30"
        ) {
            self.recentSessions = sessions
        }

        // 6. Hábitos Diários de Hoje
        let today = todayIsoDate
        if let habits: [HabitoDiarioDto] = try? await SupabaseService.shared.fetchList(
            path: "/rest/v1/daily_habits?user_id=eq.\(uid)&log_date=eq.\(today)&select=*"
        ), let h = habits.first {
            self.todayHabit = h
        } else {
            self.todayHabit = HabitoDiarioDto(
                id: nil,
                userId: uid,
                logDate: today,
                waterMl: 0,
                waterGoalMl: 3000,
                creatineTaken: false,
                preWorkoutTaken: false,
                postWorkoutTaken: false,
                sleepHours: 7.5
            )
        }

        // 7. Refeições & Nutrição
        if let mealList: [RefeicaoLogDto] = try? await SupabaseService.shared.fetchList(
            path: "/rest/v1/meal_logs?user_id=eq.\(uid)&select=*&order=logged_at.desc&limit=30"
        ) {
            self.meals = mealList
        }

        // 8. Medidas Corporais & Bioimpedância
        if let measList: [MedidaCorporalDto] = try? await SupabaseService.shared.fetchList(
            path: "/rest/v1/body_measurements?user_id=eq.\(uid)&select=*&order=measured_at.desc&limit=20"
        ) {
            self.measurements = measList
        }

        // 9. Aulas Coletivas & WODs da Academia vinculada
        if let gid = effectiveGymId {
            if let services: [ServicoAcademiaDto] = try? await SupabaseService.shared.fetchList(
                path: "/rest/v1/gym_services?gym_id=eq.\(gid)&is_active=eq.true&select=*"
            ) {
                self.gymServices = services
            }
        }

        // 10. Carteira de Alunos do Personal Trainer
        let role = (profile?.accountRole ?? SessionManager.shared.currentAccountRole).lowercased()
        if ["trainer", "gym", "admin"].contains(role) {
            if let roster: [VinculoAlunoPersonalDto] = try? await SupabaseService.shared.fetchList(
                path: "/rest/v1/trainer_students_roster?trainer_id=eq.\(uid)&select=*&order=student_name.asc"
            ) {
                self.trainerStudents = roster
            }
        }
    }

    func selectWorkoutOfTheDay(plans: [FichaTreinoDto]) -> FichaTreinoDto? {
        guard !plans.isEmpty else { return nil }
        let weekday = Calendar.current.component(.weekday, from: Date())
        let token: String = {
            switch weekday {
            case 2: return "seg"
            case 3: return "ter"
            case 4: return "qua"
            case 5: return "qui"
            case 6: return "sex"
            case 7: return "sab"
            default: return "dom"
            }
        }()
        if let matched = plans.first(where: { ($0.dayOfWeek ?? "").lowercased().contains(token) }) {
            return matched
        }
        return plans.first
    }

    // MARK: - Treino Ativo
    func prepareActiveWorkout(plan: FichaTreinoDto, autoStartTimer: Bool = true) {
        activePlan = plan
        var builtSets: [SerieEditavel] = []
        let sortedItems = plan.items.sorted { $0.sortOrder < $1.sortOrder }

        for item in sortedItems {
            let exName = item.exercise?.name ?? "Exercício"
            let muscle = item.exercise?.muscleGroup ?? "Geral"
            let repsInt = Int(item.targetReps.components(separatedBy: CharacterSet.decimalDigits.inverted).first ?? "10") ?? 10
            let weight = item.targetWeightKg ?? 20.0
            let totalSets = max(1, item.targetSets)
            for s in 1...totalSets {
                builtSets.append(
                    SerieEditavel(
                        id: "\(item.id)_set_\(s)",
                        exerciseId: item.exerciseId,
                        exerciseName: exName,
                        muscleGroup: muscle,
                        setNumber: s,
                        weightKg: weight,
                        reps: repsInt,
                        restSeconds: item.restSeconds,
                        isCompleted: false
                    )
                )
            }
        }
        activeSets = builtSets
        if autoStartTimer {
            startWorkoutTimer()
        }
    }

    func startWorkoutTimer() {
        workoutTimer?.invalidate()
        workoutTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.activeElapsedSeconds += 1
            }
        }
    }

    func startRestTimer(seconds: Int) {
        restTimer?.invalidate()
        activeRestSecondsRemaining = seconds
        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            Task { @MainActor in
                guard let self = self else { return }
                if self.activeRestSecondsRemaining > 1 {
                    self.activeRestSecondsRemaining -= 1
                } else {
                    self.activeRestSecondsRemaining = 0
                    timer.invalidate()
                }
            }
        }
    }

    func toggleSetCompletion(setId: String) {
        guard let idx = activeSets.firstIndex(where: { $0.id == setId }) else { return }
        activeSets[idx].isCompleted.toggle()
        if activeSets[idx].isCompleted {
            startRestTimer(seconds: activeSets[idx].restSeconds)
        }
    }

    func updateSetWeight(setId: String, delta: Double) {
        guard let idx = activeSets.firstIndex(where: { $0.id == setId }) else { return }
        activeSets[idx].weightKg = max(0, activeSets[idx].weightKg + delta)
    }

    func updateSetReps(setId: String, delta: Int) {
        guard let idx = activeSets.firstIndex(where: { $0.id == setId }) else { return }
        activeSets[idx].reps = max(1, activeSets[idx].reps + delta)
    }

    func finishAndSaveActiveWorkout(feeling: String = "Excelente", notes: String = "") async -> Bool {
        guard let uid = SessionManager.shared.currentUserId,
              let plan = activePlan else { return false }

        let completedSets = activeSets.filter { $0.isCompleted }
        let setsToSave = completedSets.isEmpty ? activeSets : completedSets
        let totalVolume = setsToSave.reduce(0.0) { $0 + ($1.weightKg * Double($1.reps)) }
        let durationMin = max(1, activeElapsedSeconds / 60)
        let sessionId = UUID().uuidString
        let nowIso = ISO8601DateFormatter().string(from: Date())

        let sessionPayload: [String: Any] = [
            "id": sessionId,
            "user_id": uid,
            "plan_id": plan.id,
            "title": plan.name,
            "started_at": nowIso,
            "finished_at": nowIso,
            "duration_minutes": durationMin,
            "total_volume_kg": totalVolume,
            "feeling": feeling,
            "notes": notes
        ]

        do {
            _ = try await SupabaseService.shared.insertOrUpsert(table: "workout_sessions", payload: sessionPayload)
            for s in setsToSave {
                let logPayload: [String: Any] = [
                    "session_id": sessionId,
                    "user_id": uid,
                    "exercise_id": s.exerciseId,
                    "set_number": s.setNumber,
                    "weight_kg": s.weightKg,
                    "reps": s.reps,
                    "is_completed": true,
                    "performed_at": nowIso
                ]
                _ = try? await SupabaseService.shared.insertOrUpsert(table: "workout_session_logs", payload: logPayload)
            }
            workoutTimer?.invalidate()
            activeElapsedSeconds = 0
            await loadAllUserData()
            return true
        } catch {
            return false
        }
    }

    // MARK: - Hábitos Diários
    func addWater(ml: Int) async {
        guard let uid = SessionManager.shared.currentUserId else { return }
        var habit = todayHabit ?? HabitoDiarioDto(
            id: nil,
            userId: uid,
            logDate: todayIsoDate,
            waterMl: 0,
            waterGoalMl: 3000,
            creatineTaken: false,
            preWorkoutTaken: false,
            postWorkoutTaken: false,
            sleepHours: 7.5
        )
        habit.waterMl = max(0, habit.waterMl + ml)
        todayHabit = habit
        await saveHabit(habit)
    }

    func toggleCreatine() async {
        guard var habit = todayHabit else { return }
        habit.creatineTaken.toggle()
        todayHabit = habit
        await saveHabit(habit)
    }

    private func saveHabit(_ habit: HabitoDiarioDto) async {
        let payload: [String: Any] = [
            "user_id": habit.userId,
            "log_date": habit.logDate,
            "water_ml": habit.waterMl,
            "water_goal_ml": habit.waterGoalMl,
            "creatine_taken": habit.creatineTaken,
            "pre_workout_taken": habit.preWorkoutTaken,
            "post_workout_taken": habit.postWorkoutTaken
        ]
        _ = try? await SupabaseService.shared.insertOrUpsert(
            table: "daily_habits",
            payload: payload,
            onConflict: "user_id,log_date"
        )
    }

    // MARK: - Nutrição & Medidas Corporais
    func logMeal(
        mealType: String,
        dishName: String,
        calories: Int,
        protein: Double,
        carbs: Double,
        fat: Double,
        aiFeedback: String? = nil
    ) async {
        guard let uid = SessionManager.shared.currentUserId else { return }
        let payload: [String: Any] = [
            "user_id": uid,
            "meal_type": mealType,
            "dish_name": dishName,
            "calories_kcal": calories,
            "protein_g": protein,
            "carbs_g": carbs,
            "fat_g": fat,
            "adherence_score": 92,
            "ai_feedback": aiFeedback ?? "Excelente distribuição proteica para síntese muscular pós-treino.",
            "logged_at": ISO8601DateFormatter().string(from: Date())
        ]
        _ = try? await SupabaseService.shared.insertOrUpsert(table: "meal_logs", payload: payload)
        await loadAllUserData()
    }

    func logBodyMeasurement(weightKg: Double, bodyFatPct: Double?, waistCm: Double?, armsCm: Double?) async {
        guard let uid = SessionManager.shared.currentUserId else { return }
        var payload: [String: Any] = [
            "user_id": uid,
            "measured_at": todayIsoDate,
            "weight_kg": weightKg
        ]
        if let bf = bodyFatPct { payload["body_fat_pct"] = bf }
        if let w = waistCm { payload["waist_cm"] = w }
        if let a = armsCm { payload["arms_cm"] = a }
        _ = try? await SupabaseService.shared.insertOrUpsert(table: "body_measurements", payload: payload)
        await loadAllUserData()
    }
}
