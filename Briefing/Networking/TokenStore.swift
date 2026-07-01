import Foundation
import Security

/// Persists the auth token securely and checks its validity.
///
/// The token string lives in the iOS Keychain (survives app deletion on some devices,
/// always survives app restarts). The expiry timestamp lives in UserDefaults — it's not
/// sensitive data, just a date we use to skip stale Keychain lookups.
enum TokenStore {
    private static let keychainService = "com.vigneshk.briefing"
    private static let keychainAccount = "access_token"
    private static let expiryDefaultsKey = "briefing.token_expiry"

    // MARK: - Public API

    /// The stored token if it is still within its validity window, nil otherwise.
    static var currentToken: String? {
        guard
            let expiry = UserDefaults.standard.object(forKey: expiryDefaultsKey) as? Date,
            expiry > .now
        else { return nil }
        return readFromKeychain()
    }

    /// Persists a fresh token. The TTL is capped at 24 hours regardless of what
    /// the server reports, matching the product requirement.
    static func save(token: String, expiresIn: Int) {
        let ttl    = min(Double(expiresIn), 86_400)          // 24-hour cap
        let expiry = Date().addingTimeInterval(ttl)
        UserDefaults.standard.set(expiry, forKey: expiryDefaultsKey)
        writeToKeychain(token)
    }

    /// Removes the token and expiry (used on logout or after expiry detection).
    static func clear() {
        UserDefaults.standard.removeObject(forKey: expiryDefaultsKey)
        deleteFromKeychain()
    }

    // MARK: - Keychain helpers

    private static func writeToKeychain(_ token: String) {
        guard let data = token.data(using: .utf8) else { return }
        // Always delete before adding to avoid the duplicate-item error (-25299).
        deleteFromKeychain()
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecValueData as String:   data,
        ]
        SecItemAdd(query as CFDictionary, nil)
    }

    private static func readFromKeychain() -> String? {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String:  true,
            kSecMatchLimit as String:  kSecMatchLimitOne,
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private static func deleteFromKeychain() {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
        ]
        SecItemDelete(query as CFDictionary)
    }
}
