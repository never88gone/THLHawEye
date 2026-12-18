import SwiftUI

public struct EyeChartRootView: View {
    public enum MainTab: String, CaseIterable, Identifiable {
        case testing = "视力检测"
        case calibration = "尺寸与距离"
        case history = "视力档案"
        case settings = "设置"

        public var id: String { rawValue }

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

    public init() {}

    public var body: some View {
        TabView(selection: $selectedTab) {
            EyeChartTestingView(store: store)
                .tabItem {
                    Label(MainTab.testing.rawValue, systemImage: MainTab.testing.iconName)
                }
                .tag(MainTab.testing)

            EyeChartCalibrationView(store: store)
                .tabItem {
                    Label(MainTab.calibration.rawValue, systemImage: MainTab.calibration.iconName)
                }
                .tag(MainTab.calibration)

            EyeChartHistoryView(store: store)
                .tabItem {
                    Label(MainTab.history.rawValue, systemImage: MainTab.history.iconName)
                }
                .tag(MainTab.history)

            EyeChartSettingsView()
                .tabItem {
                    Label(MainTab.settings.rawValue, systemImage: MainTab.settings.iconName)
                }
                .tag(MainTab.settings)
        }
        .preferredColorScheme(.dark)
    }
}
