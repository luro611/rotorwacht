import Foundation

/// Pure rules around app updates (Planung 13), without Sparkle so that they can be tested.
public enum UpdateRules {
    /// Stays in the Info.plist until Lutz has created the update key (`scripts/updates-schluessel.sh`).
    public static let keyPlaceholder = "HIER-OEFFENTLICHEN-UPDATE-SCHLUESSEL-EINTRAGEN"

    /// An ed25519 public key is 32 bytes, 44 characters as Base64.
    public static func keyIsValid(_ key: String?) -> Bool {
        guard let key, key.count == 44, let data = Data(base64Encoded: key) else { return false }
        return data.count == 32
    }

    /// The only server the feed may come from (Planung 13, decision of Lutz).
    public static let feedHost = "lurohome.de"

    /// Updates are only looked for with a valid key and a feed that comes over HTTPS from `feedHost`.
    public static func isConfigured(_ info: [String: Any]) -> Bool {
        guard keyIsValid(info["SUPublicEDKey"] as? String),
              let address = info["SUFeedURL"] as? String,
              let url = URL(string: address) else { return false }
        return url.scheme == "https" && url.host == feedHost
    }

    /// The build number Sparkle compares (`CFBundleVersion`): major×1,000,000 + minor×10,000 + patch×100.
    /// `nil` for anything that is not exactly `a.b.c` with b and c below 100 (numbers could collide otherwise).
    public static func buildNumber(_ version: String) -> Int? {
        let parts = version.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 3,
              parts.allSatisfy({ !$0.isEmpty && $0.count <= 3 && $0.allSatisfy { "0123456789".contains($0) } }),
              parts.allSatisfy({ $0 == "0" || !$0.hasPrefix("0") })
        else { return nil }
        let n = parts.map { Int($0)! }
        guard n[1] < 100, n[2] < 100 else { return nil }
        return n[0] * 1_000_000 + n[1] * 10_000 + n[2] * 100
    }

    /// Only in "Applications" (of the Mac or of the user) can the app safely replace itself, and only if its folder is writable.
    public static func canReplaceItself(app: URL, home: String = NSHomeDirectory(),
                                        writable: (String) -> Bool = { FileManager.default.isWritableFile(atPath: $0) }) -> Bool {
        let path = app.standardizedFileURL.path
        guard !path.contains("/AppTranslocation/") else { return false }
        guard path.hasPrefix("/Applications/") || path.hasPrefix(home + "/Applications/") else { return false }
        return writable(app.standardizedFileURL.deletingLastPathComponent().path)
    }

    /// A found update is only shown, installed and the app only restarted while no mission is being flown
    /// (flying, paused, Endless and practice all count as a mission; the full-screen game would lose key presses to a window).
    public static func mayInstallNow(missionRunning: Bool) -> Bool { !missionRunning }
}
