import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var auth: AuthViewModel
    @StateObject private var feedVM = FeedViewModel()

    var body: some View {
        if auth.isAdmin {
            NavigationStack { AdminDashboardView().environmentObject(auth) }
        } else {
            TabView {
                NavigationStack { HomeView(feedVM: feedVM).environmentObject(auth) }
                    .tabItem { Label("Home", systemImage: "house") }

                NavigationStack { NotificationsView(feedVM: feedVM) }
                    .tabItem { Label("Notifications", systemImage: "bell") }
                    .badge(feedVM.unreadCount)

                NavigationStack { ProfileView().environmentObject(auth) }
                    .tabItem { Label("Profile", systemImage: "person.circle") }
            }
        }
    }
}

