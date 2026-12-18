import Foundation
import Security

enum TopShelfKeychainAccessGroupResolver {
    private static let lock = NSLock()
    private static var cachedGroups: [String: String] = [:]

    static func resolve(sharedSuffix: String, teamPrefixFallback: String = "876385K952") -> String {
        lock.lock()
        defer { lock.unlock() }

        if let cached = cachedGroups[sharedSuffix] {
            return cached
        }

        let resolved = probeActiveAccessGroup(expectedSuffix: sharedSuffix) ?? "\(teamPrefixFallback).\(sharedSuffix)"
        cachedGroups[sharedSuffix] = resolved
        return resolved
    }

    private static func probeActiveAccessGroup(expectedSuffix: String) -> String? {
        if let defaultGroup = probeWritableGroup(explicitGroup: nil) {
            if defaultGroup == expectedSuffix || defaultGroup.hasSuffix(".\(expectedSuffix)") {
                return defaultGroup
            }
            if let dotIndex = defaultGroup.firstIndex(of: ".") {
                let prefix = String(defaultGroup[..<dotIndex])
                let candidate = "\(prefix).\(expectedSuffix)"
                if let verified = probeWritableGroup(explicitGroup: candidate) {
                    return verified
                }
            }
        }

        if let direct = probeWritableGroup(explicitGroup: expectedSuffix) {
            return direct
        }

        return probeWritableGroup(explicitGroup: nil)
    }

    private static func probeWritableGroup(explicitGroup: String?) -> String? {
        let account = "probe.\(UUID().uuidString)"
        var baseQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.thl.tvtopshelf.probe",
            kSecAttrAccount as String: account,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]
        if let explicitGroup, !explicitGroup.isEmpty {
            baseQuery[kSecAttrAccessGroup as String] = explicitGroup
        }

        var addQuery = baseQuery
        addQuery[kSecValueData as String] = Data([0x01])
        addQuery[kSecReturnAttributes as String] = kCFBooleanTrue

        var result: AnyObject?
        let status = SecItemAdd(addQuery as CFDictionary, &result)
        SecItemDelete(baseQuery as CFDictionary)

        guard status == errSecSuccess,
              let attributes = result as? [String: Any],
              let group = attributes[kSecAttrAccessGroup as String] as? String,
              !group.isEmpty else {
            return nil
        }

        return group
    }
}
