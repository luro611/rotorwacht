import Testing
import Foundation
@testable import RotorwachtCore

/// 1.1c radio: messages come from events, are spaced, deduplicated and never touch the simulation.
@Suite struct RadioTests {
    private func status(fuel: Double = 1, onGround: Bool = true, aboard: Int = 1, capacity: Int = 12, rescued: Int = 0, total: Int = 10) -> RadioStatus {
        var s = RadioStatus(); s.fuel = fuel; s.onGround = onGround; s.aboard = aboard; s.capacity = capacity; s.rescued = rescued; s.total = total
        return s
    }

    @Test func firstBoardingSaysPersonAboard() {
        var d = RadioDirector()
        let m = d.messages(for: [.boarded(personID: 1)], status: status())
        #expect(m.map(\.text) == ["Person on board."])
        let m2 = d.messages(for: [.boarded(personID: 2)], status: status(aboard: 2))
        #expect(m2.map(\.text) == ["2 on board."])
    }

    @Test func fullCabinReplacesCount() {
        var d = RadioDirector()
        _ = d.messages(for: [.boarded(personID: 1)], status: status())
        let m = d.messages(for: [.boarded(personID: 2), .cabinFull], status: status(aboard: 12))
        #expect(m.map(\.text) == ["Cabin full. Return to base."])
    }

    @Test func lowFuelOnlyInFlightAndOnce() {
        var d = RadioDirector()
        #expect(d.messages(for: [], status: status(fuel: 0.1, onGround: true)).isEmpty)
        #expect(d.messages(for: [], status: status(fuel: 0.1, onGround: false)).map(\.text) == ["Low fuel."])
        #expect(d.messages(for: [], status: status(fuel: 0.1, onGround: false)).isEmpty)
        // After refuelling it can be sent again.
        _ = d.messages(for: [], status: status(fuel: 0.9, onGround: false))
        #expect(d.messages(for: [], status: status(fuel: 0.1, onGround: false)).count == 1)
    }

    @Test func secondFireCallIsTheSecondReport() {
        var d = RadioDirector()
        #expect(d.messages(for: [.fireStarted(x: 100)], status: status()).first?.text == "Fire report received.")
        #expect(d.messages(for: [.fireStarted(x: 900)], status: status()).first?.text == "Second report received: new fire.")
    }

    @Test func landingAndEndMessages() {
        var d = RadioDirector()
        #expect(d.messages(for: [.landed(grade: .smooth, verticalSpeed: 10)], status: status()).count == 1)
        #expect(d.messages(for: [.landed(grade: .normal, verticalSpeed: 40)], status: status()).isEmpty)
        var s = status(rescued: 8, total: 10); s.outcome = .completed
        #expect(d.messages(for: [.finished], status: s).first?.text == "Mission complete. 8 of 10 rescued.")
        var t = status(); t.outcome = .timeUp
        #expect(d.messages(for: [.finished], status: t).first?.text == "Time expired. Mission ended.")
    }

    @Test func theEndOfTheEinsatzComesBeforeOlderUrgentMessages() {
        var d = RadioDirector()
        d.enqueue(RadioMessage("old", priority: .urgent))
        d.enqueue(RadioMessage("older", priority: .urgent))
        var s = status(rescued: 3, total: 4); s.outcome = .completed
        d.feed([.finished], status: s)
        #expect(d.advance(dt: RadioDirector.gap)?.text == "Mission complete. 3 of 4 rescued.")
    }

    @Test func nextBoardingsAreNotSwallowed() {
        var d = RadioDirector()
        d.feed([.boarded(personID: 1)], status: status(aboard: 1))
        d.feed([.boarded(personID: 2)], status: status(aboard: 2))
        #expect(d.queue.count == 2)
    }

    @Test func messagesAreSpacedAndUrgentFirst() {
        var d = RadioDirector()
        d.enqueue(RadioMessage("a", priority: .calm))
        d.enqueue(RadioMessage("b", priority: .urgent))
        #expect(d.advance(dt: 3)?.text == "b")
        // The gap holds the next one back.
        #expect(d.advance(dt: 1) == nil)
        #expect(d.advance(dt: 1.5)?.text == "a")
        #expect(d.advance(dt: 5) == nil)
    }

    @Test func noRepeatWithinWindowAndQueueCapped() {
        var d = RadioDirector()
        d.enqueue(RadioMessage("x", key: "k"))
        _ = d.advance(dt: 3)
        d.enqueue(RadioMessage("x", key: "k"))
        #expect(d.queue.isEmpty)
        _ = d.advance(dt: 13)
        d.enqueue(RadioMessage("x", key: "k"))
        #expect(d.queue.count == 1)
        for i in 0..<10 { d.enqueue(RadioMessage("m\(i)", priority: i == 9 ? .urgent : .calm)) }
        #expect(d.queue.count == RadioDirector.maxQueue)
        #expect(d.queue.contains { $0.text == "m9" })
    }

    @Test func listeningDoesNotChangeTheSimulation() throws {
        // A run with and without a director reading the events gives the same final state.
        func run(listen: Bool) throws -> [Double] {
            let m = try MissionLibrary.load("hochwasser")
            var sim = MissionSimulation(mission: m, feel: .refined)
            let pilot = AutoPilot()
            var d = RadioDirector()
            var heard = 0
            for _ in 0..<(60 * 90) {
                let ev = sim.step(input: pilot.input(for: sim), dt: 1.0 / 60)
                if listen {
                    var s = RadioStatus(); s.fuel = sim.heli.fuel / m.fuel.capacity; s.aboard = sim.aboardCount
                    d.feed(ev, status: s, pointName: { m.rescuePoints[$0].name })
                    if d.advance(dt: 1.0 / 60) != nil { heard += 1 }
                }
            }
            if listen { #expect(heard > 0) }
            return [sim.heli.x, sim.heli.y, Double(sim.rescuedCount)]
        }
        #expect(try run(listen: true) == run(listen: false))
    }

    @Test func settingsOfOlderVersionsKeepTheirValuesAndGetRadioDefaults() throws {
        let old = #"{"musicOn":false,"musicVolume":0.3,"effectsVolume":0.5}"#.data(using: .utf8)!
        let s = try JSONDecoder().decode(SoundSettings.self, from: old)
        #expect(!s.musicOn && s.musicVolume == 0.3 && s.effectsVolume == 0.5)
        #expect(s.radioOn && s.radioVolume == 0.7)
        var t = SoundSettings(); t.radioOn = false; t.radioVolume = 2
        let back = try JSONDecoder().decode(SoundSettings.self, from: JSONEncoder().encode(t.clamped))
        #expect(!back.radioOn && back.radioVolume == 1)
        #expect(try JSONDecoder().decode(SoundSettings.self, from: "{}".data(using: .utf8)!) == SoundSettings())
    }

    @Test func messagesCarryEnglishTextAndGermanTranslation() {
        var d = RadioDirector()
        let m = d.messages(for: [.cabinFull, .padBlocked(pointIndex: 0)], status: status(), pointName: { _ in "Westgrat" }, pointNameEN: { _ in "West Ridge" })
        #expect(m[0].text == "Cabin full. Return to base." && m[0].translation == "Kabine voll. Zurück ins Lager.")
        #expect(m[1].text == "West Ridge: landing zone blocked." && m[1].translation == "Westgrat: Landeplatz blockiert.")
        // Without an English name the German one is used; mission texts stand for both languages by default.
        var e = RadioDirector()
        let n = e.messages(for: [.padBlocked(pointIndex: 0), .waveCalled(index: 0, text: "Neu.")], status: status(), pointName: { _ in "Nord" })
        #expect(n[0].text == "Nord: landing zone blocked.")
        #expect(n[1].text == "Neu." && n[1].translation == "Neu.")
        var f = RadioDirector()
        let o = f.messages(for: [.waveCalled(index: 0, text: "Neu.")], status: status(), missionText: { _ in (en: "New call.", de: "Neuer Ruf.") })
        #expect(o[0].text == "New call." && o[0].translation == "Neuer Ruf.")
    }
}
