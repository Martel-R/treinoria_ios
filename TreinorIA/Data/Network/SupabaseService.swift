import Foundation

enum SupabaseError: LocalizedError {
    case invalidURL
    case serverError(String)
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL inválida."
        case .serverError(let msg):
            return msg
        case .unauthorized:
            return "Sessão expirada. Faça login novamente."
        }
    }
}

final class SupabaseService {
    static let shared = SupabaseService()

    static let supabaseURL = "https://api-supabase.martel.page"
    static let supabaseAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"
    static let webBaseURL = "https://treinoria.raevan.com.br"
    static let userAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X; TreinorIA-iOS/2.15.0) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148"

    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20
        config.timeoutIntervalForResource = 30
        self.session = URLSession(configuration: config)
    }

    private func buildRequest(
        path: String,
        method: String = "GET",
        useAuthBearer: Bool = true,
        preferHeader: String? = nil,
        body: Data? = nil
    ) throws -> URLRequest {
        guard let url = URL(string: "\(Self.supabaseURL)\(path)") else {
            throw SupabaseError.invalidURL
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue(Self.supabaseAnonKey, forHTTPHeaderField: "apikey")
        let bearer = (useAuthBearer ? SessionManager.shared.accessToken : nil) ?? Self.supabaseAnonKey
        req.setValue("Bearer \(bearer)", forHTTPHeaderField: "Authorization")
        req.setValue("gym", forHTTPHeaderField: "Accept-Profile")
        req.setValue("gym", forHTTPHeaderField: "Content-Profile")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(Self.userAgent, forHTTPHeaderField: "User-Agent")
        if let prefer = preferHeader {
            req.setValue(prefer, forHTTPHeaderField: "Prefer")
        }
        req.httpBody = body
        return req
    }

    // MARK: - Autenticação Direta na Tabela gym.users (Sem Supabase Auth)
    func authenticateInGymUsersTable(email: String, password: String) async throws -> GymUsersAuthResult {
        let payload: [String: Any] = [
            "p_email": email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
            "p_password": password
        ]
        let body = try JSONSerialization.data(withJSONObject: payload)
        let req = try buildRequest(
            path: "/rest/v1/rpc/authenticate_gym_user",
            method: "POST",
            useAuthBearer: false,
            body: body
        )
        let (data, _) = try await session.data(for: req)
        return try JSONDecoder().decode(GymUsersAuthResult.self, from: data)
    }

    func registerInGymUsersTable(
        email: String,
        password: String,
        name: String,
        accountRole: String,
        cpf: String,
        whatsapp: String,
        city: String,
        state: String,
        cref: String
    ) async throws -> GymUsersAuthResult {
        var payload: [String: Any] = [
            "p_email": email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
            "p_password": password,
            "p_name": name.trimmingCharacters(in: .whitespacesAndNewlines),
            "p_account_role": accountRole.isEmpty ? "athlete" : accountRole,
            "p_cpf": cpf.filter { $0.isNumber },
            "p_whatsapp_phone": whatsapp.filter { $0.isNumber },
            "p_city": city.isEmpty ? "Macapá" : city,
            "p_state": state.isEmpty ? "AP" : state.uppercased()
        ]
        if accountRole == "trainer" && !cref.isEmpty {
            payload["p_cref_register"] = cref
        }
        let body = try JSONSerialization.data(withJSONObject: payload)
        let req = try buildRequest(
            path: "/rest/v1/rpc/register_gym_user",
            method: "POST",
            useAuthBearer: false,
            body: body
        )
        let (data, _) = try await session.data(for: req)
        return try JSONDecoder().decode(GymUsersAuthResult.self, from: data)
    }

    func refreshGymUserSession(userId: String) async throws -> GymUsersAuthResult {
        let payload: [String: Any] = ["p_user_id": userId]
        let body = try JSONSerialization.data(withJSONObject: payload)
        let req = try buildRequest(
            path: "/rest/v1/rpc/get_gym_user_by_id",
            method: "POST",
            useAuthBearer: false,
            body: body
        )
        let (data, _) = try await session.data(for: req)
        return try JSONDecoder().decode(GymUsersAuthResult.self, from: data)
    }

    // MARK: - Queries genéricas PostgREST (Schema gym)
    func fetchList<T: Decodable>(path: String) async throws -> [T] {
        let req = try buildRequest(path: path, method: "GET")
        let (data, resp) = try await session.data(for: req)
        if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            let txt = String(data: data, encoding: .utf8) ?? "HTTP \(http.statusCode)"
            throw SupabaseError.serverError(txt)
        }
        return try JSONDecoder().decode([T].self, from: data)
    }

    func insertOrUpsert(
        table: String,
        payload: [String: Any],
        onConflict: String? = nil
    ) async throws -> Data {
        var path = "/rest/v1/\(table)"
        if let conflict = onConflict {
            path += "?on_conflict=\(conflict)"
        }
        let body = try JSONSerialization.data(withJSONObject: payload)
        let prefer = onConflict != nil
            ? "resolution=merge-duplicates,return=representation"
            : "return=representation"
        let req = try buildRequest(
            path: path,
            method: "POST",
            preferHeader: prefer,
            body: body
        )
        let (data, resp) = try await session.data(for: req)
        if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            let txt = String(data: data, encoding: .utf8) ?? "HTTP \(http.statusCode)"
            throw SupabaseError.serverError(txt)
        }
        return data
    }

    func update(table: String, queryFilter: String, payload: [String: Any]) async throws {
        let body = try JSONSerialization.data(withJSONObject: payload)
        let req = try buildRequest(
            path: "/rest/v1/\(table)?\(queryFilter)",
            method: "PATCH",
            preferHeader: "return=minimal",
            body: body
        )
        let (_, _) = try await session.data(for: req)
    }

    // MARK: - Coach IA do TreinorIA (/api/ai/coach)
    func askAiCoach(prompt: String, systemContext: String = "Você é o Coach IA Oficial do TreinorIA.") async -> String {
        guard let url = URL(string: "\(Self.webBaseURL)/api/ai/coach") else {
            return "Mantenha a cadência controlada (3-1-1) e hidrate-se entre as séries!"
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(Self.userAgent, forHTTPHeaderField: "User-Agent")
        let payload: [String: Any] = [
            "messages": [
                ["role": "system", "content": systemContext],
                ["role": "user", "content": prompt]
            ]
        ]
        req.httpBody = try? JSONSerialization.data(withJSONObject: payload)
        do {
            let (data, _) = try await session.data(for: req)
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let reply = (json["reply"] as? String) ?? (json["content"] as? String) ?? (json["message"] as? String) {
                return reply
            }
        } catch {}
        return "Excelente foco! Priorize amplitude completa, controle excêntrico de 3 segundos e descanso de 90s nas séries principais."
    }
}
