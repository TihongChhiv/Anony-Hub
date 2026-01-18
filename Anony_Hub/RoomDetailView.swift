import SwiftUI

struct RoomDetailView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss

    /// Binding so callers pass `$state.rooms[idx]`
    @Binding var room: LocalStore.Room

    @State private var showDeleteAlert = false
    @State private var showEdit = false
    @State private var editSubtitle = ""
    @State private var editAbout = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // Cover image (custom imageData if present; else asset)
                ZStack {
                    if let data = room.imageData, let ui = UIImage(data: data) {
                        Image(uiImage: ui)
                            .resizable().scaledToFill()
                    } else {
                        Image(room.cover)
                            .resizable().scaledToFill()
                    }
                }
                .frame(height: 160).clipped()
                .cornerRadius(12)

                VStack(alignment: .leading, spacing: 6) {
                    Text(room.title)
                        .font(.title3).bold()

                    Label("Created Since \(room.createdYear)", systemImage: "clock")
                        .font(.caption).foregroundStyle(.secondary)

                    Text("About").font(.headline)
                    Text(room.about).foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    if room.isOwner {
                        Button {
                            // Open edit sheet with current values
                            editSubtitle = room.subtitle
                            editAbout = room.about
                            showEdit = true
                        } label: {
                            Label("Edit", systemImage: "pencil")
                                .frame(maxWidth: .infinity).padding()
                                .background(Color.purple, in: RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.white)
                        }
                    }

                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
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
        .alert("Delete Room?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                state.deleteRoom(roomID: room.id)
                LocalStore.saveRooms(state.rooms)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This action cannot be undone.")
        }
        .sheet(isPresented: $showEdit) {
            NavigationStack {
                Form {
                    Section("Subtitle") {
                        TextField("Short line", text: $editSubtitle)
                    }
                    Section("Description") {
                        TextEditor(text: $editAbout).frame(minHeight: 140)
                    }
                }
                .navigationTitle("Edit Room")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showEdit = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            if let idx = state.rooms.firstIndex(where: { $0.id == room.id }) {
                                state.rooms[idx].subtitle = editSubtitle
                                state.rooms[idx].about = editAbout
                                LocalStore.saveRooms(state.rooms)
                            }
                            showEdit = false
                        }
                    }
                }
            }
        }
    }
}
