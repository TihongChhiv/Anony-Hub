import SwiftUI

@main
struct Anony_HubApp: App {
    @StateObject private var authVM = AuthViewModel()
    @StateObject private var appState = AppState()   // ⬅️ provide AppState once at the root

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authVM)
                .environmentObject(appState)         // ⬅️ make it available to all views
                .font(.custom("HelveticaNeue-Medium", size: 16))
        }
    }
}
