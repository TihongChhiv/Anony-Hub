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

            Image(systemName: "theatermasks.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 90)
                .foregroundStyle(.gray)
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

            // HISTORY (push list of rooms created by me)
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
            // Replace with your real edit sheet if you have one
            Text("Edit Profile Coming Soon").padding()
        }
    }
}
