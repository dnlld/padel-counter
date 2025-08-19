import SwiftUI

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
    @StateObject private var historyManager = MatchHistoryManager()
    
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
                
                // Winner announcement - Nike style
                if match.isMatchComplete, let winner = match.winner {
                    VStack(spacing: AppTheme.Spacing.sm) {
                        Text("WINNER")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(2)
                        
                        Text(winner.uppercased())
                            .font(AppTheme.Typography.title())
                            .foregroundColor(AppTheme.Colors.primary)
                            .tracking(2)
                        
                        Rectangle()
                            .fill(AppTheme.Colors.accent)
                            .frame(width: 80, height: 4)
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
                            
                            // Score button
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
                            
                            // Score button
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
                            Text("\(match.playerSets.count)")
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
                            Text("\(match.opponentSets.count)")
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
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Text(match.isMatchComplete ? "FINISH MATCH" : "EXIT MATCH")
                            .font(AppTheme.Typography.headline())
                            .tracking(1)
                        Spacer()
                        Image(systemName: "arrow.right")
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
        }
        .onDisappear {
            stopTimer()
        }
        .alert("Reset Current Game?", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                resetCurrentGame()
            }
        } message: {
            Text("This will reset the current game points to 0-0. The game score will remain unchanged.")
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
        match.playerSets.append(match.playerGames)
        match.opponentSets.append(match.opponentGames)
        match.playerGames = 0
        match.opponentGames = 0
        match.isTiebreak = false
        checkMatchWin()
    }
    
    private func opponentWinsSet() {
        match.playerSets.append(match.playerGames)
        match.opponentSets.append(match.opponentGames)
        match.playerGames = 0
        match.opponentGames = 0
        match.isTiebreak = false
        checkMatchWin()
    }
    
    private func checkMatchWin() {
        let playerSetsWon = match.playerSets.count
        let opponentSetsWon = match.opponentSets.count
        
        if playerSetsWon == 2 {
            match.isMatchComplete = true
            match.winner = "You"
            stopTimer()
            saveMatchToHistory()
        } else if opponentSetsWon == 2 {
            match.isMatchComplete = true
            match.winner = opponentName
            stopTimer()
            saveMatchToHistory()
        }
    }
    
    private func resetCurrentGame() {
        match.playerPoints = 0
        match.opponentPoints = 0
        match.isDeuce = false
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
    
    private func createMatchHistory(players: MatchPlayers, endTime: Date) -> MatchHistory {
        // Create set scores from match data
        let sets = createSetScores()
        
        // Calculate comprehensive statistics
        let statistics = calculateMatchStatistics()
        
        let finalScore = MatchScore(
            sets: sets,
            playerSetsWon: match.playerSets.count,
            opponentSetsWon: match.opponentSets.count,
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
            playerSetsWon: match.playerSets.count,
            opponentSetsWon: match.opponentSets.count,
            longestGamePoints: match.gameHistory.map { $0.pointHistory.count }.max() ?? 0,
            tiebreaksPlayed: tiebreaksPlayed,
            deuceGames: deuceGames,
            goldenPointsPlayed: 0, // Would need specific tracking for golden points
            averagePointsPerGame: totalGames > 0 ? Double(totalPoints) / Double(totalGames) : 0,
            averageGamesPerSet: (match.playerSets.count + match.opponentSets.count) > 0 ? Double(totalGames) / Double(match.playerSets.count + match.opponentSets.count) : 0,
            matchEfficiency: totalPoints > 0 ? Double(playerPoints) / Double(totalPoints) : 0
        )
    }
}

#Preview {
    MatchView(gameName: "Friendly Match", opponentName: "John Doe")
}