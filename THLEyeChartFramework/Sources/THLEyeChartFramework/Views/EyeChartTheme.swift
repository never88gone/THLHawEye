import SwiftUI
import UIKit

enum EyeChartTheme {
    private static func uiColor(hex: UInt32, alpha: CGFloat = 1.0) -> UIColor {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: alpha)
    }

    private static func dynamic(
        lightHex: UInt32,
        darkHex: UInt32,
        lightAlpha: CGFloat = 1.0,
        darkAlpha: CGFloat = 1.0
    ) -> Color {
        Color(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .light
                ? uiColor(hex: lightHex, alpha: lightAlpha)
                : uiColor(hex: darkHex, alpha: darkAlpha)
        })
    }

    // 与糖葫芦Haw (TVColors) 完全统一的黑曜石红暗色 / 月耀云银浅色系统
    static let primary = dynamic(lightHex: 0xE30B1E, darkHex: 0xF50F23)
    static let accent = primary
    static let primaryHover = dynamic(lightHex: 0xF50F23, darkHex: 0xFF3647)
    static let inactiveRed = dynamic(lightHex: 0xB80616, darkHex: 0xC9081A)
    static let accentWarm = dynamic(lightHex: 0xD99B00, darkHex: 0xFFC028)

    static let background = dynamic(lightHex: 0xDDE0E6, darkHex: 0x0B0B0D)
    static let bgGradTopLeading = dynamic(lightHex: 0xE2E5EB, darkHex: 0x0B0B0D)
    static let bgGradCenter = dynamic(lightHex: 0xDCDFE6, darkHex: 0x0E0E12)
    static let bgGradBottomTrailing = dynamic(lightHex: 0xD2D6DF, darkHex: 0x111115)

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [bgGradTopLeading, bgGradCenter, bgGradBottomTrailing],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var prominentGradient: LinearGradient {
        LinearGradient(
            colors: [primary, inactiveRed],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let surfaceElevated = dynamic(lightHex: 0xFFFFFF, darkHex: 0x131316)
    static let surfaceCard = dynamic(lightHex: 0xFFFFFF, darkHex: 0x1B1B1F)
    static let surfaceFocused = dynamic(lightHex: 0xE6E9F0, darkHex: 0x222227)
    static let surfaceLight = dynamic(lightHex: 0xD5D9E2, darkHex: 0x2B2B31)
    static let sidebarBackground = dynamic(lightHex: 0xFFFFFF, darkHex: 0x131316)

    static let borderSubtle = dynamic(lightHex: 0xCED2DC, darkHex: 0xFFFFFF, lightAlpha: 1.0, darkAlpha: 0.08)
    static let borderMedium = dynamic(lightHex: 0xB4BAC6, darkHex: 0x2E2E34)
    static let focusedBorderColor = dynamic(lightHex: 0xE30B1E, darkHex: 0xF50F23)
    static let focusedShadowColor = dynamic(lightHex: 0xE30B1E, darkHex: 0xF50F23, lightAlpha: 0.28, darkAlpha: 0.45)

    static let textPrimary = dynamic(lightHex: 0x121215, darkHex: 0xF5F5F7)
    static let textSecondary = dynamic(lightHex: 0x474A54, darkHex: 0xA1A1AA)
    static let textMuted = dynamic(lightHex: 0x6E7380, darkHex: 0x6B6B73)

    static let chartPaper = Color(red: 0.97, green: 0.98, blue: 0.99)
    static let chartInk = Color(red: 0.06, green: 0.07, blue: 0.09)

    static func badgeColor(named name: String) -> Color {
        switch name {
        case "emerald": return Color(red: 0.0, green: 0.78, blue: 0.33)
        case "teal": return Color(red: 0.16, green: 0.47, blue: 1.0)
        case "amber": return accentWarm
        case "orange": return Color(red: 1.0, green: 0.59, blue: 0.0)
        case "crimson": return primary
        default: return primary
        }
    }
}

struct EyeChartCardButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 16
    var isSelected: Bool = false
    var focusedScale: CGFloat = 1.04

    func makeBody(configuration: Configuration) -> some View {
        EyeChartCardBody(
            configuration: configuration,
            cornerRadius: cornerRadius,
            isSelected: isSelected,
            focusedScale: focusedScale
        )
    }

    private struct EyeChartCardBody: View {
        @Environment(\.isFocused) private var isFocused
        let configuration: Configuration
        let cornerRadius: CGFloat
        let isSelected: Bool
        let focusedScale: CGFloat

        var body: some View {
            configuration.label
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            isFocused
                            ? EyeChartTheme.surfaceFocused
                            : (isSelected ? EyeChartTheme.primary.opacity(0.16) : EyeChartTheme.surfaceCard)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            isFocused
                            ? EyeChartTheme.focusedBorderColor
                            : (isSelected ? EyeChartTheme.primary.opacity(0.55) : EyeChartTheme.borderSubtle),
                            lineWidth: isFocused ? 3.5 : 1.2
                        )
                )
                .scaleEffect(configuration.isPressed ? 0.98 : (isFocused ? focusedScale : 1.0))
                .shadow(
                    color: isFocused ? EyeChartTheme.focusedShadowColor : .clear,
                    radius: 14,
                    y: 6
                )
                .animation(.spring(response: 0.25, dampingFraction: 0.8), value: isFocused)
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
                .foregroundStyle(.white)
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(EyeChartTheme.prominentGradient)
                        .brightness(isFocused ? 0.08 : 0)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(Color.white.opacity(isFocused ? 0.92 : 0.18), lineWidth: isFocused ? 3 : 1)
                )
                .scaleEffect(configuration.isPressed ? 0.97 : (isFocused ? 1.05 : 1.0))
                .shadow(
                    color: isFocused ? EyeChartTheme.focusedShadowColor : EyeChartTheme.primary.opacity(0.28),
                    radius: isFocused ? 16 : 8,
                    y: 5
                )
                .animation(.spring(response: 0.25, dampingFraction: 0.8), value: isFocused)
                .animation(.easeOut(duration: 0.10), value: configuration.isPressed)
        }
    }
}
