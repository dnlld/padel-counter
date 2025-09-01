import SwiftUI
import WatchConnectivity

struct ContentView: View {
    @StateObject private var watchConnectivity = WatchConnectivityManager.shared
    @EnvironmentObject var sessionManager: WatchSessionManager
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                if watchConnectivity.isConnected {
                    if watchConnectivity.isMatchActive {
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
            // Try to reconnect when app appears
            watchConnectivity.attemptReconnection()
        }
        .onChange(of: watchConnectivity.isMatchActive) { _, isActive in
            handleMatchActiveChange(isActive: isActive)
        }
        .onDisappear {
            // Stop extended session when app is closed
            sessionManager.stopExtendedSession()
        }
    }
    
    
    private func handleMatchActiveChange(isActive: Bool) {
        if isActive {
            // Start extended session when match becomes active
            sessionManager.startExtendedSession()
        } else {
            // Stop extended session when match ends
            sessionManager.stopExtendedSession()
        }
    }
}

struct WaitingForMatchView: View {
    @StateObject private var watchConnectivity = WatchConnectivityManager.shared
    
    var body: some View {
        ScrollView {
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
                
                // Debug info
                VStack(spacing: 4) {
                    Text("Debug Info:")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text("Connected: \(watchConnectivity.isConnected ? "Yes" : "No")")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text("Supported: \(WCSession.isSupported() ? "Yes" : "No")")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    if WCSession.isSupported() {
                        Text("Reachable: \(WCSession.default.isReachable ? "Yes" : "No")")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text("State: \(WCSession.default.activationState.rawValue)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    
                    // Connection buttons
                    HStack(spacing: 8) {
                        Button("Ping iPhone") {
                            sendPingToPhone()
                        }
                        .font(.caption2)
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                        
                        Button("Connect") {
                            connectToPhone()
                        }
                        .font(.caption2)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.mini)
                    }
                    .padding(.top, 4)
                }
                .padding(.top, 8)
                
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
    }
    
    private func reconnectToMatch() {
        // Add haptic feedback
        WKInterfaceDevice.current().play(.click)
        
        // Try to reactivate WatchConnectivity session
        watchConnectivity.attemptReconnection()
    }
    
    private func sendPingToPhone() {
        // Add haptic feedback
        WKInterfaceDevice.current().play(.click)
        
        if WCSession.default.isReachable {
            let message = ["type": "testPing", "timestamp": Date().timeIntervalSince1970] as [String: Any]
            WCSession.default.sendMessage(message, replyHandler: { response in
                print("Watch received ping reply: \(response)")
            }) { error in
                print("Watch ping failed: \(error.localizedDescription)")
            }
        } else {
            print("Watch: Session not reachable for ping")
        }
    }
    
    private func connectToPhone() {
        // Add haptic feedback
        WKInterfaceDevice.current().play(.click)
        
        // Force reconnection and request current match data
        watchConnectivity.attemptReconnection()
        
        // Also send a specific request for current match state
        if WCSession.default.isReachable {
            let connectMessage: [String: Any] = [
                "type": "watchConnect",
                "requestMatchData": true,
                "timestamp": Date().timeIntervalSince1970
            ]
            
            WCSession.default.sendMessage(connectMessage, replyHandler: { response in
                print("Watch connect successful: \(response)")
            }) { error in
                print("Watch connect failed: \(error.localizedDescription)")
            }
        }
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
            
            // Debug info
            VStack(spacing: 4) {
                Text("Debug Info:")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text("Connected: \(watchConnectivity.isConnected ? "Yes" : "No")")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text("Supported: \(WCSession.isSupported() ? "Yes" : "No")")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                if WCSession.isSupported() {
                    Text("Reachable: \(WCSession.default.isReachable ? "Yes" : "No")")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text("State: \(WCSession.default.activationState.rawValue)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.top, 8)
            
            HStack {
                Button("Try Reconnect") {
                    attemptReconnection()
                }
                .font(.caption)
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .controlSize(.small)
                
                Button("Ping iPhone") {
                    sendPingToPhone()
                }
                .font(.caption)
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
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
    
    private func sendPingToPhone() {
        // Add haptic feedback
        WKInterfaceDevice.current().play(.click)
        
        if WCSession.default.isReachable {
            let message = ["type": "testPing", "timestamp": Date().timeIntervalSince1970] as [String: Any]
            WCSession.default.sendMessage(message, replyHandler: { response in
                print("Watch received ping reply: \(response)")
            }) { error in
                print("Watch ping failed: \(error.localizedDescription)")
            }
        } else {
            print("Watch: Session not reachable for ping")
        }
    }
}

#Preview {
    ContentView()
}