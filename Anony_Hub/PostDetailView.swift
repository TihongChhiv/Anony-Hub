import SwiftUI

struct PostDetailView: View {
    @EnvironmentObject var state: AppState

    /// Keep the originally selected post (for id); we’ll always render the live copy from `state`.
    let post: Post

    // Reporting
    @State private var showReportPostAlert = false
    @State private var commentToReport: Comment? = nil

    // Comment input
    @State private var commentText = ""

    // Convenience to always show the latest post state
    private var currentPost: Post {
        state.posts.first(where: { $0.id == post.id }) ?? post
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {

                // Header
                HStack {
                    Image(currentPost.profileImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())

                    Text(currentPost.author).font(.subheadline).bold()
                    Spacer()
                }

                // Text
                Text(currentPost.text)

                // Stats row
                HStack(spacing: 22) {
                    Label("\(currentPost.likes)", systemImage: "heart")
                    Label("\(currentPost.comments.count)", systemImage: "text.bubble")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Divider().padding(.vertical, 8)

                // Comments
                ForEach(currentPost.comments) { c in
                    HStack(alignment: .top, spacing: 12) {
                        Circle().fill(.gray.opacity(0.3))
                            .frame(width: 28, height: 28)
                            .overlay(Image(systemName: "person.fill").font(.footnote).foregroundStyle(.gray))

                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(c.author).font(.subheadline).bold()
                                Spacer()
                                Text(c.createdAt, style: .time)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)

                                // Delete (if you already had it)
                                Button {
                                    state.deleteComment(postID: currentPost.id, commentID: c.id)
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.plain)

                                // REPORT comment
                                Button {
                                    commentToReport = c
                                } label: {
                                    Image(systemName: state.isCommentReported(c.id) ? "flag.fill" : "flag")
                                        .foregroundStyle(state.isCommentReported(c.id) ? .orange : .secondary)
                                }
                                .buttonStyle(.plain)
                                .disabled(state.isCommentReported(c.id))
                                .accessibilityLabel("Report comment")
                            }
                            Text(c.text)
                                .font(.body)
                        }
                    }
                    .padding(.vertical, 6)
                }

                // Comment box
                HStack(alignment: .center, spacing: 8) {
                    Circle().fill(.gray.opacity(0.3)).frame(width: 28, height: 28)
                        .overlay(Image(systemName: "person.fill").font(.footnote).foregroundStyle(.gray))

                    TextField("Comment", text: $commentText)
                        .textFieldStyle(.roundedBorder)

                    Button("Send") {
                        let t = commentText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !t.isEmpty else { return }
                        state.addComment(to: currentPost.id, text: t, actor: state.username)
                        commentText = ""
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.top, 8)
            }
            .padding()
        }
        .navigationTitle("Post Detail")
        // REPORT post (toolbar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showReportPostAlert = true
                } label: {
                    Image(systemName: state.isPostReported(currentPost.id) ? "flag.fill" : "flag")
                }
                .disabled(state.isPostReported(currentPost.id))
                .accessibilityLabel("Report post")
            }
        }
        // Confirm report post
        .alert("Report this post?", isPresented: $showReportPostAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Report", role: .destructive) {
                state.reportPost(id: currentPost.id)
            }
        } message: {
            Text("If this post is inappropriate, you can report it. Admins will review.")
        }
        // Confirm report comment
        .alert("Report this comment?",
               isPresented: Binding(get: { commentToReport != nil }, set: { if !$0 { commentToReport = nil } })) {
            Button("Cancel", role: .cancel) {}
            Button("Report", role: .destructive) {
                if let c = commentToReport {
                    state.reportComment(id: c.id)
                }
                commentToReport = nil
            }
        } message: {
            Text("If this comment is inappropriate, you can report it. Admins will review.")
        }
    }
}
