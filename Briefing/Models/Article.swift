import Foundation

/// A single news article returned by the /api/feed endpoint.
struct Article: Codable, Identifiable {
    let id: Int
    let title: String
    let snippet: String
    let url: String
    let imageUrl: String?      // may be absent in the JSON
    let sourceDomain: String
    let publishedAt: String    // ISO 8601 string, e.g. "2026-06-23T15:31:20Z"
    let topic: String
    let subtopic: String?      // may be absent in the JSON
    let relevanceScore: Int

    // The JSON keys already use camelCase matching these property names,
    // so no custom CodingKeys are needed — JSONDecoder handles it automatically.

    /// Formats publishedAt into a human-readable relative string like "2 hours ago".
    var relativeTime: String {
        let formatter = ISO8601DateFormatter()
        // The API returns timestamps with microseconds, e.g. "2026-06-24T03:02:10.102695Z".
        // .withFractionalSeconds is required to parse those correctly; without it the
        // formatter returns nil and we'd fall back to the raw string every time.
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: publishedAt) else {
            return publishedAt  // fall back to raw string if parsing fails
        }
        let relative = RelativeDateTimeFormatter()
        relative.unitsStyle = .full
        return relative.localizedString(for: date, relativeTo: .now)
    }
}
