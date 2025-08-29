import Foundation
import WatchConnectivity

// Match data structure for Watch
struct WatchMatchData: Codable {
    let matchName: String
    let opponentName: String
    let playerPointDisplay: String
    let opponentPointDisplay: String
    let playerGames: Int
    let opponentGames: Int
    let playerSetsWon: Int
    let opponentSetsWon: Int
    let isDeuce: Bool
    let isTiebreak: Bool
    let isMatchComplete: Bool
    let winner: String?
    let formattedDuration: String
}

class WatchConnectivityManager: NSObject, ObservableObject {
    static let shared = WatchConnectivityManager()
    
    @Published var isConnected = false
    @Published var isMatchActive = false
    @Published var matchData: WatchMatchData?
    
    private override init() {
        super.init()
        
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }
}

// MARK: - WCSessionDelegate
extension WatchConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.isConnected = activationState == .activated && session.isReachable
        }
    }
    
    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isConnected = session.isReachable
        }
    }
    
    // Receive match updates from iPhone
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        DispatchQueue.main.async {
            if let messageType = message["type"] as? String {
                switch messageType {
                case "matchStart":
                    self.handleMatchStart(message)
                case "matchUpdate":
                    self.handleMatchUpdate(message)
                case "matchEnd":
                    self.handleMatchEnd(message)
                default:
                    break
                }
            }
        }
    }
    
    private func handleMatchStart(_ message: [String: Any]) {
        if let matchName = message["matchName"] as? String,
           let opponentName = message["opponentName"] as? String {
            
            self.matchData = WatchMatchData(
                matchName: matchName,
                opponentName: opponentName,
                playerPointDisplay: "0",
                opponentPointDisplay: "0",
                playerGames: 0,
                opponentGames: 0,
                playerSetsWon: 0,
                opponentSetsWon: 0,
                isDeuce: false,
                isTiebreak: false,
                isMatchComplete: false,
                winner: nil,
                formattedDuration: "00:00"
            )
            
            self.isMatchActive = true
        }
    }
    
    private func handleMatchUpdate(_ message: [String: Any]) {
        guard let matchName = message["matchName"] as? String,
              let opponentName = message["opponentName"] as? String,
              let playerPointDisplay = message["playerPointDisplay"] as? String,
              let opponentPointDisplay = message["opponentPointDisplay"] as? String,
              let playerGames = message["playerGames"] as? Int,
              let opponentGames = message["opponentGames"] as? Int,
              let playerSetsWon = message["playerSetsWon"] as? Int,
              let opponentSetsWon = message["opponentSetsWon"] as? Int,
              let isDeuce = message["isDeuce"] as? Bool,
              let isTiebreak = message["isTiebreak"] as? Bool,
              let isMatchComplete = message["isMatchComplete"] as? Bool,
              let formattedDuration = message["formattedDuration"] as? String else {
            return
        }
        
        let winner = message["winner"] as? String
        
        self.matchData = WatchMatchData(
            matchName: matchName,
            opponentName: opponentName,
            playerPointDisplay: playerPointDisplay,
            opponentPointDisplay: opponentPointDisplay,
            playerGames: playerGames,
            opponentGames: opponentGames,
            playerSetsWon: playerSetsWon,
            opponentSetsWon: opponentSetsWon,
            isDeuce: isDeuce,
            isTiebreak: isTiebreak,
            isMatchComplete: isMatchComplete,
            winner: winner,
            formattedDuration: formattedDuration
        )
    }
    
    private func handleMatchEnd(_ message: [String: Any]) {
        self.isMatchActive = false
        // Keep match data visible so user can see final results
    }
}