import SwiftUI

struct PostDetailView: View {
    @Binding var post: Post
    @EnvironmentObject var state: AppState

    @State private var commentText = ""
    @State private var deleteTarget: UUID? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    Image(post.profileImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())
                    Text(post.author).font(.subheadline).bold()
                    Spacer()
                }

                // Body
                Text(post.text)

                // Actions (like + comment count)
                HStack(spacing: 22) {
                    Button {
                        post.liked.toggle()
                        post.likes += post.liked ? 1 : -1
                    } label: {
                        Label("\(post.likes)", systemImage: post.liked ? "heart.fill" : "heart")
                    }
                    .buttonStyle(.borderless)

                    Label("\(post.comments.count)", systemImage: "text.bubble")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Divider().padding(.vertical, 8)

                // Comments list
                if post.comments.isEmpty {
                    Text("No comments yet. Be the first to comment!")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(post.comments) { c in
                            HStack(alignment: .top, spacing: 8) {
                                Circle().fill(.gray.opacity(0.3)).frame(width: 28, height: 28)
                                    .overlay(Image(systemName: "person.fill").font(.footnote).foregroundStyle(.gray))
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(c.author).font(.subheadline).bold()
                                        Spacer()
                                        Text(c.createdAt, style: .time)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                        Button {
                                            deleteTarget = c.id
                                        } label: {
                                            Image(systemName: "trash")
                                        }
                                        .buttonStyle(.plain)
                                        .foregroundStyle(.red)
                                    }
                                    Text(c.text)
                                }
                            }
                        }
                    }
                }

                // Add comment
                HStack(spacing: 8) {
                    Circle().fill(.gray.opacity(0.3)).frame(width: 28, height: 28)
                        .overlay(Image(systemName: "person.fill").font(.footnote).foregroundStyle(.gray))
                    TextField("Comment", text: $commentText)
                        .textFieldStyle(.roundedBorder)
                    Button("Send") {
                        let t = commentText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !t.isEmpty else { return }
                        let new = Comment(author: "You", text: t)
                        post.comments.append(new)
                        commentText = ""
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
        .navigationTitle("Post Detail")
        .confirmationDialog("Delete this comment?", isPresented: .constant(deleteTarget != nil), titleVisibility: .visible) {
            Button("Delete Comment", role: .destructive) {
                if let id = deleteTarget {
                    post.comments.removeAll { $0.id == id }
                    state.deleteComment(postID: post.id, commentID: id)
                    deleteTarget = nil
                }
            }
            Button("Cancel", role: .cancel) { deleteTarget = nil }
        }
    }
}
