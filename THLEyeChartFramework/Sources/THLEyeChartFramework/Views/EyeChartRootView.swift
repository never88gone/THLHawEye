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

    public init() {}

    public var body: some View {
        ZStack(alignment: .leading) {
            // 主内容区铺满 100% 全屏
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
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                if selectedTab == .testing {
                    EyeChartTheme.chartPaper.ignoresSafeArea()
                } else {
                    EyeChartTheme.backgroundGradient.ignoresSafeArea()
                }
            }
            .disabled(isSidebarExpanded)
            .focusSection()
            .zIndex(0)

            // 收起时左上角显示当前选择的图标
            if !isSidebarExpanded {
                collapsedIconIndicator
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.top, 18)
                    .padding(.leading, 24)
                    .transition(.opacity.combined(with: .scale(scale: 0.9, anchor: .topLeading)))
                    .zIndex(5)
                    .ignoresSafeArea()
            }

            // 窄版悬浮抽屉侧边栏（232pt）
            if isSidebarExpanded {
                HStack(spacing: 0) {
                    sidebarView
                        .frame(width: 232)
                        .background(Material.regular)
                        .background(EyeChartTheme.sidebarBackground.opacity(0.90))
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .strokeBorder(EyeChartTheme.borderMedium, lineWidth: 1.2)
                        )
                        .shadow(color: Color.black.opacity(0.65), radius: 32, x: 10, y: 0)
                        .padding(.leading, 24)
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
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(EyeChartTheme.prominentGradient)
                        .frame(width: 38, height: 38)
                    Image(systemName: "eye.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(EyeChartTheme.borderMedium, lineWidth: 1)
                )
                .shadow(color: EyeChartTheme.primary.opacity(0.4), radius: 8, y: 3)

                VStack(alignment: .leading, spacing: 1) {
                    Text(THLEyeChartSDK.configuration.appDisplayName)
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                        .lineLimit(1)
                    Text(EyeChartL10n.tr("app.subtitle"))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(EyeChartTheme.textSecondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 28)
            .padding(.bottom, 22)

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
            .padding(.horizontal, 12)
            .focusSection()
            .defaultFocus($focusedNavTab, selectedTab)

            Spacer()

            VStack(alignment: .leading, spacing: 2) {
                Text("\(THLEyeChartSDK.configuration.appDisplayName) v\(THLEyeChartSDK.configuration.versionLabel)")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(EyeChartTheme.textSecondary)
                Text(EyeChartL10n.tr("app.footer.standard"))
                    .font(.system(size: 10))
                    .foregroundStyle(EyeChartTheme.textMuted)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var collapsedIconIndicator: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(EyeChartTheme.sidebarBackground.opacity(0.88))
                .frame(width: 44, height: 44)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(EyeChartTheme.borderMedium, lineWidth: 1.2)
                )
                .shadow(color: Color.black.opacity(0.32), radius: 10, y: 4)

            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(EyeChartTheme.prominentGradient)
                .frame(width: 32, height: 32)

            Image(systemName: selectedTab.iconName)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
        }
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
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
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
                Image(systemName: tab.iconName)
                    .font(.system(size: 19, weight: isSelected || isFocused ? .bold : .medium))
                    .foregroundStyle(isFocused ? .white : (isSelected ? EyeChartTheme.primary : EyeChartTheme.textSecondary))
                    .frame(width: 24)

                Text(tab.title)
                    .font(.system(size: 18, weight: isSelected || isFocused ? .bold : .medium, design: .rounded))
                    .foregroundStyle(isFocused ? .white : EyeChartTheme.textPrimary)
                    .lineLimit(1)

                Spacer(minLength: 4)
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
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
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        isFocused
                        ? AnyShapeStyle(EyeChartTheme.prominentGradient)
                        : AnyShapeStyle(isSelected ? EyeChartTheme.surfaceFocused : EyeChartTheme.surfaceCard.opacity(0.65))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(
                        isFocused ? Color.white.opacity(0.45) : (isSelected ? EyeChartTheme.primary.opacity(0.55) : Color.clear),
                        lineWidth: 2
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.97 : (isFocused ? 1.03 : 1.0))
            .shadow(color: isFocused ? EyeChartTheme.focusedShadowColor : .clear, radius: 10, y: 4)
            .animation(.spring(response: 0.22, dampingFraction: 0.8), value: isFocused)
    }
}
