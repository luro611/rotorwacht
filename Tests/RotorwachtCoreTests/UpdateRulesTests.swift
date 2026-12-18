import Testing
import Foundation
@testable import RotorwachtCore

/// Update rules (Planung 13, U2): pure functions, no Sparkle.
@Suite struct UpdateRulesTests {
    @Test func buildNumberIsMonotonicAndStrict() {
        #expect(UpdateRules.buildNumber("1.2.0") == 1_020_000)
        #expect(UpdateRules.buildNumber("1.3.0") == 1_030_000)
        #expect(UpdateRules.buildNumber("1.2.1") == 1_020_100)
        let order = ["0.9.0", "0.10.0", "1.0.0", "1.2.0", "1.2.1", "1.3.0", "2.0.0"].compactMap(UpdateRules.buildNumber)
        #expect(order.count == 7 && order == order.sorted() && Set(order).count == 7)
        for bad in ["", "1.2", "1.2.3.4", "a.b.c", "1.100.0", "1.0.100", "1..0", "1.2.0-beta", "-1.0.0", "1.2.1000", "01.2.0", "1.02.0", "1.2.00"] {
            #expect(UpdateRules.buildNumber(bad) == nil, "\(bad)")
        }
    }

    @Test func keyMustBe32Bytes() {
        let good = Data(repeating: 7, count: 32).base64EncodedString()
        #expect(UpdateRules.keyIsValid(good))
        #expect(!UpdateRules.keyIsValid(nil) && !UpdateRules.keyIsValid(UpdateRules.keyPlaceholder))
        #expect(!UpdateRules.keyIsValid(Data(repeating: 7, count: 31).base64EncodedString()))
    }

    @Test func configuredNeedsKeyAndHttps() {
        let key = Data(repeating: 1, count: 32).base64EncodedString()
        #expect(UpdateRules.isConfigured(["SUPublicEDKey": key, "SUFeedURL": "https://lurohome.de/rotorwacht/appcast.xml"]))
        #expect(!UpdateRules.isConfigured(["SUPublicEDKey": key, "SUFeedURL": "http://lurohome.de/rotorwacht/appcast.xml"]))
        #expect(!UpdateRules.isConfigured(["SUPublicEDKey": UpdateRules.keyPlaceholder, "SUFeedURL": "https://lurohome.de/x.xml"]))
        #expect(!UpdateRules.isConfigured(["SUPublicEDKey": key, "SUFeedURL": "https://evil.example/rotorwacht/appcast.xml"]))
        #expect(!UpdateRules.isConfigured(["SUPublicEDKey": key, "SUFeedURL": "https://lurohome.de.evil.example/appcast.xml"]))
        #expect(!UpdateRules.isConfigured(["SUPublicEDKey": key]))
        #expect(!UpdateRules.isConfigured([:]))
    }

    @Test func onlyApplicationsFoldersCanReplaceThemselves() {
        let yes: (String) -> Bool = { _ in true }, no: (String) -> Bool = { _ in false }
        #expect(UpdateRules.canReplaceItself(app: URL(fileURLWithPath: "/Applications/Rotorwacht.app"), writable: yes))
        #expect(UpdateRules.canReplaceItself(app: URL(fileURLWithPath: "/Users/x/Applications/Rotorwacht.app"), home: "/Users/x", writable: yes))
        #expect(!UpdateRules.canReplaceItself(app: URL(fileURLWithPath: "/Applications/Rotorwacht.app"), writable: no))
        #expect(!UpdateRules.canReplaceItself(app: URL(fileURLWithPath: "/Users/x/Downloads/Rotorwacht.app"), home: "/Users/x", writable: yes))
        #expect(!UpdateRules.canReplaceItself(app: URL(fileURLWithPath: "/private/var/folders/AppTranslocation/ABC/d/Rotorwacht.app"), writable: yes))
    }

    @Test func noInstallDuringAMission() {
        #expect(UpdateRules.mayInstallNow(missionRunning: false) && !UpdateRules.mayInstallNow(missionRunning: true))
    }
}
