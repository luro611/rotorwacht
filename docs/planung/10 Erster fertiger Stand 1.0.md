# Erster fertiger Stand: 1.0.0

Rückmeldung und Entscheidungen von Lutz am 01.12.2026 zu 0.10.0. Diese Runde wird **1.0.0** (danach 1.1, 1.2 …).

## Tunnel
- Die Tunnel sehen und spielen sich überall gleich. Gewünscht: **unterschiedliche Tunnel** je Einsatz (Verlauf von Boden und Decke, Länge, Gestein bzw. Bauart, Licht) **und je Stufe** (Länge, Zahl und Takt der Shutter, Engstellen).
- Mindestens ein **deutlich längerer Tunnel mit ein bis zwei zusätzlichen Shuttern**.

## Brücken und Unterführungen
- Die nicht überfliegbaren Brücken wirken wie eine Wand. Entscheidung: **offene, niedrige Brücken mit Himmel dahinter und darüber, frei überfliegbar**. Drunter durchfliegen ist freiwillig und gibt **Bonuspunkte**. Tunnel durch Berge bleiben Pflichtwege.

## Tanken und Lava
- Bei langen Einsätzen deckt die Lava den Tankplatz zu. Entscheidung: **Lava ist mit Wasser löschbar**: Wasser aus Meer oder See aufnehmen, abwerfen, die Lava erstarrt und der Platz ist eine Weile wieder anfliegbar. Anzeige und Hinweis, damit man das versteht.
- Alle Einsätze mit Außenposten prüfen: Tanken muss erreichbar sein.

## Hintergründe
- Noch realistischer. Nur eigene Grafik; fremde CC0-Texturen oder Fotohimmel erst nach Rückfrage bei Lutz (mit Name, Quelle, Größe).

## Dazu
- Die sechs niedrigen Befunde der Opus-Prüfung 0.10 (`pruefung-0.10.md`) mit erledigen.

## Detailentwurf Tunnel (01.12.2026)

**Neuer Baustein Engstelle** (`narrows` an einer Durchfahrt): ein fester Block, der vom Boden (`rise`) oder von der Decke (`drop`) in die Röhre ragt. Treffen wie an Decke und Wand. Jede Stelle behält mindestens Hubschrauberhöhe + 36; keine Engstelle näher als 90 an einem Shutter.

**Varianten je Stufe** (`levels` an der Durchfahrt): eigene Listen für Shutter und Engstellen. Ohne Eintrag gilt die Liste der Einsatzdatei (= Mittel). Takt, Warnzeit und Öffnungshöhe skalieren wie bisher; Engstellen werden mit den niedrigen Öffnungen der hohen Stufen gekappt.

**Länge** ist je Einsatz verschieden, je Stufe ändern sich Abschnitte (Zahl der Shutter, Engstellen).

| | Vulkan „Lavaröhre“ | Gebirge „Lawinengalerie“ | Pass „Scheiteltunnel“ |
|---|---|---|---|
| Länge | 500 | 560 | 1000 (neu, vorher 550) |
| Bauart, Licht | roher Fels, Stahlbögen, rote Glut | Betongalerie mit offenen Fensterfeldern, Tageslicht | gemauertes Gewölbe, gelbe Natriumlampen |
| Anfänger | 2 Shutter | 2 Shutter | 3 Shutter |
| Leicht | 2, 1 Felsbuckel | 2 | 3 |
| Mittel | 2, Felszahn + Felsbuckel | 2, 1 Schneewehe | 4 |
| Schwer | 2, größerer Zahn + Buckel | 3 | 4, 2 Engstellen |
| Profi | 2, noch größer | 3, 1 Engstelle | 4, 3 Engstellen |

Zwischen zwei Shuttern ist immer Platz zum Warten (Abstand mindestens 250). Der Autopilot fliegt abschnittsweise: vor jedem Tor wartet er auf ein Fenster. Tests: jede Stufe lösbar ohne Treffer, auch im Endlosmodus (dort entstehen die Tunnel aus denselben Daten und Stufen).
