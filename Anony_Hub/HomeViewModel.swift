import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var rooms: [LocalStore.Room] = LocalStore.loadRooms()

    /// Create a new room. `desc` is the short line on the card.
    /// `imageData` is the photo the user picked (nil -> use `cover` asset).
    func createRoom(
        title: String,
        desc: String,
        cover: String,
        imageData: Data?,                 // <-- NEW
        ownerName: String                 // (kept for future use if needed)
    ) {
        let room = LocalStore.Room(
            title: title,
            subtitle: desc,               // short line under title
            cover: cover,                 // fallback asset name
            about: desc,                  // use desc as long description too (edit later)
            createdYear: String(Calendar.current.component(.year, from: Date())),
            isOwner: true,                // <-- IMPORTANT: mark as created-by-me
            imageData: imageData          // <-- store picked image
        )

        rooms.insert(room, at: 0)
        LocalStore.saveRooms(rooms)
    }

    func deleteRoom(roomID: UUID) {
        rooms.removeAll { $0.id == roomID }
        LocalStore.saveRooms(rooms)
    }
}
