import SwiftUI

/// Describes a known article topic: its API identifier, display name, icon, and color.
/// Used by the filter chips and article row thumbnails/icons.
struct Topic: Identifiable {
    let id: String          // matches the "topic" field returned by the API
    let label: String       // shown in the chip bar
    let systemImage: String // SF Symbol name
    let color: Color

    static let all: [Topic] = [
        Topic(id: "ai",                   label: "AI",          systemImage: "sparkles",       color: .purple),
        Topic(id: "software_engineering", label: "Software",    systemImage: "laptopcomputer", color: .blue),
        Topic(id: "cricket",              label: "Cricket",     systemImage: "cricket.ball",   color: .green),
        Topic(id: "f1",                   label: "F1",          systemImage: "flag.checkered", color: .red),
        Topic(id: "photography",          label: "Photography", systemImage: "camera",         color: .orange),
    ]

    /// Returns the SF Symbol name and color for a given topic ID.
    /// Falls back to a generic newspaper icon for unrecognised topics.
    static func info(for id: String) -> (systemImage: String, color: Color) {
        if let match = all.first(where: { $0.id == id.lowercased() }) {
            return (match.systemImage, match.color)
        }
        return ("newspaper", Color(.secondaryLabel))
    }
}
