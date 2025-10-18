import Foundation

// MARK: Core Models
struct Room: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var subtitle: String
    var cover: String
    var about: String
    var createdYear: String
    var isOwner: Bool = false
    var imageData: Data? = nil
}

struct Comment: Identifiable, Hashable, Equatable {
    let id = UUID()
    var author: String
    var text: String
    var createdAt: Date = .init()
}

struct Post: Identifiable, Hashable, Equatable {
    let id = UUID()
    var author: String
    var text: String
    var likes: Int
    var liked: Bool = false
    var profileImage: String
    var comments: [Comment] = []

    static func == (lhs: Post, rhs: Post) -> Bool { lhs.id == rhs.id }
}

// MARK: Notifications
enum NotificationKind: String, Codable { case like, comment }

struct AppNotification: Identifiable, Hashable {
    let id = UUID()
    var kind: NotificationKind
    var actorName: String
    var postSnippet: String
    var createdAt: Date = .init()
    var isRead: Bool = false

    var message: String {
        switch kind {
        case .like:    return "\(actorName) liked your post: \"\(postSnippet)\""
        case .comment: return "\(actorName) commented: \"\(postSnippet)\""
        }
    }
}

// MARK: Seed text
let lorem = """
Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Tempor nec feugiat nisl pretium fusce id velit ut. Dui faucibus in ornare quam viverra orci sagittis. At tellus at urna condimentum mattis pellentesque id nibh.
"""
