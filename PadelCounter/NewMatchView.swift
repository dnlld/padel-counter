import SwiftUI

struct NewMatchView: View {
    @State private var gameName = ""
    @State private var opponentName = ""
    @Environment(\.presentationMode) var presentationMode
    @FocusState private var gameNameFocused: Bool
    @FocusState private var opponentNameFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Nike-style bold header
            VStack(alignment: .leading, spacing: AppTheme.Spacing.titleSpacing) {
                Spacer()
                    .frame(height: AppTheme.Spacing.xl)
                
                HStack {
                    Text("NEW")
                        .font(AppTheme.Typography.title())
                        .foregroundColor(AppTheme.Colors.primary)
                        .tracking(2)
                        .compactLineSpacing()
                    Spacer()
                }
                
                HStack {
                    Text("MATCH")
                        .font(AppTheme.Typography.title())
                        .foregroundColor(AppTheme.Colors.primary)
                        .tracking(2)
                        .compactLineSpacing()
                    Spacer()
                }
                
                Rectangle()
                    .fill(AppTheme.Colors.accent)
                    .frame(width: 50, height: 3)
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl + AppTheme.Spacing.lg)
            
            // Clean, minimal form - Nike style
            VStack(spacing: AppTheme.Spacing.xl) {
                // Match Name Input
                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    HStack {
                        Text("MATCH NAME")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(1)
                        Spacer()
                    }
                    
                    TextField("Enter match name", text: $gameName)
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.primary)
                        .focused($gameNameFocused)
                        .submitLabel(.next)
                        .onSubmit {
                            opponentNameFocused = true
                        }
                        .accessibilityLabel("Match name")
                        .accessibilityHint("Enter a name for your match")
                        .padding(.vertical, AppTheme.Spacing.md)
                        .padding(.horizontal, AppTheme.Spacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(AppTheme.Colors.backgroundSecondary)
                                .onTapGesture {
                                    gameNameFocused = true
                                }
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(gameNameFocused ? AppTheme.Colors.primary : Color.clear, lineWidth: 2)
                        )
                    
                }
                
                // Opponent Name Input
                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    HStack {
                        Text("OPPONENT")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(1)
                        Spacer()
                    }
                    
                    TextField("Enter opponent name", text: $opponentName)
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.primary)
                        .focused($opponentNameFocused)
                        .submitLabel(.done)
                        .accessibilityLabel("Opponent name")
                        .accessibilityHint("Enter your opponent's name")
                        .padding(.vertical, AppTheme.Spacing.md)
                        .padding(.horizontal, AppTheme.Spacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(AppTheme.Colors.backgroundSecondary)
                                .onTapGesture {
                                    opponentNameFocused = true
                                }
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(opponentNameFocused ? AppTheme.Colors.primary : Color.clear, lineWidth: 2)
                        )
                    
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            Spacer()
            
            // Action buttons - Nike style
            VStack(spacing: AppTheme.Spacing.md) {
                NavigationLink(destination: MatchView(gameName: gameName, opponentName: opponentName)) {
                    HStack {
                        Text("START MATCH")
                            .font(AppTheme.Typography.headline())
                            .tracking(1)
                        Spacer()
                        Image(systemName: "arrow.right")
                            .font(.system(size: 18, weight: .bold))
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                }
                .disabled(!canStartMatch)
                .buttonStyle(NikePrimaryButtonStyle(isEnabled: canStartMatch))
                .accessibilityLabel("Start match")
                .accessibilityHint(canStartMatch ? "Start the match with the entered details" : "Enter both match name and opponent name to start")
                
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Text("CANCEL")
                            .font(AppTheme.Typography.headline())
                            .tracking(1)
                        Spacer()
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                }
                .buttonStyle(NikeSecondaryButtonStyle())
                .accessibilityLabel("Cancel")
                .accessibilityHint("Cancel match creation and return to home screen")
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(AppTheme.Colors.backgroundPrimary)
        .navigationTitle("New Match")
        .navigationBarTitleDisplayMode(.large)
        .onTapGesture {
            gameNameFocused = false
            opponentNameFocused = false
        }
    }
    
    private var canStartMatch: Bool {
        !gameName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !opponentName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

#Preview {
    NewMatchView()
}