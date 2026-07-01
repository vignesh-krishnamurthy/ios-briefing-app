import SwiftUI

/// The "Briefing" wordmark shown in the navigation bar.
/// Uses an SF Symbol icon + styled text so no image asset is needed here.
struct LogoView: View {
    var body: some View {
        HStack(spacing: 6) {
            // Newspaper icon tinted with the app's accent color
            Image(systemName: "newspaper.fill")
                .font(.title3.weight(.semibold))

            Text("Briefing")
                .font(.title3.weight(.bold))
        }
        // Use the system label color so it automatically adapts to dark mode
        .foregroundStyle(.primary)
    }
}
