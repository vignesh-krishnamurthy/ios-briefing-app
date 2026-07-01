import Foundation

// MARK: - Request bodies

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct SignupRequest: Encodable {
    let firstName: String
    let lastName: String
    let email: String
    let password: String
}

// MARK: - Response types

struct AuthResponse: Decodable {
    let accessToken: String
    let tokenType: String   // "Bearer"
    let expiresIn: Int      // seconds until expiry

    // The API uses snake_case, so we need custom keys to map to camelCase.
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType   = "token_type"
        case expiresIn   = "expires_in"
    }
}

/// Generic error body Spring Boot returns on 4xx responses.
struct APIErrorResponse: Decodable {
    let message: String?
    let error: String?

    /// Returns the most descriptive message available.
    var bestMessage: String {
        message ?? error ?? "An unexpected error occurred."
    }
}
