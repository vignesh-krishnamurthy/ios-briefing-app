import Foundation
import Observation

/// Holds state for the "Read" tab — the list of articles the user has already read.
@MainActor
@Observable
final class ReadViewModel {
    var articles: [Article] = []
    var isLoading: Bool = false
    var errorMessage: String? = nil
    var isShowingCachedData: Bool = false

    private var currentPage = 0
    private var totalPages = 1

    var hasMorePages: Bool { currentPage < totalPages - 1 }

    // MARK: - Feed loading

    /// Fetches page 0 of the read feed, showing cached data first if available.
    /// Called every time the Read tab appears so newly read articles show up
    /// without requiring a manual pull-to-refresh.
    func loadFeed() async {
        errorMessage = nil
        currentPage = 0

        if let cached = FeedCache.load(for: .read), !cached.isEmpty {
            articles = cached
            isShowingCachedData = true
        }

        if articles.isEmpty { isLoading = true }

        do {
            let result = try await FeedService.fetchReadFeed(page: 0)
            articles = result.content
            totalPages = result.totalPages
            isShowingCachedData = false
            FeedCache.save(articles, for: .read)
        } catch {
            if articles.isEmpty {
                errorMessage = error.localizedDescription
            } else {
                isShowingCachedData = true
            }
            print("ReadViewModel: failed to load read feed — \(error)")
        }

        isLoading = false
    }

    /// Fetches the next page of read articles and appends them (infinite scroll).
    func loadNextPage() async {
        guard !isLoading, hasMorePages else { return }

        isLoading = true
        let nextPage = currentPage + 1

        do {
            let result = try await FeedService.fetchReadFeed(page: nextPage)
            articles.append(contentsOf: result.content)
            currentPage = nextPage
            totalPages = result.totalPages
            FeedCache.save(articles, for: .read)
        } catch {
            errorMessage = error.localizedDescription
            print("ReadViewModel: failed to load read page \(nextPage) — \(error)")
        }

        isLoading = false
    }
}
