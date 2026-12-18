import SwiftUI
import RotorwachtCore

/// Language of the game: follow the system, or German, or English. Applies at once.
struct LanguageSettingsView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        HStack(spacing: 18) {
            Eyebrow(tr("Sprache"))
            ForEach(LanguageChoice.allCases, id: \.self) { c in
                Button(label(c)) { model.languageChoice = c }
                    .buttonStyle(LevelButtonStyle(selected: model.languageChoice == c))
            }
        }
    }

    private func label(_ c: LanguageChoice) -> String {
        switch c {
        case .system: tr("System")
        case .de: "Deutsch"
        case .en: "English"
        }
    }
}
