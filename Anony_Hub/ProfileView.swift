import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var auth: AuthViewModel
    @EnvironmentObject var state: AppState

    @State private var showEdit = false

    private var myRooms: [LocalStore.Room] {
        state.rooms.filter { $0.isOwner }
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Profile")
                .font(.title)
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading)

            // show selected avatar (a2/a3/a4)
            Image(auth.avatar)
                .resizable()
                .scaledToFill()
                .frame(width: 90, height: 90)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 2))
                .padding(.top, 8)

            // Name / Join date
            HStack {
                VStack(alignment: .leading) {
                    Text("User Name")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(auth.username).bold()
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("Join Date")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(Date(), style: .date).bold()
                }
            }

            // History link
            NavigationLink {
                // ✅ no arguments — reads rooms from AppState internally
                HistoryListView()
            } label: {
                HStack {
                    Text("History").font(.headline)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
            }

            Spacer(minLength: 8)

            HStack(spacing: 16) {
                Button("Edit profile") { showEdit = true }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.white)

                Button("Log out") { auth.signOut() }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.white)
            }
        }
        .padding()
        .navigationTitle("Profile")
        .sheet(isPresented: $showEdit) {
            EditProfileSheet()
                .environmentObject(auth)
                .environmentObject(state)
        }
    }
}
