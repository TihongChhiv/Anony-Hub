import SwiftUI

struct RoomDetailView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @Binding var room: Room
    @State private var showDeleteSheet = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Group {
                    if let data = room.imageData, let ui = UIImage(data: data) {
                        Image(uiImage: ui).resizable().scaledToFill()
                    } else {
                        Rectangle().fill(Color.gray.opacity(0.35))
                            .overlay(Text(room.title).font(.largeTitle).bold().foregroundStyle(.white).opacity(0.6))
                    }
                }
                .frame(height: 220).clipped()

                VStack(alignment: .leading, spacing: 8) {
                    Text(room.title).font(.title3).bold()
                    Label("Created Since \(room.createdYear)", systemImage: "clock")
                        .font(.caption).foregroundStyle(.secondary)
                    Text("About").font(.headline)
                    Text(room.about).foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    Button { } label: {
                        Label("Edit", systemImage: "pencil")
                            .frame(maxWidth: .infinity).padding()
                            .background(Color.purple, in: RoundedRectangle(cornerRadius: 12))
                            .foregroundStyle(.white)
                    }
                    Button(role: .destructive) { showDeleteSheet = true } label: {
                        Label("Delete", systemImage: "trash")
                            .frame(maxWidth: .infinity).padding()
                            .background(Color.red, in: RoundedRectangle(cornerRadius: 12))
                            .foregroundStyle(.white)
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(room.title)
        .confirmationDialog("Delete this room?", isPresented: $showDeleteSheet, titleVisibility: .visible) {
            Button("Delete Room", role: .destructive) {
                state.deleteRoom(roomID: room.id)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        }
    }
}
