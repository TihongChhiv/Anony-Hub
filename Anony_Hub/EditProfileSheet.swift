import SwiftUI

struct EditProfileSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var selected: String = ""

    private let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Choose your anonymous avatar").font(.headline)

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(state.availableAvatars, id: \.self) { name in
                        ZStack {
                            Image(name)
                                .resizable().scaledToFill()
                                .frame(width: 90, height: 90)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                            if (selected.isEmpty ? state.profileImage : selected) == name {
                                RoundedRectangle(cornerRadius: 16)
                                    .strokeBorder(.blue, lineWidth: 3)
                                    .overlay(
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.title2)
                                            .foregroundStyle(.blue)
                                            .padding(6),
                                        alignment: .topTrailing
                                    )
                            }
                        }
                        .onTapGesture { selected = name }
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Edit Profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if !selected.isEmpty { state.profileImage = selected }
                        dismiss()
                    }
                }
            }
        }
    }
}
