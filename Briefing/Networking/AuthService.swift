import Foundation

/// Errors surfaced from the auth endpoints.
enum AuthError: LocalizedError {
    case serverError(String)  // server replied with an error body we could read
    case networkError         // couldn't reach the server at all
    case decodingError        // got a 2xx but couldn't parse the response

    var errorDescription: String? {
        switch self {
        case .serverError(let msg): return msg
        case .networkError:         return "Couldn't reach the server. Check your connection."
        case .decodingError:        return "Unexpected response from server."
        }
    }
}

/// Handles the two auth endpoints: login and signup.
enum AuthService {
    private static let baseURL = "https://briefing.vigk.dev/api/auth"

    // MARK: - Endpoints

    /// POST /api/auth/login — returns an access token on success.
    static func login(email: String, password: String) async throws -> AuthResponse {
        let url = URL(string: "\(baseURL)/login")!
        return try await post(url, body: LoginRequest(email: email, password: password))
    }

    /// POST /api/auth/signup — creates the account. No token is returned; callers
    /// should follow up with `login()` to establish a session.
    static func signup(firstName: String, lastName: String,
                       email: String, password: String) async throws {
        let url  = URL(string: "\(baseURL)/signup")!
        let body = SignupRequest(firstName: firstName, lastName: lastName,
                                 email: email, password: password)
        var request = makeRequest(url: url)
        request.httpBody = try? JSONEncoder().encode(body)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw AuthError.networkError
        }

        guard let http = response as? HTTPURLResponse else { throw AuthError.networkError }
        guard (200...299).contains(http.statusCode) else {
            let msg = (try? JSONDecoder().decode(APIErrorResponse.self, from: data))?.bestMessage
                      ?? "Signup failed (status \(http.statusCode))."
            throw AuthError.serverError(msg)
        }
    }

    // MARK: - Helpers

    /// Generic POST that decodes the response body into type T.
    private static func post<B: Encodable, T: Decodable>(_ url: URL, body: B) async throws -> T {
        var request = makeRequest(url: url)
        request.httpBody = try? JSONEncoder().encode(body)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw AuthError.networkError
        }

        guard let http = response as? HTTPURLResponse else { throw AuthError.networkError }
        guard (200...299).contains(http.statusCode) else {
            let msg = (try? JSONDecoder().decode(APIErrorResponse.self, from: data))?.bestMessage
                      ?? "Request failed (status \(http.statusCode))."
            throw AuthError.serverError(msg)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw AuthError.decodingError
        }
    }

    private static func makeRequest(url: URL) -> URLRequest {
        var r = URLRequest(url: url)
        r.httpMethod = "POST"
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        return r
    }
}
