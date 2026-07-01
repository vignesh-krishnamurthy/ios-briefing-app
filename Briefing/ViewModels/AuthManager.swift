import Foundation
import Observation

/// Central authority for authentication state.
///
/// Passed through the SwiftUI environment so any view can read
/// `isAuthenticated` or call `logout()` without prop-drilling.
@MainActor
@Observable
final class AuthManager {
    /// True when a valid, non-expired token exists in the Keychain.
    private(set) var isAuthenticated: Bool

    init() {
        // Restore session on app launch — instant because TokenStore reads
        // from Keychain synchronously.
        isAuthenticated = TokenStore.currentToken != nil
    }

    // MARK: - Actions

    func login(email: String, password: String) async throws {
        let response = try await AuthService.login(email: email, password: password)
        TokenStore.save(token: response.accessToken, expiresIn: response.expiresIn)
        isAuthenticated = true
    }

    /// Creates an account then immediately logs in so the user lands on the feed.
    func signup(firstName: String, lastName: String,
                email: String, password: String) async throws {
        try await AuthService.signup(firstName: firstName, lastName: lastName,
                                     email: email, password: password)
        try await login(email: email, password: password)
    }

    func logout() {
        TokenStore.clear()
        isAuthenticated = false
    }
}
