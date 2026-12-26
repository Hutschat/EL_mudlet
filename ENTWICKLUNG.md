# Entwicklung des Mudlet-Pakets

## Inhalt
- `src/*.lua`: Skripte des Pakets, in Namensreihenfolge geladen
  - `00_init.lua`: Grundgerüst, Event-Handler, Reaktion auf `gui aus`
  - `01_gui.lua`: rechte Spalte mit Balken (LP, MP, Gift) aus `Char.Vitals`, Knöpfe zum Tauschen und Abkoppeln (`G.arrange`); die Wahl liegt in `efferdland_fenster.lua` im Mudlet-Profil
  - `02_chat.lua`: Ebenen-Fenster mit Reitern aus `Comm.Channel.Text`
  - `03_mapper.lua`: Karte aus `Room.Info`, Speedwalk
  - `04_karte.lua`: Anfängergebiet Mittwelt (erzeugt von `tools/karte_mittwelt.py`)
  - `05_karte_laden.lua`: trägt das Anfängergebiet in die Mudlet-Karte ein, ohne Vorhandenes zu überschreiben
  - `06_generic_mapper.lua`: entfernt Mudlets allgemeinen Text-Mapper, der bei Efferdland nur Fehler meldet
  - `99_start.lua`: baut die Oberfläche auf und lädt die Anfängerkarte
- `build.py`: baut `Efferdland.mpackage`
- `VERSION`: Paketversion

## Neue Version
Aufbau der Nummer ab 34.0.0: `Neues.Erweiterung.Kleines`. Die erste Zahl zählt bei neuen Features hoch, die zweite bei Erweiterungen, die dritte bei kleinen Änderungen und Bugfixes. Die Zahlen dahinter beginnen dann wieder bei 0.

1. `VERSION` hochzählen und `python3 build.py` ausführen.
2. `Efferdland.mpackage` mit einchecken.
3. Den Stand als eigenen Branch `paket-v<Version>` pushen
   (z. B. `git push origin HEAD:refs/heads/paket-v34.0.0`). Die Adresse vorher nicht
   aufrufen, sonst merkt sich der Zwischenspeicher ein „nicht gefunden“.
4. In EL_mudlib `EL_MUDLET_VERSION` in `sys/player/gmcp.h` auf denselben Wert setzen,
   erst danach die Mudlib neu laden.

Der Server schickt beim Login per GMCP `Client.GUI` mit Version und Adresse
`https://raw.githubusercontent.com/Hutschat/EL_mudlet/paket-v<Version>/Efferdland.mpackage`.
Die Adresse zeigt auf diesen Branch statt auf `main`, weil raw.githubusercontent.com
Dateien einige Minuten zwischenspeichert: Über `main` bekam Mudlet nach einem
Update oft noch das alte Paket.
Mudlet installiert das Paket, wenn es fehlt, und aktualisiert es, wenn sich die Version ändert.
Im Spiel schaltet `gui aus` das Paket ab, `gui an` holt es zurück.

## Anfängerkarte neu erzeugen
Wenn sich Räume oder Ausgänge in EL_mittwelt ändern:
`python3 tools/karte_mittwelt.py <Pfad zu EL_mittwelt>`, dann wie oben eine neue Version bauen.

## Wege über Befehle
Kommt man über einen Befehl in einen Raum, der kein sichtbarer Ausgang ist (z. B. „kletter über stamm“), schickt der Server den Weg als `via` in `Room.Info`. Der Mapper trägt ihn als Sonderausgang ein, merkt ihn sich am Raum (`el_via`) und schiebt das neue Gebiet daneben (`M.attach`). Lage und Abstand kann man im Raum mit `P_MAP_EXITS` festlegen (Manpage in EL_mudlib). Der Speedwalk nimmt solche Wege nur, wenn es keinen anderen gibt.

## Inseln
Gebiete ohne begehbaren Weg (Schiffsreisen) platziert `P_MAP_POS` im Hafenraum der Insel (Manpage in EL_mudlib). Der Server schickt die Lage als `pos` in `Room.Info`, `M.anchor` rückt die Insel an ihren Platz und merkt sich den Bezugsraum (`el_anchors`), damit aneinandergehängte Inseln zusammen verschoben werden.

## Kartierskill
Der Server schickt Raumnummer und Ausgänge nur für Räume, die der Spieler mit der EL_Karte kartiert hat. Mittwelt und bis zu zehn Räume einschließlich des eigenen Rassenstartpunkts sind kostenlos kartiert. Mit `autokarte an` (Standard) wird jeder neue Raum beim Betreten automatisch kartiert, mit Skillwurf und Magiepunkten. Bereits in Mudlet gespeicherte Räume werden durch die serverseitige Bereinigung nicht gelöscht.

## Karte neu legen
`M.relayout()` legt die ganze Karte von der Mittwelt aus neu. Zuerst kommen alle Räume, die über Ausgänge mit Richtung erreichbar sind, genau auf ihren Platz, auch über Abstände aus `P_MAP_EXITS` (`el_via`) und `P_MAP_POS` (`el_anchor_off`). Dabei weicht kein Raum aus, damit sich kein Versatz durch die Karte zieht. Danach kommen Räume hinter Wegen ohne Richtung auf ein freies Feld daneben. Nach einem Update läuft das einmal von selbst (`EL.map.relayoutOnce`, Merker `el_layout_v34`). Wer an der Art des Neulegens etwas ändert, zählt den Merker mit hoch, damit vorhandene Karten noch einmal neu gelegt werden.
