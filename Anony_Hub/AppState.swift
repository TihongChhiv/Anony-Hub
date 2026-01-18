import SwiftUI

/// Keeps user profile + rooms for screens that still read AppState.
/// Posts/comments/notifications now live in LocalStore + FeedViewModel.
@MainActor
final class AppState: ObservableObject {
    // Session / Profile
    @Published var isLoggedIn = true
    @Published var username = "Anonymous"
    @Published var profileImage = "a2"
    let availableAvatars: [String] = ["a2", "a3", "a4"]

    // Rooms (seed from LocalStore so HomeView sees the same data)
    @Published var rooms: [Room] = LocalStore.loadRooms()

    func deleteRoom(roomID: UUID) {
        rooms.removeAll { $0.id == roomID }
        LocalStore.saveRooms(rooms)
    }
}
