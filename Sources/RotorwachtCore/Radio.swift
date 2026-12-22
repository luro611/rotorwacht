import Foundation

/// How urgent a radio message is. Calm messages are dropped first when several pile up.
public enum RadioPriority: Int, Comparable, Sendable {
    case calm = 0, notice = 1, urgent = 2
    /// The end of the Einsatz: goes before everything else.
    case final = 3
    public static func < (a: RadioPriority, b: RadioPriority) -> Bool { a.rawValue < b.rawValue }
}

/// A short text message from the control centre, shown on screen with a crackle of static.
public struct RadioMessage: Equatable, Sendable {
    /// The message as radio speaks it: English (aviation radio), also in the German version of the game.
    public var text: String
    /// The same in German, shown small under it in the German version.
    public var translation: String?
    public var priority: RadioPriority
    /// Messages with the same key are not repeated within `RadioDirector.repeatSeconds`.
    public var key: String
    /// Seconds on screen.
    public var seconds: Double

    public init(en: String, de: String, priority: RadioPriority = .notice, key: String? = nil, seconds: Double = 4.5) {
        self.init(en, translation: de, priority: priority, key: key, seconds: seconds)
    }

    public init(_ text: String, translation: String? = nil, priority: RadioPriority = .notice, key: String? = nil, seconds: Double = 4.5) {
        self.text = text
        self.translation = translation
        self.priority = priority
        self.key = key ?? text
        self.seconds = seconds
    }
}

/// What the director needs besides the events: the state of the mission at that moment.
public struct RadioStatus: Equatable, Sendable {
    /// Fuel 0...1.
    public var fuel = 1.0
    public var onGround = true
    public var aboard = 0
    public var capacity = 12
    public var rescued = 0
    public var total = 0
    /// Set once the Einsatz is over.
    public var outcome: MissionOutcome?

    public init() {}
}

/// Turns simulation events into radio messages. Pure and deterministic: it only reads what the simulation reports,
/// never changes it. Messages are queued, spaced apart and not repeated, so the radio never chatters.
public struct RadioDirector: Sendable {
    /// Pause between two messages.
    public static let gap = 2.2
    /// The same message again only after this long.
    public static let repeatSeconds = 12.0
    public static let maxQueue = 3
    /// Fuel fraction under which "Treibstoff knapp" is sent, and the one it needs to climb over to be sent again.
    public static let lowFuel = 0.2
    public static let fuelRecovered = 0.5

    public private(set) var queue: [RadioMessage] = []
    private var clock = 0.0
    private var lastSent = -100.0
    private var sentAt: [String: Double] = [:]
    private var lowFuelSent = false
    private var fireCalls = 0
    private var firstBoardSent = false

    public init() {}

    public mutating func reset() { self = RadioDirector() }

    /// The messages these events give rise to (without queueing them). Order follows the events.
    /// `pointNameEN` gives the English name of a rescue point (default: `pointName`); `missionText` gives the English
    /// and German text of an objective or wave text from the mission file (default: the text stands for both).
    public mutating func messages(for events: [SimEvent], status: RadioStatus, pointName: (Int) -> String = { _ in "" },
                                  pointNameEN: ((Int) -> String)? = nil,
                                  missionText: ((String) -> (en: String, de: String))? = nil) -> [RadioMessage] {
        var out: [RadioMessage] = []
        let mtext: (String) -> (en: String, de: String) = missionText ?? { (en: $0, de: $0) }
        for e in events {
            switch e {
            case .boarded:
                if !firstBoardSent {
                    firstBoardSent = true
                    out.append(RadioMessage(en: "Person on board.", de: "Person an Bord.", priority: .calm, key: "board1"))
                } else if status.aboard >= status.capacity {
                    break // cabin full says it better
                } else {
                    out.append(RadioMessage(en: "\(status.aboard) on board.", de: "\(status.aboard) an Bord.", priority: .calm, key: "board\(status.aboard)"))
                }
            case .cabinFull:
                out.append(RadioMessage(en: "Cabin full. Return to base.", de: "Kabine voll. Zurück ins Lager.", key: "cabin"))
            case .rescued:
                if status.total > 0 {
                    out.append(RadioMessage(en: "Unloaded at base. \(status.rescued) of \(status.total) rescued.",
                                            de: "Im Lager abgesetzt. \(status.rescued) von \(status.total) gerettet.", priority: .calm, key: "rescued\(status.rescued)"))
                }
            case .lost:
                out.append(RadioMessage(en: "People lost.", de: "Menschen verloren.", priority: .urgent, key: "lost"))
            case .fireStarted:
                fireCalls += 1
                out.append(fireCalls == 1
                    ? RadioMessage(en: "Fire report received.", de: "Brandmeldung eingegangen.", priority: .urgent, key: "fire")
                    : RadioMessage(en: "Second report received: new fire.", de: "Zweite Meldung eingegangen: neuer Brand.", priority: .urgent, key: "fire2"))
            case .floodWarning(let pi):
                out.append(RadioMessage(en: "Water rising at \((pointNameEN?(pi) ?? pointName(pi))). Expedite.", de: "Wasser steigt bei \(pointName(pi)). Beeilung.", priority: .urgent, key: "flood\(pi)"))
            case .fireWarning(let pi):
                out.append(RadioMessage(en: "Fire approaching \((pointNameEN?(pi) ?? pointName(pi))).", de: "Feuer nähert sich \(pointName(pi)).", priority: .urgent, key: "firewarn\(pi)"))
            case .flowWarning(_, let pi):
                if let pi { out.append(RadioMessage(en: "Hazard at \((pointNameEN?(pi) ?? pointName(pi))).", de: "Gefahr für \(pointName(pi)).", priority: .urgent, key: "flow\(pi)")) }
            case .tremor(let kind, let seconds):
                if kind == "debris" {
                    out.append(RadioMessage(en: "Aftershock! Debris in \(Int(seconds)) seconds. Watch the red rings.", de: "Nachbeben! Trümmer in \(Int(seconds)) Sekunden. Achtung auf die roten Ringe.", priority: .urgent, key: "debris"))
                }
            case .padBlocked(let pi):
                out.append(RadioMessage(en: "\((pointNameEN?(pi) ?? pointName(pi))): landing zone blocked.", de: "\(pointName(pi)): Landeplatz blockiert.", key: "blocked\(pi)"))
            case .padCleared(let pi):
                out.append(RadioMessage(en: "\((pointNameEN?(pi) ?? pointName(pi))) landing zone clear.", de: "\(pointName(pi)) ist wieder frei.", priority: .calm, key: "cleared\(pi)"))
            case .weatherWarning(let kind, _):
                switch kind {
                case "fog": out.append(RadioMessage(en: "Fog bank moving in.", de: "Nebelbank zieht auf.", key: "fog"))
                case "thunder": out.append(RadioMessage(en: "Thunderstorm approaching.", de: "Gewitter im Anflug.", key: "thunder"))
                case "gust": out.append(RadioMessage(en: "Gusts incoming.", de: "Böen im Anmarsch.", priority: .calm, key: "gust"))
                case "windShift": out.append(RadioMessage(en: "Wind shift reported.", de: "Windwechsel gemeldet.", priority: .calm, key: "shift"))
                default: break
                }
            case .objectiveStarted(let i, let text):
                let t = mtext(text)
                out.append(RadioMessage(en: t.en, de: t.de, priority: .notice, key: "objective\(i)", seconds: 6))
            case .objectiveDone(let i, let text, _):
                let t = mtext(text)
                out.append(RadioMessage(en: t.en, de: t.de, priority: .notice, key: "objectivedone\(i)", seconds: 6))
            case .waveCalled(let i, let text):
                let t = mtext(text)
                out.append(RadioMessage(en: t.en, de: t.de, priority: .urgent, key: "wave\(i)", seconds: 6))
            case .tankEmpty:
                out.append(RadioMessage(en: "Tank empty.", de: "Tank leer.", priority: .calm, key: "tank"))
            case .helicopterLost(let remaining):
                out.append(remaining > 0
                    ? RadioMessage(en: "Helicopter lost. Replacement on the way.", de: "Hubschrauber verloren. Ersatz kommt.", priority: .urgent, key: "heli")
                    : RadioMessage(en: "Last helicopter lost.", de: "Letzter Hubschrauber verloren.", priority: .urgent, key: "heli"))
            case .respawned:
                out.append(RadioMessage(en: "Replacement helicopter ready.", de: "Ersatzhubschrauber bereit.", priority: .calm, key: "respawn"))
            case .landed(let grade, _):
                switch grade {
                case .smooth: out.append(RadioMessage(en: "Smooth touchdown.", de: "Sanft aufgesetzt.", priority: .calm, key: "landed"))
                case .hard: out.append(RadioMessage(en: "Hard landing. Check airframe.", de: "Harte Landung. Rumpf prüfen.", key: "landed"))
                case .normal: break
                }
            case .iced:
                out.append(RadioMessage(en: "Icing. De-ice at base.", de: "Vereisung. Im Lager abtauen.", key: "ice"))
            case .finished:
                let en: String, de: String
                switch status.outcome {
                case .completed?:
                    en = "Mission complete. \(status.rescued) of \(status.total) rescued."
                    de = "Einsatz beendet. \(status.rescued) von \(status.total) gerettet."
                case .timeUp?: en = "Time expired. Mission ended."; de = "Zeit abgelaufen. Einsatz beendet."
                case .failed?: en = "Mission aborted."; de = "Einsatz abgebrochen."
                case nil: en = "Mission ended."; de = "Einsatz beendet."
                }
                out.append(RadioMessage(en: en, de: de, priority: .final, key: "end", seconds: 4))
            default:
                break
            }
        }
        // Low fuel is derived from the status, not from an event.
        if status.fuel < Self.lowFuel, status.fuel > 0, !status.onGround, !lowFuelSent {
            lowFuelSent = true
            out.append(RadioMessage(en: "Low fuel.", de: "Treibstoff knapp.", priority: .urgent, key: "fuel"))
        }
        if status.fuel > Self.fuelRecovered { lowFuelSent = false }
        return out
    }

    /// Takes the events of one simulation step.
    public mutating func feed(_ events: [SimEvent], status: RadioStatus, pointName: (Int) -> String = { _ in "" },
                              pointNameEN: ((Int) -> String)? = nil,
                              missionText: ((String) -> (en: String, de: String))? = nil) {
        for m in messages(for: events, status: status, pointName: pointName, pointNameEN: pointNameEN, missionText: missionText) { enqueue(m) }
    }

    /// Adds a message by hand (for example a second wave of calls in a later block).
    public mutating func enqueue(_ m: RadioMessage) {
        if let t = sentAt[m.key], clock - t < Self.repeatSeconds { return }
        if queue.contains(where: { $0.key == m.key }) { return }
        queue.append(m)
        // Too many waiting: drop the least important (the oldest among equals).
        while queue.count > Self.maxQueue {
            let lowest = queue.map(\.priority).min() ?? .calm
            if let i = queue.firstIndex(where: { $0.priority == lowest }) { queue.remove(at: i) }
        }
    }

    /// Moves time on by `dt` and returns the next message when it is time. Urgent ones go first.
    public mutating func advance(dt: Double) -> RadioMessage? {
        clock += dt
        guard !queue.isEmpty, clock - lastSent >= Self.gap else { return nil }
        let top = queue.map(\.priority).max() ?? .calm
        guard let i = queue.firstIndex(where: { $0.priority == top }) else { return nil }
        let m = queue.remove(at: i)
        lastSent = clock
        sentAt[m.key] = clock
        return m
    }
}
