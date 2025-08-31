import SwiftUI

struct ContentView: View {
    @StateObject private var watchConnectivity = WatchConnectivityManager.shared
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                if watchConnectivity.isConnected || isSimulator {
                    if watchConnectivity.isMatchActive || isSimulator {
                        // Live match view
                        LiveMatchView()
                    } else {
                        // Waiting for match
                        WaitingForMatchView()
                    }
                } else {
                    // No connection to iPhone
                    DisconnectedView()
                }
            }
        }
        .onAppear {
            // Add mock data for simulator testing
            if isSimulator {
                setupSimulatorMockData()
            }
        }
    }
    
    // Check if running in simulator
    private var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }
    
    private func setupSimulatorMockData() {
        // Create mock match data for simulator testing
        watchConnectivity.matchData = WatchMatchData(
            matchName: "Demo Match",
            opponentName: "Maria",
            playerPointDisplay: "30",
            opponentPointDisplay: "15",
            playerGames: 3,
            opponentGames: 2,
            playerSetsWon: 1,
            opponentSetsWon: 0,
            isDeuce: false,
            isTiebreak: false,
            isMatchComplete: false,
            winner: nil,
            formattedDuration: "15:42"
        )
        watchConnectivity.isConnected = true
        watchConnectivity.isMatchActive = true
    }
}

struct WaitingForMatchView: View {
    @StateObject private var watchConnectivity = WatchConnectivityManager.shared
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "tennisball")
                .font(.system(size: 40))
                .foregroundColor(.orange)
            
            Text("PADEL COUNTER")
                .font(.headline)
                .fontWeight(.bold)
            
            Text("Start a match on your iPhone to see live stats here")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            // Reconnection button if there was previous match data
            if watchConnectivity.matchData != nil {
                Button("Reconnect to Match") {
                    reconnectToMatch()
                }
                .font(.caption)
                .buttonStyle(.bordered)
                .tint(.orange)
                .controlSize(.small)
                .padding(.top, 8)
            }
        }
        .padding()
    }
    
    private func reconnectToMatch() {
        // Add haptic feedback
        WKInterfaceDevice.current().play(.click)
        
        // Try to reactivate WatchConnectivity session
        watchConnectivity.attemptReconnection()
    }
}

struct DisconnectedView: View {
    @StateObject private var watchConnectivity = WatchConnectivityManager.shared
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "iphone.slash")
                .font(.system(size: 40))
                .foregroundColor(.red)
            
            Text("No Connection")
                .font(.headline)
                .fontWeight(.bold)
            
            Text("Make sure your iPhone is nearby and the Padel Counter app is running")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            Button("Try Reconnect") {
                attemptReconnection()
            }
            .font(.caption)
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .controlSize(.small)
            .padding(.top, 8)
        }
        .padding()
    }
    
    private func attemptReconnection() {
        // Add haptic feedback
        WKInterfaceDevice.current().play(.click)
        
        // Try to reactivate WatchConnectivity session
        watchConnectivity.attemptReconnection()
    }
}

#Preview {
    ContentView()
}