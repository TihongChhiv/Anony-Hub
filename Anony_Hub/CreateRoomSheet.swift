import SwiftUI
import PhotosUI

struct CreateRoomSheet: View {
    @EnvironmentObject var auth: AuthViewModel
    @EnvironmentObject var homeVM: HomeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var desc  = ""
    @State private var cover = "campus"      // fallback asset if no photo picked

    // NEW: photo picker state
    @State private var photoItem: PhotosPickerItem?
    @State private var pickedImageData: Data?

    var body: some View {
        NavigationStack {
            Form {
                Section("Basics") {
                    TextField("Title", text: $title)
                    TextField("Short line (subtitle)", text: $desc)
                }

                Section("Cover Photo") {
                    HStack(spacing: 12) {
                        Group {
                            if let data = pickedImageData, let ui = UIImage(data: data) {
                                Image(uiImage: ui).resizable().scaledToFill()
                            } else {
                                Image(cover).resizable().scaledToFill()
                            }
                        }
                        .frame(width: 72, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                        PhotosPicker(selection: $photoItem, matching: .images) {
                            Label("Choose Photo", systemImage: "photo")
                        }
                        .onChange(of: photoItem) { _, newItem in
                            guard let item = newItem else { return }
                            Task {
                                // Load image bytes
                                pickedImageData = try? await item.loadTransferable(type: Data.self)
                            }
                        }
                    }
                }
            }
            .navigationTitle("New Room")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !t.isEmpty else { return }

                        homeVM.createRoom(
                            title: t,
                            desc: desc,
                            cover: cover,                     // used only if no photo
                            imageData: pickedImageData,       // <-- pass picked image
                            ownerName: auth.username
                        )

                        dismiss()
                    }
                }
            }
        }
    }
}
