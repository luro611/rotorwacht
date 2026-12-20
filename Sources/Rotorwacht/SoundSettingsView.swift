import SwiftUI
import RotorwachtCore

/// Music on/off, radio on/off and the volumes. Used in the start menu and in the pause card.
struct SoundSettingsView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        // Zwei Zeilen: in einer Zeile war sie breiter als das Startmenü und staucht die Beschriftungen senkrecht.
        VStack(spacing: 8) {
            HStack(spacing: 18) {
                Eyebrow(tr("Ton")).fixedSize()
                musicRow
            }
            HStack(spacing: 18) { radioRow }
        }
    }

    @ViewBuilder private var musicRow: some View {
            Button(model.sound.musicOn ? tr("Musik an") : tr("Musik aus")) { model.sound.musicOn.toggle() }
                .buttonStyle(LevelButtonStyle(selected: model.sound.musicOn))
                .accessibilityLabel(tr("Musik ein- oder ausschalten"))
            slider(tr("Musik"), value: $model.sound.musicVolume).opacity(model.sound.musicOn ? 1 : 0.4)
            slider(tr("Effekte"), value: $model.sound.effectsVolume)
    }

    @ViewBuilder private var radioRow: some View {
            Button(model.sound.radioOn ? tr("Funk an") : tr("Funk aus")) { model.sound.radioOn.toggle() }
                .buttonStyle(LevelButtonStyle(selected: model.sound.radioOn))
                .accessibilityLabel(tr("Funkmeldungen ein- oder ausschalten"))
            slider(tr("Funk"), value: $model.sound.radioVolume).opacity(model.sound.radioOn ? 1 : 0.4)
            if L10n.language == .de {
                Button(model.sound.radioTranslate ? tr("Funk übersetzen") : tr("Funk nicht übersetzen")) { model.sound.radioTranslate.toggle() }
                    .buttonStyle(LevelButtonStyle(selected: model.sound.radioTranslate))
                    .accessibilityLabel(tr("Deutsche Übersetzung unter dem Funk ein- oder ausschalten"))
            }
    }

    private func slider(_ title: String, value: Binding<Double>) -> some View {
        HStack(spacing: 8) {
            Text(title).font(Theme.text(12)).foregroundColor(Theme.muted).fixedSize()
            Slider(value: value, in: 0...1).tint(Theme.accent).frame(width: 110)
                .accessibilityLabel(tr("Lautstärke %@", title))
        }
    }
}
