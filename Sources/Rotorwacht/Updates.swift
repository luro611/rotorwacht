import SwiftUI
import Sparkle
import RotorwachtCore

/// Updates with Sparkle (Planung 13). Sparkle only runs when the app is set up for it (valid key, feed on lurohome.de)
/// and sits in "Programme"; while an Einsatz is open (flying, paused, Endless, practice) no window appears and no
/// update is installed or relaunched: the notice waits for the menu.
@MainActor
final class UpdateController: NSObject, ObservableObject, SPUUpdaterDelegate, SPUStandardUserDriverDelegate {
    enum State: Equatable { case notConfigured, notInApplications, ready, checking, waiting }

    @Published private(set) var state: State
    @Published var automaticChecks = false { didSet { if automaticChecks != oldValue { controller?.updater.automaticallyChecksForUpdates = automaticChecks; defaults.set(automaticChecks, forKey: Self.autoKey) } } }
    /// Set by the app model: true while an Einsatz is open.
    var missionRunning: () -> Bool = { false }
    /// A found update that is shown in the menu once the Einsatz is over.
    @Published private(set) var pendingVersion: String?

    private var controller: SPUStandardUpdaterController?
    private var releaseRelaunch: (() -> Void)?
    private let defaults = UserDefaults.standard
    private static let autoKey = "updateAutoChecks"
    private static let askedKey = "updateAsked"

    override init() {
        let info = Bundle.main.infoDictionary ?? [:]
        let configured = UpdateRules.isConfigured(info)
        let replace = UpdateRules.canReplaceItself(app: Bundle.main.bundleURL)
        state = !configured ? .notConfigured : (replace ? .ready : .notInApplications)
        super.init()
        guard state == .ready else { return }
        controller = SPUStandardUpdaterController(startingUpdater: false, updaterDelegate: self, userDriverDelegate: self)
        // Automatic checks only after the user said yes once (asked by the app itself, "Nein" is the default).
        automaticChecks = defaults.bool(forKey: Self.autoKey)
        controller?.updater.automaticallyChecksForUpdates = automaticChecks
        controller?.startUpdater()
    }

    var canCheck: Bool { state == .ready && (controller?.updater.canCheckForUpdates ?? false) }

    var statusText: String {
        switch state {
        case .notConfigured: return "Updates sind noch nicht eingerichtet."
        case .notInApplications: return "Zum Aktualisieren die App in den Ordner „Programme“ legen."
        case .ready: return pendingVersion.map { "Neue Version \($0) ist da." } ?? "Beim Suchen wird nur die Liste der Versionen von lurohome.de abgerufen."
        case .checking: return "Suche läuft …"
        case .waiting: return "Das Update wird installiert, sobald du aus dem Einsatz zurück bist."
        }
    }

    func check() {
        guard canCheck, !missionRunning() else { return }
        askFirstTimeIfNeeded()
        controller?.checkForUpdates(nil)
    }

    /// The app asks once, in its own words, whether to look automatically. "Nein" is the default.
    private func askFirstTimeIfNeeded() {
        guard !defaults.bool(forKey: Self.askedKey) else { return }
        defaults.set(true, forKey: Self.askedKey)
        let alert = NSAlert()
        alert.messageText = "Automatisch nach Updates suchen?"
        alert.informativeText = "Dann fragt Rotorwacht einmal am Tag bei lurohome.de nach der Liste der Versionen. Es werden keine Daten über dich oder deinen Mac gesendet. Du kannst es jederzeit im Startmenü ändern."
        alert.addButton(withTitle: "Nein")
        alert.addButton(withTitle: "Ja, automatisch")
        automaticChecks = alert.runModal() == .alertSecondButtonReturn
    }

    /// Called by the model when the Einsatz is over: lets a held relaunch go on.
    func missionEnded() {
        guard !missionRunning(), let go = releaseRelaunch else { return }
        releaseRelaunch = nil
        state = .ready
        go()
    }

    // MARK: SPUUpdaterDelegate

    nonisolated func updater(_ updater: SPUUpdater, didFindValidUpdate item: SUAppcastItem) {
        let v = item.displayVersionString
        Task { @MainActor in pendingVersion = v }
    }

    nonisolated func updaterDidNotFindUpdate(_ updater: SPUUpdater) {
        Task { @MainActor in pendingVersion = nil }
    }

    /// Never relaunch in the middle of an Einsatz: hold it until the menu is back.
    nonisolated func updater(_ updater: SPUUpdater, shouldPostponeRelaunchForUpdate item: SUAppcastItem, untilInvokingBlock installHandler: @escaping () -> Void) -> Bool {
        MainActor.assumeIsolated {
            guard missionRunning() else { return false }
            releaseRelaunch = installHandler
            state = .waiting
            return true
        }
    }

    // MARK: SPUStandardUserDriverDelegate

    nonisolated var supportsGentleScheduledUpdateReminders: Bool { true }

    /// A scheduled (automatic) search shows its window only outside an Einsatz; otherwise the notice waits in the menu.
    nonisolated func standardUserDriverShouldHandleShowingScheduledUpdate(_ update: SUAppcastItem, andInImmediateFocus immediateFocus: Bool) -> Bool {
        MainActor.assumeIsolated { !missionRunning() }
    }
}

/// "Updates" row of the start menu: search button, automatic search and a short status.
struct UpdateSettingsView: View {
    @EnvironmentObject var updates: UpdateController

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 18) {
                Eyebrow("Updates")
                Button("Nach Updates suchen") { updates.check() }
                    .buttonStyle(LevelButtonStyle(selected: false))
                    .disabled(!updates.canCheck)
                    .opacity(updates.canCheck ? 1 : 0.4)
                    .accessibilityLabel("Nach Updates suchen")
                Button(updates.automaticChecks ? "Automatisch an" : "Automatisch aus") { updates.automaticChecks.toggle() }
                    .buttonStyle(LevelButtonStyle(selected: updates.automaticChecks))
                    .disabled(updates.state != .ready)
                    .opacity(updates.state == .ready ? 1 : 0.4)
                    .accessibilityLabel("Automatisch nach Updates suchen ein- oder ausschalten")
            }
            Text(updates.statusText).font(Theme.text(11)).foregroundColor(Theme.muted)
        }
    }
}
