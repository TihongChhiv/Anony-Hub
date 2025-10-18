import SwiftUI

struct EditProfileSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedAvatar = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Profile Picture")) {
                    // Current avatar preview
                    HStack(spacing: 12) {
                        Image(selectedAvatar.isEmpty ? state.profileImage : selectedAvatar)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 56, height: 56)
                            .clipShape(Circle())
                            .shadow(radius: 2)

                        Text("Choose an avatar").foregroundStyle(.secondary)
                    }

                    // Avatar grid
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 5), spacing: 12) {
                        ForEach(state.availableAvatars, id: \.self) { name in
                            Button {
                                selectedAvatar = name
                            } label: {
                                Image(name)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 54, height: 54)
                                    .clipShape(Circle())
                                    .overlay(
                                        Circle().stroke(selectedAvatar == name ? Color.blue : .clear, lineWidth: 3)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Choose avatar \(name)")
                        }
                    }
                    .padding(.top, 6)
                }
            }
            .navigationTitle("Edit Profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
            .onAppear {
                // Start with current avatar
                selectedAvatar = state.profileImage
                if selectedAvatar.isEmpty { selectedAvatar = state.availableAvatars.first ?? "a2" }
            }
        }
    }

    private func save() {
        // ✅ Update the profile image
        state.profileImage = selectedAvatar

        // ✅ Also update existing posts authored by this user so they reflect the new avatar right away
        for i in state.posts.indices {
            if state.posts[i].author == state.username {
                state.posts[i].profileImage = selectedAvatar
            }
        }

        dismiss()
    }
}
