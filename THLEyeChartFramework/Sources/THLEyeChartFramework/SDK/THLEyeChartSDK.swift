import SwiftUI
import THLTVTopShelf

public struct THLEyeChartConfiguration {
    public var appDisplayName: String
    public var urlScheme: String
    public var keychainSharedSuffix: String
    public var customTelegramTitle: String?
    public var telegramHandle: String
    public var customTelegramHint: String?
    public var versionLabel: String
    public var onFeedbackCardTriggered: (@MainActor () -> Void)?

    public var telegramTitle: String {
        customTelegramTitle ?? EyeChartL10n.tr("settings.contact.telegram_title")
    }

    public var telegramHint: String {
        customTelegramHint ?? EyeChartL10n.tr("settings.contact.telegram_hint")
    }

    public init(
        appDisplayName: String = "THLHawEye",
        urlScheme: String = "thlredhaw",
        keychainSharedSuffix: String = "com.never88gone.thlredhaw.topshelf.shared",
        telegramTitle: String? = nil,
        telegramHandle: String = "@TANGHULUTVOS",
        telegramHint: String? = nil,
        versionLabel: String = "1.0.0",
        onFeedbackCardTriggered: (@MainActor () -> Void)? = nil
    ) {
        self.appDisplayName = appDisplayName
        self.urlScheme = urlScheme
        self.keychainSharedSuffix = keychainSharedSuffix
        self.customTelegramTitle = telegramTitle
        self.telegramHandle = telegramHandle
        self.customTelegramHint = telegramHint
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
