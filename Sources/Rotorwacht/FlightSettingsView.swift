import SwiftUI
import RotorwachtCore

/// Flight behaviour (classic as in 1.0 or refined) and the camera look-ahead. Applies from the next Einsatz.
struct FlightSettingsView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 18) {
                Eyebrow("Flugverhalten")
                Button("Klassisch") { model.flight.mode = .classic }
                    .buttonStyle(LevelButtonStyle(selected: model.flight.mode == .classic))
                    .accessibilityLabel("Flugverhalten klassisch")
                Button("Verfeinert") { model.flight.mode = .refined }
                    .buttonStyle(LevelButtonStyle(selected: model.flight.mode == .refined))
                    .accessibilityLabel("Flugverhalten verfeinert")
                Button(model.flight.cameraLookAhead ? "Kamera schaut voraus" : "Kamera ruhig") { model.flight.cameraLookAhead.toggle() }
                    .buttonStyle(LevelButtonStyle(selected: model.flight.cameraLookAhead))
                    .disabled(model.flight.mode == .classic)
                    .opacity(model.flight.mode == .classic ? 0.4 : 1)
                    .accessibilityLabel("Kamera schaut voraus ein- oder ausschalten")
            }
            Text(model.flight.mode == .refined
                 ? "Verfeinert: weicher Schub, Böen spürbar, Landungen werden gewertet. Gilt ab dem nächsten Einsatz; der Modus wird in den Bestenlisten nicht vermerkt."
                 : "Klassisch: Flugverhalten wie in 1.0 (Staub und Funken sehen etwas anders aus). Gilt ab dem nächsten Einsatz.")
                .font(Theme.text(11)).foregroundColor(Theme.muted)
        }
    }
}
