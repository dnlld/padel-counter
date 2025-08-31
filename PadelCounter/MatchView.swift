import SwiftUI
import UIKit

struct PadelMatch {
    var playerSets: [Int] = []
    var opponentSets: [Int] = []
    var playerGames = 0
    var opponentGames = 0
    var playerPoints = 0
    var opponentPoints = 0
    var isDeuce = false
    var isTiebreak = false
    var isMatchComplete = false
    var winner: String? = nil
    
    // Match tracking
    let matchId = UUID()
    let startTime = Date()
    var pointHistory: [PointEvent] = []
    var gameHistory: [GameScore] = []
    var totalPlayerPoints = 0
    var totalOpponentPoints = 0
    
    func getPointDisplay(points: Int, isPlayer: Bool) -> String {
        if isTiebreak {
            return "\(points)"
        }
        
        if isDeuce {
            if isPlayer {
                return points > opponentPoints ? "Ad" : "40"
            } else {
                return points > playerPoints ? "Ad" : "40"
            }
        }
        
        switch points {
        case 0: return "0"
        case 1: return "15"
        case 2: return "30"
        case 3: return "40"
        default: return "40"
        }
    }
}

struct MatchView: View {
    let gameName: String
    let opponentName: String
    @Environment(\.presentationMode) var presentationMode
    
    @State private var match = PadelMatch()
    @State private var startTime = Date()
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var useGoldenPoint = true
    @State private var showingResetAlert = false
    @State private var showingFinishMatchAlert = false
    @State private var showingContinueMatchAlert = false
    @State private var potentialWinner = ""
    @StateObject private var historyManager = MatchHistoryManager()
    @StateObject private var watchConnectivity = PhoneConnectivityManager.shared
    
    // Computed properties for sets won
    private var playerSetsWonCount: Int {
        zip(match.playerSets, match.opponentSets).reduce(0) { count, games in
            return count + (games.0 > games.1 ? 1 : 0)
        }
    }
    
    private var opponentSetsWonCount: Int {
        zip(match.playerSets, match.opponentSets).reduce(0) { count, games in
            return count + (games.1 > games.0 ? 1 : 0)
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Nike-style header with timer
            VStack(spacing: AppTheme.Spacing.lg) {
                Spacer()
                    .frame(height: AppTheme.Spacing.md)
                
                // Match name and timer
                VStack(spacing: AppTheme.Spacing.sm) {
                    HStack {
                        Text(gameName.uppercased())
                            .font(AppTheme.Typography.headline())
                            .foregroundColor(AppTheme.Colors.primary)
                            .tracking(1)
                        Spacer()
                    }
                    
                    HStack {
                        Text(formatTime(elapsedTime))
                            .font(AppTheme.Typography.body())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(2)
                        Spacer()
                    }
                }
                
                // Winner announcement and stats - Nike style
                if match.isMatchComplete, let winner = match.winner {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        // Winner announcement
                        VStack(spacing: AppTheme.Spacing.sm) {
                            Text("MATCH COMPLETE")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                                .tracking(2)
                            
                            Text(winner.uppercased())
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.primary)
                                .tracking(2)
                            
                            Text("WINS!")
                                .font(AppTheme.Typography.headline())
                                .foregroundColor(AppTheme.Colors.accent)
                                .tracking(1)
                            
                            Rectangle()
                                .fill(AppTheme.Colors.accent)
                                .frame(width: 80, height: 4)
                        }
                        
                        // Match summary stats
                        VStack(spacing: AppTheme.Spacing.md) {
                            Text("MATCH SUMMARY")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                                .tracking(2)
                            
                            HStack(spacing: AppTheme.Spacing.xl) {
                                VStack(spacing: AppTheme.Spacing.xs) {
                                    Text("SETS")
                                        .font(AppTheme.Typography.caption())
                                        .foregroundColor(AppTheme.Colors.secondaryText)
                                    Text("\(playerSetsWonCount)-\(opponentSetsWonCount)")
                                        .font(AppTheme.Typography.headline())
                                        .foregroundColor(AppTheme.Colors.primary)
                                }
                                
                                VStack(spacing: AppTheme.Spacing.xs) {
                                    Text("GAMES")
                                        .font(AppTheme.Typography.caption())
                                        .foregroundColor(AppTheme.Colors.secondaryText)
                                    Text("\(match.playerSets.reduce(0, +))-\(match.opponentSets.reduce(0, +))")
                                        .font(AppTheme.Typography.headline())
                                        .foregroundColor(AppTheme.Colors.primary)
                                }
                                
                                VStack(spacing: AppTheme.Spacing.xs) {
                                    Text("DURATION")
                                        .font(AppTheme.Typography.caption())
                                        .foregroundColor(AppTheme.Colors.secondaryText)
                                    Text(formatTime(elapsedTime))
                                        .font(AppTheme.Typography.headline())
                                        .foregroundColor(AppTheme.Colors.primary)
                                }
                            }
                        }
                    }
                    .padding(.vertical, AppTheme.Spacing.lg)
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            Spacer()
            
            // Current game score - Bold Nike style
            if !match.isMatchComplete {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Current game label
                    Text(match.isTiebreak ? "TIEBREAK" : "CURRENT GAME")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .tracking(2)
                    
                    // Score display
                    HStack(spacing: AppTheme.Spacing.xxl) {
                        // Player score
                        VStack(spacing: AppTheme.Spacing.lg) {
                            Text("YOU")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.playerColor)
                                .tracking(1)
                            
                            Text(match.getPointDisplay(points: match.playerPoints, isPlayer: true))
                                .font(AppTheme.Typography.scoreDisplay())
                                .foregroundColor(AppTheme.Colors.playerColor)
                                .accessibilityLabel("You score: \(match.getPointDisplay(points: match.playerPoints, isPlayer: true))")
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                                .frame(minWidth: 100, minHeight: 80)
                            
                            // Score buttons
                            HStack(spacing: AppTheme.Spacing.md) {
                                // Minus button
                                Button(action: { playerLosesPoint() }) {
                                    Rectangle()
                                        .fill(AppTheme.Colors.playerColor.opacity(0.7))
                                        .frame(width: 50, height: 50)
                                        .overlay(
                                            Image(systemName: "minus")
                                                .font(.system(size: 20, weight: .bold))
                                                .foregroundColor(.white)
                                        )
                                }
                                .disabled(match.isMatchComplete || !canSubtractPlayerPoint())
                                .accessibilityLabel("Remove point from you")
                                .accessibilityHint("Tap to subtract a point from your score")
                                
                                // Plus button
                                Button(action: { playerScores() }) {
                                    Rectangle()
                                        .fill(AppTheme.Colors.playerColor)
                                        .frame(width: 80, height: 60)
                                        .overlay(
                                            Image(systemName: "plus")
                                                .font(.system(size: 24, weight: .bold))
                                                .foregroundColor(.white)
                                        )
                                }
                                .disabled(match.isMatchComplete)
                                .accessibilityLabel("You score button")
                                .accessibilityHint("Tap to add a point for You")
                            }
                        }
                        
                        // VS divider
                        Text("VS")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(2)
                        
                        // Opponent score
                        VStack(spacing: AppTheme.Spacing.lg) {
                            Text(opponentName.uppercased())
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.opponentColor)
                                .tracking(1)
                            
                            Text(match.getPointDisplay(points: match.opponentPoints, isPlayer: false))
                                .font(AppTheme.Typography.scoreDisplay())
                                .foregroundColor(AppTheme.Colors.opponentColor)
                                .accessibilityLabel("\(opponentName) score: \(match.getPointDisplay(points: match.opponentPoints, isPlayer: false))")
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                                .frame(minWidth: 100, minHeight: 80)
                            
                            // Score buttons
                            HStack(spacing: AppTheme.Spacing.md) {
                                // Minus button
                                Button(action: { opponentLosesPoint() }) {
                                    Rectangle()
                                        .fill(AppTheme.Colors.opponentColor.opacity(0.7))
                                        .frame(width: 50, height: 50)
                                        .overlay(
                                            Image(systemName: "minus")
                                                .font(.system(size: 20, weight: .bold))
                                                .foregroundColor(.white)
                                        )
                                }
                                .disabled(match.isMatchComplete || !canSubtractOpponentPoint())
                                .accessibilityLabel("Remove point from \(opponentName)")
                                .accessibilityHint("Tap to subtract a point from \(opponentName)'s score")
                                
                                // Plus button
                                Button(action: { opponentScores() }) {
                                    Rectangle()
                                        .fill(AppTheme.Colors.opponentColor)
                                        .frame(width: 80, height: 60)
                                        .overlay(
                                            Image(systemName: "plus")
                                                .font(.system(size: 24, weight: .bold))
                                                .foregroundColor(.white)
                                        )
                                }
                                .disabled(match.isMatchComplete)
                                .accessibilityLabel("\(opponentName) score button")
                                .accessibilityHint("Tap to add a point for \(opponentName)")
                            }
                        }
                    }
                    
                    // Special state indicator
                    if match.isDeuce {
                        Text(useGoldenPoint ? "GOLDEN POINT" : "DEUCE")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.accent)
                            .tracking(2)
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
            }
            
            Spacer()
            
            // Games and Sets summary - Clean layout
            VStack(spacing: AppTheme.Spacing.lg) {
                // Games
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text("GAMES")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .tracking(2)
                    
                    HStack(spacing: AppTheme.Spacing.xl) {
                        VStack {
                            Text("YOU")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.playerColor)
                            Text("\(match.playerGames)")
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.playerColor)
                        }
                        
                        Text("-")
                            .font(AppTheme.Typography.title())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                        
                        VStack {
                            Text(opponentName.uppercased())
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.opponentColor)
                            Text("\(match.opponentGames)")
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.opponentColor)
                        }
                    }
                }
                
                // Sets
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text("SETS")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .tracking(2)
                    
                    HStack(spacing: AppTheme.Spacing.xl) {
                        VStack {
                            Text("YOU")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.playerColor)
                            Text("\(playerSetsWonCount)")
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.playerColor)
                        }
                        
                        Text("-")
                            .font(AppTheme.Typography.title())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                        
                        VStack {
                            Text(opponentName.uppercased())
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.opponentColor)
                            Text("\(opponentSetsWonCount)")
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.opponentColor)
                        }
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            Spacer()
            
            // Action buttons - Nike style
            VStack(spacing: AppTheme.Spacing.md) {
                if !match.isMatchComplete {
                    Button(action: { showingResetAlert = true }) {
                        HStack {
                            Text("RESET GAME")
                                .font(AppTheme.Typography.headline())
                                .tracking(1)
                            Spacer()
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                    }
                    .buttonStyle(NikeSecondaryButtonStyle())
                }
                
                Button(action: {
                    if match.isMatchComplete {
                        presentationMode.wrappedValue.dismiss()
                    } else {
                        showingFinishMatchAlert = true
                    }
                }) {
                    HStack {
                        Text(match.isMatchComplete ? "BACK TO HOME" : "FINISH MATCH")
                            .font(AppTheme.Typography.headline())
                            .tracking(1)
                        Spacer()
                        Image(systemName: match.isMatchComplete ? "house" : "arrow.right")
                            .font(.system(size: 18, weight: .bold))
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                }
                .buttonStyle(NikePrimaryButtonStyle())
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(AppTheme.Colors.backgroundPrimary)
        .navigationTitle("Live Match")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            startTimer()
            // Send match start to Watch
            watchConnectivity.sendMatchStart(matchName: gameName, opponentName: opponentName)
            
            // Set up watch scoring callback
            watchConnectivity.onWatchScoring = { [weak watchConnectivity] player in
                if player == "player" {
                    playerScores()
                } else if player == "opponent" {
                    opponentScores()
                }
            }
            
            // Set up watch point reduction callback
            watchConnectivity.onWatchPointReduction = { [weak watchConnectivity] player in
                if player == "player" {
                    playerLosesPoint()
                } else if player == "opponent" {
                    opponentLosesPoint()
                }
            }
            
            // Set up current match data provider for reconnection
            watchConnectivity.currentMatchDataProvider = {
                return getCurrentMatchDataForWatch()
            }
        }
        .onDisappear {
            stopTimer()
            // Send match end to Watch when leaving
            if match.isMatchComplete {
                watchConnectivity.sendMatchEnd()
            }
            
            // Clear match data provider
            watchConnectivity.currentMatchDataProvider = nil
        }
        .alert("Reset Current Game?", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                resetCurrentGame()
            }
        } message: {
            Text("This will reset the current game points to 0-0. The game score will remain unchanged.")
        }
        .alert("Finish Match?", isPresented: $showingFinishMatchAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Finish Match", role: .destructive) {
                finishMatchEarly()
            }
        } message: {
            Text("Are you sure you want to end this match? The match will be saved to your history.")
        }
        .alert("Match Complete!", isPresented: $showingContinueMatchAlert) {
            Button("Finish Match", role: .destructive) {
                finishMatch()
            }
            Button("Continue Playing") {
                continueMatch()
            }
        } message: {
            Text("\(potentialWinner) won 2 sets! Would you like to finish the match or continue playing?")
        }
    }
    
    // MARK: - Timer Functions
    private func startTimer() {
        startTime = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime = Date().timeIntervalSince(startTime)
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // MARK: - Scoring Logic
    private func playerScores() {
        if match.isTiebreak {
            match.playerPoints += 1
            checkTiebreakWin()
        } else {
            match.playerPoints += 1
            checkGameWin()
        }
        
        // Track the point
        match.totalPlayerPoints += 1
        addPointToHistory(winner: .player)
        
        // Send update to Watch
        sendMatchUpdateToWatch()
    }
    
    private func opponentScores() {
        if match.isTiebreak {
            match.opponentPoints += 1
            checkTiebreakWin()
        } else {
            match.opponentPoints += 1
            checkGameWin()
        }
        
        // Track the point
        match.totalOpponentPoints += 1
        addPointToHistory(winner: .opponent)
        
        // Send update to Watch
        sendMatchUpdateToWatch()
    }
    
    private func checkGameWin() {
        let playerPts = match.playerPoints
        let opponentPts = match.opponentPoints
        
        // Check for deuce
        if playerPts >= 3 && opponentPts >= 3 {
            if playerPts == opponentPts {
                match.isDeuce = true
                return
            } else {
                match.isDeuce = true
                if useGoldenPoint {
                    // Golden Point: next point wins
                    if playerPts > opponentPts {
                        playerWinsGame()
                    } else {
                        opponentWinsGame()
                    }
                    return
                } else {
                    // Traditional deuce: need 2-point advantage
                    if abs(playerPts - opponentPts) >= 2 {
                        if playerPts > opponentPts {
                            playerWinsGame()
                        } else {
                            opponentWinsGame()
                        }
                        return
                    }
                }
            }
        }
        
        // Check for regular game win
        if playerPts >= 4 && playerPts > opponentPts {
            playerWinsGame()
        } else if opponentPts >= 4 && opponentPts > playerPts {
            opponentWinsGame()
        }
    }
    
    private func checkTiebreakWin() {
        let playerPts = match.playerPoints
        let opponentPts = match.opponentPoints
        
        if (playerPts >= 7 || opponentPts >= 7) && abs(playerPts - opponentPts) >= 2 {
            if playerPts > opponentPts {
                playerWinsGame()
            } else {
                opponentWinsGame()
            }
        }
    }
    
    private func playerWinsGame() {
        // Record the completed game
        let gameScore = GameScore(
            gameNumber: match.gameHistory.count + 1,
            playerPoints: match.playerPoints,
            opponentPoints: match.opponentPoints,
            winner: .player,
            isTiebreak: match.isTiebreak,
            pointHistory: [] // Would need to track points within this game
        )
        match.gameHistory.append(gameScore)
        
        match.playerGames += 1
        
        // Haptic feedback for game won
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        resetGamePoints()
        checkSetWin()
    }
    
    private func opponentWinsGame() {
        // Record the completed game
        let gameScore = GameScore(
            gameNumber: match.gameHistory.count + 1,
            playerPoints: match.playerPoints,
            opponentPoints: match.opponentPoints,
            winner: .opponent,
            isTiebreak: match.isTiebreak,
            pointHistory: [] // Would need to track points within this game
        )
        match.gameHistory.append(gameScore)
        
        match.opponentGames += 1
        
        // Haptic feedback for game won
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        resetGamePoints()
        checkSetWin()
    }
    
    private func resetGamePoints() {
        match.playerPoints = 0
        match.opponentPoints = 0
        match.isDeuce = false
        match.isTiebreak = false
    }
    
    private func checkSetWin() {
        let playerGames = match.playerGames
        let opponentGames = match.opponentGames
        
        // Check for tiebreak
        if playerGames == 6 && opponentGames == 6 {
            match.isTiebreak = true
            return
        }
        
        // Check for set win
        if playerGames >= 6 && playerGames - opponentGames >= 2 {
            playerWinsSet()
        } else if opponentGames >= 6 && opponentGames - playerGames >= 2 {
            opponentWinsSet()
        } else if (playerGames == 7 && opponentGames == 6) || (playerGames == 6 && opponentGames == 7) {
            if playerGames > opponentGames {
                playerWinsSet()
            } else {
                opponentWinsSet()
            }
        }
    }
    
    private func playerWinsSet() {
        // Record the games won in this set for both players
        match.playerSets.append(match.playerGames)
        match.opponentSets.append(match.opponentGames)
        
        // Reset games for next set
        match.playerGames = 0
        match.opponentGames = 0
        match.isTiebreak = false
        checkMatchWin()
    }
    
    private func opponentWinsSet() {
        // Record the games won in this set for both players
        match.playerSets.append(match.playerGames)
        match.opponentSets.append(match.opponentGames)
        
        // Reset games for next set
        match.playerGames = 0
        match.opponentGames = 0
        match.isTiebreak = false
        checkMatchWin()
    }
    
    private func checkMatchWin() {
        // Count how many sets each player has won
        let playerSetsWon = zip(match.playerSets, match.opponentSets).reduce(0) { count, games in
            return count + (games.0 > games.1 ? 1 : 0)
        }
        let opponentSetsWon = zip(match.playerSets, match.opponentSets).reduce(0) { count, games in
            return count + (games.1 > games.0 ? 1 : 0)
        }
        
        if playerSetsWon == 2 {
            potentialWinner = "You"
            showingContinueMatchAlert = true
            // Send match win notification to watch
            watchConnectivity.sendMatchWinNotification(winner: "You", playerName: "You", opponentName: opponentName)
        } else if opponentSetsWon == 2 {
            potentialWinner = opponentName
            showingContinueMatchAlert = true
            // Send match win notification to watch
            watchConnectivity.sendMatchWinNotification(winner: opponentName, playerName: "You", opponentName: opponentName)
        }
    }
    
    private func resetCurrentGame() {
        match.playerPoints = 0
        match.opponentPoints = 0
        match.isDeuce = false
    }
    
    private func finishMatchEarly() {
        stopTimer()
        saveIncompleteMatchToHistory()
        presentationMode.wrappedValue.dismiss()
    }
    
    private func finishMatch() {
        match.isMatchComplete = true
        match.winner = potentialWinner
        stopTimer()
        saveMatchToHistory()
        // Send match complete to watch
        watchConnectivity.sendMatchEnd()
    }
    
    private func continueMatch() {
        // Reset for next set but keep the current score
        resetGamePoints()
        // Send continue match to watch
        watchConnectivity.sendMatchContinue()
    }
    
    // MARK: - Point Subtraction Logic
    private func playerLosesPoint() {
        guard canSubtractPlayerPoint() else { return }
        
        if match.isTiebreak {
            match.playerPoints -= 1
        } else {
            match.playerPoints -= 1
            // Reset deuce state if we go below deuce threshold
            if match.playerPoints < 3 || match.opponentPoints < 3 {
                match.isDeuce = false
            } else if match.playerPoints >= 3 && match.opponentPoints >= 3 {
                match.isDeuce = true
            }
        }
        
        // Subtract from total points and remove from history
        match.totalPlayerPoints = max(0, match.totalPlayerPoints - 1)
        removeLastPlayerPointFromHistory()
        
        // Send update to Watch
        sendMatchUpdateToWatch()
    }
    
    private func opponentLosesPoint() {
        guard canSubtractOpponentPoint() else { return }
        
        if match.isTiebreak {
            match.opponentPoints -= 1
        } else {
            match.opponentPoints -= 1
            // Reset deuce state if we go below deuce threshold
            if match.playerPoints < 3 || match.opponentPoints < 3 {
                match.isDeuce = false
            } else if match.playerPoints >= 3 && match.opponentPoints >= 3 {
                match.isDeuce = true
            }
        }
        
        // Subtract from total points and remove from history
        match.totalOpponentPoints = max(0, match.totalOpponentPoints - 1)
        removeLastOpponentPointFromHistory()
        
        // Send update to Watch
        sendMatchUpdateToWatch()
    }
    
    private func canSubtractPlayerPoint() -> Bool {
        return match.playerPoints > 0 && !match.isMatchComplete
    }
    
    private func canSubtractOpponentPoint() -> Bool {
        return match.opponentPoints > 0 && !match.isMatchComplete
    }
    
    private func removeLastPlayerPointFromHistory() {
        if let lastIndex = match.pointHistory.lastIndex(where: { $0.winner == .player }) {
            match.pointHistory.remove(at: lastIndex)
        }
    }
    
    private func removeLastOpponentPointFromHistory() {
        if let lastIndex = match.pointHistory.lastIndex(where: { $0.winner == .opponent }) {
            match.pointHistory.remove(at: lastIndex)
        }
    }
    
    // MARK: - Watch Communication
    private func sendMatchUpdateToWatch() {
        watchConnectivity.sendMatchUpdate(
            matchName: gameName,
            opponentName: opponentName,
            playerPointDisplay: match.getPointDisplay(points: match.playerPoints, isPlayer: true),
            opponentPointDisplay: match.getPointDisplay(points: match.opponentPoints, isPlayer: false),
            playerGames: match.playerGames,
            opponentGames: match.opponentGames,
            playerSetsWon: playerSetsWonCount,
            opponentSetsWon: opponentSetsWonCount,
            isDeuce: match.isDeuce,
            isTiebreak: match.isTiebreak,
            isMatchComplete: match.isMatchComplete,
            winner: match.winner,
            formattedDuration: formatTime(elapsedTime)
        )
    }
    
    // MARK: - Match History Tracking
    private func addPointToHistory(winner: GameWinner) {
        let pointEvent = PointEvent(
            id: UUID(),
            timestamp: Date(),
            winner: winner,
            playerScore: match.getPointDisplay(points: match.playerPoints, isPlayer: true),
            opponentScore: match.getPointDisplay(points: match.opponentPoints, isPlayer: false),
            gameState: GameState(
                playerGames: match.playerGames,
                opponentGames: match.opponentGames,
                playerSets: match.playerSets.count,
                opponentSets: match.opponentSets.count,
                isDeuce: match.isDeuce,
                isTiebreak: match.isTiebreak
            )
        )
        match.pointHistory.append(pointEvent)
    }
    
    private func saveMatchToHistory() {
        let players = MatchPlayers(
            player: "You",
            opponent: opponentName,
            matchName: gameName
        )
        
        let endTime = Date()
        let matchHistory = createMatchHistory(players: players, endTime: endTime)
        historyManager.saveMatch(matchHistory)
    }
    
    private func saveIncompleteMatchToHistory() {
        let players = MatchPlayers(
            player: "You",
            opponent: opponentName,
            matchName: gameName
        )
        
        let endTime = Date()
        let matchHistory = createIncompleteMatchHistory(players: players, endTime: endTime)
        historyManager.saveMatch(matchHistory)
    }
    
    private func createMatchHistory(players: MatchPlayers, endTime: Date) -> MatchHistory {
        // Create set scores from match data
        let sets = createSetScores()
        
        // Calculate comprehensive statistics
        let statistics = calculateMatchStatistics()
        
        let finalScore = MatchScore(
            sets: sets,
            playerSetsWon: playerSetsWonCount,
            opponentSetsWon: opponentSetsWonCount,
            totalGamesPlayer: match.playerSets.reduce(0, +),
            totalGamesOpponent: match.opponentSets.reduce(0, +),
            totalPointsPlayer: match.totalPlayerPoints,
            totalPointsOpponent: match.totalOpponentPoints
        )
        
        return MatchHistory(
            id: match.matchId,
            startTime: match.startTime,
            endTime: endTime,
            status: .finished,
            players: players,
            rules: MatchRules(useGoldenPoint: useGoldenPoint),
            finalScore: finalScore,
            statistics: statistics
        )
    }
    
    private func createIncompleteMatchHistory(players: MatchPlayers, endTime: Date) -> MatchHistory {
        // Create set scores from match data (including current incomplete set if any games played)
        let sets = createIncompleteSetScores()
        
        // Calculate statistics for incomplete match
        let statistics = calculateMatchStatistics()
        
        let finalScore = MatchScore(
            sets: sets,
            playerSetsWon: playerSetsWonCount,
            opponentSetsWon: opponentSetsWonCount,
            totalGamesPlayer: match.playerSets.reduce(0, +) + match.playerGames,
            totalGamesOpponent: match.opponentSets.reduce(0, +) + match.opponentGames,
            totalPointsPlayer: match.totalPlayerPoints,
            totalPointsOpponent: match.totalOpponentPoints
        )
        
        return MatchHistory(
            id: match.matchId,
            startTime: match.startTime,
            endTime: endTime,
            status: .abandoned,
            players: players,
            rules: MatchRules(useGoldenPoint: useGoldenPoint),
            finalScore: finalScore,
            statistics: statistics
        )
    }
    
    private func createSetScores() -> [SetScore] {
        var sets: [SetScore] = []
        
        for (index, playerGamesInSet) in match.playerSets.enumerated() {
            let opponentGamesInSet = index < match.opponentSets.count ? match.opponentSets[index] : 0
            
            let setScore = SetScore(
                setNumber: index + 1,
                playerGames: playerGamesInSet,
                opponentGames: opponentGamesInSet,
                games: [] // Could be enhanced to track individual games within sets
            )
            sets.append(setScore)
        }
        
        return sets
    }
    
    private func createIncompleteSetScores() -> [SetScore] {
        var sets: [SetScore] = []
        
        // Add completed sets
        for (index, playerGamesInSet) in match.playerSets.enumerated() {
            let opponentGamesInSet = index < match.opponentSets.count ? match.opponentSets[index] : 0
            
            let setScore = SetScore(
                setNumber: index + 1,
                playerGames: playerGamesInSet,
                opponentGames: opponentGamesInSet,
                games: []
            )
            sets.append(setScore)
        }
        
        // Add current incomplete set if any games have been played
        if match.playerGames > 0 || match.opponentGames > 0 {
            let currentSetNumber = match.playerSets.count + 1
            let currentSetScore = SetScore(
                setNumber: currentSetNumber,
                playerGames: match.playerGames,
                opponentGames: match.opponentGames,
                games: []
            )
            sets.append(currentSetScore)
        }
        
        return sets
    }
    
    private func calculateMatchStatistics() -> MatchStatistics {
        let totalPoints = match.pointHistory.count
        let playerPoints = match.pointHistory.filter { $0.winner == .player }.count
        let opponentPoints = match.pointHistory.filter { $0.winner == .opponent }.count
        
        let totalGames = match.gameHistory.count
        let playerGames = match.gameHistory.filter { $0.winner == .player }.count
        let opponentGames = match.gameHistory.filter { $0.winner == .opponent }.count
        
        let tiebreaksPlayed = match.gameHistory.filter { $0.isTiebreak }.count
        let deuceGames = match.pointHistory.filter { $0.gameState.isDeuce }.count
        
        return MatchStatistics(
            totalPointsPlayed: totalPoints,
            playerPointsWon: playerPoints,
            opponentPointsWon: opponentPoints,
            playerPointWinPercentage: totalPoints > 0 ? Double(playerPoints) / Double(totalPoints) * 100 : 0,
            totalGamesPlayed: totalGames,
            playerGamesWon: playerGames,
            opponentGamesWon: opponentGames,
            playerGameWinPercentage: totalGames > 0 ? Double(playerGames) / Double(totalGames) * 100 : 0,
            playerSetsWon: playerSetsWonCount,
            opponentSetsWon: opponentSetsWonCount,
            longestGamePoints: match.gameHistory.map { $0.pointHistory.count }.max() ?? 0,
            tiebreaksPlayed: tiebreaksPlayed,
            deuceGames: deuceGames,
            goldenPointsPlayed: 0, // Would need specific tracking for golden points
            averagePointsPerGame: totalGames > 0 ? Double(totalPoints) / Double(totalGames) : 0,
            averageGamesPerSet: (match.playerSets.count + match.opponentSets.count) > 0 ? Double(totalGames) / Double(match.playerSets.count + match.opponentSets.count) : 0,
            matchEfficiency: totalPoints > 0 ? Double(playerPoints) / Double(totalPoints) : 0
        )
    }
    
    // MARK: - Watch Reconnection Support
    private func getCurrentMatchDataForWatch() -> [String: Any] {
        return [
            "matchName": gameName,
            "opponentName": opponentName,
            "playerPointDisplay": match.getPointDisplay(points: match.playerPoints, isPlayer: true),
            "opponentPointDisplay": match.getPointDisplay(points: match.opponentPoints, isPlayer: false),
            "playerGames": match.playerGames,
            "opponentGames": match.opponentGames,
            "playerSetsWon": match.playerSets.count,
            "opponentSetsWon": match.opponentSets.count,
            "isDeuce": match.isDeuce,
            "isTiebreak": match.isTiebreak,
            "isMatchComplete": match.isMatchComplete,
            "winner": match.winner ?? "",
            "formattedDuration": formatTime(elapsedTime)
        ]
    }
}

#Preview {
    MatchView(gameName: "Friendly Match", opponentName: "John Doe")
}