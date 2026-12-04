import Foundation

// MARK: - Resposta de Autenticação da Tabela gym.users
struct GymUsersAuthResult: Codable {
    let ok: Bool
    let user: GymUserDto?
    let accessToken: String?
    let error: String?
    let message: String?

    enum CodingKeys: String, CodingKey {
        case ok
        case user
        case accessToken = "access_token"
        case error
        case message
    }
}

struct GymUserDto: Codable, Identifiable {
    let id: String
    let email: String
    let name: String?
    let accountRole: String?

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case name
        case accountRole = "account_role"
    }
}

// MARK: - Perfil do Usuário (gym.profiles)
struct PerfilDto: Codable, Identifiable {
    let id: String
    var name: String
    var email: String?
    var avatarUrl: String?
    var cpf: String?
    var birthDate: String?
    var city: String?
    var state: String?
    var accountRole: String
    var crefRegister: String?
    var gymBrandName: String?
    var whatsappPhone: String?
    var subscriptionStatus: String
    var subscriptionPlan: String
    var trialEndsAt: String?
    var assignedTrainerId: String?
    var assignedGymId: String?
    var weightKg: Double?
    var heightCm: Double?
    var goal: String
    var weeklyGoal: Int
    var defaultRestSeconds: Int

    enum CodingKeys: String, CodingKey {
        case id, name, email, cpf, city, state, goal
        case avatarUrl = "avatar_url"
        case birthDate = "birth_date"
        case accountRole = "account_role"
        case crefRegister = "cref_register"
        case gymBrandName = "gym_brand_name"
        case whatsappPhone = "whatsapp_phone"
        case subscriptionStatus = "subscription_status"
        case subscriptionPlan = "subscription_plan"
        case trialEndsAt = "trial_ends_at"
        case assignedTrainerId = "assigned_trainer_id"
        case assignedGymId = "assigned_gym_id"
        case weightKg = "weight_kg"
        case heightCm = "height_cm"
        case weeklyGoal = "weekly_goal_days"
        case defaultRestSeconds = "default_rest_seconds"
    }

    init(
        id: String = "",
        name: String = "Atleta",
        email: String? = nil,
        avatarUrl: String? = nil,
        cpf: String? = nil,
        birthDate: String? = nil,
        city: String? = "Macapá",
        state: String? = "AP",
        accountRole: String = "athlete",
        crefRegister: String? = nil,
        gymBrandName: String? = nil,
        whatsappPhone: String? = nil,
        subscriptionStatus: String = "trial",
        subscriptionPlan: String = "trial_7d",
        trialEndsAt: String? = nil,
        assignedTrainerId: String? = nil,
        assignedGymId: String? = nil,
        weightKg: Double? = nil,
        heightCm: Double? = nil,
        goal: String = "Hipertrofia",
        weeklyGoal: Int = 5,
        defaultRestSeconds: Int = 90
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.avatarUrl = avatarUrl
        self.cpf = cpf
        self.birthDate = birthDate
        self.city = city
        self.state = state
        self.accountRole = accountRole
        self.crefRegister = crefRegister
        self.gymBrandName = gymBrandName
        self.whatsappPhone = whatsappPhone
        self.subscriptionStatus = subscriptionStatus
        self.subscriptionPlan = subscriptionPlan
        self.trialEndsAt = trialEndsAt
        self.assignedTrainerId = assignedTrainerId
        self.assignedGymId = assignedGymId
        self.weightKg = weightKg
        self.heightCm = heightCm
        self.goal = goal
        self.weeklyGoal = weeklyGoal
        self.defaultRestSeconds = defaultRestSeconds
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? ""
        name = (try? c.decode(String.self, forKey: .name)) ?? "Atleta"
        email = try? c.decode(String.self, forKey: .email)
        avatarUrl = try? c.decode(String.self, forKey: .avatarUrl)
        cpf = try? c.decode(String.self, forKey: .cpf)
        birthDate = try? c.decode(String.self, forKey: .birthDate)
        city = try? c.decode(String.self, forKey: .city)
        state = try? c.decode(String.self, forKey: .state)
        accountRole = (try? c.decode(String.self, forKey: .accountRole)) ?? "athlete"
        crefRegister = try? c.decode(String.self, forKey: .crefRegister)
        gymBrandName = try? c.decode(String.self, forKey: .gymBrandName)
        whatsappPhone = try? c.decode(String.self, forKey: .whatsappPhone)
        subscriptionStatus = (try? c.decode(String.self, forKey: .subscriptionStatus)) ?? "trial"
        subscriptionPlan = (try? c.decode(String.self, forKey: .subscriptionPlan)) ?? "trial_7d"
        trialEndsAt = try? c.decode(String.self, forKey: .trialEndsAt)
        assignedTrainerId = try? c.decode(String.self, forKey: .assignedTrainerId)
        assignedGymId = try? c.decode(String.self, forKey: .assignedGymId)
        weightKg = try? c.decode(Double.self, forKey: .weightKg)
        heightCm = try? c.decode(Double.self, forKey: .heightCm)
        goal = (try? c.decode(String.self, forKey: .goal)) ?? "Hipertrofia"
        weeklyGoal = (try? c.decode(Int.self, forKey: .weeklyGoal)) ?? 5
        defaultRestSeconds = (try? c.decode(Int.self, forKey: .defaultRestSeconds)) ?? 90
    }
}

// MARK: - Exercícios & Fichas de Treino (gym.exercises, gym.workout_plans, gym.workout_plan_items)
struct ExercicioDto: Codable, Identifiable, Hashable {
    let id: String
    var userId: String?
    var name: String
    var muscleGroup: String
    var equipment: String
    var imageUrl: String?
    var videoUrl: String?
    var instructions: String?
    var isCustom: Bool

    enum CodingKeys: String, CodingKey {
        case id, name, equipment, instructions
        case userId = "user_id"
        case muscleGroup = "muscle_group"
        case imageUrl = "image_url"
        case videoUrl = "video_url"
        case isCustom = "is_custom"
    }

    init(
        id: String = UUID().uuidString,
        userId: String? = nil,
        name: String = "",
        muscleGroup: String = "Peito",
        equipment: String = "Barra",
        imageUrl: String? = nil,
        videoUrl: String? = nil,
        instructions: String? = nil,
        isCustom: Bool = false
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.muscleGroup = muscleGroup
        self.equipment = equipment
        self.imageUrl = imageUrl
        self.videoUrl = videoUrl
        self.instructions = instructions
        self.isCustom = isCustom
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        userId = try? c.decode(String.self, forKey: .userId)
        name = (try? c.decode(String.self, forKey: .name)) ?? ""
        muscleGroup = (try? c.decode(String.self, forKey: .muscleGroup)) ?? "Geral"
        equipment = (try? c.decode(String.self, forKey: .equipment)) ?? "Livre"
        imageUrl = try? c.decode(String.self, forKey: .imageUrl)
        videoUrl = try? c.decode(String.self, forKey: .videoUrl)
        instructions = try? c.decode(String.self, forKey: .instructions)
        isCustom = (try? c.decode(Bool.self, forKey: .isCustom)) ?? false
    }
}

struct ItemFichaTreinoDto: Codable, Identifiable, Hashable {
    let id: String
    var planId: String
    var exerciseId: String
    var sortOrder: Int
    var targetSets: Int
    var targetReps: String
    var targetWeightKg: Double?
    var restSeconds: Int
    var notes: String?
    var exercise: ExercicioDto?

    enum CodingKeys: String, CodingKey {
        case id, notes, exercise
        case planId = "plan_id"
        case exerciseId = "exercise_id"
        case sortOrder = "sort_order"
        case targetSets = "target_sets"
        case targetReps = "target_reps"
        case targetWeightKg = "target_weight_kg"
        case restSeconds = "rest_seconds"
    }

    init(
        id: String = UUID().uuidString,
        planId: String = "",
        exerciseId: String = "",
        sortOrder: Int = 1,
        targetSets: Int = 4,
        targetReps: String = "8-12",
        targetWeightKg: Double? = nil,
        restSeconds: Int = 90,
        notes: String? = nil,
        exercise: ExercicioDto? = nil
    ) {
        self.id = id
        self.planId = planId
        self.exerciseId = exerciseId
        self.sortOrder = sortOrder
        self.targetSets = targetSets
        self.targetReps = targetReps
        self.targetWeightKg = targetWeightKg
        self.restSeconds = restSeconds
        self.notes = notes
        self.exercise = exercise
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        planId = (try? c.decode(String.self, forKey: .planId)) ?? ""
        exerciseId = (try? c.decode(String.self, forKey: .exerciseId)) ?? ""
        sortOrder = (try? c.decode(Int.self, forKey: .sortOrder)) ?? 1
        targetSets = (try? c.decode(Int.self, forKey: .targetSets)) ?? 4
        targetReps = (try? c.decode(String.self, forKey: .targetReps)) ?? "8-12"
        targetWeightKg = try? c.decode(Double.self, forKey: .targetWeightKg)
        restSeconds = (try? c.decode(Int.self, forKey: .restSeconds)) ?? 90
        notes = try? c.decode(String.self, forKey: .notes)
        exercise = try? c.decode(ExercicioDto.self, forKey: .exercise)
    }
}

struct FichaTreinoDto: Codable, Identifiable, Hashable {
    let id: String
    var userId: String
    var name: String
    var description: String?
    var color: String
    var dayOfWeek: String?
    var preWorkoutMeal: String?
    var postWorkoutMeal: String?
    var prescribedByName: String?
    var isActive: Bool
    var items: [ItemFichaTreinoDto]

    enum CodingKeys: String, CodingKey {
        case id, name, description, color, items
        case userId = "user_id"
        case dayOfWeek = "day_of_week"
        case preWorkoutMeal = "pre_workout_meal"
        case postWorkoutMeal = "post_workout_meal"
        case prescribedByName = "prescribed_by_name"
        case isActive = "is_active"
    }

    init(
        id: String = UUID().uuidString,
        userId: String = "",
        name: String = "",
        description: String? = nil,
        color: String = "#10b981",
        dayOfWeek: String? = nil,
        preWorkoutMeal: String? = nil,
        postWorkoutMeal: String? = nil,
        prescribedByName: String? = nil,
        isActive: Bool = true,
        items: [ItemFichaTreinoDto] = []
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.description = description
        self.color = color
        self.dayOfWeek = dayOfWeek
        self.preWorkoutMeal = preWorkoutMeal
        self.postWorkoutMeal = postWorkoutMeal
        self.prescribedByName = prescribedByName
        self.isActive = isActive
        self.items = items
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        userId = (try? c.decode(String.self, forKey: .userId)) ?? ""
        name = (try? c.decode(String.self, forKey: .name)) ?? "Ficha de Treino"
        description = try? c.decode(String.self, forKey: .description)
        color = (try? c.decode(String.self, forKey: .color)) ?? "#10b981"
        dayOfWeek = try? c.decode(String.self, forKey: .dayOfWeek)
        preWorkoutMeal = try? c.decode(String.self, forKey: .preWorkoutMeal)
        postWorkoutMeal = try? c.decode(String.self, forKey: .postWorkoutMeal)
        prescribedByName = try? c.decode(String.self, forKey: .prescribedByName)
        isActive = (try? c.decode(Bool.self, forKey: .isActive)) ?? true
        items = (try? c.decode([ItemFichaTreinoDto].self, forKey: .items)) ?? []
    }
}

// MARK: - Sessões de Treino & Séries Executadas (gym.workout_sessions, gym.workout_session_logs)
struct SessaoTreinoDto: Codable, Identifiable {
    let id: String
    var userId: String
    var planId: String?
    var title: String
    var startedAt: String
    var finishedAt: String?
    var durationMinutes: Int?
    var totalVolumeKg: Double
    var feeling: String?
    var notes: String?

    enum CodingKeys: String, CodingKey {
        case id, title, feeling, notes
        case userId = "user_id"
        case planId = "plan_id"
        case startedAt = "started_at"
        case finishedAt = "finished_at"
        case durationMinutes = "duration_minutes"
        case totalVolumeKg = "total_volume_kg"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        userId = (try? c.decode(String.self, forKey: .userId)) ?? ""
        planId = try? c.decode(String.self, forKey: .planId)
        title = (try? c.decode(String.self, forKey: .title)) ?? "Treino Concluído"
        startedAt = (try? c.decode(String.self, forKey: .startedAt)) ?? ""
        finishedAt = try? c.decode(String.self, forKey: .finishedAt)
        durationMinutes = try? c.decode(Int.self, forKey: .durationMinutes)
        totalVolumeKg = (try? c.decode(Double.self, forKey: .totalVolumeKg)) ?? 0.0
        feeling = try? c.decode(String.self, forKey: .feeling)
        notes = try? c.decode(String.self, forKey: .notes)
    }
}

struct SerieEditavel: Identifiable, Hashable {
    let id: String
    let exerciseId: String
    let exerciseName: String
    let muscleGroup: String
    let setNumber: Int
    var weightKg: Double
    var reps: Int
    var restSeconds: Int
    var isCompleted: Bool
}

// MARK: - Hábitos Diários, Nutrição, Medidas e Serviços da Academia
struct HabitoDiarioDto: Codable {
    var id: String?
    var userId: String
    var logDate: String
    var waterMl: Int
    var waterGoalMl: Int
    var creatineTaken: Bool
    var preWorkoutTaken: Bool
    var postWorkoutTaken: Bool
    var sleepHours: Double?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case logDate = "log_date"
        case waterMl = "water_ml"
        case waterGoalMl = "water_goal_ml"
        case creatineTaken = "creatine_taken"
        case preWorkoutTaken = "pre_workout_taken"
        case postWorkoutTaken = "post_workout_taken"
        case sleepHours = "sleep_hours"
    }
}

struct RefeicaoLogDto: Codable, Identifiable {
    let id: String
    var userId: String
    var mealType: String
    var dishName: String
    var caloriesKcal: Int
    var proteinG: Double
    var carbsG: Double
    var fatG: Double
    var adherenceScore: Int?
    var aiFeedback: String?
    var loggedAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case mealType = "meal_type"
        case dishName = "dish_name"
        case caloriesKcal = "calories_kcal"
        case proteinG = "protein_g"
        case carbsG = "carbs_g"
        case fatG = "fat_g"
        case adherenceScore = "adherence_score"
        case aiFeedback = "ai_feedback"
        case loggedAt = "logged_at"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        userId = (try? c.decode(String.self, forKey: .userId)) ?? ""
        mealType = (try? c.decode(String.self, forKey: .mealType)) ?? "Refeição"
        dishName = (try? c.decode(String.self, forKey: .dishName)) ?? ""
        caloriesKcal = (try? c.decode(Int.self, forKey: .caloriesKcal)) ?? 0
        proteinG = (try? c.decode(Double.self, forKey: .proteinG)) ?? 0
        carbsG = (try? c.decode(Double.self, forKey: .carbsG)) ?? 0
        fatG = (try? c.decode(Double.self, forKey: .fatG)) ?? 0
        adherenceScore = try? c.decode(Int.self, forKey: .adherenceScore)
        aiFeedback = try? c.decode(String.self, forKey: .aiFeedback)
        loggedAt = (try? c.decode(String.self, forKey: .loggedAt)) ?? ""
    }
}

struct MedidaCorporalDto: Codable, Identifiable {
    let id: String
    var userId: String
    var measuredAt: String
    var weightKg: Double?
    var bodyFatPct: Double?
    var chestCm: Double?
    var waistCm: Double?
    var armsCm: Double?
    var legsCm: Double?
    var notes: String?

    enum CodingKeys: String, CodingKey {
        case id, notes
        case userId = "user_id"
        case measuredAt = "measured_at"
        case weightKg = "weight_kg"
        case bodyFatPct = "body_fat_pct"
        case chestCm = "chest_cm"
        case waistCm = "waist_cm"
        case armsCm = "arms_cm"
        case legsCm = "legs_cm"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        userId = (try? c.decode(String.self, forKey: .userId)) ?? ""
        measuredAt = (try? c.decode(String.self, forKey: .measuredAt)) ?? ""
        weightKg = try? c.decode(Double.self, forKey: .weightKg)
        bodyFatPct = try? c.decode(Double.self, forKey: .bodyFatPct)
        chestCm = try? c.decode(Double.self, forKey: .chestCm)
        waistCm = try? c.decode(Double.self, forKey: .waistCm)
        armsCm = try? c.decode(Double.self, forKey: .armsCm)
        legsCm = try? c.decode(Double.self, forKey: .legsCm)
        notes = try? c.decode(String.self, forKey: .notes)
    }
}

struct VinculoAlunoPersonalDto: Codable, Identifiable {
    let id: String
    var trainerId: String
    var studentId: String?
    var studentName: String
    var studentEmail: String?
    var studentWhatsapp: String?
    var studentGoal: String
    var status: String
    var notes: String?

    enum CodingKeys: String, CodingKey {
        case id, status, notes
        case trainerId = "trainer_id"
        case studentId = "student_id"
        case studentName = "student_name"
        case studentEmail = "student_email"
        case studentWhatsapp = "student_whatsapp"
        case studentGoal = "student_goal"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        trainerId = (try? c.decode(String.self, forKey: .trainerId)) ?? ""
        studentId = try? c.decode(String.self, forKey: .studentId)
        studentName = (try? c.decode(String.self, forKey: .studentName)) ?? "Aluno"
        studentEmail = try? c.decode(String.self, forKey: .studentEmail)
        studentWhatsapp = try? c.decode(String.self, forKey: .studentWhatsapp)
        studentGoal = (try? c.decode(String.self, forKey: .studentGoal)) ?? "Hipertrofia"
        status = (try? c.decode(String.self, forKey: .status)) ?? "active"
        notes = try? c.decode(String.self, forKey: .notes)
    }
}

struct ServicoAcademiaDto: Codable, Identifiable {
    let id: String
    var gymId: String
    var name: String
    var category: String
    var description: String?
    var durationMinutes: Int
    var instructorName: String?
    var roomOrSpace: String?
    var scheduleInfo: String?
    var timeSlots: [String]

    enum CodingKeys: String, CodingKey {
        case id, name, category, description
        case gymId = "gym_id"
        case durationMinutes = "duration_minutes"
        case instructorName = "instructor_name"
        case roomOrSpace = "room_or_space"
        case scheduleInfo = "schedule_info"
        case timeSlots = "time_slots"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        gymId = (try? c.decode(String.self, forKey: .gymId)) ?? ""
        name = (try? c.decode(String.self, forKey: .name)) ?? ""
        category = (try? c.decode(String.self, forKey: .category)) ?? "Aulas Coletivas"
        description = try? c.decode(String.self, forKey: .description)
        durationMinutes = (try? c.decode(Int.self, forKey: .durationMinutes)) ?? 45
        instructorName = try? c.decode(String.self, forKey: .instructorName)
        roomOrSpace = try? c.decode(String.self, forKey: .roomOrSpace)
        scheduleInfo = try? c.decode(String.self, forKey: .scheduleInfo)
        timeSlots = (try? c.decode([String].self, forKey: .timeSlots)) ?? ["07:00", "18:00", "19:00"]
    }
}
