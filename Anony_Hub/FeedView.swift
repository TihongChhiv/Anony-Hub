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
                        // PostDetailView expects a value (not a Binding)
                        PostDetailView(post: post)
                    } label: {
                        // Row gets a Binding so likes/comments update live
                        PostRow(post: postBinding(post))
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(room.title.uppercased())
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showNewPost = true } label: {
                    Image(systemName: "plus.circle")
                }
                .accessibilityLabel("Create Post")
            }
        }
        .sheet(isPresented: $showNewPost) {
            NewPostSheet { text in
                state.createPost(text: text)
            }
        }
    }

    // Convert an element of the posts array to a Binding<Post>
    private func postBinding(_ post: Post) -> Binding<Post> {
        if let idx = state.posts.firstIndex(where: { $0.id == post.id }) {
            return $state.posts[idx]
        } else {
            // Fallback to a constant to avoid crashes if the post disappears
            return .constant(post)
        }
    }
}
