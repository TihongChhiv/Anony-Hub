import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        TabView {
            NavigationStack { HomeView() }
                .tabItem { Label("Home", systemImage: "house") }

            // NEW: Notifications in the middle
            NavigationStack { NotificationsView() }
                .tabItem { Label("Notifications", systemImage: "bell") }
                .badge(state.unreadCount) // hides automatically when 0

            NavigationStack { ProfileView() }
                .tabItem { Label("Profile", systemImage: "person.circle") }
        }
    }
}
