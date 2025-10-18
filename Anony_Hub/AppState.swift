import SwiftUI

/// Central app store for UI state and business logic.
/// NOTE: Models (`Room`, `Post`, `Comment`, `NotificationKind`, `AppNotification`, `lorem`)
/// must be defined in `Models.swift` to avoid duplicate symbol errors.
final class AppState: ObservableObject {

    // MARK: - Session / Profile
    @Published var isLoggedIn = false              // set to false to show Sign In/Up first
    @Published var username = "Anonymous"
    @Published var profileImage = "a2"             // default avatar
    let availableAvatars: [String] = ["a2", "a3", "a4"]

    // MARK: - (Prototype) Local Accounts
    // Simple in-memory store so you can sign up / sign in before wiring Firebase Auth.
    private struct Account { var username: String; var password: String }
    @Published private var accounts: [String: Account] = [:]   // keyed by lowercase username

    // MARK: - Rooms
    @Published var rooms: [Room] = [
        .init(title: "ABAC Talk",   subtitle: "info blah blah", cover: "abac",   about: lorem, createdYear: "2018"),
        .init(title: "Dcondo Talk", subtitle: "info blah blah", cover: "dcondo", about: "Community for residents around Bangna campus.", createdYear: "2019"),
        .init(title: "BU Talk",     subtitle: "info blah blah", cover: "BU",     about: "Bangkok University students discussion board.", createdYear: "2020")
    ]

    // MARK: - Posts (shared demo feed)
    @Published var posts: [Post] = [
        .init(author: "Anonymous01",
              text: "UXR/UX: You can only bring one item to a remote island to assist your research of native use of tools and usability. What do you bring? #TellMeAboutYou",
              likes: 21, liked: false, profileImage: "a2",
              comments: [Comment(author: "AnonA", text: "A notebook!"),
                         Comment(author: "AnonB", text: "Solar charger")]),
        .init(author: "Anonymous02",
              text: "Y’all ready for this next post?",
              likes: 13, liked: false, profileImage: "a3",
              comments: [Comment(author: "AnonC", text: "Always")]),
        .init(author: "Anonymous03",
              text: "Kobe’s passing is really sticking w/ me in a way I didn’t expect. He was an icon…",
              likes: 12, liked: false, profileImage: "a4",
              comments: [])
    ]

    // MARK: - Notifications
    @Published var notifications: [AppNotification] = []
    var unreadCount: Int { notifications.filter { !$0.isRead }.count }

    // MARK: - Auth (prototype only)
    /// Sign up a new account. Returns `nil` on success or an error string to display.
    func signUp(username raw: String, password rawPass: String) -> String? {
        let u = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let p = rawPass.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !u.isEmpty, !p.isEmpty else { return "All fields are required." }
        guard u.count >= 4 else { return "Username must be at least 4 characters." }
        guard p.count >= 6 else { return "Password must be at least 6 characters." }

        let key = u.lowercased()
        guard accounts[key] == nil else { return "This username is already taken." }

        accounts[key] = Account(username: u, password: p)   // (plaintext for demo only)
        username = u
        isLoggedIn = true
        return nil
    }

    /// Sign in with an existing account. Returns `nil` on success or an error string.
    func signIn(username raw: String, password rawPass: String) -> String? {
        let u = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let p = rawPass.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !u.isEmpty, !p.isEmpty else { return "All fields are required." }

        let key = u.lowercased()
        guard let acc = accounts[key] else { return "Account not found." }
        guard acc.password == p else { return "Incorrect password." }

        username = acc.username
        isLoggedIn = true
        return nil
    }

    /// Optional helper if you add a Log out button.
    func signOut() {
        isLoggedIn = false
        // keep username/accounts for demo; clear if you want a fresh state
    }

    // MARK: - Posts & Comments (with notification side-effects)
    func createPost(text: String) {
        let p = Post(author: username,
                     text: text,
                     likes: 0,
                     liked: false,
                     profileImage: profileImage,
                     comments: [])
        posts.insert(p, at: 0)
    }

    func toggleLike(on postID: UUID, actor: String) {
        guard let idx = posts.firstIndex(where: { $0.id == postID }) else { return }
        posts[idx].liked.toggle()
        posts[idx].likes += posts[idx].liked ? 1 : -1
        pushNotification(kind: .like, actor: actor, postText: posts[idx].text)
    }

    func addComment(to postID: UUID, text: String, actor: String) {
        guard let idx = posts.firstIndex(where: { $0.id == postID }) else { return }
        let new = Comment(author: actor, text: text)
        posts[idx].comments.append(new)
        pushNotification(kind: .comment, actor: actor, postText: text)
    }

    func deleteComment(postID: UUID, commentID: UUID) {
        guard let pIdx = posts.firstIndex(where: { $0.id == postID }) else { return }
        posts[pIdx].comments.removeAll { $0.id == commentID }
    }

    // MARK: - Rooms
    func deleteRoom(roomID: UUID) {
        rooms.removeAll { $0.id == roomID }
    }

    // MARK: - Notification helpers
    func pushNotification(kind: NotificationKind, actor: String, postText: String) {
        var snippet = postText
        if snippet.count > 40 { snippet = String(snippet.prefix(40)) + "…" }
        let notif = AppNotification(kind: kind, actorName: actor, postSnippet: snippet)
        notifications.insert(notif, at: 0)
    }

    func markAllNotificationsRead() {
        for i in notifications.indices {
            notifications[i].isRead = true
        }
    }
}
