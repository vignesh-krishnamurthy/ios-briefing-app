import SwiftUI

/// The main screen of the app: a scrolling list of news articles.
struct FeedView: View {
    @Environment(AuthManager.self) private var authManager
    @State private var viewModel = FeedViewModel()
    @State private var selectedArticle: Article? = nil
    @State private var searchText = ""

    /// Articles filtered client-side by the keyword search.
    /// Topic filtering is done server-side via viewModel.selectedTopic.
    private var filteredArticles: [Article] {
        let q = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return viewModel.articles }
        return viewModel.articles.filter {
            $0.title.lowercased().contains(q) || $0.snippet.lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("")
                .toolbar {
                    ToolbarItem(placement: .principal) { LogoView() }
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button("Log Out",
                                   systemImage: "rectangle.portrait.and.arrow.right",
                                   role: .destructive) {
                                authManager.logout()
                            }
                        } label: {
                            Image(systemName: "person.circle").imageScale(.large)
                        }
                    }
                }
                .task {
                    await viewModel.loadFeed()
                }
                .refreshable {
                    await viewModel.loadFeed()
                }
                .onChange(of: viewModel.selectedTopic) { _, _ in
                    Task { await viewModel.loadFeed() }
                }
                .sheet(item: $selectedArticle) { article in
                    if let url = URL(string: article.url) {
                        SafariView(url: url).ignoresSafeArea()
                    }
                }
        }
    }

    // MARK: - Content states

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && viewModel.articles.isEmpty {
            // Chips + full-screen spinner for first load.
            VStack(spacing: 0) {
                topicChipBar
                ProgressView("Loading…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } else if let errorMessage = viewModel.errorMessage, viewModel.articles.isEmpty {
            // Chips + error state when loading failed and there's nothing cached.
            VStack(spacing: 0) {
                topicChipBar
                errorView(message: errorMessage)
            }
        } else if filteredArticles.isEmpty,
                  !searchText.trimmingCharacters(in: .whitespaces).isEmpty {
            // Chips + "no results" hint when keyword search matches nothing.
            VStack(spacing: 0) {
                topicChipBar
                noSearchResults
            }
        } else {
            // Article list. The chip bar is pinned above the list via safeAreaInset
            // so it stays visible while the list scrolls underneath it.
            // .searchable is applied here on the List (the correct container) so
            // the search bar sits properly in the navigation bar without displacing
            // the chip bar or causing layout conflicts.
            articleList
                .safeAreaInset(edge: .top, spacing: 0) {
                    topicChipBar
                }
                .searchable(text: $searchText, prompt: "Search articles")
        }
    }

    // MARK: - Topic chip bar

    private var topicChipBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ChipView(
                    label: "All",
                    systemImage: "square.grid.2x2",
                    color: .blue,
                    isSelected: viewModel.selectedTopic == nil
                ) {
                    viewModel.selectedTopic = nil
                }
                ForEach(Topic.all) { topic in
                    ChipView(
                        label: topic.label,
                        systemImage: topic.systemImage,
                        color: topic.color,
                        isSelected: viewModel.selectedTopic == topic.id
                    ) {
                        viewModel.selectedTopic = viewModel.selectedTopic == topic.id
                            ? nil : topic.id
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(Color(.systemBackground))
        .overlay(alignment: .bottom) { Divider() }
    }

    // MARK: - Article list

    private var articleList: some View {
        List {
            if viewModel.isShowingCachedData {
                HStack(spacing: 6) {
                    Image(systemName: "wifi.slash")
                    Text("Showing cached feed · Pull to refresh")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .listRowSeparator(.hidden)
                .listRowBackground(Color(.systemGray6))
            }

            ForEach(filteredArticles) { article in
                ArticleRowView(article: article)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedArticle = article
                        Task { await viewModel.markArticleRead(article) }
                    }
                    .listRowSeparator(.visible)
            }

            if viewModel.hasMorePages && searchText.trimmingCharacters(in: .whitespaces).isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .listRowSeparator(.hidden)
                    .task { await viewModel.loadNextPage() }
            }
        }
        .listStyle(.plain)
    }

    // MARK: - Empty / error views

    private var noSearchResults: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("No results for \"\(searchText.trimmingCharacters(in: .whitespaces))\"")
                .font(.headline)
            Text("Try a different keyword or clear the search.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Couldn't load articles")
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Text("Pull down to try again.")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
