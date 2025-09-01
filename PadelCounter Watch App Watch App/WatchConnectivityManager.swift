import Foundation
import WatchConnectivity
import WatchKit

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
    @Published var showingMatchWinNotification = false
    @Published var matchWinMessage = ""
    
    private var reachabilityTimer: Timer?
    private let reachabilityGracePeriod: TimeInterval = 3.0
    
    private override init() {
        super.init()
        
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
            
            // In simulator, give some time for session to establish
            #if targetEnvironment(simulator)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.checkSimulatorConnection()
            }
            #endif
        }
    }
    
    #if targetEnvironment(simulator)
    private func checkSimulatorConnection() {
        print("Watch checking simulator connection - reachable: \(WCSession.default.isReachable), state: \(WCSession.default.activationState.rawValue)")
        
        // Force update connection status based on actual reachability
        self.isConnected = WCSession.default.activationState == .activated && WCSession.default.isReachable
        
        print("Watch connection status updated: \(self.isConnected)")
    }
    #endif
}

// MARK: - WCSessionDelegate
extension WatchConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.isConnected = activationState == .activated && session.isReachable
            print("Watch session activation: \(activationState.rawValue), reachable: \(session.isReachable), error: \(error?.localizedDescription ?? "none")")
        }
    }
    
    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            if session.isReachable {
                // If reachable, immediately update and cancel any pending timer
                self.reachabilityTimer?.invalidate()
                self.reachabilityTimer = nil
                self.isConnected = true
                print("Watch session became reachable: \(session.isReachable)")
            } else {
                // If not reachable, start grace period timer before marking as disconnected
                // This prevents false "No Connection" when screen turns off/on
                print("Watch session became unreachable, starting grace period: \(self.reachabilityGracePeriod)s")
                
                self.reachabilityTimer?.invalidate()
                self.reachabilityTimer = Timer.scheduledTimer(withTimeInterval: self.reachabilityGracePeriod, repeats: false) { _ in
                    DispatchQueue.main.async {
                        // Double-check reachability after grace period
                        if !WCSession.default.isReachable {
                            self.isConnected = false
                            print("Watch session still unreachable after grace period, marking as disconnected")
                        } else {
                            print("Watch session became reachable during grace period, staying connected")
                        }
                        self.reachabilityTimer = nil
                    }
                }
            }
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
                case "matchWinNotification":
                    self.handleMatchWinNotification(message)
                case "matchContinue":
                    self.handleMatchContinue(message)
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
    
    private func handleMatchWinNotification(_ message: [String: Any]) {
        guard let winner = message["winner"] as? String,
              let playerName = message["playerName"] as? String,
              let _ = message["opponentName"] as? String else {
            return
        }
        
        if winner == playerName {
            matchWinMessage = "🎉 You won 2 sets!\n\nContinue playing or finish match on iPhone"
        } else {
            matchWinMessage = "🏆 \(winner) won 2 sets!\n\nContinue playing or finish match on iPhone"
        }
        
        showingMatchWinNotification = true
        
        // Add strong haptic feedback for match win
        WKInterfaceDevice.current().play(.notification)
    }
    
    private func handleMatchContinue(_ message: [String: Any]) {
        // Dismiss notification and continue match
        showingMatchWinNotification = false
        // Match continues - no other action needed as regular updates will continue
    }
}

// MARK: - Scoring Functions
extension WatchConnectivityManager {
    func sendScoringUpdate(for player: PlayerScoring) {
        guard WCSession.default.isReachable else { return }
        
        let scoringMessage: [String: Any] = [
            "type": "watchScoring",
            "player": player == .player ? "player" : "opponent"
        ]
        
        WCSession.default.sendMessage(scoringMessage, replyHandler: nil) { error in
            print("Error sending scoring update: \(error.localizedDescription)")
        }
    }
    
    func sendPointReduction(for player: PlayerScoring) {
        guard WCSession.default.isReachable else { return }
        
        let reductionMessage: [String: Any] = [
            "type": "watchPointReduction",
            "player": player == .player ? "player" : "opponent"
        ]
        
        WCSession.default.sendMessage(reductionMessage, replyHandler: nil) { error in
            print("Error sending point reduction: \(error.localizedDescription)")
        }
    }
    
    func sendUndo() {
        guard WCSession.default.isReachable else { return }
        
        let undoMessage: [String: Any] = [
            "type": "watchUndo"
        ]
        
        WCSession.default.sendMessage(undoMessage, replyHandler: nil) { error in
            print("Error sending undo: \(error.localizedDescription)")
        }
    }
}

// MARK: - Reconnection Functions
extension WatchConnectivityManager {
    func attemptReconnection() {
        print("Watch attempting reconnection...")
        // Try to reactivate the WCSession
        if WCSession.isSupported() {
            let session = WCSession.default
            print("Watch session state - reachable: \(session.isReachable), activationState: \(session.activationState.rawValue)")
            
            // Force reactivation
            session.activate()
            
            // Send a ping message to iPhone to request current match state
            if session.isReachable {
                print("Watch sending ping to iPhone...")
                let pingMessage: [String: Any] = [
                    "type": "watchPing",
                    "requestMatchData": true
                ]
                
                session.sendMessage(pingMessage, replyHandler: { [weak self] reply in
                    print("Watch received ping reply: \(reply)")
                    DispatchQueue.main.async {
                        self?.handlePingReply(reply)
                    }
                }) { error in
                    print("Error sending ping: \(error.localizedDescription)")
                }
            } else {
                print("Watch session not reachable, cannot send ping")
            }
        }
    }
    
    private func handlePingReply(_ reply: [String: Any]) {
        // Handle response from iPhone with current match state
        if let matchActive = reply["isMatchActive"] as? Bool {
            self.isMatchActive = matchActive
        }
        
        if let connected = reply["isConnected"] as? Bool {
            self.isConnected = connected
        }
        
        // If there's current match data in the reply, update it
        if let matchDataDict = reply["currentMatch"] as? [String: Any] {
            updateFromPingReply(matchDataDict)
        }
    }
    
    private func updateFromPingReply(_ matchDict: [String: Any]) {
        guard let matchName = matchDict["matchName"] as? String,
              let opponentName = matchDict["opponentName"] as? String,
              let playerPointDisplay = matchDict["playerPointDisplay"] as? String,
              let opponentPointDisplay = matchDict["opponentPointDisplay"] as? String,
              let playerGames = matchDict["playerGames"] as? Int,
              let opponentGames = matchDict["opponentGames"] as? Int,
              let playerSetsWon = matchDict["playerSetsWon"] as? Int,
              let opponentSetsWon = matchDict["opponentSetsWon"] as? Int,
              let isDeuce = matchDict["isDeuce"] as? Bool,
              let isTiebreak = matchDict["isTiebreak"] as? Bool,
              let isMatchComplete = matchDict["isMatchComplete"] as? Bool,
              let formattedDuration = matchDict["formattedDuration"] as? String else {
            return
        }
        
        let winner = matchDict["winner"] as? String
        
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
}

// MARK: - Watch Session Manager for Always-On Screen
class WatchSessionManager: NSObject, ObservableObject {
    private var extendedRuntimeSession: WKExtendedRuntimeSession?
    
    @Published var isExtendedSessionActive = false
    
    override init() {
        super.init()
        setupExtendedRuntimeSession()
    }
    
    private func setupExtendedRuntimeSession() {
        extendedRuntimeSession = WKExtendedRuntimeSession()
        extendedRuntimeSession?.delegate = self
    }
    
    func startExtendedSession() {
        guard let session = extendedRuntimeSession,
              session.state == .notStarted else {
            print("Extended runtime session already started or unavailable")
            return
        }
        
        session.start()
        print("Starting extended runtime session for match")
        
        // Enable water lock mode or request screen to stay interactive
        // Note: This requests the system to keep the screen responsive
        WKInterfaceDevice.current().enableWaterLock()
    }
    
    func stopExtendedSession() {
        guard let session = extendedRuntimeSession,
              session.state == .running else {
            print("Extended runtime session not running")
            return
        }
        
        session.invalidate()
        print("Stopping extended runtime session")
    }
    
    deinit {
        extendedRuntimeSession?.invalidate()
    }
}

// MARK: - WKExtendedRuntimeSessionDelegate
extension WatchSessionManager: WKExtendedRuntimeSessionDelegate {
    func extendedRuntimeSessionDidStart(_ extendedRuntimeSession: WKExtendedRuntimeSession) {
        DispatchQueue.main.async {
            self.isExtendedSessionActive = true
            print("Extended runtime session started successfully")
        }
    }
    
    func extendedRuntimeSessionWillExpire(_ extendedRuntimeSession: WKExtendedRuntimeSession) {
        print("Extended runtime session will expire soon")
        // Could show a warning to user here
    }
    
    func extendedRuntimeSession(_ extendedRuntimeSession: WKExtendedRuntimeSession, didInvalidateWith reason: WKExtendedRuntimeSessionInvalidationReason, error: (any Error)?) {
        DispatchQueue.main.async {
            self.isExtendedSessionActive = false
        }
        
        print("Extended runtime session invalidated with reason: \(reason)")
        if let error = error {
            print("Error: \(error.localizedDescription)")
        }
        
        // Recreate session for next time
        setupExtendedRuntimeSession()
    }
}