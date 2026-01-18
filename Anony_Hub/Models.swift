import Foundation

// App-level notification models (unique, single source of truth)
public enum NotificationKind: String, Codable {
    case like
    case comment
}

public struct AppNotification: Identifiable, Hashable, Codable {
    public let id = UUID()
    public var kind: NotificationKind
    public var actorName: String
    public var postSnippet: String
    public var isRead: Bool = false

    public init(kind: NotificationKind, actorName: String, postSnippet: String, isRead: Bool = false) {
        self.kind = kind
        self.actorName = actorName
        self.postSnippet = postSnippet
        self.isRead = isRead
    }
}
