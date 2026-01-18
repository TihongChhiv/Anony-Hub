import SwiftUI

struct HistoryListView: View {
    @EnvironmentObject var state: AppState

    private var myRooms: [LocalStore.Room] {
        state.rooms.filter { $0.isOwner }   // only rooms I created
    }

    var body: some View {
        Group {
            if myRooms.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 38))
                        .foregroundStyle(.secondary)
                    Text("No Created Rooms").font(.headline)
                    Text("Rooms you create will appear here.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            } else {
                List(myRooms) { room in
                    HStack(spacing: 12) {
                        // Use picked image if present; else fallback asset
                        Group {
                            if let data = room.imageData, let ui = UIImage(data: data) {
                                Image(uiImage: ui).resizable().scaledToFill()
                            } else {
                                Image(room.cover).resizable().scaledToFill()
                            }
                        }
                        .frame(width: 68, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(room.title).font(.headline)
                            Text(room.subtitle).font(.subheadline).foregroundStyle(.secondary)
                        }

                        Spacer()

                        NavigationLink("", destination: RoomDetailView(room: binding(for: room)))
                            .opacity(0) // no chevron
                    }
                    .contentShape(Rectangle())
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("History")
    }

    // Helper to get a binding into state.rooms for detail/edit
    private func binding(for room: LocalStore.Room) -> Binding<LocalStore.Room> {
        guard let idx = state.rooms.firstIndex(where: { $0.id == room.id }) else {
            return .constant(room)
        }
        return $state.rooms[idx]
    }
}
