import SwiftUI

struct FrostedPanel<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(AppTheme.Metrics.panelPadding)
            .background(.ultraThinMaterial)
            .background(AppTheme.Colors.panel.opacity(0.76))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Metrics.cornerRadius)
                    .stroke(AppTheme.Colors.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Metrics.cornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.04), radius: 18, y: 8)
    }
}

struct GhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(AppTheme.Colors.textPrimary)
            .padding(.horizontal, 13)
            .padding(.vertical, 11)
            .background(AppTheme.Colors.panelSecondary.opacity(configuration.isPressed ? 0.72 : 0.42))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(AppTheme.Colors.border, lineWidth: 1))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
