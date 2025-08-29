import SwiftUI

struct TopNavigationBar: View {
    let title: String
    let subtitle: String?
    let onBack: () -> Void
    
    init(title: String, subtitle: String? = nil, onBack: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.onBack = onBack
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
            Spacer()
                .frame(height: AppTheme.Spacing.sm)
            
            // Back button
            HStack {
                Button(action: onBack) {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppTheme.Colors.primary)
                        Text("BACK")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.primary)
                            .tracking(1)
                    }
                }
                Spacer()
            }
            .padding(.bottom, AppTheme.Spacing.sm)
            
            // Title
            HStack {
                Text(title.uppercased())
                    .font(AppTheme.Typography.headline())
                    .foregroundColor(AppTheme.Colors.primary)
                    .tracking(1)
                Spacer()
            }
            
            // Subtitle (optional)
            if let subtitle = subtitle {
                HStack {
                    Text(subtitle.uppercased())
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .tracking(1)
                    Spacer()
                }
            }
            
            // Accent line
            Rectangle()
                .fill(AppTheme.Colors.accent)
                .frame(width: 40, height: 2)
        }
        .padding(.horizontal, AppTheme.Spacing.lg)
        .padding(.bottom, AppTheme.Spacing.lg)
        .background(AppTheme.Colors.backgroundPrimary)
    }
}

#Preview {
    TopNavigationBar(title: "Match Details", subtitle: "Friday Evening vs John Doe") {
        print("Back tapped")
    }
}