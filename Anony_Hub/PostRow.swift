import SwiftUI

struct PostRow: View {
    let post: LocalStore.Post
    let onLike: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            // Avatar + author + trailing meta (likes/comments)
            HStack(alignment: .top, spacing: 12) {
                Image(post.profileImage) // a2/a3/a4
                    .resizable()
                    .scaledToFill()
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(post.author).bold()
                    Text(post.text)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 12)

                // ➜ Same style as Post Detail (caption + secondary)
                HStack(spacing: 16) {
                    Button(action: onLike) {
                        Label("\(post.likes)", systemImage: post.likedByMe ? "heart.fill" : "heart")
                    }
                    .buttonStyle(.borderless)            // IMPORTANT in a List/NavigationLink
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    Label("\(post.comments.count)", systemImage: "text.bubble")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Divider().opacity(0.3)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())         // so taps anywhere select the row
    }
}
