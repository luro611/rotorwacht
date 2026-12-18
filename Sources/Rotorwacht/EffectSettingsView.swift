import SwiftUI
import RotorwachtCore

/// Effect level: all extra picture (fire light, sparks, soft rotor, headlight cone, steam, foam) or only the basics. Applies from the next Einsatz.
struct EffectSettingsView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 18) {
                Eyebrow(tr("Effekte"))
                Button(tr("Hoch")) { model.effects.level = .high }
                    .buttonStyle(LevelButtonStyle(selected: model.effects.level == .high))
                    .accessibilityLabel(tr("Effektstufe hoch"))
                Button(tr("Niedrig")) { model.effects.level = .low }
                    .buttonStyle(LevelButtonStyle(selected: model.effects.level == .low))
                    .accessibilityLabel(tr("Effektstufe niedrig"))
            }
            Text(model.effects.level == .high
                 ? tr("Hoch: Feuerschein, Funken, weicher Rotor, Scheinwerferkegel, Dampf und Gischt. Gilt ab dem nächsten Einsatz.")
                 : tr("Niedrig: nur das Nötigste, schont ältere Macs. Gilt ab dem nächsten Einsatz."))
                .font(Theme.text(11)).foregroundColor(Theme.muted)
        }
    }
}
