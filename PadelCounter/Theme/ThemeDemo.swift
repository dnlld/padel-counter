import SwiftUI

// MARK: - Theme Demo View
// This demonstrates how easy it is to change themes

struct ThemeDemo: View {
    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Text("Theme Demo")
                .font(AppTheme.Typography.title())
                .foregroundColor(AppTheme.Colors.primary)
            
            Text("Current CTA Color: \(ThemeConfiguration.currentCTAColor)")
                .font(AppTheme.Typography.body())
                .foregroundColor(AppTheme.Colors.secondaryText)
            
            // Sample buttons showing current theme
            Button("Primary CTA Button") {}
                .buttonStyle(NikePrimaryButtonStyle())
            
            Button("Secondary Button") {}
                .buttonStyle(NikeSecondaryButtonStyle())
            
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                Text("Sample Card")
                    .font(AppTheme.Typography.headline())
                
                Text("This card uses the current theme styling")
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.secondaryText)
            }
            .padding(AppTheme.Spacing.md)
            .cardStyle()
            
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text("🎨 To change CTA color:")
                    .font(AppTheme.Typography.caption())
                    .fontWeight(.semibold)
                
                Text("1. Open ThemeConfiguration.swift")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.secondaryText)
                
                Text("2. Change currentCTAColor to .blue or .green")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.secondaryText)
                
                Text("3. All buttons update instantly!")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.accent)
                    .fontWeight(.semibold)
            }
            .padding(AppTheme.Spacing.sm)
            .background(AppTheme.Colors.backgroundSecondary)
            .cornerRadius(8)
            
            Spacer()
        }
        .padding(AppTheme.Spacing.lg)
        .background(AppTheme.Colors.backgroundPrimary)
        .navigationTitle("Theme Demo")
    }
}

#Preview {
    NavigationView {
        ThemeDemo()
    }
}