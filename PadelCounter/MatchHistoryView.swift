import SwiftUI

struct MatchHistoryView: View {
    @StateObject private var historyManager = MatchHistoryManager()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        VStack(spacing: 0) {
            // Nike-style header
            VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                Spacer()
                    .frame(height: AppTheme.Spacing.xl)
                
                HStack {
                    Text("MATCH")
                        .font(AppTheme.Typography.title())
                        .foregroundColor(AppTheme.Colors.primary)
                        .tracking(2)
                    Spacer()
                }
                
                HStack {
                    Text("HISTORY")
                        .font(AppTheme.Typography.title())
                        .foregroundColor(AppTheme.Colors.primary)
                        .tracking(2)
                    Spacer()
                }
                
                Rectangle()
                    .fill(AppTheme.Colors.accent)
                    .frame(width: 60, height: 3)
                
                // Quick stats summary
                if !historyManager.matches.isEmpty {
                    let stats = historyManager.getPlayerStats()
                    
                    HStack(spacing: AppTheme.Spacing.xl) {
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                            Text("MATCHES")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                                .tracking(1)
                            Text("\(stats.totalMatches)")
                                .font(AppTheme.Typography.headline())
                                .foregroundColor(AppTheme.Colors.primary)
                        }
                        
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                            Text("WIN RATE")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                                .tracking(1)
                            Text(String(format: "%.0f%%", stats.winPercentage))
                                .font(AppTheme.Typography.headline())
                                .foregroundColor(AppTheme.Colors.primary)
                        }
                        
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                            Text("PLAYTIME")
                                .font(AppTheme.Typography.caption())
                                .foregroundColor(AppTheme.Colors.secondaryText)
                                .tracking(1)
                            Text(stats.formattedTotalPlayTime)
                                .font(AppTheme.Typography.headline())
                                .foregroundColor(AppTheme.Colors.primary)
                        }
                        
                        Spacer()
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
            
            // Match list
            if historyManager.matches.isEmpty {
                // Empty state
                Spacer()
                
                VStack(spacing: AppTheme.Spacing.lg) {
                    Image(systemName: "clock")
                        .font(.system(size: 64, weight: .ultraLight))
                        .foregroundColor(AppTheme.Colors.secondaryText)
                    
                    Text("NO MATCHES YET")
                        .font(AppTheme.Typography.headline())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .tracking(1)
                    
                    Text("Your completed matches will appear here")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
            } else {
                // Match list
                ScrollView {
                    LazyVStack(spacing: AppTheme.Spacing.md) {
                        ForEach(historyManager.matches) { match in
                            NavigationLink(destination: MatchDetailView(match: match)) {
                                MatchHistoryRow(match: match)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.bottom, AppTheme.Spacing.xxl)
                }
            }
            
            // Back button
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                HStack {
                    Text("BACK")
                        .font(AppTheme.Typography.headline())
                        .tracking(1)
                    Spacer()
                    Image(systemName: "arrow.left")
                        .font(.system(size: 18, weight: .bold))
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
            }
            .buttonStyle(NikeSecondaryButtonStyle())
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(AppTheme.Colors.backgroundPrimary)
        .navigationTitle("Match History")
        .navigationBarTitleDisplayMode(.large)
        .navigationBarHidden(true)
    }
}

struct MatchHistoryRow: View {
    let match: MatchHistory
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: AppTheme.Spacing.md) {
                // Match info
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    Text(match.players.matchName.uppercased())
                        .font(AppTheme.Typography.headline())
                        .foregroundColor(AppTheme.Colors.primary)
                        .tracking(1)
                        .lineLimit(1)
                    
                    Text("vs \(match.players.opponent)".uppercased())
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .tracking(1)
                    
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Text(match.startTime.formatted(date: .abbreviated, time: .omitted))
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                        
                        Text("•")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                        
                        Text(match.formattedDuration)
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                    }
                }
                
                Spacer()
                
                // Score and result
                VStack(alignment: .trailing, spacing: AppTheme.Spacing.xs) {
                    Text(match.scoreDisplay)
                        .font(AppTheme.Typography.title())
                        .foregroundColor(AppTheme.Colors.primary)
                    
                    Text(match.winner == "You" ? "WON" : match.winner == "Draw" ? "DRAW" : "LOST")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(
                            match.winner == "You" ? AppTheme.Colors.accent :
                            match.winner == "Draw" ? AppTheme.Colors.secondaryText : 
                            AppTheme.Colors.opponentColor
                        )
                        .tracking(1)
                }
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(AppTheme.Colors.secondaryText)
            }
            .padding(.vertical, AppTheme.Spacing.lg)
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            // Divider
            Rectangle()
                .fill(AppTheme.Colors.secondaryText.opacity(0.2))
                .frame(height: 1)
                .padding(.horizontal, AppTheme.Spacing.lg)
        }
        .background(AppTheme.Colors.backgroundPrimary)
        .accessibilityLabel("Match: \(match.players.matchName) vs \(match.players.opponent)")
        .accessibilityValue("Score: \(match.scoreDisplay), Result: \(match.winner == "You" ? "Won" : match.winner == "Draw" ? "Draw" : "Lost")")
        .accessibilityHint("Tap to view match details")
    }
}

#Preview {
    NavigationView {
        MatchHistoryView()
    }
}