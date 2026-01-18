import Foundation
import UserNotifications

@MainActor
final class FeedViewModel: ObservableObject {
    @Published var posts: [LocalStore.Post] = LocalStore.loadPosts()
    @Published var notifications: [AppNotification] = []
    var unreadCount: Int { notifications.filter { !$0.isRead }.count }

    // MARK: - Post actions

    func likeToggle(postId: UUID, actor: String) {
        guard let idx = posts.firstIndex(where: { $0.id == postId }) else { return }

        posts[idx].likedByMe.toggle()
        if posts[idx].likedByMe {
            posts[idx].likes += 1
        } else {
            posts[idx].likes = max(0, posts[idx].likes - 1)
        }

        LocalStore.savePosts(posts)
        push(.like, actor: actor, text: posts[idx].text)
    }

    func addComment(postId: UUID, text: String, actor: String) {
        guard let idx = posts.firstIndex(where: { $0.id == postId }) else { return }
        posts[idx].comments.append(.init(id: UUID(),
                                         author: actor,
                                         text: text,
                                         timestamp: Date()))
        LocalStore.savePosts(posts)
        push(.comment, actor: actor, text: text)
    }

    func deleteComment(postId: UUID, commentId: UUID) {
        guard let idx = posts.firstIndex(where: { $0.id == postId }) else { return }
        posts[idx].comments.removeAll { $0.id == commentId }
        LocalStore.savePosts(posts)
    }

    func newPost(roomId: UUID, author: String, avatar: String, text: String) {
        let p = LocalStore.Post(author: author,
                                text: text,
                                likes: 0,
                                likedByMe: false,
                                profileImage: avatar,
                                comments: [],
                                roomId: roomId)
        posts.insert(p, at: 0)
        LocalStore.savePosts(posts)
    }

    // MARK: - Reporting (re-added)

    func reportPost(roomId: UUID, postId: UUID, by reporter: String, reason: String?) {
        var reports = LocalStore.loadReports()
        reports.append(.init(id: UUID(),
                             type: "post",
                             roomId: roomId,
                             postId: postId,
                             commentId: nil,
                             reporter: reporter,
                             reason: reason ?? "",
                             status: "pending",
                             createdAt: Date()))
        LocalStore.saveReports(reports)
    }

    func reportComment(roomId: UUID, postId: UUID, commentId: UUID, by reporter: String, reason: String?) {
        var reports = LocalStore.loadReports()
        reports.append(.init(id: UUID(),
                             type: "comment",
                             roomId: roomId,
                             postId: postId,
                             commentId: commentId,
                             reporter: reporter,
                             reason: reason ?? "",
                             status: "pending",
                             createdAt: Date()))
        LocalStore.saveReports(reports)
    }

    // MARK: - Notifications

    func push(_ kind: NotificationKind, actor: String, text: String) {
        let snip = text.count > 40 ? String(text.prefix(40)) + "…" : text
        notifications.insert(AppNotification(kind: kind, actorName: actor, postSnippet: snip), at: 0)

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { ok, _ in
            guard ok else { return }
            let content = UNMutableNotificationContent()
            content.title = (kind == .like ? "New like" : "New comment")
            content.body = "\(actor): \(snip)"
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            let req = UNNotificationRequest(identifier: UUID().uuidString,
                                            content: content,
                                            trigger: trigger)
            UNUserNotificationCenter.current().add(req)
        }
    }

    func markAllRead() {
        for i in notifications.indices { notifications[i].isRead = true }
    }
}
