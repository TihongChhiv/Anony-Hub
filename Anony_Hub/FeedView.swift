import SwiftUI

struct FeedView: View {
    @EnvironmentObject var auth: AuthViewModel
    let room: LocalStore.Room
    @ObservedObject var feedVM: FeedViewModel
    @State private var showNewPost = false

    private var roomPosts: [LocalStore.Post] {
        feedVM.posts.filter { $0.roomId == room.id }
    }

    var body: some View {
        List {
            ForEach(roomPosts) { post in
                NavigationLink {
                    PostDetailView(feedVM: feedVM, post: post, room: room)
                } label: {
                    PostRow(post: post) {
                        withAnimation(.spring(response: 0.2, dampingFraction: 0.75)) {
                            feedVM.likeToggle(postId: post.id, actor: auth.username)
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(room.title.uppercased())
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showNewPost = true } label: { Image(systemName: "plus.circle") }
            }
        }
        .sheet(isPresented: $showNewPost) {
            NewPostSheet { text in
                feedVM.newPost(roomId: room.id,
                               author: auth.username,
                               avatar: auth.avatar,   // use current avatar
                               text: text)
            }
        }
    }
}
