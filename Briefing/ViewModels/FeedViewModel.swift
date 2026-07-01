import Foundation
import Observation

@MainActor
@Observable
final class FeedViewModel {
    var articles: [Article] = []
    var isLoading: Bool = false
    var errorMessage: String? = nil
    var isShowingCachedData: Bool = false

    // nil = "All" (no filter). Set to a topic ID like "ai" to filter server-side.
    var selectedTopic: String? = nil

    private var currentPage = 0
    private var totalPages = 1

    var hasMorePages: Bool { currentPage < totalPages - 1 }

    // MARK: - Feed loading

    /// Resets to page 0 and fetches fresh articles.
    /// When no topic is selected, cached data is shown immediately while the
    /// network request runs. When a topic is selected we always fetch fresh
    /// (cache holds the unfiltered feed and isn't useful here).
    func loadFeed() async {
        errorMessage = nil
        currentPage = 0

        if selectedTopic == nil, let cached = FeedCache.load(for: .feed), !cached.isEmpty {
            articles = cached
            isShowingCachedData = true
        } else {
            // Clear stale results so the spinner appears instead of the old list.
            articles = []
        }

        if articles.isEmpty { isLoading = true }

        do {
            let result = try await FeedService.fetchFeed(page: 0, topic: selectedTopic)
            articles = result.content
            totalPages = result.totalPages
            isShowingCachedData = false
            if selectedTopic == nil {
                FeedCache.save(articles, for: .feed)
            }
        } catch {
            if articles.isEmpty {
                errorMessage = error.localizedDescription
            } else {
                isShowingCachedData = true
            }
            print("FeedViewModel: failed to load feed — \(error)")
        }

        isLoading = false
    }

    /// Fetches the next page and appends its articles (infinite scroll).
    func loadNextPage() async {
        guard !isLoading, hasMorePages else { return }

        isLoading = true
        let nextPage = currentPage + 1

        do {
            let result = try await FeedService.fetchFeed(page: nextPage, topic: selectedTopic)
            articles.append(contentsOf: result.content)
            currentPage = nextPage
            totalPages = result.totalPages
            if selectedTopic == nil {
                FeedCache.save(articles, for: .feed)
            }
        } catch {
            errorMessage = error.localizedDescription
            print("FeedViewModel: failed to load page \(nextPage) — \(error)")
        }

        isLoading = false
    }

    // MARK: - Mark as read

    /// Removes the article optimistically then POSTs to the server.
    func markArticleRead(_ article: Article) async {
        articles.removeAll { $0.id == article.id }
        if selectedTopic == nil { FeedCache.save(articles, for: .feed) }

        do {
            try await FeedService.markAsRead(id: article.id)
        } catch {
            print("FeedViewModel: failed to mark article \(article.id) as read — \(error)")
        }
    }
}
