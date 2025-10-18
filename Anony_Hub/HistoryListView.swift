import SwiftUI

struct HistoryListView: View {
    // Rooms passed from ProfileView (rooms the user created)
    var rooms: [Room]

    // We’ll use AppState to find a live binding to the same Room inside the store
    @EnvironmentObject var state: AppState

    var body: some View {
        List(rooms) { room in
            NavigationLink {
                // Try to get a real binding to this room from the global store
                if let idx = state.rooms.firstIndex(where: { $0.id == room.id }) {
                    // RoomDetailView expects Binding<Room>
                    RoomDetailView(room: $state.rooms[idx])
                } else {
                    // Fallback (e.g., if the room was filtered out): pass a constant binding
                    RoomDetailView(room: .constant(room))
                }
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(room.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    Text("you created this group")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
        .overlay {
            if rooms.isEmpty {
                ContentUnavailableView(
                    "No created rooms",
                    systemImage: "tray",
                    description: Text("Create a room from Home (+) and it will appear here.")
                )
            }
        }
        .listStyle(.plain)
        .navigationTitle("History")
    }
}
