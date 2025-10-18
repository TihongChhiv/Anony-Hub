import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var state: AppState
    @State private var showEdit = false

    // Rooms created by the current user
    var myRooms: [Room] { state.rooms.filter { $0.isOwner } }

    var body: some View {
        VStack(spacing: 16) {
            Text("Profile")
                .font(.title3).bold()
                .frame(maxWidth: .infinity, alignment: .leading)

            // ✅ Show the selected avatar image (not a system symbol)
            Image(state.profileImage)
                .resizable()
                .scaledToFill()
                .frame(width: 96, height: 96)
                .clipShape(Circle())
                .shadow(radius: 3)
                .padding(.top, 8)

            HStack {
                VStack(alignment: .leading) {
                    Text("User Name").font(.caption).foregroundStyle(.secondary)
                    Text(state.username).bold()
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Join Date").font(.caption).foregroundStyle(.secondary)
                    Text(Date(), style: .date).bold()
                }
            }

            // History
            NavigationLink {
                HistoryListView(rooms: myRooms)
            } label: {
                HStack {
                    Text("History").font(.headline)
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(.secondary)
                }
                .padding()
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
            }

            Spacer()

            HStack(spacing: 12) {
                Button("Edit profile") { showEdit = true }
                    .frame(maxWidth: .infinity).padding()
                    .background(Color.purple, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.white)

                Button("Log out") { state.signOut() }
                    .frame(maxWidth: .infinity).padding()
                    .background(Color.red, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.white)
            }
        }
        .padding()
        .navigationTitle("Profile")
        .sheet(isPresented: $showEdit) {
            EditProfileSheet()              // only avatar editing
                .environmentObject(state)
        }
    }
}
