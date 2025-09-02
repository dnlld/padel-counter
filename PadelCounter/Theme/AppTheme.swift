import SwiftUI
import UIKit

// MARK: - Comprehensive App Theme System
// This extends your existing theme with professional best practices

struct AppTheme {
    
    // MARK: - Design Tokens (Base Values)
    struct Tokens {
        
        // MARK: - Colors (using Asset Catalog for dark mode support)
        struct Colors {
            // Custom brand colors from Asset Catalog
            static let primary = Color("Primary")
            static let secondary = Color("Secondary") 
            static let accent = Color("Accent")
            
            // System adaptive colors for automatic dark mode
            static let background = Color(.systemBackground)
            static let secondaryBackground = Color(.secondarySystemBackground)
            static let surface = Color(.tertiarySystemBackground)
            
            // Text colors that adapt to dark mode
            static let textPrimary = Color(.label)
            static let textSecondary = Color(.secondaryLabel)
            static let textTertiary = Color(.tertiaryLabel)
            
            // Status colors
            static let success = Color(.systemGreen)
            static let warning = Color(.systemOrange)
            static let error = Color(.systemRed)
            static let info = Color(.systemBlue)
        }
        
        // MARK: - Typography Scale
        struct Typography {
            static func heroTitle(_ weight: Font.Weight = .black) -> Font {
                Font.system(size: 48, weight: weight, design: .default)
            }
            
            static func title(_ weight: Font.Weight = .heavy) -> Font {
                Font.system(size: 32, weight: weight, design: .default)
            }
            
            static func headline(_ weight: Font.Weight = .bold) -> Font {
                Font.system(size: 20, weight: weight, design: .default)
            }
            
            static func headlineCompact(_ weight: Font.Weight = .bold) -> Font {
                Font.system(size: 20, weight: weight, design: .default)
            }
            
            static func body(_ weight: Font.Weight = .medium) -> Font {
                Font.system(size: 16, weight: weight, design: .default)
            }
            
            static func caption(_ weight: Font.Weight = .regular) -> Font {
                Font.system(size: 12, weight: weight, design: .default)
            }
            
            static func scoreDisplay(_ weight: Font.Weight = .black) -> Font {
                Font.system(size: 72, weight: weight, design: .default)
            }
        }
        
        // MARK: - Spacing System (8pt grid)
        struct Spacing {
            static let xs: CGFloat = 4
            static let sm: CGFloat = 8
            static let md: CGFloat = 16
            static let lg: CGFloat = 24
            static let xl: CGFloat = 32
            static let xxl: CGFloat = 48
            static let titleSpacing: CGFloat = -2
        }
        
        // MARK: - Corner Radius
        struct Radius {
            static let sm: CGFloat = 8
            static let md: CGFloat = 12
            static let lg: CGFloat = 16
        }
    }
    
    // MARK: - Public API (Backward Compatible)
    struct Colors {
        // Maintain existing API for backward compatibility
        static let primary = Color.black  // Will fallback to Asset Catalog when available
        static let accent = Color.orange
        static let background = Color.white
        static let secondaryText = Color.gray
        static let playerColor = Color.black
        static let opponentColor = Color.red
        
        // New adaptive colors for modern theming
        static var backgroundPrimary: Color {
            // Try Asset Catalog first, fallback to hardcoded
            if let _ = UIColor(named: "BackgroundPrimary") {
                return Color("BackgroundPrimary")
            }
            return Color(.systemBackground)
        }
        
        static var backgroundSecondary: Color {
            if let _ = UIColor(named: "BackgroundSecondary") {
                return Color("BackgroundSecondary") 
            }
            return Color(.secondarySystemBackground)
        }
        
        // Easy CTA color switching
        static var ctaPrimary: Color {
            return primary
        }
        
        static var ctaAccent: Color {
            return accent
        }
    }
    
    struct Typography {
        // Maintain existing API
        static func heroTitle() -> Font {
            Tokens.Typography.heroTitle()
        }
        
        static func title() -> Font {
            Tokens.Typography.title()
        }
        
        static func headline() -> Font {
            Tokens.Typography.headline()
        }
        
        static func headlineCompact() -> Font {
            Tokens.Typography.headlineCompact()
        }
        
        static func body() -> Font {
            Tokens.Typography.body()
        }
        
        static func caption() -> Font {
            Tokens.Typography.caption()
        }
        
        static func scoreDisplay() -> Font {
            Tokens.Typography.scoreDisplay()
        }
    }
    
    struct Spacing {
        // Maintain existing API
        static let xs = Tokens.Spacing.xs
        static let sm = Tokens.Spacing.sm
        static let md = Tokens.Spacing.md
        static let lg = Tokens.Spacing.lg
        static let xl = Tokens.Spacing.xl
        static let xxl = Tokens.Spacing.xxl
        static let titleSpacing = Tokens.Spacing.titleSpacing
    }
}

// MARK: - Enhanced View Modifiers
struct PrimaryButtonModifier: ViewModifier {
    let isEnabled: Bool
    
    init(isEnabled: Bool = true) {
        self.isEnabled = isEnabled
    }
    
    func body(content: Content) -> some View {
        content
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                Rectangle()
                    .fill(isEnabled ? AppTheme.Colors.ctaPrimary : Color.gray)
            )
    }
}

struct SecondaryButtonModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundColor(AppTheme.Colors.ctaPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                Rectangle()
                    .stroke(AppTheme.Colors.ctaPrimary, lineWidth: 2)
                    .background(Color.clear)
            )
    }
}

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(AppTheme.Colors.backgroundSecondary)
            .cornerRadius(AppTheme.Tokens.Radius.md)
    }
}

// MARK: - View Extensions
extension View {
    func primaryButtonStyle(isEnabled: Bool = true) -> some View {
        self.modifier(PrimaryButtonModifier(isEnabled: isEnabled))
    }
    
    func secondaryButtonStyle() -> some View {
        self.modifier(SecondaryButtonModifier())
    }
    
    func cardStyle() -> some View {
        self.modifier(CardModifier())
    }
    
    func compactLineSpacing() -> some View {
        self.lineSpacing(AppTheme.Spacing.titleSpacing)
    }
}

// MARK: - Accessibility Helpers (moved here from ContentView)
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
}