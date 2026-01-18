import Foundation

/// Lightweight local persistence for prototype.
/// Stores JSON in UserDefaults. Also seeds demo data on first run.
enum LocalStore {

    // MARK: - Content Models
    struct Comment: Identifiable, Hashable, Codable {
        let id: UUID
        var author: String
        var text: String
        var timestamp: Date

        init(id: UUID = UUID(), author: String, text: String, timestamp: Date = Date()) {
            self.id = id
            self.author = author
            self.text = text
            self.timestamp = timestamp
        }
    }

    struct Post: Identifiable, Hashable, Codable {
        let id: UUID
        var author: String
        var text: String
        var likes: Int
        var likedByMe: Bool
        var profileImage: String
        var comments: [Comment]
        var roomId: UUID

        init(id: UUID = UUID(),
             author: String,
             text: String,
             likes: Int = 0,
             likedByMe: Bool = false,
             profileImage: String,
             comments: [Comment] = [],
             roomId: UUID) {
            self.id = id
            self.author = author
            self.text = text
            self.likes = likes
            self.likedByMe = likedByMe
            self.profileImage = profileImage
            self.comments = comments
            self.roomId = roomId
        }
    }

    struct Room: Identifiable, Hashable, Codable {
        let id: UUID
        var title: String
        var subtitle: String
        var cover: String            // asset name for built-in covers
        var about: String
        var createdYear: String
        var isOwner: Bool
        var imageData: Data?         // optional custom image
        init(id: UUID = UUID(),
             title: String, subtitle: String, cover: String,
             about: String, createdYear: String, isOwner: Bool = false,
             imageData: Data? = nil) {
            self.id = id
            self.title = title
            self.subtitle = subtitle
            self.cover = cover
            self.about = about
            self.createdYear = createdYear
            self.isOwner = isOwner
            self.imageData = imageData
        }
    }

    struct Report: Identifiable, Hashable, Codable {
        let id: UUID
        var type: String            // "post" or "comment"
        var roomId: UUID
        var postId: UUID
        var commentId: UUID?
        var reporter: String
        var reason: String
        var status: String          // pending / ignored / actioned
        var createdAt: Date
    }

    // MARK: - Accounts (for local auth)
    struct Account: Identifiable, Hashable, Codable {
        var id: UUID = UUID()
        var username: String
        var passwordHash: String
        var isAdmin: Bool
        var avatar: String
        var createdAt: Date
    }

    // MARK: - Keys
    private enum K {
        static let rooms = "local.rooms.v1"
        static let posts = "local.posts.v1"
        static let reports = "local.reports.v1"
        static let accounts = "local.accounts.v1"
        static let currentUser = "local.currentUser.v1"
        static let seeded = "local.seeded.v1"
    }

    // MARK: - Generic helpers
    private static func load<T: Decodable>(_ key: String, as type: T.Type) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
    private static func save<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    // MARK: - Seeding
    private static func seedIfNeeded() {
        guard UserDefaults.standard.bool(forKey: K.seeded) == false else { return }
        let r1 = Room(title: "ABAC Talk", subtitle: "info blah blah",
                      cover: "abac", about: lorem, createdYear: "2018")
        let r2 = Room(title: "Dcondo Talk", subtitle: "info blah blah",
                      cover: "dcondo", about: "Community for residents around Bangna campus.", createdYear: "2019")
        let r3 = Room(title: "BU Talk", subtitle: "info blah blah",
                      cover: "BU", about: "Bangkok University students discussion board.", createdYear: "2020")
        save([r1, r2, r3], key: K.rooms)

        let p1 = Post(author: "Anonymous01",
                      text: "UXR/UX: You can only bring one item to a remote island to assist your research of native use of tools and usability. What do you bring? #TellMeAboutYou",
                      likes: 21, likedByMe: false, profileImage: "a2",
                      comments: [Comment(author: "AnonA", text: "A notebook!"),
                                 Comment(author: "AnonB", text: "Solar charger")],
                      roomId: r1.id)
        let p2 = Post(author: "Anonymous02",
                      text: "Y’all ready for this next post?",
                      likes: 13, likedByMe: false, profileImage: "a3",
                      comments: [Comment(author: "AnonC", text: "Always")],
                      roomId: r1.id)
        let p3 = Post(author: "Anonymous03",
                      text: "Kobe’s passing is really sticking w/ me in a way I didn’t expect. He was an icon…",
                      likes: 12, likedByMe: false, profileImage: "a4",
                      comments: [],
                      roomId: r1.id)
        save([p1, p2, p3], key: K.posts)

        let admin = Account(username: "admin", passwordHash: "admin", isAdmin: true, avatar: "a2", createdAt: Date())
        save([admin], key: K.accounts)

        UserDefaults.standard.set(true, forKey: K.seeded)
    }

    // MARK: - Rooms
    static func loadRooms() -> [Room] { seedIfNeeded(); return load(K.rooms, as: [Room].self) ?? [] }
    static func saveRooms(_ arr: [Room]) { save(arr, key: K.rooms) }

    // MARK: - Posts
    static func loadPosts() -> [Post] { seedIfNeeded(); return load(K.posts, as: [Post].self) ?? [] }
    static func savePosts(_ arr: [Post]) { save(arr, key: K.posts) }

    // MARK: - Reports
    static func loadReports() -> [Report] { seedIfNeeded(); return load(K.reports, as: [Report].self) ?? [] }
    static func saveReports(_ arr: [Report]) { save(arr, key: K.reports) }

    // MARK: - Accounts / Session
    static func allAccounts() -> [Account] { seedIfNeeded(); return load(K.accounts, as: [Account].self) ?? [] }
    static func saveAccounts(_ arr: [Account]) { save(arr, key: K.accounts) }

    static func currentUsername() -> String? { UserDefaults.standard.string(forKey: K.currentUser) }
    static func setCurrent(username: String?) { UserDefaults.standard.set(username, forKey: K.currentUser) }

    // MARK: - Utilities
    static func updateAvatar(for username: String, to newAvatar: String) {
        var posts = loadPosts()
        for i in posts.indices where posts[i].author == username {
            posts[i].profileImage = newAvatar
        }
        savePosts(posts)
    }
}

// Convenience typealiases so your existing views keep using Room/Post/Comment names
typealias Room = LocalStore.Room
typealias Post = LocalStore.Post
typealias Comment = LocalStore.Comment

// Demo lipsum used in seeding
let lorem = """
Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Tempor nec feugiat nisl pretium fusce id velit ut. Dui faucibus in ornare quam viverra orci sagittis. At tellus at urna condimentum mattis pellentesque id nibh.
"""
