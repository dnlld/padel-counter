import Foundation
import WatchConnectivity

class PhoneConnectivityManager: NSObject, ObservableObject {
    static let shared = PhoneConnectivityManager()
    
    @Published var isWatchConnected = false
    
    private override init() {
        super.init()
        
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }
    
    // Send match start to Watch
    func sendMatchStart(matchName: String, opponentName: String) {
        guard WCSession.default.isReachable else { return }
        
        let message: [String: Any] = [
            "type": "matchStart",
            "matchName": matchName,
            "opponentName": opponentName
        ]
        
        WCSession.default.sendMessage(message, replyHandler: nil) { error in
            print("Error sending match start: \(error.localizedDescription)")
        }
    }
    
    // Send match updates to Watch
    func sendMatchUpdate(
        matchName: String,
        opponentName: String,
        playerPointDisplay: String,
        opponentPointDisplay: String,
        playerGames: Int,
        opponentGames: Int,
        playerSetsWon: Int,
        opponentSetsWon: Int,
        isDeuce: Bool,
        isTiebreak: Bool,
        isMatchComplete: Bool,
        winner: String?,
        formattedDuration: String
    ) {
        guard WCSession.default.isReachable else { return }
        
        var message: [String: Any] = [
            "type": "matchUpdate",
            "matchName": matchName,
            "opponentName": opponentName,
            "playerPointDisplay": playerPointDisplay,
            "opponentPointDisplay": opponentPointDisplay,
            "playerGames": playerGames,
            "opponentGames": opponentGames,
            "playerSetsWon": playerSetsWon,
            "opponentSetsWon": opponentSetsWon,
            "isDeuce": isDeuce,
            "isTiebreak": isTiebreak,
            "isMatchComplete": isMatchComplete,
            "formattedDuration": formattedDuration
        ]
        
        if let winner = winner {
            message["winner"] = winner
        }
        
        WCSession.default.sendMessage(message, replyHandler: nil) { error in
            print("Error sending match update: \(error.localizedDescription)")
        }
    }
    
    // Send match end to Watch
    func sendMatchEnd() {
        guard WCSession.default.isReachable else { return }
        
        let message: [String: Any] = [
            "type": "matchEnd"
        ]
        
        WCSession.default.sendMessage(message, replyHandler: nil) { error in
            print("Error sending match end: \(error.localizedDescription)")
        }
    }
}

// MARK: - WCSessionDelegate
extension PhoneConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.isWatchConnected = activationState == .activated && session.isPaired && session.isWatchAppInstalled
        }
    }
    
    func sessionDidBecomeInactive(_ session: WCSession) {
        // iPhone specific - session became inactive
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        // iPhone specific - session deactivated, reactivate
        session.activate()
    }
    
    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isWatchConnected = session.isReachable
        }
    }
}