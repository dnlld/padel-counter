import SwiftUI
import WatchKit

@main
struct PadelCounterWatchApp: App {
    @StateObject private var sessionManager = WatchSessionManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(sessionManager)
        }
    }
}