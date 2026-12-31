import Foundation

extension L10nTables {
    /// German text → English text.
    static let help: [String: String] = [
        "Ziel": "Goal",
        "Vulkan: Asche, Lavabrocken und ein Tunnel mit Shuttern.": "Volcano: ash, lava bombs and a tunnel with shutters.",
        "Bohrinsel im Sturm: Feuer an Deck, Tank tief über dem Meer füllen.": "Oil rig in the storm: fire on deck, fill the tank low over the sea.",
        "Schneesturm am Pass: Vereisung und schlechte Sicht.": "Blizzard at the pass: icing and poor visibility.",
        "Steinbruch: Terrassen mit Plätzen, fallende Brocken, eine Sprenganlage.": "Quarry: terraces with pads, falling rocks, a blasting system.",
        "Einsätze im Bild": "Missions in pictures",
        "Hochwasser im Flusstal: Das Wasser steigt, hole die Gefährdetsten zuerst.": "Flood in the river valley: the water rises, rescue the most endangered first.",
        "Wüste: Sandsturm und ein Funkmast, der instand gesetzt werden will.": "Desert: sandstorm and a radio mast that needs repairing.",
        "Waldbrand: Löschwasser tief über dem See laden und die Flammen eindämmen.": "Wildfire: take on water low over the lake and contain the flames.",
        "Küste: Fischerdorf mit Booten, Wind und Seegang.": "Coast: fishing village with boats, wind and swell.",
        "Altstadt: enge Gassen, Dächer mit Schornsteinen, Gauben und Giebeln.": "Old town: narrow lanes, roofs with chimneys, dormers and gables.",
        "Staudamm: Vorsprünge mit Seilwinde hoch über dem Wasser.": "Dam: ledges with a winch high above the water.",
        "Gebirge: Lawinen und Böen; an der Seilwinde ruhig halten.": "Mountains: avalanches and gusts; hold steady at the winch.",
        "Basistunnel: ein langer Flug durch das Bergmassiv, mit Shuttern und Engstellen.": "Base tunnel: a long flight through the massif, with shutters and narrow places.",
        "Gletscherbruch: Vereisung, Spalten für die Seilwinde und Eislawinen.": "Icefall: icing, crevasses for the winch and ice avalanches.",
        "Hafen: Kräne, schwankende Decks, Seegang und Blitze.": "Harbour: cranes, swaying decks, swell and lightning.",
        "Freizeitpark: Nachtrettung im Gewitter, Dächer rund ums Riesenrad.": "Amusement park: night rescue in a thunderstorm, roofs around the Ferris wheel.",
        "Du fliegst einen Rettungshubschrauber seitlich durch die Landschaft. Menschen warten auf Inseln, Dächern, Vorsprüngen und Plätzen. Du holst sie ab und bringst sie ins Lager am rechten Ende der Karte, bevor die Zeit abläuft oder die Gefahr sie erreicht.":
            "You fly a rescue helicopter sideways through the landscape. People wait on islands, rooftops, ledges and plazas. Pick them up and bring them to the base camp at the right end of the map before time runs out or the danger reaches them.",
        "Der erste Einsatz ist offen, jeder weitere öffnet, wenn der vorige geschafft ist. Fünfzehn Einsätze von der Flut im Flusstal bis zum Freizeitpark.":
            "The first mission is open; each further one unlocks when the previous one is completed. Fifteen missions, from the flood in the river valley to the amusement park.",
        "Steuerung": "Controls",
        "Pfeiltasten: fliegen. Pfeil hoch startet, hebt und gibt Schub, Pfeil runter sinkt, links und rechts neigen den Hubschrauber und fahren.":
            "Arrow keys: fly. Up arrow takes off, lifts and gives thrust, down arrow descends, left and right tilt the helicopter and move it sideways.",
        "Leertaste: Löschwasser abwerfen, solange sie gehalten wird.":
            "Space bar: drop water for as long as it is held.",
        "Esc: Pause. Von dort geht es mit „Weiter“ oder erneutem Esc zurück in den Einsatz.":
            "Esc: pause. From there, “Resume” or Esc again takes you back into the mission.",
        "Controller (Xbox, PlayStation, MFi, per Bluetooth oder Kabel): Stick oder Steuerkreuz fliegen und wählen, A bestätigt und wirft Wasser ab, Start pausiert. Die Tastatur geht jederzeit parallel.":
            "Controller (Xbox, PlayStation, MFi, via Bluetooth or cable): stick or D-pad flies and selects, A confirms and drops water, Start pauses. The keyboard works at the same time.",
        "An der Seilwinde schwebst du ruhig über dem Vorsprung (in Seillänge, kaum Tempo, gerade); dann zieht das Seil die Menschen von selbst hoch. Wackelst du, läuft die Winde zurück.":
            "At the winch, hold steady above the ledge (within cable length, almost no speed, level); the cable then pulls people up by itself. If you wobble, the winch runs back.",
        "Ablauf eines Einsatzes": "How a mission works",
        "Du startest im Lager rechts. Lies das Briefing, dann Pfeil hoch.":
            "You start at the base camp on the right. Read the briefing, then press up arrow.",
        "Lande sanft auf der markierten Fläche eines Rettungspunkts. Die Wartenden steigen ein. Die Kabine fasst zwölf Menschen (je Einsatz kann das abweichen); ist sie voll, meldet der Funk „Cabin full“ (die deutsche Übersetzung steht darunter).":
            "Land gently on the marked area of a rescue point. The people waiting climb aboard. The cabin holds twelve people (this can differ per mission); when it is full, the radio calls “Cabin full”.",
        "Fliege zurück ins Lager und lande dort: Die Menschen steigen aus und zählen als gerettet. Im Lager tankst du auch auf.":
            "Fly back to base and land there: the people get out and count as rescued. You also refuel at base.",
        "Du hast mehrere Hubschrauber (je nach Stufe). Ein harter Absturz kostet einen. Sind alle weg oder ist die Zeit um, endet der Einsatz.":
            "You have several helicopters (depending on level). A hard crash costs one. When all are gone or time is up, the mission ends.",
        "Oben links stehen Treibstoff, Haltbarkeit und Wasser, daneben Punkte, Menschen an Bord und Hubschrauber, oben rechts gerettet und Zeit. Die Übersichtskarte zeigt die Rettungspunkte, darunter erscheint der Funk.":
            "Top left show fuel, durability and water, next to them points, people on board and helicopters; top right show rescued and time. The overview map shows the rescue points, and the radio appears below it.",
        "Rettungspunkte und Landen": "Rescue points and landing",
        "Rettungspunkte sind Inseln, Dächer, Plätze und Vorsprünge. Setze langsam, gerade und mit wenig seitlichem Tempo auf. Harte Landungen schaden, sehr harte zerstören den Hubschrauber.":
            "Rescue points are islands, rooftops, plazas and ledges. Touch down slowly, level and with little sideways speed. Hard landings cause damage; very hard ones destroy the helicopter.",
        "Vorsprünge mit Seilwinde (Gebirge, Bohrinsel, Staudamm, Steinbruch) landest du nicht an: Du schwebst darüber, das Seil zieht die Menschen hoch.":
            "You can't land on winch ledges (mountains, oil rig, dam, quarry): you hover above, and the cable pulls the people up.",
        "Manche Punkte sind eine Weile gesperrt (Trümmer, Brocken). Warte, bis die Sperre weg ist.":
            "Some points are blocked for a while (debris, boulders). Wait until the block clears.",
        "Bei verfeinertem Flugverhalten werden sanfte Landungen bei der Arbeit mit 10 Punkten belohnt.":
            "With the refined flight model, gentle landings during rescue work earn 10 points.",
        "Treibstoff und Löschwasser": "Fuel and water",
        "Treibstoff verbrennt beim Fliegen. Im Lager und an Außenposten (Tankstellen) füllst du nach. Hitze und Vereisung machen den Motor durstiger oder träger.":
            "Fuel burns while flying. You refill at base and at outposts (fuel stops). Heat and icing make the engine thirstier or sluggish.",
        "Bei Bränden und Lava ist der Tank wichtig: Fülle ihn tief über See oder Fluss (oder im Lager) und wirf mit der Leertaste ab. Wasser löscht Flammen und lässt Lava erstarren. Dampf zeigt, dass es wirkt.":
            "The tank matters with fires and lava: fill it low over a lake or river (or at base) and drop with the space bar. Water puts out flames and hardens lava. Steam shows that it works.",
        "Wertung, Sterne und Bestenliste": "Scoring, stars and high scores",
        "100 Punkte je gerettetem Menschen, dazu Zeitbonus, Kettenbonus für Rettungen ohne Schaden, 50 Punkte für eine volle Kabine, 300 für alle Menschen in einem Flug, 75 fürs Unterfliegen einer Brücke und 150 je erledigtem Zwischenziel. Minus 50 je verlorenem Hubschrauber, plus die übrigen Sekunden bei vollem Erfolg.":
            "100 points per rescued person, plus a time bonus, a chain bonus for rescues without damage, 50 points for a full cabin, 300 for all people in one flight, 75 for flying under a bridge and 150 per completed objective. Minus 50 per lost helicopter, plus the remaining seconds on full success.",
        "Sterne: einer ab der Hälfte der Menschen, zwei ab 80 Prozent, drei bei allen und ohne verlorenen Hubschrauber.":
            "Stars: one for half of the people, two for 80 percent, three for everyone with no helicopter lost.",
        "Die Bestenliste führt je Einsatz und Stufe die besten Läufe, mit Namen und, wenn der Durchlauf gewürfelt war, mit Tageszeit und Wetter.":
            "The high scores list the best runs per mission and level, with name and, if the run was randomized, time of day and weather.",
        "Stufen und Rang": "Levels and rank",
        "Fünf Stufen: Anfänger (sechs Hubschrauber, viel Zeit, schwächere Gefahren), Leicht, Mittel, Schwer und Profi (ein Hubschrauber, wenig Zeit, kurze Warnzeiten).":
            "Five levels: Beginner (six helicopters, plenty of time, weaker hazards), Easy, Medium, Hard and Pro (one helicopter, little time, short warning times).",
        "Dein Rang wächst mit den Sternen, schwerere Stufen zählen mehr: Anwärter, Helfer, Retter, Rettungsflieger, Bergungsflieger, Staffelflieger, Staffelführer, Rettungsmeister, Einsatzleiter. Der Rang steht im Startmenü und in der Wertung.":
            "Your rank grows with your stars, and harder levels count more: Cadet, Helper, Rescuer, Rescue Pilot, Recovery Pilot, Squadron Pilot, Squadron Leader, Rescue Master, Incident Commander. The rank is shown in the start menu and in the results.",
        "Gefahren und Wetter": "Hazards and weather",
        "Wind und Böen schieben dich zur Seite; ein Windsack zeigt die Richtung. Nebel und Sandsturm nehmen die Sicht, nachts leuchtet dein Scheinwerfer.":
            "Wind and gusts push you sideways; a windsock shows the direction. Fog and sandstorms reduce visibility; at night your searchlight lights the way.",
        "Gewitter: Ein roter Strahl kündigt einen Blitz an, fliege zur Seite. Trümmer, Lavabrocken und Lawinen fallen auf gestrichelten oder rot markierten Bahnen.":
            "Thunderstorms: a red beam announces a lightning strike, so fly aside. Debris, lava bombs and avalanches fall along dashed or red-marked paths.",
        "Hochwasser, Flutwellen und steigendes Wasser holen die Wartenden ein: Hole zuerst die Gefährdetsten. Feuer und Lava breiten sich aus.":
            "Floods, surges and rising water catch up with those waiting: rescue the most endangered first. Fire and lava spread.",
        "Brücken überfliegst du oder unterfliegst sie für Bonuspunkte. Tunnel haben Shutter: Gelb warnt, Rot ist zu, im Tor steckenzubleiben kostet den Hubschrauber.":
            "Fly over bridges, or under them for bonus points. Tunnels have shutters: yellow warns, red is closed, and getting stuck in the gate costs you the helicopter.",
        "Hindernisse: Hochspannungsleitungen, Kräne, Seilbahnen und Windräder. Leitungen und Rotoren berühren schadet.":
            "Obstacles: power lines, cranes, cable cars and wind turbines. Touching lines and rotors causes damage.",
        "Manche Einsätze haben Zwischenziele (z. B. einen Mast instand setzen, indem du am Ort ein paar Sekunden gelandet stehst); danach können weitere Notrufe eingehen. Einsätze werden je Durchlauf mit Tageszeit und Wetter gewürfelt, abschaltbar.":
            "Some missions have objectives (e.g. repairing a mast by staying landed on the spot for a few seconds); further emergency calls may follow. Time of day and weather are randomized for each run; this can be switched off.",
        "Üben und Endlos": "Practice and Endless",
        "Üben: kurze Kurse je Gefahr ohne Wertung, mit unbegrenzten Hubschraubern.":
            "Practice: short courses per hazard, without scoring and with unlimited helicopters.",
        "Endlos: Einsätze aus den Bausteinen der anderen, immer schwerer, mit einem begrenzten Vorrat an Hubschraubern.":
            "Endless: missions built from the parts of the others, getting harder and harder, with a limited supply of helicopters.",
        "Einstellungen im Startmenü": "Settings in the start menu",
        "Ton: Musik, Effekte und Funk an oder aus, mit Lautstärken. Funk sind kurze Textmeldungen mit Rauschen. Der Funk ist in beiden Sprachen englisch, wie in der Luftfahrt üblich; in der deutschen Fassung steht die deutsche Übersetzung klein darunter (abschaltbar mit „Funk übersetzen“).":
            "Sound: music, effects and radio on or off, with volumes. The radio consists of short text messages with static. As is usual in aviation, the radio is in English in both languages; in the German version the German translation appears in small type below it (switch off with “Translate radio”).",
        "Flugverhalten: „Klassisch“ ist das Verhalten von 1.0, „Verfeinert“ (Standard) hat weicheren Schub, spürbare Böen und gewertete Landungen; dazu „Kamera schaut voraus“. Gilt ab dem nächsten Einsatz.":
            "Flight model: “Classic” is how 1.0 flew; “Refined” (default) has softer thrust, noticeable gusts and scored landings; plus “Camera looks ahead”. Takes effect from the next mission.",
        "Effekte hoch oder niedrig (niedrig spart Leistung). Durchläufe wechselnd oder wie geschrieben.":
            "Effects high or low (low saves performance). Runs varying or as written.",
        "Sprache: System, Deutsch oder English. Die Wahl gilt sofort, die Einsätze werden neu geladen; Bestenlisten und Spielstände bleiben erhalten.":
            "Language: System, Deutsch or English. The choice applies immediately and the missions are reloaded; high scores and saved progress are kept.",
        "Updates": "Updates",
        "Im Menü „Hilfe“ und im Startmenü findest du „Nach Updates suchen“. Rotorwacht fragt dann bei lurohome.de die Liste der Versionen ab; es wird kein Systemprofil gesendet (wie bei jedem Abruf sieht der Server deine IP-Adresse). „Automatisch“ sucht einmal am Tag.":
            "You will find “Check for Updates” in the Help menu and in the start menu. Rotorwacht then fetches the list of versions from lurohome.de; no system profile is sent (as with any request, the server sees your IP address). “Automatic” checks once a day.",
        "Updates funktionieren, wenn die App im Ordner „Programme“ liegt. Während eines Einsatzes erscheint nie ein Fenster, ein Update wird erst danach installiert. Die erste Version mit diesem Knopf (1.3.0) installierst du einmal von Hand, danach aktualisiert sich die App selbst.":
            "Updates work when the app is in the Applications folder. No window ever appears during a mission; an update is installed only afterwards. You install the first version with this button (1.3.0) by hand once; after that the app updates itself.",
        "Bedienungsanleitung": "User guide",
        "Ein Hubschrauber-Rettungsspiel. Menschen abholen, ins Lager bringen, Gefahren umfliegen.":
            "A helicopter rescue game. Pick up people, bring them to base, fly around hazards.",
        "Eigenes Spiel, nur für den privaten Gebrauch.": "A personal game, for private use only.",
        "Nach Updates suchen …": "Check for Updates …",
    ]
}
