import SwiftUI

struct FeedView: View {
    @EnvironmentObject var state: AppState
    let room: Room
    @State private var showNewPost = false

    var body: some View {
        List {
            Section {
                ForEach(state.posts) { post in
                    NavigationLink {
                        PostDetailView(post: postBinding(post))
                    } label: {
                        PostRow(post: postBinding(post))
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(room.title.uppercased())
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showNewPost = true } label: { Image(systemName: "plus.circle") }
                    .accessibilityLabel("Create Post")
            }
        }
        .sheet(isPresented: $showNewPost) {
            NewPostSheet { state.createPost(text: $0) }
        }
    }

    // Convert array element to a Binding<Post>
    private func postBinding(_ post: Post) -> Binding<Post> {
        guard let idx = state.posts.firstIndex(where: { $0.id == post.id }) else {
            fatalError("Post not found")
        }
        return Binding(
            get: { state.posts[idx] },
            set: { state.posts[idx] = $0 }
        )
    }
}

struct PostRow: View {
    @Binding var post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Image(post.profileImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())
                Text(post.author)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                Image(systemName: "ellipsis")
                    .foregroundStyle(.secondary)
            }

            // Text
            Text(post.text)
                .font(.body)
                .foregroundColor(.primary)
                .padding(.vertical, 2)

            // Actions
            HStack(spacing: 24) {
                Button {
                    post.liked.toggle()
                    post.likes += post.liked ? 1 : -1
                } label: {
                    Label("\(post.likes)", systemImage: post.liked ? "heart.fill" : "heart")
                        .foregroundStyle(post.liked ? .red : .secondary)
                }
                .buttonStyle(.borderless) // <- important so it works inside NavigationLink row

                Label("\(post.comments.count)", systemImage: "text.bubble")
                    .foregroundStyle(.secondary)
            }
            .font(.caption)
        }
        .padding(.vertical, 8)
    }
}
