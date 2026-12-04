import SwiftUI
import RotorwachtCore

/// Rank in the start menu: the name in the serif italic, nine hairline segments (one per rank, the next one fills up
/// with the progress) and what is missing for the next rank. Derived from the progress, nothing is stored.
struct RankBadge: View {
    let standing: RankStanding

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 10) {
                Eyebrow("Rang")
                Text(standing.rank.label).font(Theme.serifItalic(22)).foregroundColor(Theme.accent)
                Text(standing.next.map { "noch \(standing.missing) Punkte bis \($0.label)" } ?? "höchster Rang erreicht")
                    .font(Theme.mono(11)).foregroundColor(Theme.muted)
            }
            HStack(spacing: 3) {
                ForEach(Rank.allCases, id: \.rawValue) { r in
                    segment(r)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rang \(standing.rank.label), \(standing.points) Punkte")
    }

    private func segment(_ r: Rank) -> some View {
        let fill: CGFloat = r <= standing.rank ? 1 : (r == standing.next ? CGFloat(standing.fraction) : 0)
        return ZStack(alignment: .leading) {
            Rectangle().fill(Theme.line).frame(width: 26, height: 3)
            Rectangle().fill(Theme.accent).frame(width: 26 * fill, height: 3)
        }
        .help(r.label)
    }
}

/// Switch in the start menu: each run draws time of day and weather (within the limits of the Einsatz), or as written.
struct VariationSettingsView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 18) {
                Eyebrow("Durchläufe")
                Button("Wechselnd") { model.varyRuns = true }
                    .buttonStyle(LevelButtonStyle(selected: model.varyRuns))
                    .accessibilityLabel("Tageszeit und Wetter wechseln")
                Button("Wie geschrieben") { model.varyRuns = false }
                    .buttonStyle(LevelButtonStyle(selected: !model.varyRuns))
                    .accessibilityLabel("Tageszeit und Wetter fest")
            }
            Text(model.varyRuns
                 ? "Wechselnd: Tageszeit und Wetter wählt jeder Durchlauf neu, innerhalb der Grenzen des Einsatzes. Die Bestenliste zeigt, wie geflogen wurde."
                 : "Wie geschrieben: jeder Einsatz immer mit demselben Himmel und Wetter. Gilt ab dem nächsten Einsatz.")
                .font(Theme.text(11)).foregroundColor(Theme.muted)
        }
    }
}
