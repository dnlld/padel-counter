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
    
    var body: some View {
        VStack(spacing: 20) {
            // Timer and match info
            VStack(spacing: 10) {
                Text(gameName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                HStack {
                    Image(systemName: "timer")
                        .foregroundColor(.secondary)
                    Text(formatTime(elapsedTime))
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                
                if match.isMatchComplete, let winner = match.winner {
                    Text("🏆 \(winner) Wins!")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
            }
            .padding(.top, 10)
            
            // Sets overview
            VStack(spacing: 10) {
                Text("Sets")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                HStack {
                    VStack {
                        Text("You")
                            .font(.caption)
                            .foregroundColor(.blue)
                        Text("\(match.playerSets.count)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                    
                    // Set history
                    ForEach(0..<max(match.playerSets.count, match.opponentSets.count), id: \.self) { index in
                        VStack(spacing: 4) {
                            Text(index < match.playerSets.count ? "\(match.playerSets[index])" : "")
                                .font(.caption)
                                .foregroundColor(.blue)
                            Text("-")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(index < match.opponentSets.count ? "\(match.opponentSets[index])" : "")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    Spacer()
                    
                    VStack {
                        Text(opponentName)
                            .font(.caption)
                            .foregroundColor(.red)
                        Text("\(match.opponentSets.count)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 15)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
            .padding(.horizontal)
            
            // Current set - Games
            VStack(spacing: 10) {
                Text(match.isTiebreak ? "Tiebreak" : "Games")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 50) {
                    VStack {
                        Text("You")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                        Text("\(match.playerGames)")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.blue)
                    }
                    
                    Text(":")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.secondary)
                    
                    VStack {
                        Text(opponentName)
                            .font(.subheadline)
                            .foregroundColor(.red)
                        Text("\(match.opponentGames)")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.red)
                    }
                }
            }
            
            // Current game - Points
            if !match.isMatchComplete {
                VStack(spacing: 15) {
                    Text("Current Game")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 50) {
                        VStack {
                            Text(match.getPointDisplay(points: match.playerPoints, isPlayer: true))
                                .font(.system(size: 35, weight: .bold))
                                .foregroundColor(.blue)
                            
                            Button(action: { playerScores() }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.blue)
                            }
                            .disabled(match.isMatchComplete)
                        }
                        
                        Text(":")
                            .font(.system(size: 25, weight: .bold))
                            .foregroundColor(.secondary)
                        
                        VStack {
                            Text(match.getPointDisplay(points: match.opponentPoints, isPlayer: false))
                                .font(.system(size: 35, weight: .bold))
                                .foregroundColor(.red)
                            
                            Button(action: { opponentScores() }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.red)
                            }
                            .disabled(match.isMatchComplete)
                        }
                    }
                    
                    if match.isDeuce && !useGoldenPoint {
                        Text("Deuce")
                            .font(.subheadline)
                            .foregroundColor(.orange)
                    } else if match.isDeuce && useGoldenPoint {
                        Text("Golden Point")
                            .font(.subheadline)
                            .foregroundColor(.yellow)
                    }
                }
                .padding(.vertical, 15)
                .background(Color.blue.opacity(0.05))
                .cornerRadius(12)
                .padding(.horizontal)
            }
            
            Spacer()
            
            // Action buttons
            HStack(spacing: 15) {
                if !match.isMatchComplete {
                    Button(action: resetCurrentGame) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Reset Game")
                        }
                        .font(.headline)
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(12)
                    }
                }
                
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Image(systemName: match.isMatchComplete ? "checkmark.circle.fill" : "xmark.circle.fill")
                        Text(match.isMatchComplete ? "Finish" : "Exit")
                    }
                    .font(.headline)
                    .foregroundColor(match.isMatchComplete ? .green : .red)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background((match.isMatchComplete ? Color.green : Color.red).opacity(0.1))
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 30)
        }
        .navigationTitle("Live Match")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            startTimer()
        }
        .onDisappear {
            stopTimer()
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
    }
    
    private func opponentScores() {
        if match.isTiebreak {
            match.opponentPoints += 1
            checkTiebreakWin()
        } else {
            match.opponentPoints += 1
            checkGameWin()
        }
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
        match.playerGames += 1
        resetGamePoints()
        checkSetWin()
    }
    
    private func opponentWinsGame() {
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
        } else if opponentSetsWon == 2 {
            match.isMatchComplete = true
            match.winner = opponentName
            stopTimer()
        }
    }
    
    private func resetCurrentGame() {
        match.playerPoints = 0
        match.opponentPoints = 0
        match.isDeuce = false
    }
}

#Preview {
    MatchView(gameName: "Friendly Match", opponentName: "John Doe")
}