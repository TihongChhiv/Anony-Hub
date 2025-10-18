import SwiftUI
import PhotosUI

struct HomeView: View {
    @EnvironmentObject var state: AppState
    @State private var showingCreate = false

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(state.rooms) { room in
                    RoomCard(room: room)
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
        .sheet(isPresented: $showingCreate) { CreateRoomSheet() }
    }
}

struct RoomCard: View {
    let room: Room

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 8, y: 3)

            HStack(spacing: 12) {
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

                NavigationLink { FeedView(room: room) } label: {
                    Text("Join")
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(Color.blue, in: Capsule())
                        .foregroundStyle(.white)
                }
            }
            .padding()
        }
        .frame(height: 88)
    }
}
