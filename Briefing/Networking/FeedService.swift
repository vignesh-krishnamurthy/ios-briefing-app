import Foundation

/// Errors that can occur when talking to the feed API.
enum FeedError: Error, LocalizedError {
    case invalidResponse   // server returned a non-2xx HTTP status
    case decodingFailed    // JSON didn't match the expected shape

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The server returned an unexpected response."
        case .decodingFailed:  return "Could not read the articles from the server."
        }
    }
}

/// The paginated wrapper the API returns at the top level.
struct FeedResponse: Decodable {
    let content: [Article]
    let totalPages: Int
}

/// Responsible for all HTTP calls to the Briefing backend.
enum FeedService {
    private static let baseURL = "https://briefing.vigk.dev/api/feed"

    // MARK: - Feed

    /// Fetches one page of unread articles from GET /api/feed.
    static func fetchFeed(page: Int = 0, topic: String? = nil) async throws -> FeedResponse {
        var components = URLComponents(string: baseURL)!
        var queryItems = [URLQueryItem(name: "page", value: "\(page)")]
        if let topic {
            queryItems.append(URLQueryItem(name: "topics", value: topic))
        }
        components.queryItems = queryItems
        guard let url = components.url else { throw FeedError.invalidResponse }
        return try await get(url)
    }

    // MARK: - Read articles

    /// Fetches one page of already-read articles from GET /api/feed/read.
    static func fetchReadFeed(page: Int = 0) async throws -> FeedResponse {
        var components = URLComponents(string: "\(baseURL)/read")!
        components.queryItems = [URLQueryItem(name: "page", value: "\(page)")]
        guard let url = components.url else { throw FeedError.invalidResponse }
        return try await get(url)
    }

    /// Marks an article as read via POST /api/feed/{id}/read.
    static func markAsRead(id: Int) async throws {
        guard let url = URL(string: "\(baseURL)/\(id)/read") else {
            throw FeedError.invalidResponse
        }
        var request = authorizedRequest(url: url, method: "POST")
        let (_, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw FeedError.invalidResponse
        }
    }

    // MARK: - Helpers

    private static func get(_ url: URL) async throws -> FeedResponse {
        let request = authorizedRequest(url: url, method: "GET")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw FeedError.invalidResponse
        }
        do {
            return try JSONDecoder().decode(FeedResponse.self, from: data)
        } catch {
            throw FeedError.decodingFailed
        }
    }

    /// Builds a URLRequest with the stored Bearer token attached (if one exists).
    private static func authorizedRequest(url: URL, method: String) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        if let token = TokenStore.currentToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }
}
