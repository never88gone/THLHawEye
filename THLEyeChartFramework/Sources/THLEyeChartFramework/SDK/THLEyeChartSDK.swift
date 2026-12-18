import SwiftUI
import THLTVTopShelf

public struct THLEyeChartConfiguration {
    public var appDisplayName: String
    public var urlScheme: String
    public var keychainSharedSuffix: String
    public var telegramTitle: String
    public var telegramHandle: String
    public var telegramHint: String
    public var versionLabel: String
    public var onFeedbackCardTriggered: (@MainActor () -> Void)?

    public init(
        appDisplayName: String = "THLHawEye",
        urlScheme: String = "thlredhaw",
        keychainSharedSuffix: String = "com.never88gone.thlredhaw.topshelf.shared",
        telegramTitle: String = "官方 Telegram 支持与反馈",
        telegramHandle: String = "@TANGHULUTVOS",
        telegramHint: String = "扫码或搜索加入反馈频道，反馈视力表屏幕适配与功能建议",
        versionLabel: String = "1.0.0",
        onFeedbackCardTriggered: (@MainActor () -> Void)? = nil
    ) {
        self.appDisplayName = appDisplayName
        self.urlScheme = urlScheme
        self.keychainSharedSuffix = keychainSharedSuffix
        self.telegramTitle = telegramTitle
        self.telegramHandle = telegramHandle
        self.telegramHint = telegramHint
        self.versionLabel = versionLabel
        self.onFeedbackCardTriggered = onFeedbackCardTriggered
    }
}

public enum THLEyeChartSDK {
    private static let lock = NSLock()
    private static var _configuration = THLEyeChartConfiguration()

    public static var configuration: THLEyeChartConfiguration {
        get {
            lock.lock()
            defer { lock.unlock() }
            return _configuration
        }
        set {
            lock.lock()
            _configuration = newValue
            lock.unlock()
        }
    }

    public static func configure(_ configuration: THLEyeChartConfiguration) {
        self.configuration = configuration
    }
}
