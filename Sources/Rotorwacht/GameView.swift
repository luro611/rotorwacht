import SwiftUI
import SpriteKit
import RotorwachtCore

struct GameView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        ZStack {
            if let scene = model.scene {
                SpriteView(scene: scene, preferredFramesPerSecond: 60, options: [.ignoresSiblingOrder])
                    .ignoresSafeArea()
            }
            HUDView(hud: model.hud, translate: model.sound.radioTranslate)
                .allowsHitTesting(false)
            if model.paused { PauseOverlay() }
            if model.screen == .result, let r = model.result { ResultOverlay(result: r, mission: model.mission) }
        }
        .background(Color.black)
    }
}

private struct Bar: View {
    let label: String
    let value: Double
    var warnBelow = 0.25
    var tint: Color? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased()).font(Theme.mono(10)).tracking(1.4).foregroundColor(Theme.muted)
            ZStack(alignment: .leading) {
                Rectangle().fill(Theme.soft)
                GeometryReader { g in
                    Rectangle().fill(value < warnBelow ? Theme.accentStrong : (tint ?? Theme.accent))
                        .frame(width: g.size.width * CGFloat(max(0, min(1, value))))
                }
            }
            .frame(width: 150, height: 6)
            .overlay(Rectangle().stroke(Theme.line, lineWidth: 1))
        }
    }
}

private struct Stat: View {
    let label: String
    let value: String
    var alignment: HorizontalAlignment = .leading
    var body: some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(label.uppercased()).font(Theme.mono(10)).tracking(1.4).foregroundColor(Theme.muted)
            Text(value).font(Theme.serif(28)).foregroundColor(Theme.ink)
        }
    }
}

struct HUDView: View {
    let hud: HUDSnapshot
    /// Show the German version under radio messages (German interface and the setting on).
    var translate = false

    private func time(_ s: Double) -> String {
        if s > 50_000 { return "∞" }
        let t = Int(s.rounded(.up))
        return String(format: "%d:%02d", t / 60, t % 60)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 18) {
                panel {
                    VStack(alignment: .leading, spacing: 10) {
                        Bar(label: tr("Treibstoff"), value: hud.fuel)
                        Bar(label: tr("Haltbarkeit"), value: hud.durability)
                        Bar(label: hud.filling ? tr("Wasser · füllt") : tr("Wasser"), value: hud.water, warnBelow: 0.12, tint: Theme.ink)
                        if hud.ice >= 0 { Bar(label: tr("Eis"), value: hud.ice, warnBelow: 0, tint: hud.ice > 0.5 ? Theme.accentStrong : Theme.muted) }
                        if hud.swelter >= 0 { Bar(label: tr("Hitze"), value: hud.swelter, warnBelow: 0, tint: Theme.accentStrong) }
                    }
                }
                panel {
                    HStack(spacing: 18) {
                        Stat(label: hud.combo >= 2 ? tr("Punkte · Kombo ×%d", hud.combo) : tr("Punkte"), value: "\(hud.score)")
                        Stat(label: tr("An Bord"), value: "\(hud.aboard)/\(hud.capacity)")
                        Stat(label: tr("Hubschrauber"), value: hud.helicoptersTotal < 0 ? "∞" : "\(hud.helicoptersLeft)/\(hud.helicoptersTotal)")
                    }
                }
                Spacer(minLength: 8)
                panel {
                    HStack(spacing: 18) {
                        Stat(label: tr("Gerettet"), value: "\(hud.rescued)/\(hud.total)", alignment: .trailing)
                        Stat(label: tr("Zeit"), value: time(hud.timeLeft), alignment: .trailing)
                    }
                }
            }
            MiniMap(hud: hud).padding(.top, 10)
            if let o = hud.objective { ObjectiveStrip(line: o).padding(.top, 6) }
            if let text = hud.radio {
                RadioStrip(text: text, translation: translate && L10n.language == .de ? hud.radioTranslation : nil, id: hud.radioID).padding(.top, 8)
            }
            Spacer()
            if hud.winch >= 0 {
                VStack(spacing: 4) {
                    Bar(label: hud.winchSteady ? tr("Seilwinde · ruhig halten") : tr("Seilwinde · zu unruhig"), value: hud.winch, warnBelow: 0, tint: hud.winchSteady ? Theme.accent : Theme.accentStrong)
                }
                .padding(.bottom, 8)
            }
            VStack(spacing: 6) {
                ForEach(Array(hud.messages.enumerated()), id: \.offset) { _, m in
                    Text(m).font(Theme.textMedium(14)).foregroundColor(Theme.ink)
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(Theme.bg.opacity(0.85))
                        .overlay(RoundedRectangle(cornerRadius: Theme.radius).stroke(Theme.line, lineWidth: 1))
                }
            }
            .padding(.bottom, 18)
        }
        .padding(16)
    }

    private func panel<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(Theme.bg.opacity(0.82))
            .overlay(RoundedRectangle(cornerRadius: Theme.radius).stroke(Theme.line, lineWidth: 1))
    }
}

/// The current step of the Einsatz under the overview: "Ziel · Funkmast instand setzen" with a hairline bar while it works.
struct ObjectiveStrip: View {
    let line: ObjectiveLine
    var body: some View {
        HStack(spacing: 10) {
            Text(tr("ZIEL")).font(Theme.mono(10)).foregroundColor(Theme.accentStrong)
            Text(line.text).font(Theme.textMedium(13)).foregroundColor(Theme.ink).lineLimit(1)
            if line.progress >= 0 {
                ZStack(alignment: .leading) {
                    Rectangle().fill(Theme.line).frame(width: 90, height: 3)
                    Rectangle().fill(Theme.accent).frame(width: 90 * max(0, min(1, line.progress)), height: 3)
                }
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 6)
        .background(Theme.bg.opacity(0.82))
        .overlay(RoundedRectangle(cornerRadius: Theme.radius).stroke(Theme.line, lineWidth: 1))
    }
}

/// Thin overview of the whole valley: camp, waiting people, own position.
struct MiniMap: View {
    let hud: HUDSnapshot

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, midY = size.height / 2
            func x(_ v: Double) -> CGFloat { CGFloat(v / hud.worldWidth) * w }
            var line = Path(); line.move(to: CGPoint(x: 0, y: midY)); line.addLine(to: CGPoint(x: w, y: midY))
            ctx.stroke(line, with: .color(Theme.line), lineWidth: 1)
            // Camp
            ctx.fill(Path(CGRect(x: x(hud.baseX) - 6, y: midY - 6, width: 12, height: 12)), with: .color(Theme.ink))
            for p in hud.points where p.waiting > 0 {
                let col = p.endangered ? Theme.accentStrong : Theme.accent
                ctx.fill(Path(ellipseIn: CGRect(x: x(p.x) - 5, y: midY - 5, width: 10, height: 10)), with: .color(col))
                ctx.draw(Text("\(p.waiting)").font(Theme.mono(9)).foregroundColor(Theme.muted), at: CGPoint(x: x(p.x), y: midY - 13))
            }
            for sp in hud.spans {
                let r = CGRect(x: x(sp.lo), y: midY - 4, width: max(3, x(sp.hi) - x(sp.lo)), height: 8)
                ctx.fill(Path(r), with: .color(sp.lava ? Theme.accentStrong : Theme.muted))
            }
            for cx in hud.crusts {
                let w2 = x(LavaCrust.cellWidth) / 2 + 0.5
                ctx.fill(Path(CGRect(x: x(cx) - w2, y: midY - 4, width: w2 * 2, height: 8)), with: .color(Theme.muted))
            }
            for ox in hud.outposts {
                ctx.stroke(Path(CGRect(x: x(ox) - 5, y: midY - 5, width: 10, height: 10)), with: .color(Theme.ink), lineWidth: 1.2)
            }
            for fx in hud.fires {
                ctx.fill(Path(CGRect(x: x(fx) - 2, y: midY - 9, width: 4, height: 7)), with: .color(Theme.accentStrong))
            }
            var tri = Path()
            let hx = x(hud.heliX)
            tri.move(to: CGPoint(x: hx, y: midY + 3)); tri.addLine(to: CGPoint(x: hx - 5, y: midY + 12)); tri.addLine(to: CGPoint(x: hx + 5, y: midY + 12)); tri.closeSubpath()
            ctx.fill(tri, with: .color(Theme.ink))
        }
        .frame(width: 520, height: 34)
        .padding(.horizontal, 12)
        .background(Theme.bg.opacity(0.82))
        .overlay(RoundedRectangle(cornerRadius: Theme.radius).stroke(Theme.line, lineWidth: 1))
    }
}

struct PauseOverlay: View {
    @EnvironmentObject var model: AppModel
    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
            VStack(alignment: .leading, spacing: 14) {
                Eyebrow(tr("Pause"))
                AccentTitle(plain: tr("Kurz "), accent: tr("durchatmen"), size: 40)
                HStack(spacing: 10) {
                    Button(tr("Weiter")) { model.setPaused(false) }
                        .buttonStyle(PrimaryButtonStyle()).keyboardShortcut(.defaultAction)
                        .modifier(PadFocusRing(on: model.controllerName != nil && model.overlayFocus == 0))
                    Button(tr("Einsatz abbrechen")) { model.backToStart() }
                        .buttonStyle(QuietButtonStyle())
                        .modifier(PadFocusRing(on: model.controllerName != nil && model.overlayFocus == 1))
                }
                Text(model.controllerName != nil ? tr("Esc oder Start setzt den Einsatz fort, A bestätigt.") : tr("Esc setzt den Einsatz fort."))
                    .font(Theme.mono(11)).foregroundColor(Theme.muted)
                if model.controllerLost {
                    Text(tr("Controller getrennt. Wieder anschließen oder mit der Tastatur weiterfliegen."))
                        .font(Theme.mono(11)).foregroundColor(Theme.accentStrong)
                }
                SoundSettingsView()
            }
            .padding(26)
            .background(Theme.surface)
            .overlay(RoundedRectangle(cornerRadius: Theme.radius).stroke(Theme.line, lineWidth: 1))
        }
    }
}

struct ResultOverlay: View {
    @EnvironmentObject var model: AppModel
    let result: MissionResult
    var mission: Mission? = nil
    private var fireMission: Bool { mission?.isFire ?? false }
    /// What takes the people who are not rescued: "Vom Wasser erreicht" etc. nil = not shown separately.
    private var lostLabel: String? {
        switch mission?.hazard {
        case "fire": return nil
        case "volcano": return tr("Von der Lava erreicht")
        case "avalanche": return tr("Von Lawinen erfasst")
        case "surge": return tr("Von der Flutwelle erreicht")
        case "storm", "quake", "rig", "blizzard", "sandstorm", "quarry": return nil
        default: return tr("Vom Wasser erreicht")
        }
    }

    private var headline: (String, String) {
        switch result.outcome {
        case .completed: return (tr("Einsatz "), tr("geschafft"))
        case .timeUp: return (tr("Die Zeit ist "), tr("abgelaufen"))
        case .failed: return (tr("Alle Hubschrauber "), tr("verloren"))
        }
    }

    private func row(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k).font(Theme.text(14)).foregroundColor(Theme.muted)
            Spacer()
            Text(v).font(Theme.mono(14)).foregroundColor(Theme.ink)
        }
        .padding(.vertical, 7)
        .overlay(Rectangle().fill(Theme.line).frame(height: 1), alignment: .bottom)
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
            HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                if let run = model.endless {
                    Eyebrow(tr("Endlos · Stufe %d · %@", mission?.number ?? run.stage, mission?.title ?? ""))
                    AccentTitle(plain: run.isOver ? tr("Der Lauf ist ") : tr("Stufe "), accent: run.isOver ? tr("zu Ende") : tr("geschafft"), size: 44)
                } else {
                    Eyebrow(tr("Einsatz %d · %@ · %@%@", mission?.number ?? 1, mission?.title ?? tr("Hochwasser im Flusstal"), model.playedLevel.label, model.playedLook.label.isEmpty ? "" : " · " + model.playedLook.label))
                    AccentTitle(plain: headline.0, accent: headline.1, size: 44)
                }
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { i in
                        Text("★").font(.system(size: 26)).foregroundColor(i < result.stars ? Theme.accent : Theme.line)
                    }
                    Text(tr("%d Punkte", result.score)).font(Theme.mono(13)).foregroundColor(Theme.muted).padding(.leading, 10)
                }
                VStack(spacing: 0) {
                    row(tr("Gerettet"), tr("%d von %d", result.rescued, result.total))
                    if let l = lostLabel { row(l, "\(result.lost)") }
                    row(fireMission ? tr("Vom Feuer verletzt oder nicht abgeholt") : tr("Verletzt oder nicht abgeholt"), "\(result.injured + (lostLabel == nil && !fireMission ? result.lost : 0))")
                    row(tr("Hubschrauber verloren"), "\(result.helicoptersLost)")
                    if result.timeBonus + result.comboBonus + result.flightBonus + result.bridgeBonus + result.landingBonus + result.objectiveBonus > 0 {
                        row(tr("Bonus Zeit"), "+\(result.timeBonus)")
                        row(tr("Bonus Kombo (längste Serie ×%d)", result.bestCombo), "+\(result.comboBonus)")
                        if result.flightBonus > 0 { row(tr("Bonus Flüge"), "+\(result.flightBonus)") }
                        if result.bridgeBonus > 0 { row(tr("Bonus Brücken"), "+\(result.bridgeBonus)") }
                        if result.landingBonus > 0 { row(tr("Bonus sanfte Landungen"), "+\(result.landingBonus)") }
                        if result.objectiveBonus > 0 { row(tr("Bonus Ziele"), "+\(result.objectiveBonus)") }
                    }
                    row(tr("Zeit"), String(format: "%d:%02d", Int(result.timeUsed) / 60, Int(result.timeUsed) % 60))
                    if model.endless == nil { row(tr("Rang"), model.standing.rank.label) }
                }
                .padding(.top, 4)
                if model.endless == nil, let up = model.promotion {
                    HStack(spacing: 8) {
                        Text(tr("BEFÖRDERT")).font(Theme.mono(10)).foregroundColor(Theme.accentStrong)
                        Text(tr("zum %@", up.label)).font(Theme.serifItalic(22)).foregroundColor(Theme.accent)
                    }
                }
                HStack(spacing: 10) {
                    Button(model.endless == nil ? tr("Noch einmal") : (model.endless?.isOver == true ? tr("Neuer Lauf") : tr("Nächster Einsatz"))) { model.playAgain() }
                        .buttonStyle(PrimaryButtonStyle()).modifier(DefaultActionIf((model.lastEntry == nil && model.lastEndlessEntry == nil) || model.nameConfirmed))
                        .modifier(PadFocusRing(on: model.controllerName != nil && model.overlayFocus == 0))
                    Button(tr("Zum Start")) { model.backToStart() }
                        .buttonStyle(QuietButtonStyle())
                        .modifier(PadFocusRing(on: model.controllerName != nil && model.overlayFocus == 1))
                }
                .padding(.top, 8)
            }
            .padding(28)
            .frame(width: 460)
            VStack(alignment: .leading, spacing: 10) {
                if let run = model.endless {
                    EndlessSidePanel(run: run, next: model.endlessNext)
                } else {
                Eyebrow(tr("Bestenliste · %@", model.playedLevel.label))
                ScoreListView(entries: model.scores(model.missionID, model.playedLevel), highlight: model.lastEntry, compact: true)
                }
                if model.lastEntry != nil || model.lastEndlessEntry != nil {
                    Text(tr("Neuer Eintrag: Platz %d", ((model.lastEntry?.place ?? model.lastEndlessEntry?.place) ?? 0) + 1)).font(Theme.mono(11)).foregroundColor(Theme.accentStrong)
                    if !model.nameConfirmed { NameField() }
                }
                Spacer(minLength: 0)
            }
            .padding(28)
            .frame(width: 330, alignment: .topLeading)
            .overlay(Rectangle().fill(Theme.line).frame(width: 1), alignment: .leading)
            }
            .background(Theme.surface)
            .overlay(RoundedRectangle(cornerRadius: Theme.radius).stroke(Theme.line, lineWidth: 1))
            .fixedSize()
        }
    }
}

/// Accent ring around the button the controller would press.
struct PadFocusRing: ViewModifier {
    let on: Bool
    func body(content: Content) -> some View {
        content.overlay(RoundedRectangle(cornerRadius: Theme.radius).stroke(Theme.accent, lineWidth: 2).padding(-4).opacity(on ? 1 : 0))
    }
}

/// A radio message: small mono "Funk" label and the text, thin hairline frame like the other panels.
struct RadioStrip: View {
    let text: String
    /// German version, shown small under the English text (nil: not shown).
    var translation: String? = nil
    let id: Int

    var body: some View {
        HStack(spacing: 10) {
            Text(tr("FUNK")).font(Theme.mono(11)).tracking(1.6).foregroundColor(Theme.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text(text).font(Theme.textMedium(14)).foregroundColor(Theme.ink)
                    .lineLimit(2).multilineTextAlignment(.leading)
                if let translation, !translation.isEmpty {
                    Text(translation).font(Theme.text(11)).foregroundColor(Theme.muted)
                        .lineLimit(2).multilineTextAlignment(.leading)
                }
            }
        }
        .frame(maxWidth: 460)
        .padding(.horizontal, 14).padding(.vertical, 7)
        .background(Theme.bg.opacity(0.88))
        .overlay(RoundedRectangle(cornerRadius: Theme.radius).stroke(Theme.line, lineWidth: 1))
        .id(id)
        .transition(.opacity)
        .animation(.easeOut(duration: 0.2), value: id)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(tr("Funk: %@", text))
    }
}
