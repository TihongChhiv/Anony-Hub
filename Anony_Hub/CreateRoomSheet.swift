import SwiftUI
import PhotosUI

struct CreateRoomSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var desc = ""
    @State private var pickedData: Data? = nil
    @State private var pickerItem: PhotosPickerItem? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.gray.opacity(0.1))
                        .frame(height: 160)

                    if let data = pickedData, let ui = UIImage(data: data) {
                        Image(uiImage: ui)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 160)
                            .clipped()
                            .cornerRadius(14)
                    } else {
                        VStack(spacing: 6) {
                            Image(systemName: "photo").font(.largeTitle)
                            Text("Tap to add an image")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                // Invisible overlay to open the photo picker
                .overlay {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Rectangle().fill(.clear)
                    }
                }
                // Load the selected image data
                .onChange(of: pickerItem) { _, item in
                    guard let item else { return }
                    Task {
                        if let data = try? await item.loadTransferable(type: Data.self) {
                            await MainActor.run { pickedData = data }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Room Name").font(.caption).foregroundStyle(.secondary)
                    TextField("Enter an event name", text: $title)
                        .padding(12)
                        .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Description").font(.caption).foregroundStyle(.secondary)
                    TextEditor(text: $desc)
                        .frame(height: 110)
                        .padding(8)
                        .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                }

                HStack {
                    Button { dismiss() } label: {
                        Label("Discard", systemImage: "xmark")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    }

                    Button {
                        let new = Room(
                            title: title.isEmpty ? "New Room" : title,
                            subtitle: "info blah blah",
                            cover: "abac",
                            about: desc.isEmpty ? "No description." : desc,
                            createdYear: String(Calendar.current.component(.year, from: Date())),
                            isOwner: true,
                            imageData: pickedData
                        )
                        state.rooms.insert(new, at: 0)
                        dismiss()
                    } label: {
                        Label("Save", systemImage: "checkmark")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.purple, in: RoundedRectangle(cornerRadius: 12))
                            .foregroundStyle(.white)
                    }
                }
            }
            .padding()
            .navigationTitle("Create a New Room")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}
