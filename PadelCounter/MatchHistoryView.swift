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
                            MatchHistoryRowWithNavigation(match: match, historyManager: historyManager)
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
    let historyManager: MatchHistoryManager
    @State private var isNavigating = false
    @State private var isDragging = false
    @State private var tapStartTime: Date?
    @State private var showingDeleteAlert = false
    @State private var showingRenameAlert = false
    @State private var newMatchName = ""
    
    var body: some View {
        MatchHistoryRow(match: match)
            .onTapGesture {
                // Only navigate if we're not dragging and no long press is happening
                if !isDragging && !showingDeleteAlert {
                    isNavigating = true
                }
            }
            .onLongPressGesture(minimumDuration: 0.6, maximumDistance: 10) {
                // Long press action - show delete options
                isDragging = true // Prevent navigation
                
                // Add haptic feedback
                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                impactFeedback.impactOccurred()
                
                showingDeleteAlert = true
            }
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
        .background(
            NavigationLink(
                destination: MatchDetailView(match: match),
                isActive: $isNavigating
            ) {
                EmptyView()
            }
            .hidden()
        )
        .actionSheet(isPresented: $showingDeleteAlert) {
            ActionSheet(
                title: Text("Match Options"),
                message: Text("Choose an action for this match"),
                buttons: [
                    .default(Text("Rename")) {
                        showRenameAlert()
                    },
                    .destructive(Text("Delete")) {
                        confirmDeleteMatch()
                    },
                    .cancel {
                        // Reset dragging state after a delay to allow normal taps
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            isDragging = false
                        }
                    }
                ]
            )
        }
        .alert("Rename Match", isPresented: $showingRenameAlert) {
            TextField("Match name", text: $newMatchName)
            Button("Cancel", role: .cancel) {
                resetState()
            }
            Button("Rename") {
                renameMatch()
            }
            .disabled(newMatchName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        } message: {
            Text("Enter a new name for this match")
        }
    }
    
    private func showRenameAlert() {
        newMatchName = match.players.matchName
        showingRenameAlert = true
    }
    
    private func confirmDeleteMatch() {
        // Show a second confirmation for delete
        showingDeleteAlert = false
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let alert = UIAlertController(
                title: "Delete Match",
                message: "Are you sure you want to delete this match? This action cannot be undone.",
                preferredStyle: .alert
            )
            
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
                self.resetState()
            })
            
            alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
                self.deleteMatch()
            })
            
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootViewController = windowScene.windows.first?.rootViewController {
                rootViewController.present(alert, animated: true)
            }
        }
    }
    
    private func deleteMatch() {
        // Add haptic feedback for delete action
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.success)
        
        // Delete the match
        historyManager.deleteMatch(match)
        
        // Reset state
        resetState()
    }
    
    private func renameMatch() {
        let trimmedName = newMatchName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        // Add haptic feedback for rename action
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.success)
        
        // Rename the match
        historyManager.renameMatch(match, newName: trimmedName)
        
        // Reset state
        resetState()
    }
    
    private func resetState() {
        isDragging = false
        newMatchName = ""
        showingRenameAlert = false
        showingDeleteAlert = false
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