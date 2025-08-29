import SwiftUI

struct ContentView: View {
    @StateObject private var watchConnectivity = WatchConnectivityManager.shared
    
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
    }
}

struct WaitingForMatchView: View {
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
        }
        .padding()
    }
}

struct DisconnectedView: View {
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
        }
        .padding()
    }
}

#Preview {
    ContentView()
}