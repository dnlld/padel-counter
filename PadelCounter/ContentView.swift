import SwiftUI

// MARK: - Nike-Inspired Theme
struct AppTheme {
    struct Colors {
        // Nike-inspired color palette
        static let primary = Color.black
        static let accent = Color.orange
        static let background = Color.white
        static let secondaryText = Color.gray
        
        // Player colors - bold and contrasting
        static let playerColor = Color.black
        static let opponentColor = Color.red
        
        // Background colors
        static var backgroundPrimary: Color {
            Color.white
        }
        
        static var backgroundSecondary: Color {
            Color(red: 0.97, green: 0.97, blue: 0.97)
        }
    }
    
    struct Typography {
        // Nike-style bold, impact typography
        static func heroTitle() -> Font {
            .system(size: 48, weight: .black, design: .default)
        }
        
        static func title() -> Font {
            .system(size: 32, weight: .heavy, design: .default)
        }
        
        static func headline() -> Font {
            .system(size: 20, weight: .bold, design: .default)
        }
        
        static func headlineCompact() -> Font {
            .system(size: 20, weight: .bold, design: .default)
        }
        
        static func body() -> Font {
            .system(size: 16, weight: .medium, design: .default)
        }
        
        static func caption() -> Font {
            .system(size: 12, weight: .regular, design: .default)
        }
        
        static func scoreDisplay() -> Font {
            .system(size: 72, weight: .black, design: .default)
        }
    }
    
    struct Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
        static let titleSpacing: CGFloat = -2  // Very tight spacing for title lines
    }
}

// MARK: - Accessibility Helpers
extension View {
    func accessibilityScoreButton(for player: String, currentScore: String) -> some View {
        self.accessibilityLabel("\(player) score button")
            .accessibilityHint("Tap to add a point for \(player). Current score: \(currentScore)")
            .accessibilityAddTraits(.isButton)
    }
    
    func accessibilityScore(_ score: String, for player: String) -> some View {
        self.accessibilityLabel("\(player) score: \(score)")
            .accessibilityAddTraits(.isStaticText)
    }
    
    func compactLineSpacing() -> some View {
        self.lineSpacing(-8)
    }
}

// MARK: - Nike-Inspired Button Styles
struct NikePrimaryButtonStyle: ButtonStyle {
    let isEnabled: Bool
    
    init(isEnabled: Bool = true) {
        self.isEnabled = isEnabled
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                Rectangle()
                    .fill(isEnabled ? AppTheme.Colors.primary : Color.gray)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct NikeSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(AppTheme.Colors.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                Rectangle()
                    .stroke(AppTheme.Colors.primary, lineWidth: 2)
                    .background(Color.clear)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct ContentView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Nike-style minimal header
                VStack(spacing: AppTheme.Spacing.xl) {
                    Spacer()
                        .frame(height: AppTheme.Spacing.xxl)
                    
                    // Bold, impact title - Nike style
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.titleSpacing) {
                        HStack {
                            Text("PADEL")
                                .font(AppTheme.Typography.heroTitle())
                                .foregroundColor(AppTheme.Colors.primary)
                                .tracking(2)
                                .compactLineSpacing()
                            Spacer()
                        }
                        
                        HStack {
                            Text("COUNTER")
                                .font(AppTheme.Typography.heroTitle())
                                .foregroundColor(AppTheme.Colors.primary)
                                .tracking(2)
                                .compactLineSpacing()
                            Spacer()
                        }
                        
                        Rectangle()
                            .fill(AppTheme.Colors.accent)
                            .frame(width: 60, height: 4)
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.bottom, AppTheme.Spacing.lg)
                    
                    // Minimal tagline
                    HStack {
                        Text("Track. Score. Win.")
                            .font(AppTheme.Typography.body())
                            .foregroundColor(AppTheme.Colors.secondaryText)
                            .tracking(1)
                        Spacer()
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                }
                
                Spacer()
                
                // Clean, minimal action buttons - Nike style
                VStack(spacing: AppTheme.Spacing.lg) {
                    NavigationLink(destination: NewMatchView()) {
                        HStack {
                            Text("START NEW MATCH")
                                .font(AppTheme.Typography.headline())
                                .tracking(1)
                            Spacer()
                            Image(systemName: "arrow.right")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                    }
                    .buttonStyle(NikePrimaryButtonStyle())
                    .accessibilityLabel("Start new match")
                    .accessibilityHint("Navigate to create a new padel match")
                    
                    Button(action: {
                        print("Join Match tapped")
                    }) {
                        HStack {
                            Text("JOIN MATCH")
                                .font(AppTheme.Typography.headline())
                                .tracking(1)
                            Spacer()
                            Image(systemName: "qrcode")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                    }
                    .buttonStyle(NikeSecondaryButtonStyle())
                    .accessibilityLabel("Join match")
                    .accessibilityHint("Join an existing match using QR code")
                    
                    NavigationLink(destination: MatchHistoryView()) {
                        HStack {
                            Text("HISTORY")
                                .font(AppTheme.Typography.headline())
                                .tracking(1)
                            Spacer()
                            Image(systemName: "clock")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                    }
                    .buttonStyle(NikeSecondaryButtonStyle())
                    .accessibilityLabel("Match history")
                    .accessibilityHint("View previous matches and statistics")
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                
                Spacer()
                    .frame(height: AppTheme.Spacing.xxl)
            }
            .background(AppTheme.Colors.backgroundPrimary)
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .interactiveDismissDisabled(false)
    }
}


#Preview {
    ContentView()
}