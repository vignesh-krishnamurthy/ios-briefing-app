import SwiftUI

@main
struct BriefingApp: App {
    // AuthManager checks the Keychain on init and sets isAuthenticated immediately.
    @State private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            Group {
                if authManager.isAuthenticated {
                    TabView {
                        FeedView()
                            .tabItem { Label("Feed", systemImage: "newspaper") }
                        ReadView()
                            .tabItem { Label("Read", systemImage: "checkmark.circle.fill") }
                    }
                } else {
                    LoginView()
                }
            }
            // Make AuthManager available to every view in the app via @Environment.
            .environment(authManager)
        }
    }
}
