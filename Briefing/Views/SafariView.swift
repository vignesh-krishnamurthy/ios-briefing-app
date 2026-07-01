import SwiftUI
import SafariServices

/// Wraps SFSafariViewController so it can be used inside a SwiftUI sheet.
///
/// SFSafariViewController is a UIKit view controller that provides a full
/// in-app browser with Reader mode, content blockers, and share sheet —
/// UIViewControllerRepresentable is the bridge that lets SwiftUI host it.
struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        return SFSafariViewController(url: url)
    }

    // Nothing to update after creation — the URL is fixed for a given sheet.
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
