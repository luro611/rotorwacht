import SwiftUI
import RotorwachtCore

/// "Über Rotorwacht": who made the game, with what, under which licenses. Designsprache lurohome.
struct AboutView: View {
    var body: some View {
        VStack(spacing: 18) {
            Siegel(size: 96)
            (Text(verbatim: "Rotor").font(Theme.serif(40)).foregroundColor(Theme.ink)
             + Text(verbatim: "wacht").font(Theme.serifItalic(40)).foregroundColor(Theme.accent))
            Text(tr("Version %@", appVersion)).font(Theme.mono(11)).foregroundColor(Theme.muted)
            Text(tr("Ein Rettungshubschrauber-Spiel für den Mac, geflogen von der Seite durch fünfzehn Katastrophen-Einsätze."))
                .font(Theme.text(14)).foregroundColor(Theme.ink).multilineTextAlignment(.center)
            Rectangle().fill(Theme.line).frame(height: 1)
            VStack(alignment: .leading, spacing: 14) {
                block(tr("Von"), tr("Lutz Rothe (luro), entwickelt gemeinsam mit Claude von Anthropic."))
                block(tr("Technik"), tr("Swift, SpriteKit und SwiftUI. Grafiken mit Blender gerechnet, Musik und Klänge im Programm erzeugt, Updates mit Sparkle."))
                block(tr("Lizenzen"), tr("Programmcode: MIT. Eigene Grafiken und Töne: CC BY 4.0 („Rotorwacht von Lutz Rothe“). Schriften Instrument Serif, Inter, Archivo und Geist Mono: SIL Open Font License 1.1. Sparkle: MIT."))
                Text(tr("Eigenes Spiel: Thema, Figuren, Grafiken, Einsätze, Musik und Geräusche sind selbst entstanden, nichts stammt aus anderen Spielen. Es inspiriert sich nur am allgemeinen Prinzip der Hubschrauber-Rettungsspiele."))
                    .font(Theme.text(12)).foregroundColor(Theme.muted).fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(tr("Kontakt").uppercased()).font(Theme.mono(10)).foregroundColor(Theme.muted)
                    Link(destination: URL(string: "https://lurohome.de")!) { Text(verbatim: "lurohome.de") }.font(Theme.text(13)).foregroundColor(Theme.accent)
                    Link(destination: URL(string: "mailto:info@lurohome.de")!) { Text(verbatim: "info(at)lurohome.de") }.font(Theme.text(13)).foregroundColor(Theme.accent)
                }
            }
            Rectangle().fill(Theme.line).frame(height: 1)
            HStack {
                Text(tr("© 2026 Lutz Rothe")).font(Theme.mono(10)).foregroundColor(Theme.muted)
                Spacer()
                Wordmark(size: 22)
            }
        }
        .padding(30)
        .frame(width: 460)
        .background(Theme.bg)
    }

    private func block(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased()).font(Theme.mono(10)).foregroundColor(Theme.muted)
            Text(text).font(Theme.text(13)).foregroundColor(Theme.ink).fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct AboutMenuItem: View {
    @Environment(\.openWindow) private var openWindow
    var body: some View { Button(tr("Über Rotorwacht")) { openWindow(id: "ueber") } }
}
