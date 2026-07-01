import SwiftUI

/// A single row in the article feed list.
struct ArticleRowView: View {
    let article: Article

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // --- Thumbnail ---
            thumbnailView
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            // --- Text content ---
            VStack(alignment: .leading, spacing: 4) {
                Text(article.title)
                    .font(.headline)
                    .lineLimit(3)

                Spacer(minLength: 0)

                // Source line: topic icon + domain + relative time
                HStack(spacing: 4) {
                    let info = Topic.info(for: article.topic)
                    Image(systemName: info.systemImage)
                        .font(.caption)
                        .foregroundStyle(info.color)
                    Text(article.sourceDomain)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("·")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(article.relativeTime)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Subviews

    @ViewBuilder
    private var thumbnailView: some View {
        if let rawURL = article.imageUrl, let url = URL(string: rawURL) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure, .empty:
                    placeholderImage
                @unknown default:
                    placeholderImage
                }
            }
        } else {
            placeholderImage
        }
    }

    /// Topic-colored placeholder shown when no image is available.
    private var placeholderImage: some View {
        let info = Topic.info(for: article.topic)
        return ZStack {
            info.color.opacity(0.12)
            Image(systemName: info.systemImage)
                .font(.title2)
                .foregroundStyle(info.color)
        }
    }
}
