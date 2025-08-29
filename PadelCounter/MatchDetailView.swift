import SwiftUI

struct MatchDetailView: View {
    let match: MatchHistory
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedTab = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: AppTheme.Spacing.titleSpacing) {
                HStack {
                    Text("MATCH")
                        .font(AppTheme.Typography.title())
                        .foregroundColor(AppTheme.Colors.primary)
                        .tracking(2)
                        .compactLineSpacing()
                    Spacer()
                }
                
                HStack {
                    Text("DETAILS")
                        .font(AppTheme.Typography.title())
                        .foregroundColor(AppTheme.Colors.primary)
                        .tracking(2)
                        .compactLineSpacing()
                    Spacer()
                }
                
                Rectangle()
                    .fill(AppTheme.Colors.accent)
                    .frame(width: 60, height: 3)
                
                // Match title
                Text("\(match.players.matchName) vs \(match.players.opponent)".uppercased())
                    .font(AppTheme.Typography.headline())
                    .foregroundColor(AppTheme.Colors.primary)
                    .tracking(1)
                    .padding(.top, AppTheme.Spacing.sm)
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
            
            // Match info
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                HStack(spacing: AppTheme.Spacing.md) {
                    Text(match.startTime.formatted(date: .complete, time: .shortened))
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                    
                    Text("•")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                    
                    Text(match.formattedDuration)
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                    
                    Spacer()
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.lg)
            
            // Tab selection
            HStack(spacing: 0) {
                Button(action: { selectedTab = 0 }) {
                    VStack(spacing: AppTheme.Spacing.xs) {
                        Text("SCORE")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(selectedTab == 0 ? AppTheme.Colors.primary : AppTheme.Colors.secondaryText)
                            .tracking(1)
                        
                        Rectangle()
                            .fill(selectedTab == 0 ? AppTheme.Colors.primary : Color.clear)
                            .frame(height: 2)
                    }
                }
                
                Button(action: { selectedTab = 1 }) {
                    VStack(spacing: AppTheme.Spacing.xs) {
                        Text("STATS")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(selectedTab == 1 ? AppTheme.Colors.primary : AppTheme.Colors.secondaryText)
                            .tracking(1)
                        
                        Rectangle()
                            .fill(selectedTab == 1 ? AppTheme.Colors.primary : Color.clear)
                            .frame(height: 2)
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.lg)
            
            // Content
            ScrollView {
                if selectedTab == 0 {
                    ScoreDetailView(match: match)
                } else {
                    StatisticsDetailView(match: match)
                }
            }
        }
        .background(AppTheme.Colors.backgroundPrimary)
        .navigationTitle("")
        .navigationBarHidden(true)
        .ignoresSafeArea(.container, edges: .bottom)
        .safeAreaInset(edge: .top) {
            Color.clear.frame(height: 20)
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    if value.startLocation.x < 20 && value.translation.width > 50 {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
        )
    }
}

struct ScoreDetailView: View {
    let match: MatchHistory
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            // Final result
            VStack(spacing: AppTheme.Spacing.lg) {
                Text("FINAL RESULT")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.secondaryText)
                    .tracking(2)
                
                HStack(spacing: AppTheme.Spacing.xxl) {
                    // Player side
                    VStack(spacing: AppTheme.Spacing.md) {
                        Text("YOU")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.playerColor)
                            .tracking(1)
                        
                        Text("\(match.finalScore.playerSetsWon)")
                            .font(AppTheme.Typography.scoreDisplay())
                            .foregroundColor(AppTheme.Colors.playerColor)
                    }
                    
                    Text("VS")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .tracking(2)
                    
                    // Opponent side
                    VStack(spacing: AppTheme.Spacing.md) {
                        Text(match.players.opponent.uppercased())
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.opponentColor)
                            .tracking(1)
                        
                        Text("\(match.finalScore.opponentSetsWon)")
                            .font(AppTheme.Typography.scoreDisplay())
                            .foregroundColor(AppTheme.Colors.opponentColor)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.xl)
                .padding(.horizontal, AppTheme.Spacing.lg)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.1))
                )
                
                // Winner banner
                Text(match.winner == "You" ? "YOU WON!" : match.winner == "Draw" ? "DRAW" : "\(match.players.opponent.uppercased()) WON")
                    .font(AppTheme.Typography.headline())
                    .foregroundColor(
                        match.winner == "You" ? AppTheme.Colors.accent :
                        match.winner == "Draw" ? AppTheme.Colors.secondaryText :
                        AppTheme.Colors.opponentColor
                    )
                    .tracking(1)
                    .padding(.top, AppTheme.Spacing.md)
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            // Set breakdown
            if !match.finalScore.sets.isEmpty {
                VStack(spacing: AppTheme.Spacing.lg) {
                    Text("SET BREAKDOWN")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .tracking(2)
                    
                    ForEach(match.finalScore.sets, id: \.setNumber) { set in
                        HStack {
                            Text("SET \(set.setNumber)")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                                .tracking(1)
                            
                            Spacer()
                            
                            HStack(spacing: AppTheme.Spacing.md) {
                                Text("\(set.playerGames)")
                                    .font(AppTheme.Typography.headline())
                                    .foregroundColor(AppTheme.Colors.playerColor)
                                
                                Text("-")
                                    .font(AppTheme.Typography.headline())
                                    .foregroundColor(AppTheme.Colors.secondaryText)
                                
                                Text("\(set.opponentGames)")
                                    .font(AppTheme.Typography.headline())
                                    .foregroundColor(AppTheme.Colors.opponentColor)
                            }
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                    }
                }
            }
            
            // Quick stats
            VStack(spacing: AppTheme.Spacing.lg) {
                Text("QUICK STATS")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.secondaryText)
                    .tracking(2)
                
                HStack(spacing: AppTheme.Spacing.xl) {
                    VStack(spacing: AppTheme.Spacing.xs) {
                        Text("GAMES WON")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(1)
                        Text("\(match.finalScore.totalGamesPlayer)-\(match.finalScore.totalGamesOpponent)")
                            .font(AppTheme.Typography.headline())
                            .foregroundColor(AppTheme.Colors.primary)
                    }
                    
                    VStack(spacing: AppTheme.Spacing.xs) {
                        Text("POINTS WON")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(1)
                        Text("\(match.finalScore.totalPointsPlayer)-\(match.finalScore.totalPointsOpponent)")
                            .font(AppTheme.Typography.headline())
                            .foregroundColor(AppTheme.Colors.primary)
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
        }
        .padding(.vertical, AppTheme.Spacing.lg)
    }
}

struct StatisticsDetailView: View {
    let match: MatchHistory
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            // Performance overview
            VStack(spacing: AppTheme.Spacing.lg) {
                Text("PERFORMANCE")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.secondaryText)
                    .tracking(2)
                
                HStack(spacing: AppTheme.Spacing.xl) {
                    VStack(spacing: AppTheme.Spacing.xs) {
                        Text("POINT WIN %")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(1)
                        Text(String(format: "%.1f%%", match.statistics.playerPointWinPercentage))
                            .font(AppTheme.Typography.headline())
                            .foregroundColor(AppTheme.Colors.primary)
                    }
                    
                    VStack(spacing: AppTheme.Spacing.xs) {
                        Text("GAME WIN %")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(1)
                        Text(String(format: "%.1f%%", match.statistics.playerGameWinPercentage))
                            .font(AppTheme.Typography.headline())
                            .foregroundColor(AppTheme.Colors.primary)
                    }
                    
                    VStack(spacing: AppTheme.Spacing.xs) {
                        Text("EFFICIENCY")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(1)
                        Text(String(format: "%.1f%%", match.statistics.matchEfficiency * 100))
                            .font(AppTheme.Typography.headline())
                            .foregroundColor(AppTheme.Colors.primary)
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            // Match totals
            VStack(spacing: AppTheme.Spacing.lg) {
                Text("MATCH TOTALS")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.secondaryText)
                    .tracking(2)
                
                VStack(spacing: AppTheme.Spacing.md) {
                    StatRow(label: "TOTAL POINTS", value: "\(match.statistics.totalPointsPlayed)")
                    StatRow(label: "TOTAL GAMES", value: "\(match.statistics.totalGamesPlayed)")
                    StatRow(label: "SETS PLAYED", value: "\(match.statistics.playerSetsWon + match.statistics.opponentSetsWon)")
                    StatRow(label: "TIEBREAKS", value: "\(match.statistics.tiebreaksPlayed)")
                    StatRow(label: "DEUCE GAMES", value: "\(match.statistics.deuceGames)")
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            // Averages
            VStack(spacing: AppTheme.Spacing.lg) {
                Text("AVERAGES")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.secondaryText)
                    .tracking(2)
                
                VStack(spacing: AppTheme.Spacing.md) {
                    StatRow(label: "POINTS PER GAME", value: String(format: "%.1f", match.statistics.averagePointsPerGame))
                    StatRow(label: "GAMES PER SET", value: String(format: "%.1f", match.statistics.averageGamesPerSet))
                    if match.statistics.longestGamePoints > 0 {
                        StatRow(label: "LONGEST GAME", value: "\(match.statistics.longestGamePoints) points")
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            // Point breakdown
            VStack(spacing: AppTheme.Spacing.lg) {
                Text("POINT BREAKDOWN")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.secondaryText)
                    .tracking(2)
                
                HStack {
                    // Player column
                    VStack(spacing: AppTheme.Spacing.md) {
                        Text("YOU")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.playerColor)
                            .tracking(1)
                        
                        VStack(spacing: AppTheme.Spacing.xs) {
                            Text("\(match.statistics.playerPointsWon)")
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.playerColor)
                            Text("POINTS")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                        }
                        
                        VStack(spacing: AppTheme.Spacing.xs) {
                            Text("\(match.statistics.playerGamesWon)")
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.playerColor)
                            Text("GAMES")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                        }
                        
                        VStack(spacing: AppTheme.Spacing.xs) {
                            Text("\(match.statistics.playerSetsWon)")
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.playerColor)
                            Text("SETS")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                        }
                    }
                    
                    Spacer()
                    
                    Text("VS")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .tracking(2)
                    
                    Spacer()
                    
                    // Opponent column
                    VStack(spacing: AppTheme.Spacing.md) {
                        Text(match.players.opponent.uppercased())
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.opponentColor)
                            .tracking(1)
                        
                        VStack(spacing: AppTheme.Spacing.xs) {
                            Text("\(match.statistics.opponentPointsWon)")
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.opponentColor)
                            Text("POINTS")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                        }
                        
                        VStack(spacing: AppTheme.Spacing.xs) {
                            Text("\(match.statistics.opponentGamesWon)")
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.opponentColor)
                            Text("GAMES")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                        }
                        
                        VStack(spacing: AppTheme.Spacing.xs) {
                            Text("\(match.statistics.opponentSetsWon)")
                                .font(AppTheme.Typography.title())
                                .foregroundColor(AppTheme.Colors.opponentColor)
                            Text("SETS")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                        }
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
        }
        .padding(.vertical, AppTheme.Spacing.lg)
    }
}

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(AppTheme.Typography.caption())
                .foregroundColor(AppTheme.Colors.secondaryText)
                .tracking(1)
            
            Spacer()
            
            Text(value)
                .font(AppTheme.Typography.body())
                .foregroundColor(AppTheme.Colors.primary)
        }
    }
}

#Preview {
    let sampleMatch = MatchHistory(
        id: UUID(),
        startTime: Date().addingTimeInterval(-3600),
        endTime: Date(),
        status: .finished,
        players: MatchPlayers(player: "You", opponent: "John Doe", matchName: "Friday Evening"),
        rules: MatchRules(),
        finalScore: MatchScore(
            sets: [
                SetScore(setNumber: 1, playerGames: 6, opponentGames: 4, games: []),
                SetScore(setNumber: 2, playerGames: 3, opponentGames: 6, games: []),
                SetScore(setNumber: 3, playerGames: 6, opponentGames: 2, games: [])
            ],
            playerSetsWon: 2,
            opponentSetsWon: 1,
            totalGamesPlayer: 15,
            totalGamesOpponent: 12,
            totalPointsPlayer: 95,
            totalPointsOpponent: 82
        ),
        statistics: MatchStatistics(
            totalPointsPlayed: 177,
            playerPointsWon: 95,
            opponentPointsWon: 82,
            playerPointWinPercentage: 53.7,
            totalGamesPlayed: 27,
            playerGamesWon: 15,
            opponentGamesWon: 12,
            playerGameWinPercentage: 55.6,
            playerSetsWon: 2,
            opponentSetsWon: 1,
            longestGamePoints: 14,
            tiebreaksPlayed: 0,
            deuceGames: 8,
            goldenPointsPlayed: 3,
            averagePointsPerGame: 6.6,
            averageGamesPerSet: 9.0,
            matchEfficiency: 0.537
        )
    )
    
    NavigationView {
        MatchDetailView(match: sampleMatch)
    }
}