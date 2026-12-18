import SwiftUI

enum EyeChartTheme {
    static let background = Color(red: 0.05, green: 0.07, blue: 0.11)
    static let surfaceElevated = Color(red: 0.10, green: 0.13, blue: 0.20)
    static let surfaceCard = Color(red: 0.13, green: 0.17, blue: 0.25)
    static let surfaceFocused = Color(red: 0.18, green: 0.24, blue: 0.36)
    static let borderSubtle = Color.white.opacity(0.12)
    static let accent = Color(red: 0.16, green: 0.72, blue: 0.68)
    static let accentWarm = Color(red: 0.96, green: 0.62, blue: 0.24)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.70)
    static let chartPaper = Color(red: 0.97, green: 0.98, blue: 0.99)
    static let chartInk = Color(red: 0.06, green: 0.07, blue: 0.09)

    static func badgeColor(named name: String) -> Color {
        switch name {
        case "emerald": return Color(red: 0.14, green: 0.78, blue: 0.56)
        case "teal": return accent
        case "amber": return Color(red: 0.96, green: 0.73, blue: 0.22)
        case "orange": return Color(red: 0.96, green: 0.50, blue: 0.22)
        case "crimson": return Color(red: 0.92, green: 0.30, blue: 0.36)
        default: return accent
        }
    }
}

struct EyeChartCardButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 18
    var isSelected: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        EyeChartCardBody(
            configuration: configuration,
            cornerRadius: cornerRadius,
            isSelected: isSelected
        )
    }

    private struct EyeChartCardBody: View {
        @Environment(\.isFocused) private var isFocused
        let configuration: Configuration
        let cornerRadius: CGFloat
        let isSelected: Bool

        var body: some View {
            configuration.label
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            isFocused
                            ? EyeChartTheme.surfaceFocused
                            : (isSelected ? EyeChartTheme.accent.opacity(0.18) : EyeChartTheme.surfaceCard)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            isFocused
                            ? EyeChartTheme.accent
                            : (isSelected ? EyeChartTheme.accent.opacity(0.65) : EyeChartTheme.borderSubtle),
                            lineWidth: isFocused ? 3 : 1.5
                        )
                )
                .scaleEffect(configuration.isPressed ? 0.97 : (isFocused ? 1.03 : 1.0))
                .shadow(
                    color: isFocused ? EyeChartTheme.accent.opacity(0.32) : .clear,
                    radius: 14,
                    y: 6
                )
                .animation(.easeOut(duration: 0.16), value: isFocused)
                .animation(.easeOut(duration: 0.10), value: configuration.isPressed)
        }
    }
}

struct EyeChartPrimaryButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 16

    func makeBody(configuration: Configuration) -> some View {
        PrimaryBody(configuration: configuration, cornerRadius: cornerRadius)
    }

    private struct PrimaryBody: View {
        @Environment(\.isFocused) private var isFocused
        let configuration: Configuration
        let cornerRadius: CGFloat

        var body: some View {
            configuration.label
                .foregroundStyle(.black)
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(isFocused ? Color(red: 0.24, green: 0.86, blue: 0.80) : EyeChartTheme.accent)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(Color.white.opacity(isFocused ? 0.92 : 0), lineWidth: 3)
                )
                .scaleEffect(configuration.isPressed ? 0.97 : (isFocused ? 1.04 : 1.0))
                .shadow(
                    color: isFocused ? EyeChartTheme.accent.opacity(0.45) : .clear,
                    radius: 16,
                    y: 6
                )
                .animation(.easeOut(duration: 0.16), value: isFocused)
                .animation(.easeOut(duration: 0.10), value: configuration.isPressed)
        }
    }
}
