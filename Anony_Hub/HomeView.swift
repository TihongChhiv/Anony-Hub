import SwiftUI

struct HomeView: View {
    @EnvironmentObject var auth: AuthViewModel
    @StateObject var vm = HomeViewModel()          // owns rooms & create/delete logic
    let feedVM: FeedViewModel                      // shared instance from MainTabView
    @State private var showingCreate = false

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(vm.rooms) { room in
                    RoomCard(
                        room: room,
                        feedVM: feedVM,
                        onDelete: { vm.deleteRoom(roomID: room.id) }   // ✅ call object, not Binding
                    )
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal)
        }
        .navigationTitle("Home")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingCreate = true } label: {
                    Image(systemName: "plus.circle.fill").font(.title3)
                }
                .accessibilityLabel("Create Room")
            }
        }
        // Present the sheet with env objects; the sheet will call vm.createRoom(...)
        .sheet(isPresented: $showingCreate) {
            CreateRoomSheet()
                .environmentObject(auth)
                .environmentObject(vm)
        }
    }
}

struct RoomCard: View {
    let room: LocalStore.Room
    let feedVM: FeedViewModel
    var onDelete: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 8, y: 3)

            HStack(spacing: 12) {
                // Thumbnail (custom image if present; else asset)
                Group {
                    if let data = room.imageData, let ui = UIImage(data: data) {
                        Image(uiImage: ui).resizable().scaledToFill()
                    } else {
                        Image(room.cover).resizable().scaledToFill()
                    }
                }
                .frame(width: 95, height: 64)
                .clipped()
                .cornerRadius(10)

                VStack(alignment: .leading, spacing: 2) {
                    Text(room.title).fontWeight(.semibold)
                    Text(room.subtitle).font(.caption).foregroundStyle(.secondary)
                }

                Spacer()

                NavigationLink {
                    FeedView(room: room, feedVM: feedVM)
                } label: {
                    Text("Join")
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.blue, in: Capsule())
                        .foregroundStyle(.white)
                }
            }
            .padding()
        }
        .frame(height: 88)
        .contextMenu {
            Button(role: .destructive) { onDelete() } label: {
                Label("Delete Room", systemImage: "trash")
            }
        }
    }
}
