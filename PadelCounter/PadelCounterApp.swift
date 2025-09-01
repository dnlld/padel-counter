import SwiftUI

@main
struct PadelCounterApp: App {
    
    init() {
        // Initialize PhoneConnectivityManager on app startup
        _ = PhoneConnectivityManager.shared
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
