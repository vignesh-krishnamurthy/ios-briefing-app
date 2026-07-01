import Foundation

/// Persists article lists to disk so the app can show content offline
/// or while a fresh fetch is in progress.
///
/// Uses the system Caches directory — iOS may purge it under disk pressure,
/// which is fine: the app will just fetch fresh on the next launch.
enum FeedCache {
    /// Distinguishes the main feed cache from the read-articles cache.
    enum CacheKey: String {
        case feed = "feed_cache.json"
        case read = "read_cache.json"
    }

    private static func cacheURL(for key: CacheKey) -> URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(key.rawValue)
    }

    /// Saves articles to disk for the given cache slot, replacing any previous data.
    static func save(_ articles: [Article], for key: CacheKey) {
        guard let data = try? JSONEncoder().encode(articles) else { return }
        // .atomic writes to a temp file first then renames — prevents a corrupt
        // cache file if the app is killed mid-write.
        try? data.write(to: cacheURL(for: key), options: .atomic)
    }

    /// Loads previously cached articles from disk, or nil if none exist yet.
    static func load(for key: CacheKey) -> [Article]? {
        guard let data = try? Data(contentsOf: cacheURL(for: key)) else { return nil }
        return try? JSONDecoder().decode([Article].self, from: data)
    }
}
