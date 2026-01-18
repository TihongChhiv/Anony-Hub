import SwiftUI

struct EditProfileSheet: View {
    @EnvironmentObject var auth: AuthViewModel
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedAvatar = ""

    private var avatarChoices: [String] {
        state.availableAvatars.isEmpty ? ["a2", "a3", "a4"] : state.availableAvatars
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Profile Picture")) {
                    HStack(spacing: 12) {
                        Image(selectedAvatar.isEmpty ? auth.avatar : selectedAvatar)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 56, height: 56)
                            .clipShape(Circle())
                            .shadow(radius: 2)
                        Text("Choose an avatar").foregroundStyle(.secondary)
                    }

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 5), spacing: 12) {
                        ForEach(avatarChoices, id: \.self) { name in
                            Button {
                                selectedAvatar = name
                            } label: {
                                Image(name)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 54, height: 54)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(selectedAvatar == name ? Color.blue : .clear, lineWidth: 3))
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
                selectedAvatar = auth.avatar
                if selectedAvatar.isEmpty { selectedAvatar = avatarChoices.first ?? "a2" }
            }
        }
    }

    private func save() {
        // Update source of truth
        auth.updateAvatar(selectedAvatar)   // uses your AuthViewModel helper

        // Optional sync for any places still reading AppState
        state.profileImage = selectedAvatar

        // Update persisted posts’ profile images for this author
        LocalStore.updateAvatar(for: auth.username, to: selectedAvatar)

        dismiss()
    }
}
