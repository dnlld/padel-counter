import SwiftUI

struct LiveMatchView: View {
    @StateObject private var watchConnectivity = WatchConnectivityManager.shared
    @EnvironmentObject var sessionManager: WatchSessionManager
    @State private var tapCount = 0
    @State private var tapTimer: Timer?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Match header
                VStack(spacing: 4) {
                    Text(watchConnectivity.matchData?.matchName ?? "PADEL MATCH")
                        .font(.headline)
                        .fontWeight(.bold)
                        .lineLimit(1)
                    
                    Text("vs \(watchConnectivity.matchData?.opponentName ?? "Opponent")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                // Current game score
                VStack(spacing: 8) {
                    Text("CURRENT GAME")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 20) {
                        // Player score
                        VStack(spacing: 4) {
                            Text("YOU")
                                .font(.caption2)
                                .foregroundColor(.blue)
                                .fontWeight(.medium)
                            
                            Text(watchConnectivity.matchData?.playerPointDisplay ?? "0")
                                .font(.title)
                                .fontWeight(.black)
                                .foregroundColor(.blue)
                        }
                        
                        Text(":")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        // Opponent score
                        VStack(spacing: 4) {
                            Text(watchConnectivity.matchData?.opponentName.uppercased().prefix(8) ?? "OPP")
                                .font(.caption2)
                                .foregroundColor(.red)
                                .fontWeight(.medium)
                                .lineLimit(1)
                            
                            Text(watchConnectivity.matchData?.opponentPointDisplay ?? "0")
                                .font(.title)
                                .fontWeight(.black)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Special state indicator
                    if let matchData = watchConnectivity.matchData {
                        if matchData.isDeuce {
                            Text("DEUCE")
                                .font(.caption)
                                .foregroundColor(.orange)
                                .fontWeight(.bold)
                        } else if matchData.isTiebreak {
                            Text("TIEBREAK")
                                .font(.caption)
                                .foregroundColor(.orange)
                                .fontWeight(.bold)
                        }
                    }
                }
                .padding(.vertical, 8)
                
                // Games score
                VStack(spacing: 6) {
                    Text("GAMES")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 16) {
                        Text("\(watchConnectivity.matchData?.playerGames ?? 0)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        
                        Text("-")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        Text("\(watchConnectivity.matchData?.opponentGames ?? 0)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                }
                
                // Sets score
                VStack(spacing: 6) {
                    Text("SETS")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 16) {
                        Text("\(watchConnectivity.matchData?.playerSetsWon ?? 0)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        
                        Text("-")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        Text("\(watchConnectivity.matchData?.opponentSetsWon ?? 0)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                }
                
                // Match duration
                if let duration = watchConnectivity.matchData?.formattedDuration {
                    VStack(spacing: 4) {
                        Text("DURATION")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .fontWeight(.semibold)
                        
                        Text(duration)
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                }
                
                // Match complete indicator
                if watchConnectivity.matchData?.isMatchComplete == true {
                    VStack(spacing: 4) {
                        Text("MATCH COMPLETE")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .fontWeight(.bold)
                        
                        if let winner = watchConnectivity.matchData?.winner {
                            Text("\(winner) WINS!")
                                .font(.headline)
                                .fontWeight(.black)
                                .foregroundColor(.orange)
                        }
                    }
                    .padding(.top, 8)
                } else if let matchData = watchConnectivity.matchData, 
                         (matchData.playerSetsWon >= 2 || matchData.opponentSetsWon >= 2) {
                    // Show when someone has won 2+ sets but match is continuing
                    VStack(spacing: 4) {
                        let leader = matchData.playerSetsWon >= 2 ? "You" : matchData.opponentName
                        Text("MATCH EXTENDED")
                            .font(.caption2)
                            .foregroundColor(.blue)
                            .fontWeight(.bold)
                        
                        Text("\(leader) won 2 sets - continuing play")
                            .font(.caption2)
                            .foregroundColor(.blue)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 4)
                }
                
                // Always-on session indicator
                if sessionManager.isExtendedSessionActive {
                    HStack {
                        Circle()
                            .fill(.green)
                            .frame(width: 6, height: 6)
                        Text("Always-On Active")
                            .font(.caption2)
                            .foregroundColor(.green)
                    }
                    .opacity(0.7)
                    .padding(.top, 2)
                }
                
                // Scoring instructions and controls (only show if match is active and not complete)
                if watchConnectivity.matchData?.isMatchComplete != true {
                    VStack(spacing: 8) {
                        Text("SCORING")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 4) {
                            Text("Single tap: Your point")
                                .font(.caption2)
                                .foregroundColor(.blue)
                            
                            Text("Double tap: Opponent point")
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                        
                        // Point reduction and undo buttons
                        HStack(spacing: 8) {
                            Button("−1 You") {
                                reducePoint(for: .player)
                            }
                            .font(.caption2)
                            .buttonStyle(.bordered)
                            .tint(.blue)
                            .controlSize(.mini)
                            
                            Button("−1 Opp") {
                                reducePoint(for: .opponent)
                            }
                            .font(.caption2)
                            .buttonStyle(.bordered)
                            .tint(.red)
                            .controlSize(.mini)
                            
                            Button("↶ Undo") {
                                undoLastPoint()
                            }
                            .font(.caption2)
                            .buttonStyle(.bordered)
                            .tint(.orange)
                            .controlSize(.mini)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.top, 8)
                }
            }
            .padding()
        }
        .onTapGesture {
            handleTap()
        }
        .gesture(
            DragGesture(minimumDistance: 30, coordinateSpace: .local)
                .onEnded { value in
                    // Two-finger swipe left to undo (simulated by swipe left with sufficient distance)
                    if value.translation.width < -60 && abs(value.translation.height) < 30 {
                        undoLastPoint()
                    }
                }
        )
        .alert("Match Win!", isPresented: $watchConnectivity.showingMatchWinNotification) {
            Button("OK") {
                // Just dismiss the alert - user needs to decide on iPhone
            }
        } message: {
            Text(watchConnectivity.matchWinMessage)
        }
    }
    
    private func handleTap() {
        // Don't allow scoring if match is complete
        guard watchConnectivity.matchData?.isMatchComplete != true else { return }
        
        tapCount += 1
        
        // Cancel existing timer
        tapTimer?.invalidate()
        
        // Set timer for 0.3 seconds to detect single vs double tap
        tapTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: false) { _ in
            if tapCount == 1 {
                // Single tap - player scores
                scorePoint(for: .player)
            } else if tapCount >= 2 {
                // Double tap - opponent scores
                scorePoint(for: .opponent)
            }
            tapCount = 0
        }
    }
    
    private func undoLastPoint() {
        // Add haptic feedback
        WKInterfaceDevice.current().play(.click)
        
        // Always try to send real message to iPhone
        watchConnectivity.sendUndo()
    }
    
    private func reducePoint(for player: PlayerScoring) {
        // Add haptic feedback
        WKInterfaceDevice.current().play(.click)
        
        // Always try to send real message to iPhone
        watchConnectivity.sendPointReduction(for: player)
    }
    
    private func scorePoint(for player: PlayerScoring) {
        // Add haptic feedback
        WKInterfaceDevice.current().play(.success)
        
        // Always try to send real message to iPhone
        watchConnectivity.sendScoringUpdate(for: player)
    }
    
    // Check if running in simulator
    private var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }
    
    private func simulateScoring(for player: PlayerScoring) {
        guard let currentData = watchConnectivity.matchData else { return }
        
        // Simulate score update in simulator
        var newPlayerPoints = Int(currentData.playerPointDisplay) ?? 0
        var newOpponentPoints = Int(currentData.opponentPointDisplay) ?? 0
        
        if player == .player {
            newPlayerPoints += 15
            if newPlayerPoints > 40 { newPlayerPoints = 0 }
        } else {
            newOpponentPoints += 15
            if newOpponentPoints > 40 { newOpponentPoints = 0 }
        }
        
        // Convert back to tennis scoring
        let playerDisplay = newPlayerPoints == 0 ? "0" : newPlayerPoints == 15 ? "15" : newPlayerPoints == 30 ? "30" : "40"
        let opponentDisplay = newOpponentPoints == 0 ? "0" : newOpponentPoints == 15 ? "15" : newOpponentPoints == 30 ? "30" : "40"
        
        watchConnectivity.matchData = WatchMatchData(
            matchName: currentData.matchName,
            opponentName: currentData.opponentName,
            playerPointDisplay: playerDisplay,
            opponentPointDisplay: opponentDisplay,
            playerGames: currentData.playerGames,
            opponentGames: currentData.opponentGames,
            playerSetsWon: currentData.playerSetsWon,
            opponentSetsWon: currentData.opponentSetsWon,
            isDeuce: currentData.isDeuce,
            isTiebreak: currentData.isTiebreak,
            isMatchComplete: currentData.isMatchComplete,
            winner: currentData.winner,
            formattedDuration: currentData.formattedDuration
        )
    }
    
    private func simulatePointReduction(for player: PlayerScoring) {
        guard let currentData = watchConnectivity.matchData else { return }
        
        // Simulate point reduction in simulator
        var newPlayerPoints = Int(currentData.playerPointDisplay) ?? 0
        var newOpponentPoints = Int(currentData.opponentPointDisplay) ?? 0
        
        if player == .player {
            newPlayerPoints = max(0, newPlayerPoints - 15)
        } else {
            newOpponentPoints = max(0, newOpponentPoints - 15)
        }
        
        // Convert back to tennis scoring
        let playerDisplay = newPlayerPoints == 0 ? "0" : newPlayerPoints == 15 ? "15" : newPlayerPoints == 30 ? "30" : "40"
        let opponentDisplay = newOpponentPoints == 0 ? "0" : newOpponentPoints == 15 ? "15" : newOpponentPoints == 30 ? "30" : "40"
        
        watchConnectivity.matchData = WatchMatchData(
            matchName: currentData.matchName,
            opponentName: currentData.opponentName,
            playerPointDisplay: playerDisplay,
            opponentPointDisplay: opponentDisplay,
            playerGames: currentData.playerGames,
            opponentGames: currentData.opponentGames,
            playerSetsWon: currentData.playerSetsWon,
            opponentSetsWon: currentData.opponentSetsWon,
            isDeuce: currentData.isDeuce,
            isTiebreak: currentData.isTiebreak,
            isMatchComplete: currentData.isMatchComplete,
            winner: currentData.winner,
            formattedDuration: currentData.formattedDuration
        )
    }
}

enum PlayerScoring {
    case player
    case opponent
}

#Preview {
    LiveMatchView()
}