import SwiftUI

struct MatchHistoryView: View {
    @StateObject private var historyManager = MatchHistoryManager()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        VStack(spacing: 0) {
            // Nike-style header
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
                    Text("HISTORY")
                        .font(AppTheme.Typography.title())
                        .foregroundColor(AppTheme.Colors.primary)
                        .tracking(2)
                        .compactLineSpacing()
                    Spacer()
                }
                
                Rectangle()
                    .fill(AppTheme.Colors.accent)
                    .frame(width: 60, height: 3)
                    .padding(.bottom, AppTheme.Spacing.xxl)
                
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
            .padding(.bottom, AppTheme.Spacing.lg)
            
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
                            MatchHistoryRowWithNavigation(match: match)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, AppTheme.Spacing.xxl)
                }
                .simultaneousGesture(
                    DragGesture()
                        .onChanged { value in
                            if value.startLocation.x < 20 && value.translation.width > 50 {
                                presentationMode.wrappedValue.dismiss()
                            }
                        }
                )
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

struct MatchHistoryRowWithNavigation: View {
    let match: MatchHistory
    @State private var isNavigating = false
    @State private var isDragging = false
    @State private var tapStartTime: Date?
    
    var body: some View {
        Button(action: {
            // Only navigate if we're not dragging and the tap was quick
            if !isDragging {
                if let startTime = tapStartTime {
                    let tapDuration = Date().timeIntervalSince(startTime)
                    if tapDuration < 0.3 { // Quick tap
                        isNavigating = true
                    }
                } else {
                    isNavigating = true
                }
            }
        }) {
            MatchHistoryRow(match: match)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 5)
                .onChanged { _ in
                    isDragging = true
                }
                .onEnded { _ in
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        isDragging = false
                    }
                }
        )
        .onLongPressGesture(minimumDuration: 0, maximumDistance: 5, pressing: { pressing in
            if pressing {
                tapStartTime = Date()
            } else {
                tapStartTime = nil
            }
        }, perform: {})
        .background(
            NavigationLink(
                destination: MatchDetailView(match: match),
                isActive: $isNavigating
            ) {
                EmptyView()
            }
            .hidden()
        )
    }
}

struct MatchHistoryRow: View {
    let match: MatchHistory
    
    var body: some View {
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
        .padding(AppTheme.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.1))
        )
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