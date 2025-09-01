import Foundation
import WatchConnectivity

class PhoneConnectivityManager: NSObject, ObservableObject {
    static let shared = PhoneConnectivityManager()
    
    @Published var isWatchConnected = false
    
    // Closure to handle scoring from watch
    var onWatchScoring: ((String) -> Void)?
    var onWatchPointReduction: ((String) -> Void)?
    var onWatchUndo: (() -> Void)?
    
    // Current match data provider for reconnection
    var currentMatchDataProvider: (() -> [String: Any]?)?
    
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
            print("iPhone session activation: \(activationState.rawValue), paired: \(session.isPaired), watchAppInstalled: \(session.isWatchAppInstalled), reachable: \(session.isReachable), error: \(error?.localizedDescription ?? "none")")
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
            print("iPhone session reachability changed: \(session.isReachable)")
        }
    }
    
    // Handle incoming messages from Watch
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        DispatchQueue.main.async {
            if let messageType = message["type"] as? String {
                switch messageType {
                case "watchScoring":
                    if let player = message["player"] as? String {
                        self.onWatchScoring?(player)
                    }
                case "watchPointReduction":
                    if let player = message["player"] as? String {
                        self.onWatchPointReduction?(player)
                    }
                case "watchUndo":
                    self.onWatchUndo?()
                default:
                    break
                }
            }
        }
    }
    
    // Handle incoming messages with reply handler (for ping requests)
    func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        print("iPhone received message from watch: \(message)")
        DispatchQueue.main.async {
            if let messageType = message["type"] as? String {
                switch messageType {
                case "watchPing":
                    print("iPhone handling ping request from watch")
                    self.handlePingRequest(replyHandler: replyHandler)
                case "testPing":
                    print("iPhone handling test ping from watch")
                    replyHandler(["status": "pong", "timestamp": Date().timeIntervalSince1970])
                case "watchConnect":
                    print("iPhone handling connect request from watch")
                    self.handlePingRequest(replyHandler: replyHandler)
                case "watchScoring":
                    if let player = message["player"] as? String {
                        self.onWatchScoring?(player)
                    }
                    replyHandler(["status": "ok"])
                case "watchPointReduction":
                    if let player = message["player"] as? String {
                        self.onWatchPointReduction?(player)
                    }
                    replyHandler(["status": "ok"])
                case "watchUndo":
                    self.onWatchUndo?()
                    replyHandler(["status": "ok"])
                default:
                    replyHandler(["status": "unknown"])
                }
            }
        }
    }
    
    private func handlePingRequest(replyHandler: @escaping ([String : Any]) -> Void) {
        var reply: [String: Any] = [
            "isConnected": true,
            "isMatchActive": false
        ]
        
        // Get current match data if available
        if let currentMatchData = currentMatchDataProvider?() {
            print("iPhone has active match data, sending to watch")
            reply["isMatchActive"] = true
            reply["currentMatch"] = currentMatchData
        } else {
            print("iPhone has no active match data")
        }
        
        print("iPhone sending ping reply: \(reply)")
        replyHandler(reply)
    }
    
    // Send match win notification to watch
    func sendMatchWinNotification(winner: String, playerName: String, opponentName: String) {
        guard WCSession.default.isReachable else { return }
        
        let message: [String: Any] = [
            "type": "matchWinNotification",
            "winner": winner,
            "playerName": playerName,
            "opponentName": opponentName
        ]
        
        WCSession.default.sendMessage(message, replyHandler: nil) { error in
            print("Error sending match win notification: \(error.localizedDescription)")
        }
    }
    
    // Send match continue message to watch
    func sendMatchContinue() {
        guard WCSession.default.isReachable else { return }
        
        let message: [String: Any] = [
            "type": "matchContinue"
        ]
        
        WCSession.default.sendMessage(message, replyHandler: nil) { error in
            print("Error sending match continue: \(error.localizedDescription)")
        }
    }
}