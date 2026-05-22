import SwiftUI

enum AppTheme {
    enum Colors {
        static let background = Color(red: 0.972, green: 0.965, blue: 0.952)
        static let panel = Color(red: 0.958, green: 0.947, blue: 0.928)
        static let panelSecondary = Color(red: 0.925, green: 0.914, blue: 0.894)
        static let accent = Color(red: 0.51, green: 0.55, blue: 0.51)
        static let textPrimary = Color(red: 0.17, green: 0.16, blue: 0.15)
        static let textSecondary = Color(red: 0.50, green: 0.47, blue: 0.44)
        static let border = Color(red: 0.84, green: 0.81, blue: 0.77)
        static let marker = Color(red: 0.22, green: 0.21, blue: 0.20)
        static let line = Color(red: 0.76, green: 0.73, blue: 0.69)
        static let mapVeil = Color(red: 0.95, green: 0.93, blue: 0.89)
    }

    enum Metrics {
        static let cornerRadius: CGFloat = 22
        static let panelPadding: CGFloat = 16
        static let sectionSpacing: CGFloat = 20
    }
}
