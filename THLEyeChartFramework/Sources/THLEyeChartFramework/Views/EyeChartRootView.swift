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
            case .testing: return "全屏视力表"
            case .calibration: return "尺寸与距离"
            case .history: return "视力档案"
            case .settings: return "设置"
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
    @State private var columnVisibility: NavigationSplitViewVisibility = .detailOnly
    @State private var contentFocusTrigger: Int = 0

    public init() {}

    public var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            sidebarView
                .background(EyeChartTheme.sidebarBackground.ignoresSafeArea())
                .navigationSplitViewColumnWidth(min: 280, ideal: 310, max: 350)
        } detail: {
            ZStack {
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
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(EyeChartTheme.backgroundGradient.ignoresSafeArea())
            .overlay(alignment: .topLeading) {
                if columnVisibility == .detailOnly {
                    collapsedNavIndicator
                        .padding(.top, 18)
                        .padding(.leading, 32)
                        .transition(.opacity.combined(with: .scale(scale: 0.92, anchor: .topLeading)))
                        .animation(.easeInOut(duration: 0.2), value: selectedTab)
                }
            }
        }
        .onExitCommand {
            openSidebar()
        }
        .onChange(of: focusedNavTab) { _, newTab in
            if let tab = newTab {
                selectedTab = tab
                if columnVisibility != .all {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                        columnVisibility = .all
                    }
                }
            } else {
                if columnVisibility != .detailOnly {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                        columnVisibility = .detailOnly
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var sidebarView: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(EyeChartTheme.prominentGradient)
                        .frame(width: 44, height: 44)
                    Image(systemName: "eye.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .stroke(EyeChartTheme.borderMedium, lineWidth: 1.2)
                )
                .shadow(color: EyeChartTheme.primary.opacity(0.4), radius: 8, y: 3)

                VStack(alignment: .leading, spacing: 2) {
                    Text(THLEyeChartSDK.configuration.appDisplayName)
                        .font(.system(size: 23, weight: .black, design: .rounded))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                    Text("标准对数视力表")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(EyeChartTheme.textSecondary)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 36)
            .padding(.bottom, 26)

            VStack(alignment: .leading, spacing: 12) {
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
            .padding(.horizontal, 14)
            .focusSection()
            .defaultFocus($focusedNavTab, selectedTab)

            Spacer()

            VStack(alignment: .leading, spacing: 3) {
                Text("\(THLEyeChartSDK.configuration.appDisplayName) v\(THLEyeChartSDK.configuration.versionLabel)")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(EyeChartTheme.textSecondary)
                Text("Apple TV • GB/T 11533")
                    .font(.system(size: 11))
                    .foregroundStyle(EyeChartTheme.textMuted)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var collapsedNavIndicator: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(EyeChartTheme.prominentGradient)
                    .frame(width: 28, height: 28)
                Image(systemName: selectedTab.iconName)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
            }

            Text(selectedTab.title)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(EyeChartTheme.textPrimary)

            Image(systemName: "chevron.left.2")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(EyeChartTheme.textMuted)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(EyeChartTheme.surfaceElevated.opacity(0.92))
                .overlay(
                    Capsule()
                        .stroke(EyeChartTheme.borderSubtle, lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(0.35), radius: 10, y: 4)
        .allowsHitTesting(false)
    }

    private func openSidebar() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            columnVisibility = .all
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) {
            focusedNavTab = selectedTab
        }
    }

    private func closeSidebarAndFocusContent() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            columnVisibility = .detailOnly
        }
        focusedNavTab = nil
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
            HStack(spacing: 14) {
                Image(systemName: tab.iconName)
                    .font(.system(size: 20, weight: isSelected || isFocused ? .bold : .medium))
                    .foregroundStyle(isFocused ? .white : (isSelected ? EyeChartTheme.primary : EyeChartTheme.textSecondary))
                    .frame(width: 28)

                Text(tab.title)
                    .font(.system(size: 20, weight: isSelected || isFocused ? .bold : .medium, design: .rounded))
                    .foregroundStyle(isFocused ? .white : EyeChartTheme.textPrimary)

                Spacer()
            }
            .padding(.horizontal, 18)
            .frame(height: 58)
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
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        isFocused
                        ? AnyShapeStyle(EyeChartTheme.prominentGradient)
                        : AnyShapeStyle(isSelected ? EyeChartTheme.surfaceFocused : EyeChartTheme.surfaceCard.opacity(0.6))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(
                        isFocused ? Color.white.opacity(0.42) : (isSelected ? EyeChartTheme.primary.opacity(0.5) : Color.clear),
                        lineWidth: 2
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.97 : (isFocused ? 1.03 : 1.0))
            .shadow(color: isFocused ? EyeChartTheme.focusedShadowColor : .clear, radius: 12, y: 4)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: isFocused)
    }
}
