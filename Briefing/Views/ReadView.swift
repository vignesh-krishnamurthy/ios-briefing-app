import SwiftUI

/// The "Read" tab — a paginated list of articles the user has already opened.
struct ReadView: View {
    @Environment(AuthManager.self) private var authManager
    @State private var viewModel = ReadViewModel()
    @State private var selectedArticle: Article? = nil

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Read")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button("Log Out", systemImage: "rectangle.portrait.and.arrow.right",
                                   role: .destructive) {
                                authManager.logout()
                            }
                        } label: {
                            Image(systemName: "person.circle")
                                .imageScale(.large)
                        }
                    }
                }
                // Re-fetch every time the tab appears so articles marked as read
                // in the Feed tab show up here without a manual pull-to-refresh.
                .onAppear {
                    Task { await viewModel.loadFeed() }
                }
                .refreshable {
                    await viewModel.loadFeed()
                }
                .sheet(item: $selectedArticle) { article in
                    if let url = URL(string: article.url) {
                        SafariView(url: url)
                            .ignoresSafeArea()
                    }
                }
        }
    }

    // MARK: - Content states

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && viewModel.articles.isEmpty {
            ProgressView("Loading…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let errorMessage = viewModel.errorMessage, viewModel.articles.isEmpty {
            errorView(message: errorMessage)
        } else if viewModel.articles.isEmpty {
            emptyState
        } else {
            articleList
        }
    }

    /// Shown the first time the user visits this tab before reading anything.
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Nothing read yet")
                .font(.headline)
            Text("Articles you open from your feed will appear here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var articleList: some View {
        List {
            if viewModel.isShowingCachedData {
                HStack(spacing: 6) {
                    Image(systemName: "wifi.slash")
                    Text("Showing cached list · Pull to refresh")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .listRowSeparator(.hidden)
                .listRowBackground(Color(.systemGray6))
            }

            ForEach(viewModel.articles) { article in
                ArticleRowView(article: article)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .contentShape(Rectangle())
                    .onTapGesture { selectedArticle = article }
                    .listRowSeparator(.visible)
            }

            if viewModel.hasMorePages {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .listRowSeparator(.hidden)
                    .task { await viewModel.loadNextPage() }
            }
        }
        .listStyle(.plain)
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Couldn't load read articles")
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
