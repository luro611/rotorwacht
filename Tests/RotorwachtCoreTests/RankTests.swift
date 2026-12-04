import Testing
import Foundation
@testable import RotorwachtCore

/// Rang (Planung 11, 1.1d, Punkt 12): derived, never stored.
@Suite struct RankTests {
    private func result(stars: Int, score: Int = 1000) -> MissionResult {
        MissionResult(outcome: .completed, total: 10, rescued: 10, lost: 0, injured: 0, timeUsed: 100, helicoptersLost: 0, score: score, stars: stars)
    }

    @Test func nineRanksWithTheirOwnGermanNames() {
        #expect(Rank.allCases.count == 9)
        #expect(Rank.anwaerter.label == "Anwärter" && Rank.einsatzleiter.label == "Einsatzleiter")
        #expect(Set(Rank.allCases.map(\.label)).count == 9)
        #expect(Rank.thresholds.count == 9 && Rank.thresholds.first == 0)
        #expect(zip(Rank.thresholds, Rank.thresholds.dropFirst()).allSatisfy { $0 < $1 })
    }

    @Test func rankFollowsThePointsMonotonicallyAndSharpAtTheThresholds() {
        var last = Rank.anwaerter
        for p in 0...500 {
            let r = Rank.of(points: p)
            #expect(r >= last)
            last = r
        }
        for r in Rank.allCases {
            #expect(Rank.of(points: r.threshold) == r)
            if r.threshold > 0 { #expect(Rank.of(points: r.threshold - 1) == r.rawValue.advanced(by: -1).asRank) }
        }
        #expect(Rank.of(points: 100_000) == .einsatzleiter && Rank.of(points: -5) == .anwaerter)
    }

    @Test func theTopIsReachableButNotWithEasyLevelsAlone() {
        let n = MissionLibrary.all.count
        #expect(PlayerProgress.maxRankPoints(missions: n) >= Rank.einsatzleiter.threshold)
        // Everything on the three easier levels with three stars is still below the top rank.
        var p = PlayerProgress()
        for id in MissionLibrary.all { for l in [Difficulty.beginner, .easy, .medium] { p.record(missionID: id, level: l, result: result(stars: 3)) } }
        #expect(p.rank < .einsatzleiter)
        for id in MissionLibrary.all { for l in Difficulty.allCases { p.record(missionID: id, level: l, result: result(stars: 3)) } }
        #expect(p.rank == .einsatzleiter && p.rankPoints() == PlayerProgress.maxRankPoints(missions: n))
    }

    @Test func emptyProgressIsTheLowestRank() {
        let s = PlayerProgress().standing()
        #expect(s.rank == .anwaerter && s.points == 0 && s.next == .helfer && s.missing == Rank.helfer.threshold && s.fraction == 0)
    }

    @Test func starsTimesLevelWeightAreSummedAndTheBestRecordCounts() {
        var p = PlayerProgress()
        p.record(missionID: "hochwasser", level: .medium, result: result(stars: 2))
        p.record(missionID: "hochwasser", level: .medium, result: result(stars: 1))   // worse: does not lower it
        p.record(missionID: "waldbrand", level: .pro, result: result(stars: 1))
        #expect(p.rankPoints() == 2 * 3 + 1 * 5)
        // A record of an Einsatz that no longer exists does not count.
        p.record(missionID: "gibtsnicht", level: .pro, result: result(stars: 3))
        #expect(p.rankPoints() == 11)
    }

    @Test func standingShowsTheWayToTheNextRank() {
        let s = RankStanding(points: 6)
        #expect(s.rank == .helfer && s.next == .retter && s.missing == 6 && abs(s.fraction - 0.25) < 1e-9)
        let top = RankStanding(points: 400)
        #expect(top.rank == .einsatzleiter && top.next == nil && top.missing == 0 && top.fraction == 1)
    }

    @Test func aRecordPromotes() {
        var p = PlayerProgress()
        let before = p.rank
        for id in MissionLibrary.all.prefix(2) { p.record(missionID: id, level: .medium, result: result(stars: 3)) }   // 18 points
        #expect(before == .anwaerter && p.rank == .retter)
    }

    @Test func oldProgressFilesGiveARankWithoutMigration() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString)-progress.json")
        try #"{"records":{"hochwasser|easy":{"stars":2,"score":900},"kueste|hard":{"stars":3,"score":1500},"vulkan|medium":{"stars":1,"score":400}}}"#
            .write(to: url, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: url) }
        let p = PlayerProgress.load(from: url)
        #expect(p.rankPoints() == 2 * 2 + 3 * 4 + 1 * 3)
        // The file format did not change: saving writes only the records.
        let saved = try JSONEncoder().encode(p)
        #expect(try JSONSerialization.jsonObject(with: saved) is [String: Any])
        #expect(String(decoding: saved, as: UTF8.self).contains("rank") == false)
    }
}

private extension Int {
    var asRank: Rank { Rank(rawValue: self)! }
}
