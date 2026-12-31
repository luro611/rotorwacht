import SwiftUI
import AppKit
import RotorwachtCore

/// Bedienungsanleitung im Menü „Hilfe“ (eigenes Fenster). Die Angaben stammen aus dem Spiel selbst
/// (Steuerung, Wertung, Stufen, Rang), nicht aus Annahmen.
struct HelpView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                header
                section(tr("Ziel"), [
                    tr("Du fliegst einen Rettungshubschrauber seitlich durch die Landschaft. Menschen warten auf Inseln, Dächern, Vorsprüngen und Plätzen. Du holst sie ab und bringst sie ins Lager am rechten Ende der Karte, bevor die Zeit abläuft oder die Gefahr sie erreicht."),
                    tr("Der erste Einsatz ist offen, jeder weitere öffnet, wenn der vorige geschafft ist. Fünfzehn Einsätze von der Flut im Flusstal bis zum Freizeitpark.")])
                gallery
                section(tr("Steuerung"), [
                    tr("Pfeiltasten: fliegen. Pfeil hoch startet, hebt und gibt Schub, Pfeil runter sinkt, links und rechts neigen den Hubschrauber und fahren."),
                    tr("Leertaste: Löschwasser abwerfen, solange sie gehalten wird."),
                    tr("Esc: Pause. Von dort geht es mit „Weiter“ oder erneutem Esc zurück in den Einsatz."),
                    tr("Controller (Xbox, PlayStation, MFi, per Bluetooth oder Kabel): Stick oder Steuerkreuz fliegen und wählen, A bestätigt und wirft Wasser ab, Start pausiert. Die Tastatur geht jederzeit parallel."),
                    tr("An der Seilwinde schwebst du ruhig über dem Vorsprung (in Seillänge, kaum Tempo, gerade); dann zieht das Seil die Menschen von selbst hoch. Wackelst du, läuft die Winde zurück.")])
                section(tr("Ablauf eines Einsatzes"), [
                    tr("Du startest im Lager rechts. Lies das Briefing, dann Pfeil hoch."),
                    tr("Lande sanft auf der markierten Fläche eines Rettungspunkts. Die Wartenden steigen ein. Die Kabine fasst zwölf Menschen (je Einsatz kann das abweichen); ist sie voll, meldet der Funk „Cabin full“ (die deutsche Übersetzung steht darunter)."),
                    tr("Fliege zurück ins Lager und lande dort: Die Menschen steigen aus und zählen als gerettet. Im Lager tankst du auch auf."),
                    tr("Du hast mehrere Hubschrauber (je nach Stufe). Ein harter Absturz kostet einen. Sind alle weg oder ist die Zeit um, endet der Einsatz."),
                    tr("Oben links stehen Treibstoff, Haltbarkeit und Wasser, daneben Punkte, Menschen an Bord und Hubschrauber, oben rechts gerettet und Zeit. Die Übersichtskarte zeigt die Rettungspunkte, darunter erscheint der Funk.")])
                section(tr("Rettungspunkte und Landen"), [
                    tr("Rettungspunkte sind Inseln, Dächer, Plätze und Vorsprünge. Setze langsam, gerade und mit wenig seitlichem Tempo auf. Harte Landungen schaden, sehr harte zerstören den Hubschrauber."),
                    tr("Vorsprünge mit Seilwinde (Gebirge, Bohrinsel, Staudamm, Steinbruch) landest du nicht an: Du schwebst darüber, das Seil zieht die Menschen hoch."),
                    tr("Manche Punkte sind eine Weile gesperrt (Trümmer, Brocken). Warte, bis die Sperre weg ist."),
                    tr("Bei verfeinertem Flugverhalten werden sanfte Landungen bei der Arbeit mit 10 Punkten belohnt.")])
                section(tr("Treibstoff und Löschwasser"), [
                    tr("Treibstoff verbrennt beim Fliegen. Im Lager und an Außenposten (Tankstellen) füllst du nach. Hitze und Vereisung machen den Motor durstiger oder träger."),
                    tr("Bei Bränden und Lava ist der Tank wichtig: Fülle ihn tief über See oder Fluss (oder im Lager) und wirf mit der Leertaste ab. Wasser löscht Flammen und lässt Lava erstarren. Dampf zeigt, dass es wirkt.")])
                section(tr("Wertung, Sterne und Bestenliste"), [
                    tr("100 Punkte je gerettetem Menschen, dazu Zeitbonus, Kettenbonus für Rettungen ohne Schaden, 50 Punkte für eine volle Kabine, 300 für alle Menschen in einem Flug, 75 fürs Unterfliegen einer Brücke und 150 je erledigtem Zwischenziel. Minus 50 je verlorenem Hubschrauber, plus die übrigen Sekunden bei vollem Erfolg."),
                    tr("Sterne: einer ab der Hälfte der Menschen, zwei ab 80 Prozent, drei bei allen und ohne verlorenen Hubschrauber."),
                    tr("Die Bestenliste führt je Einsatz und Stufe die besten Läufe, mit Namen und, wenn der Durchlauf gewürfelt war, mit Tageszeit und Wetter.")])
                section(tr("Stufen und Rang"), [
                    tr("Fünf Stufen: Anfänger (sechs Hubschrauber, viel Zeit, schwächere Gefahren), Leicht, Mittel, Schwer und Profi (ein Hubschrauber, wenig Zeit, kurze Warnzeiten)."),
                    tr("Dein Rang wächst mit den Sternen, schwerere Stufen zählen mehr: Anwärter, Helfer, Retter, Rettungsflieger, Bergungsflieger, Staffelflieger, Staffelführer, Rettungsmeister, Einsatzleiter. Der Rang steht im Startmenü und in der Wertung.")])
                section(tr("Gefahren und Wetter"), [
                    tr("Wind und Böen schieben dich zur Seite; ein Windsack zeigt die Richtung. Nebel und Sandsturm nehmen die Sicht, nachts leuchtet dein Scheinwerfer."),
                    tr("Gewitter: Ein roter Strahl kündigt einen Blitz an, fliege zur Seite. Trümmer, Lavabrocken und Lawinen fallen auf gestrichelten oder rot markierten Bahnen."),
                    tr("Hochwasser, Flutwellen und steigendes Wasser holen die Wartenden ein: Hole zuerst die Gefährdetsten. Feuer und Lava breiten sich aus."),
                    tr("Brücken überfliegst du oder unterfliegst sie für Bonuspunkte. Tunnel haben Shutter: Gelb warnt, Rot ist zu, im Tor steckenzubleiben kostet den Hubschrauber."),
                    tr("Hindernisse: Hochspannungsleitungen, Kräne, Seilbahnen und Windräder. Leitungen und Rotoren berühren schadet."),
                    tr("Manche Einsätze haben Zwischenziele (z. B. einen Mast instand setzen, indem du am Ort ein paar Sekunden gelandet stehst); danach können weitere Notrufe eingehen. Einsätze werden je Durchlauf mit Tageszeit und Wetter gewürfelt, abschaltbar.")])
                section(tr("Üben und Endlos"), [
                    tr("Üben: kurze Kurse je Gefahr ohne Wertung, mit unbegrenzten Hubschraubern."),
                    tr("Endlos: Einsätze aus den Bausteinen der anderen, immer schwerer, mit einem begrenzten Vorrat an Hubschraubern.")])
                section(tr("Einstellungen im Startmenü"), [
                    tr("Ton: Musik, Effekte und Funk an oder aus, mit Lautstärken. Funk sind kurze Textmeldungen mit Rauschen. Der Funk ist in beiden Sprachen englisch, wie in der Luftfahrt üblich; in der deutschen Fassung steht die deutsche Übersetzung klein darunter (abschaltbar mit „Funk übersetzen“)."),
                    tr("Flugverhalten: „Klassisch“ ist das Verhalten von 1.0, „Verfeinert“ (Standard) hat weicheren Schub, spürbare Böen und gewertete Landungen; dazu „Kamera schaut voraus“. Gilt ab dem nächsten Einsatz."),
                    tr("Effekte hoch oder niedrig (niedrig spart Leistung). Durchläufe wechselnd oder wie geschrieben."),
                    tr("Sprache: System, Deutsch oder English. Die Wahl gilt sofort, die Einsätze werden neu geladen; Bestenlisten und Spielstände bleiben erhalten.")])
                section(tr("Updates"), [
                    tr("Im Menü „Hilfe“ und im Startmenü findest du „Nach Updates suchen“. Rotorwacht fragt dann bei lurohome.de die Liste der Versionen ab; es wird kein Systemprofil gesendet (wie bei jedem Abruf sieht der Server deine IP-Adresse). „Automatisch“ sucht einmal am Tag."),
                    tr("Updates funktionieren, wenn die App im Ordner „Programme“ liegt. Während eines Einsatzes erscheint nie ein Fenster, ein Update wird erst danach installiert. Die erste Version mit diesem Knopf (1.3.0) installierst du einmal von Hand, danach aktualisiert sich die App selbst.")])
                footer
            }
            .padding(.horizontal, 40).padding(.vertical, 32)
            .frame(maxWidth: 760, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg)
        .frame(minWidth: 620, minHeight: 480)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Eyebrow(tr("Bedienungsanleitung"))
            HStack(spacing: 0) {
                Text(verbatim: "Rotor").font(Theme.serif(40)).foregroundColor(Theme.ink)
                Text(verbatim: "wacht").font(Theme.serifItalic(40)).foregroundColor(Theme.accent)
            }
            Text(tr("Ein Hubschrauber-Rettungsspiel. Menschen abholen, ins Lager bringen, Gefahren umfliegen."))
                .font(Theme.text(14)).foregroundColor(Theme.muted)
        }
    }

    private var shots: [(String, String)] { [
        ("hochwasser", tr("Hochwasser im Flusstal: Das Wasser steigt, hole die Gefährdetsten zuerst.")),
        ("waldbrand", tr("Waldbrand: Löschwasser tief über dem See laden und die Flammen eindämmen.")),
        ("kueste", tr("Küste: Fischerdorf mit Booten, Wind und Seegang.")),
        ("altstadt", tr("Altstadt: enge Gassen, Dächer mit Schornsteinen, Gauben und Giebeln.")),
        ("vulkan", tr("Vulkan: Asche, Lavabrocken und ein Tunnel mit Shuttern.")),
        ("gebirge", tr("Gebirge: Lawinen und Böen; an der Seilwinde ruhig halten.")),
        ("bohrinsel", tr("Bohrinsel im Sturm: Feuer an Deck, Tank tief über dem Meer füllen.")),
        ("staudamm", tr("Staudamm: Vorsprünge mit Seilwinde hoch über dem Wasser.")),
        ("pass", tr("Schneesturm am Pass: Vereisung und schlechte Sicht.")),
        ("wueste", tr("Wüste: Sandsturm und ein Funkmast, der instand gesetzt werden will.")),
        ("steinbruch", tr("Steinbruch: Terrassen mit Plätzen, fallende Brocken, eine Sprenganlage.")),
        ("tunnel", tr("Basistunnel: ein langer Flug durch das Bergmassiv, mit Shuttern und Engstellen.")),
        ("gletscher", tr("Gletscherbruch: Vereisung, Spalten für die Seilwinde und Eislawinen.")),
        ("hafen", tr("Hafen: Kräne, schwankende Decks, Seegang und Blitze.")),
        ("park", tr("Freizeitpark: Nachtrettung im Gewitter, Dächer rund ums Riesenrad.")),
    ] }

    private var gallery: some View {
        VStack(alignment: .leading, spacing: 12) {
            Rectangle().fill(Theme.line).frame(height: 1)
            Eyebrow(tr("Einsätze im Bild"))
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], alignment: .leading, spacing: 16) {
                ForEach(shots, id: \.0) { shot in
                    VStack(alignment: .leading, spacing: 6) {
                        if let u = Res.url(shot.0, "jpg", in: "Images/help"), let img = NSImage(contentsOf: u) {
                            Image(nsImage: img).resizable().aspectRatio(16.0 / 9.0, contentMode: .fit)
                                .clipShape(RoundedRectangle(cornerRadius: 2))
                                .overlay(RoundedRectangle(cornerRadius: 2).stroke(Theme.line, lineWidth: 1))
                        }
                        Text(shot.1).font(Theme.mono(11)).foregroundColor(Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    private func section(_ title: String, _ paragraphs: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Rectangle().fill(Theme.line).frame(height: 1)
            Eyebrow(title)
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, p in
                Text(p).font(Theme.text(14)).foregroundColor(Theme.ink).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var footer: some View {
        HStack {
            Text(tr("Eigenes Spiel, nur für den privaten Gebrauch.")).font(Theme.mono(11)).foregroundColor(Theme.muted)
            Spacer()
            Wordmark(size: 22)
        }
        .padding(.top, 8)
    }
}

/// Menu items of "Hilfe": update search and the manual.
struct HelpMenuItems: View {
    @EnvironmentObject var updates: UpdateController
    @EnvironmentObject var model: AppModel
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button(tr("Nach Updates suchen …")) { updates.check() }
            .disabled(!updates.canCheck || model.screen == .playing)
        Divider()
        Button(tr("Bedienungsanleitung")) { openWindow(id: "anleitung") }
    }
}
