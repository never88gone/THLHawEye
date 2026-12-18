import Foundation

public enum EyeChartL10n {
    public static func tr(_ key: String) -> String {
        let bundle = EyeChartResourceBundle.bundle
        let value = bundle.localizedString(forKey: key, value: nil, table: "Localizable")
        if value != key {
            return value
        }
        // Fallback to Base / zh-Hans bundle if a specific system locale is partial
        if let zhPath = bundle.path(forResource: "zh-Hans", ofType: "lproj"),
           let zhBundle = Bundle(path: zhPath) {
            return zhBundle.localizedString(forKey: key, value: key, table: "Localizable")
        }
        return key
    }

    public static func format(_ key: String, _ arguments: CVarArg...) -> String {
        let format = tr(key)
        return String(format: format, locale: Locale.current, arguments: arguments)
    }
}
