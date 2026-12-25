import Foundation

enum Preferences {
    static let domain = "com.github.gonzariosm.tinycast-password-generator"
    @MainActor static let shared: UserDefaults = {
        if Bundle.main.bundleIdentifier == domain { return .standard }
        return UserDefaults(suiteName: domain) ?? .standard
    }()

    static func length(_ key: String, in prefs: UserDefaults) -> Int {
        let n = prefs.integer(forKey: key)
        return Generator.lengths.contains(n) ? n : 16
    }

    static func quick(in prefs: UserDefaults) throws -> String {
        try Generator.random(length: length("quickLength", in: prefs),
                             numbers: prefs.object(forKey: "quickNumbers") as? Bool ?? true,
                             special: prefs.object(forKey: "quickSymbols") as? Bool ?? true)
    }
}
