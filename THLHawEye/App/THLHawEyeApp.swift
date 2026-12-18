import SwiftUI
import THLEyeChartFramework

@main
struct THLHawEyeApp: App {
    init() {
        THLEyeChartSDK.configure(
            THLEyeChartConfiguration(
                appDisplayName: "THLHawEye",
                urlScheme: "thlredhaw",
                keychainSharedSuffix: "com.never88gone.thlredhaw.topshelf.shared",
                versionLabel: "1.0.0"
            )
        )
    }

    var body: some Scene {
        WindowGroup {
            EyeChartRootView()
        }
    }
}
