import SwiftUI
import Foundation

// MARK: - Core Match Models
struct MatchHistory: Codable, Identifiable {
    let id: UUID
    let startTime: Date
    let endTime: Date?
    let status: MatchStatus
    let players: MatchPlayers
    let rules: MatchRules
    let finalScore: MatchScore
    let statistics: MatchStatistics
    
    var duration: TimeInterval? {
        guard let endTime = endTime else { return nil }
        return endTime.timeIntervalSince(startTime)
    }
    
    var isComplete: Bool {
        status == .finished
    }
    
    var formattedDuration: String {
        guard let duration = duration else { return "In Progress" }
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var winner: String {
        // If match is finished, determine winner by sets
        if status == .finished {
            if finalScore.playerSetsWon > finalScore.opponentSetsWon {
                return "You"
            } else if finalScore.opponentSetsWon > finalScore.playerSetsWon {
                return players.opponent
            } else {
                return "Draw"
            }
        } 
        // If match was abandoned/incomplete, determine winner by total points
        else if status == .abandoned {
            if finalScore.totalPointsPlayer > finalScore.totalPointsOpponent {
                return "You"
            } else if finalScore.totalPointsOpponent > finalScore.totalPointsPlayer {
                return players.opponent
            } else {
                return "Draw"
            }
        }
        // For other statuses (planned, live), return draw
        else {
            return "Draw"
        }
    }
    
    var scoreDisplay: String {
        return "\(finalScore.playerSetsWon)-\(finalScore.opponentSetsWon)"
    }
}

struct MatchPlayers: Codable {
    let player: String
    let opponent: String
    let matchName: String
}

struct MatchRules: Codable {
    let setsToWin: Int
    let useGoldenPoint: Bool
    let tiebreakPoints: Int
    
    init(setsToWin: Int = 2, useGoldenPoint: Bool = true, tiebreakPoints: Int = 7) {
        self.setsToWin = setsToWin
        self.useGoldenPoint = useGoldenPoint
        self.tiebreakPoints = tiebreakPoints
    }
}

enum MatchStatus: String, Codable, CaseIterable {
    case planned = "planned"
    case live = "live"
    case finished = "finished"
    case abandoned = "abandoned"
}

// MARK: - Detailed Scoring Data
struct MatchScore: Codable {
    let sets: [SetScore]
    let playerSetsWon: Int
    let opponentSetsWon: Int
    let totalGamesPlayer: Int
    let totalGamesOpponent: Int
    let totalPointsPlayer: Int
    let totalPointsOpponent: Int
}

struct SetScore: Codable {
    let setNumber: Int
    let playerGames: Int
    let opponentGames: Int
    let games: [GameScore]
}

struct GameScore: Codable {
    let gameNumber: Int
    let playerPoints: Int
    let opponentPoints: Int
    let winner: GameWinner
    let isTiebreak: Bool
    let pointHistory: [PointEvent]
}

enum GameWinner: String, Codable {
    case player = "player"
    case opponent = "opponent"
}

struct PointEvent: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let winner: GameWinner
    let playerScore: String
    let opponentScore: String
    let gameState: GameState
}

struct GameState: Codable {
    let playerGames: Int
    let opponentGames: Int
    let playerSets: Int
    let opponentSets: Int
    let isDeuce: Bool
    let isTiebreak: Bool
}

// MARK: - Match Statistics
struct MatchStatistics: Codable {
    let totalPointsPlayed: Int
    let playerPointsWon: Int
    let opponentPointsWon: Int
    let playerPointWinPercentage: Double
    
    let totalGamesPlayed: Int
    let playerGamesWon: Int
    let opponentGamesWon: Int
    let playerGameWinPercentage: Double
    
    let playerSetsWon: Int
    let opponentSetsWon: Int
    
    let longestGamePoints: Int
    let tiebreaksPlayed: Int
    let deuceGames: Int
    let goldenPointsPlayed: Int
    
    let averagePointsPerGame: Double
    let averageGamesPerSet: Double
    let matchEfficiency: Double
}

// MARK: - Local Persistence Manager
class MatchHistoryManager: ObservableObject {
    @Published var matches: [MatchHistory] = []
    
    private let userDefaults = UserDefaults.standard
    private let matchesKey = "saved_matches"
    
    init() {
        loadMatches()
    }
    
    func saveMatch(_ match: MatchHistory) {
        matches.insert(match, at: 0) // Insert at beginning for newest first
        saveToStorage()
    }
    
    func updateMatch(_ match: MatchHistory) {
        if let index = matches.firstIndex(where: { $0.id == match.id }) {
            matches[index] = match
            saveToStorage()
        }
    }
    
    func deleteMatch(_ match: MatchHistory) {
        matches.removeAll { $0.id == match.id }
        saveToStorage()
    }
    
    func deleteMatch(at offsets: IndexSet) {
        matches.remove(atOffsets: offsets)
        saveToStorage()
    }
    
    func renameMatch(_ match: MatchHistory, newName: String) {
        if let index = matches.firstIndex(where: { $0.id == match.id }) {
            let updatedPlayers = MatchPlayers(
                player: matches[index].players.player,
                opponent: matches[index].players.opponent,
                matchName: newName
            )
            
            let updatedMatch = MatchHistory(
                id: matches[index].id,
                startTime: matches[index].startTime,
                endTime: matches[index].endTime,
                status: matches[index].status,
                players: updatedPlayers,
                rules: matches[index].rules,
                finalScore: matches[index].finalScore,
                statistics: matches[index].statistics
            )
            
            matches[index] = updatedMatch
            saveToStorage()
        }
    }
    
    private func saveToStorage() {
        if let encoded = try? JSONEncoder().encode(matches) {
            userDefaults.set(encoded, forKey: matchesKey)
        }
    }
    
    private func loadMatches() {
        if let data = userDefaults.data(forKey: matchesKey),
           let decoded = try? JSONDecoder().decode([MatchHistory].self, from: data) {
            matches = decoded.sorted { $0.startTime > $1.startTime } // Newest first
        }
    }
    
    // Statistics helpers
    func getPlayerStats() -> PlayerStats {
        let completedMatches = matches.filter { $0.isComplete }
        
        let matchesWon = completedMatches.filter { match in
            match.finalScore.playerSetsWon > match.finalScore.opponentSetsWon
        }.count
        
        let totalPlayTime = completedMatches.compactMap { $0.duration }.reduce(0, +)
        let averageDuration = completedMatches.count > 0 ? totalPlayTime / Double(completedMatches.count) : 0
        
        return PlayerStats(
            totalMatches: completedMatches.count,
            matchesWon: matchesWon,
            totalPlayTime: totalPlayTime,
            averageMatchDuration: averageDuration,
            opponents: Set(completedMatches.map { $0.players.opponent }).sorted()
        )
    }
}

struct PlayerStats: Codable {
    let totalMatches: Int
    let matchesWon: Int
    let totalPlayTime: TimeInterval
    let averageMatchDuration: TimeInterval
    let opponents: [String]
    
    var winPercentage: Double {
        totalMatches > 0 ? Double(matchesWon) / Double(totalMatches) * 100 : 0
    }
    
    var formattedTotalPlayTime: String {
        let hours = Int(totalPlayTime) / 3600
        let minutes = Int(totalPlayTime) % 3600 / 60
        return "\(hours)h \(minutes)m"
    }
    
    var formattedAverageMatchDuration: String {
        let minutes = Int(averageMatchDuration) / 60
        let seconds = Int(averageMatchDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Enhanced PadelMatch Integration
extension PadelMatch {
    // Convert current match to history record
    func toMatchHistory(players: MatchPlayers, endTime: Date, pointHistory: [PointEvent] = [], gameHistory: [GameScore] = []) -> MatchHistory {
        
        // Calculate statistics from current match state
        let totalPointsPlayer = pointHistory.filter { $0.winner == .player }.count
        let totalPointsOpponent = pointHistory.filter { $0.winner == .opponent }.count
        let totalPoints = pointHistory.count
        
        let totalGamesPlayer = gameHistory.filter { $0.winner == .player }.count
        let totalGamesOpponent = gameHistory.filter { $0.winner == .opponent }.count
        let totalGames = gameHistory.count
        
        let statistics = MatchStatistics(
            totalPointsPlayed: totalPoints,
            playerPointsWon: totalPointsPlayer,
            opponentPointsWon: totalPointsOpponent,
            playerPointWinPercentage: totalPoints > 0 ? Double(totalPointsPlayer) / Double(totalPoints) * 100 : 0,
            totalGamesPlayed: totalGames,
            playerGamesWon: totalGamesPlayer,
            opponentGamesWon: totalGamesOpponent,
            playerGameWinPercentage: totalGames > 0 ? Double(totalGamesPlayer) / Double(totalGames) * 100 : 0,
            playerSetsWon: playerSets.count,
            opponentSetsWon: opponentSets.count,
            longestGamePoints: gameHistory.map { $0.pointHistory.count }.max() ?? 0,
            tiebreaksPlayed: gameHistory.filter { $0.isTiebreak }.count,
            deuceGames: gameHistory.filter { $0.pointHistory.contains { $0.gameState.isDeuce } }.count,
            goldenPointsPlayed: 0,
            averagePointsPerGame: totalGames > 0 ? Double(totalPoints) / Double(totalGames) : 0,
            averageGamesPerSet: playerSets.count + opponentSets.count > 0 ? Double(totalGames) / Double(playerSets.count + opponentSets.count) : 0,
            matchEfficiency: totalPoints > 0 ? Double(totalPointsPlayer) / Double(totalPoints) : 0
        )
        
        // Create set scores from current match
        let sets = createSetScores(from: gameHistory)
        
        let finalScore = MatchScore(
            sets: sets,
            playerSetsWon: playerSets.count,
            opponentSetsWon: opponentSets.count,
            totalGamesPlayer: playerSets.reduce(0, +),
            totalGamesOpponent: opponentSets.reduce(0, +),
            totalPointsPlayer: totalPointsPlayer,
            totalPointsOpponent: totalPointsOpponent
        )
        
        return MatchHistory(
            id: UUID(), // Generate new ID for history
            startTime: Date().addingTimeInterval(-3600), // Placeholder - you'll track this properly
            endTime: endTime,
            status: .finished,
            players: players,
            rules: MatchRules(),
            finalScore: finalScore,
            statistics: statistics
        )
    }
    
    private func createSetScores(from gameHistory: [GameScore]) -> [SetScore] {
        // This is a simplified version - you'll need to enhance based on your actual game tracking
        var sets: [SetScore] = []
        var _: [GameScore] = []
        var setNumber = 1
        
        // For now, create sets based on current playerSets and opponentSets
        for (index, playerGamesInSet) in playerSets.enumerated() {
            let opponentGamesInSet = index < opponentSets.count ? opponentSets[index] : 0
            
            let setScore = SetScore(
                setNumber: setNumber,
                playerGames: playerGamesInSet,
                opponentGames: opponentGamesInSet,
                games: [] // You'll need to track individual games within sets
            )
            sets.append(setScore)
            setNumber += 1
        }
        
        return sets
    }
}