import SwiftUI

struct ContentView: View {
    @StateObject private var state: AppState
    @AppStorage("app.isDarkMode") private var isDark = false

    init() {
        _state = StateObject(wrappedValue: AppState())   // robust init
    }

    var body: some View {
        Group {
            if state.isLoggedIn {
                MainTabView().environmentObject(state)
            } else {
                AuthView().environmentObject(state)
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }
}

#Preview { ContentView() }
