import SwiftUI

// MARK: - Easy Theme Configuration
// This is where you can quickly change your app's appearance

struct ThemeConfiguration {
    
    // MARK: - Easy CTA Color Changes
    // 🎨 Change this to instantly update all CTA buttons throughout your app!
    enum CTAColor {
        case black      // Current Nike style
        case blue       // Modern blue
        case green      // Fresh green  
        case red        // Bold red
        case purple     // Creative purple
        case orange     // Energetic orange
        case custom(Color) // Your own color
        
        var color: Color {
            switch self {
            case .black:
                return Color.black
            case .blue:
                return Color.blue
            case .green:
                return Color.green
            case .red:
                return Color.red
            case .purple:
                return Color.purple
            case .orange:
                return Color.orange
            case .custom(let color):
                return color
            }
        }
    }
    
    // 🚀 CHANGE THIS LINE to instantly change your CTA color!
    static let currentCTAColor: CTAColor = .black
    
    // MARK: - Theme Styles
    enum AppStyle {
        case nike       // Sharp, minimal, bold
        case modern     // Rounded, colorful
        case sport      // High contrast
        case minimal    // Clean, lots of space
    }
    
    // Change this to switch overall app style
    static let currentStyle: AppStyle = .nike
    
    // MARK: - Computed Properties
    static var buttonCornerRadius: CGFloat {
        switch currentStyle {
        case .nike: return 0      // Sharp Nike style
        case .modern: return 12   // Rounded modern
        case .sport: return 8     // Slightly rounded
        case .minimal: return 16  // Very rounded
        }
    }
    
    static var cardCornerRadius: CGFloat {
        switch currentStyle {
        case .nike: return 0      // Sharp minimal
        case .modern: return 16   // Well rounded
        case .sport: return 12    // Moderately rounded  
        case .minimal: return 20  // Very soft
        }
    }
}

// MARK: - Usage Instructions
/*
 🎨 HOW TO QUICKLY CHANGE YOUR APP'S COLORS:
 
 1. CHANGE CTA COLOR:
    Change `currentCTAColor` above to:
    - .blue for blue buttons
    - .green for green buttons
    - .red for red buttons
    - .custom(Color.pink) for any custom color
 
 2. CHANGE OVERALL STYLE:
    Change `currentStyle` to:
    - .modern for rounded corners and colorful design
    - .sport for high-contrast athletic look
    - .minimal for ultra-clean design
 
 3. EXAMPLES:
    // For a blue modern theme:
    static let currentCTAColor: CTAColor = .blue
    static let currentStyle: AppStyle = .modern
    
    // For a green sport theme:
    static let currentCTAColor: CTAColor = .green
    static let currentStyle: AppStyle = .sport
 
 All your buttons, cards, and UI elements will update automatically!
 */
