import SwiftUI

public struct EyeChartRootView: View {
    public enum MainTab: String, CaseIterable, Identifiable {
        case testing = "testing"
        case calibration = "calibration"
        case history = "history"
        case settings = "settings"

        public var id: String { rawValue }

        var title: String {
            switch self {
            case .testing: return EyeChartL10n.tr("tab.testing")
            case .calibration: return EyeChartL10n.tr("tab.calibration")
            case .history: return EyeChartL10n.tr("tab.history")
            case .settings: return EyeChartL10n.tr("tab.settings")
            }
        }

        var iconName: String {
            switch self {
            case .testing: return "eye.fill"
            case .calibration: return "ruler.fill"
            case .history: return "clock.arrow.circlepath"
            case .settings: return "gearshape.fill"
            }
        }
    }

    @ObservedObject private var store = EyeChartStore.shared
    @State private var selectedTab: MainTab = .testing
    @FocusState private var focusedNavTab: MainTab?
    @State private var isSidebarExpanded: Bool = false
    @State private var contentFocusTrigger: Int = 0

    private let sidebarWidth: CGFloat = 248
    private let sidebarLeadingInset: CGFloat = 24

    public init() {}

    private var shouldPushDetailContent: Bool {
        isSidebarExpanded && selectedTab != .testing
    }

    public var body: some View {
        ZStack(alignment: .leading) {
            Group {
                switch selectedTab {
                case .testing:
                    EyeChartTestingView(
                        store: store,
                        focusTrigger: contentFocusTrigger,
                        onRequestFocusSidebar: { openSidebar() }
                    )
                case .calibration:
                    EyeChartCalibrationView(
                        store: store,
                        focusTrigger: contentFocusTrigger,
                        onRequestFocusSidebar: { openSidebar() }
                    )
                case .history:
                    EyeChartHistoryView(
                        store: store,
                        onRequestFocusSidebar: { openSidebar() }
                    )
                case .settings:
                    EyeChartSettingsView(
                        focusTrigger: contentFocusTrigger,
                        onRequestFocusSidebar: { openSidebar() }
                    )
                }
            }
            .padding(.top, selectedTab == .testing ? 0 : 56)
            .padding(.leading, shouldPushDetailContent ? (sidebarWidth + sidebarLeadingInset + 8) : 0)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                if selectedTab == .testing {
                    EyeChartTheme.chartPaper.ignoresSafeArea()
                } else {
                    EyeChartTheme.backgroundGradient.ignoresSafeArea()
                }
            }
            .overlay {
                if isSidebarExpanded && selectedTab == .testing {
                    Color.black.opacity(0.30)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }
            }
            .disabled(isSidebarExpanded)
            .focusSection()
            .zIndex(0)

            if !isSidebarExpanded {
                collapsedIconIndicator
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.top, 20)
                    .padding(.leading, 32)
                    .transition(.opacity.combined(with: .scale(scale: 0.92, anchor: .topLeading)))
                    .zIndex(5)
                    .ignoresSafeArea()
            }

            if isSidebarExpanded {
                HStack(spacing: 0) {
                    sidebarView
                        .frame(width: sidebarWidth)
                        .background(Material.regular)
                        .background(EyeChartTheme.sidebarBackground.opacity(0.92))
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1.2)
                        )
                        .shadow(color: Color.black.opacity(0.62), radius: 34, x: 12, y: 0)
                        .padding(.leading, sidebarLeadingInset)
                        .padding(.vertical, 28)
                        .transition(.move(edge: .leading).combined(with: .opacity))
                        .focusSection()

                    Spacer()
                }
                .zIndex(10)
                .ignoresSafeArea()
            }
        }
        .ignoresSafeArea()
        .animation(.spring(response: 0.32, dampingFraction: 0.84), value: isSidebarExpanded)
        .onExitCommand {
            if isSidebarExpanded {
                closeSidebarAndFocusContent()
            } else {
                openSidebar()
            }
        }
        .onChange(of: focusedNavTab) { _, newTab in
            if let tab = newTab {
                selectedTab = tab
            } else if isSidebarExpanded {
                isSidebarExpanded = false
            }
        }
        .preferredColorScheme(.dark)
    }

    private var sidebarView: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(EyeChartTheme.prominentGradient)
                        .frame(width: 42, height: 42)
                    Image(systemName: "eye.fill")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(.white)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.24), lineWidth: 1)
                )
                .shadow(color: EyeChartTheme.primary.opacity(0.45), radius: 10, y: 4)

                VStack(alignment: .leading, spacing: 2) {
                    Text(THLEyeChartSDK.configuration.appDisplayName)
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                        .lineLimit(1)
                    Text(EyeChartL10n.tr("app.subtitle"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(EyeChartTheme.textSecondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 28)
            .padding(.bottom, 18)

            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(height: 1)
                .padding(.horizontal, 18)
                .padding(.bottom, 18)

            VStack(alignment: .leading, spacing: 10) {
                ForEach(MainTab.allCases) { tab in
                    let isSelected = (selectedTab == tab)
                    let isFocused = (focusedNavTab == tab)
                    SidebarTabButton(
                        tab: tab,
                        isSelected: isSelected,
                        isFocused: isFocused,
                        onSelect: {
                            selectedTab = tab
                            closeSidebarAndFocusContent()
                        },
                        onMoveRight: {
                            selectedTab = tab
                            closeSidebarAndFocusContent()
                        }
                    )
                    .focused($focusedNavTab, equals: tab)
                    .accessibilityIdentifier("nav.\(tab.rawValue)")
                }
            }
            .padding(.horizontal, 16)
            .focusSection()
            .defaultFocus($focusedNavTab, selectedTab)

            Spacer()

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "appletvremote.gen4.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(EyeChartTheme.primaryHover)
                    Text(EyeChartL10n.tr("app.footer.hint"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(EyeChartTheme.textSecondary)
                        .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                )

                Text("\(THLEyeChartSDK.configuration.appDisplayName) v\(THLEyeChartSDK.configuration.versionLabel) · GB/T 11533")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(EyeChartTheme.textMuted)
                    .padding(.top, 2)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var collapsedIconIndicator: some View {
        HStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(EyeChartTheme.prominentGradient)
                    .frame(width: 28, height: 28)

                Image(systemName: selectedTab.iconName)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
            }

            Text(selectedTab.title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(EyeChartTheme.textPrimary)
                .lineLimit(1)

            Image(systemName: "chevron.right")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(EyeChartTheme.textMuted)
        }
        .padding(.leading, 7)
        .padding(.trailing, 13)
        .padding(.vertical, 6)
        .background(
            Capsule(style: .continuous)
                .fill(EyeChartTheme.surfaceCard.opacity(0.94))
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.36), radius: 12, y: 4)
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("nav.collapsedIndicator")
        .accessibilityLabel(EyeChartL10n.format("nav.collapsed.label", selectedTab.title))
        .accessibilityValue(selectedTab.rawValue)
    }

    private func openSidebar() {
        isSidebarExpanded = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) {
            focusedNavTab = selectedTab
        }
    }

    private func closeSidebarAndFocusContent() {
        focusedNavTab = nil
        isSidebarExpanded = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
            contentFocusTrigger += 1
        }
    }
}

private struct SidebarTabButton: View {
    let tab: EyeChartRootView.MainTab
    let isSelected: Bool
    let isFocused: Bool
    let onSelect: () -> Void
    let onMoveRight: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(isFocused ? Color.white : (isSelected ? EyeChartTheme.primary : Color.clear))
                    .frame(width: 4, height: isFocused ? 24 : 18)

                Image(systemName: tab.iconName)
                    .font(.system(size: 19, weight: isSelected || isFocused ? .bold : .medium))
                    .foregroundStyle(isFocused ? .white : (isSelected ? EyeChartTheme.primaryHover : EyeChartTheme.textSecondary))
                    .frame(width: 24)

                Text(tab.title)
                    .font(.system(size: 18, weight: isSelected || isFocused ? .bold : .medium, design: .rounded))
                    .foregroundStyle(isFocused ? .white : EyeChartTheme.textPrimary)
                    .lineLimit(1)

                Spacer(minLength: 4)

                if isFocused {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white.opacity(0.92))
                } else if isSelected {
                    Circle()
                        .fill(EyeChartTheme.primary)
                        .frame(width: 6, height: 6)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 54)
        }
        .buttonStyle(SidebarTabButtonStyle(isSelected: isSelected, isFocused: isFocused))
        .focusEffectDisabled()
        .onMoveCommand { direction in
            if direction == .right {
                onMoveRight()
            }
        }
    }
}

private struct SidebarTabButtonStyle: ButtonStyle {
    let isSelected: Bool
    let isFocused: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(
                        isFocused
                        ? AnyShapeStyle(EyeChartTheme.prominentGradient)
                        : AnyShapeStyle(isSelected ? EyeChartTheme.primary.opacity(0.14) : Color.white.opacity(0.04))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(
                        isFocused
                        ? Color.white.opacity(0.85)
                        : (isSelected ? EyeChartTheme.primary.opacity(0.42) : Color.white.opacity(0.07)),
                        lineWidth: isFocused ? 2.4 : 1.0
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.97 : (isFocused ? 1.03 : 1.0))
            .shadow(
                color: isFocused ? EyeChartTheme.focusedShadowColor : .clear,
                radius: 14,
                y: 4
            )
            .animation(.spring(response: 0.24, dampingFraction: 0.8), value: isFocused)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}
