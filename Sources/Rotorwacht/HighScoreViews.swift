import SwiftUI
import RotorwachtCore

/// One list of the best results: place, name, stars, points, date. `highlight` marks the player's own new entry.
struct ScoreListView: View {
    let entries: [ScoreEntry]
    var highlight: (place: Int, date: Date)? = nil
    var compact = false

    private static var dateFormat: DateFormatter {
        let f = DateFormatter(); f.locale = Locale(identifier: L10n.language == .en ? "en_US" : "de_DE"); f.dateFormat = tr("dd.MM.yy"); return f
    }

    var body: some View {
        VStack(spacing: 0) {
            if entries.isEmpty {
                Text(tr("Noch keine Einträge.")).font(Theme.text(13)).foregroundColor(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 10)
            }
            ForEach(Array(entries.enumerated()), id: \.offset) { i, e in
                let mine = highlight?.place == i && highlight?.date == e.date
                HStack(spacing: 10) {
                    Text("\(i + 1)").font(Theme.mono(12)).foregroundColor(mine ? Theme.accentStrong : Theme.muted).frame(width: 22, alignment: .trailing)
                    Text(e.name).font(mine ? Theme.textMedium(compact ? 13 : 14) : Theme.text(compact ? 13 : 14))
                        .foregroundColor(mine ? Theme.accentStrong : Theme.ink).lineLimit(1)
                    if let look = e.look, !look.isEmpty {
                        Text(RunLook.localized(look)).font(Theme.mono(10)).foregroundColor(Theme.muted).lineLimit(1)
                    }
                    Spacer(minLength: 6)
                    Text(String(repeating: "★", count: e.stars) + String(repeating: "☆", count: 3 - min(3, e.stars)))
                        .font(.system(size: 11)).foregroundColor(mine ? Theme.accent : Theme.muted)
                    Text("\(e.score)").font(Theme.mono(13)).foregroundColor(Theme.ink).frame(width: 52, alignment: .trailing)
                    if !compact {
                        Text(Self.dateFormat.string(from: e.date)).font(Theme.mono(11)).foregroundColor(Theme.muted).frame(width: 64, alignment: .trailing)
                    }
                }
                .padding(.vertical, compact ? 4 : 6)
                .padding(.horizontal, 6)
                .background(mine ? Theme.soft : Color.clear)
                .overlay(Rectangle().fill(Theme.line).frame(height: 1), alignment: .bottom)
            }
        }
    }
}

/// The Bestenliste of the start menu: choose Einsatz and level.
struct HighScoreSheet: View {
    @EnvironmentObject var model: AppModel
    private var missionID: String { model.scoreMission }
    private var level: Difficulty { model.scoreLevel }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Eyebrow(tr("Bestenliste · Top 10"))
            AccentTitle(plain: tr("Die besten "), accent: tr("Piloten"), size: 34)
            HStack(spacing: 8) {
                ForEach(Array(model.missions.enumerated()), id: \.element.id) { _, m in
                    Button("\(m.number ?? 1)") { model.scoreMission = m.id }
                        .buttonStyle(LevelButtonStyle(selected: missionID == m.id))
                        .help(m.title)
                }
                Spacer()
            }
            HStack(spacing: 8) {
                ForEach(Difficulty.allCases, id: \.self) { l in
                    Button(l.label) { model.scoreLevel = l }.buttonStyle(LevelButtonStyle(selected: level == l))
                }
                Spacer()
            }
            if let m = model.missions.first(where: { $0.id == missionID }) {
                Text(tr("Einsatz %d · %@", m.number ?? 1, m.title)).font(Theme.mono(12)).foregroundColor(Theme.muted)
            }
            ScoreListView(entries: model.scores(missionID, level))
            HStack {
                Text(tr("Gespeichert auf diesem Mac. Name ändern: Einstellungen (Cmd+,).")).font(Theme.mono(10)).foregroundColor(Theme.muted)
                Spacer()
                Button(tr("Schließen")) { model.showScores = false }.buttonStyle(QuietButtonStyle()).keyboardShortcut(.cancelAction)
            }
            .padding(.top, 6)
        }
        .padding(26)
        .frame(width: 560)
        .background(Theme.bg)
        .onAppear { model.scoreLevel = model.difficulty; model.scoreMission = model.missions.first?.id ?? model.scoreMission }
    }
}

/// Name field on the result card, shown until the name has been confirmed once.
struct NameField: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        HStack(spacing: 8) {
            Text(tr("Name")).font(Theme.mono(11)).foregroundColor(Theme.muted)
            TextField(tr("Pilot"), text: $model.nameDraft)
                .textFieldStyle(.plain).font(Theme.text(13)).foregroundColor(Theme.ink)
                .padding(.horizontal, 8).padding(.vertical, 5)
                .overlay(RoundedRectangle(cornerRadius: Theme.radius).stroke(Theme.line, lineWidth: 1))
                .onSubmit { model.confirmName(model.nameDraft) }
            Button(tr("Eintragen")) { model.confirmName(model.nameDraft) }.buttonStyle(QuietButtonStyle())
        }
    }
}

/// Practice mode: pick a course, level and optionally slower hazards.
struct PracticeSheet: View {
    @EnvironmentObject var model: AppModel

    private func courseColumn(_ courses: [PracticeCourse]) -> some View {
        VStack(spacing: 0) {
            ForEach(courses, id: \.id) { c in
                let on = model.practiceCourse == c.id
                Button { model.practiceCourse = c.id } label: {
                    Text(c.title).font(on ? Theme.textMedium(14) : Theme.text(14)).foregroundColor(on ? Theme.accentStrong : Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 7).padding(.horizontal, 6)
                        .background(on ? Theme.soft : Color.clear)
                        .overlay(Rectangle().fill(Theme.line).frame(height: 1), alignment: .bottom)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(c.hint)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Eyebrow(tr("Üben · ohne Wertung"))
            AccentTitle(plain: tr("Gefahren "), accent: tr("üben"), size: 34)
            Text(tr("Unbegrenzt Hubschrauber, nach einem Verlust geht es sofort am Start weiter. Kein Punktestand, keine Bestenliste, der Fortschritt bleibt unverändert."))
                .font(Theme.text(12)).foregroundColor(Theme.muted).fixedSize(horizontal: false, vertical: true)
            // Two columns, so all courses are visible without scrolling; the hint of the chosen one stands below.
            HStack(alignment: .top, spacing: 14) {
                let half = (Practice.courses.count + 1) / 2
                courseColumn(Array(Practice.courses.prefix(half)))
                courseColumn(Array(Practice.courses.dropFirst(half)))
            }
            Text(Practice.course(model.practiceCourse)?.hint ?? "")
                .font(Theme.text(12)).foregroundColor(Theme.muted).frame(maxWidth: .infinity, minHeight: 18, alignment: .leading)
            HStack(spacing: 10) {
                Eyebrow(tr("Stufe"))
                ForEach(Difficulty.allCases, id: \.self) { l in
                    Button(l.label) { model.difficulty = l }.buttonStyle(LevelButtonStyle(selected: model.difficulty == l))
                }
                Spacer()
                Button(model.practiceSlow ? tr("Langsamer: an") : tr("Langsamer: aus")) { model.practiceSlow.toggle() }
                    .buttonStyle(LevelButtonStyle(selected: model.practiceSlow))
                    .help(tr("Shutter, Gefahren, Wetter, Eis, Hitze und Seegang langsamer und milder"))
            }
            HStack {
                Button(tr("Schließen")) { model.showPractice = false }.buttonStyle(QuietButtonStyle()).keyboardShortcut(.cancelAction)
                Spacer()
                Button(tr("Üben starten")) { model.startPractice() }.buttonStyle(PrimaryButtonStyle()).keyboardShortcut(.defaultAction)
            }
            .padding(.top, 6)
        }
        .padding(26)
        .frame(width: 600)
        .background(Theme.bg)
    }
}
