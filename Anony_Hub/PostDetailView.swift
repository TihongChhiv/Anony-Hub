import SwiftUI

struct PostDetailView: View {
    @EnvironmentObject var auth: AuthViewModel
    @ObservedObject var feedVM: FeedViewModel

    let post: LocalStore.Post
    let room: LocalStore.Room

    @State private var commentText: String = ""
    @State private var showReport: Bool = false
    /// ("post", nil) or ("comment", some UUID)
    @State private var reportTarget: (type: String, commentId: UUID?)? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {

                // Header
                HStack {
                    Image(post.profileImage)        // "a2"/"a3"/"a4"
                        .resizable()
                        .scaledToFill()
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())

                    Text(post.author)
                        .font(.subheadline)
                        .bold()

                    Spacer()

                    // Report menu (post)
                    Menu {
                        Button(role: .destructive) {
                            reportTarget = ("post", nil)
                            showReport = true
                        } label: { Label("Report Post", systemImage: "flag") }
                    } label: {
                        Image(systemName: "ellipsis").foregroundStyle(.secondary)
                    }
                }

                // Text
                Text(post.text)

                // Meta (same style you showed)
                HStack(spacing: 22) {
                    Label("\(post.likes)", systemImage: post.likedByMe ? "heart.fill" : "heart")
                    Label("\(post.comments.count)", systemImage: "text.bubble")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Divider().padding(.vertical, 8)

                // Comments
                ForEach(post.comments) { c in
                    HStack(alignment: .top, spacing: 10) {
                        Circle().fill(.gray.opacity(0.3))
                            .frame(width: 28, height: 28)
                            .overlay(Image(systemName: "person.fill").font(.footnote).foregroundStyle(.gray))

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(c.author).fontWeight(.semibold)
                                Spacer()
                                Menu {
                                    // Delete comment (author or admin)
                                    if c.author == auth.username || auth.isAdmin {
                                        Button(role: .destructive) {
                                            feedVM.deleteComment(postId: post.id, commentId: c.id)
                                        } label: { Label("Delete Comment", systemImage: "trash") }
                                    }
                                    Button(role: .destructive) {
                                        reportTarget = ("comment", c.id)
                                        showReport = true
                                    } label: { Label("Report Comment", systemImage: "flag") }
                                } label: {
                                    Image(systemName: "ellipsis").foregroundStyle(.secondary)
                                }
                            }
                            Text(c.text).font(.subheadline)
                        }
                    }
                    .padding(.vertical, 6)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        if c.author == auth.username || auth.isAdmin {
                            Button(role: .destructive) {
                                feedVM.deleteComment(postId: post.id, commentId: c.id)
                            } label: { Label("Delete", systemImage: "trash") }
                        }
                    }
                }

                // Add comment box
                HStack {
                    TextField("Write a comment…", text: $commentText, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                    Button("Send") {
                        let trimmed = commentText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        feedVM.addComment(postId: post.id, text: trimmed, actor: auth.username)
                        commentText = ""
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
        .navigationTitle("Post Detail")
        .alert("Report this \(reportTarget?.type ?? "")?", isPresented: $showReport) {
            Button("Cancel", role: .cancel) { }
            Button("Report", role: .destructive) {
                guard let target = reportTarget else { return }
                switch target.type {
                case "post":
                    feedVM.reportPost(roomId: room.id, postId: post.id, by: auth.username, reason: nil)
                case "comment":
                    if let cid = target.commentId {
                        feedVM.reportComment(roomId: room.id, postId: post.id, commentId: cid, by: auth.username, reason: nil)
                    }
                default: break
                }
                reportTarget = nil
            }
        } message: {
            Text("This helps admins review inappropriate content.")
        }
    }
}
