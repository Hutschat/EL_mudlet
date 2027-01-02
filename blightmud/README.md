# Efferdland für Blightmud

Ein Skript für den Terminal-Client [Blightmud](https://github.com/Blightmud/Blightmud),
das Efferdland (früher AnderLand) ähnlich aussehen lässt wie der
TinTin++-Webclient:

- **Balken** für LP, MP und Gift, dazu Stufe und Erfahrungspunkte
- **Karte** aus dem Spiel. Es wird nie von selbst kartiert.
- **Ebenen** in einem eigenen Feld neben der Karte
- **Tasten** F1 bis F12 für häufige Befehle

## Start

```
blightmud --script efferdland.lua
```

Das Skript verbindet sich selbst mit `efferdland.de`, Port 31416 (TLS).
Unter Windows läuft Blightmud nur im WSL.

Das Skript meldet sich beim MUD als TinTin++, weil es nur dafür Karte und
Ebenen schickt. Es ist daher nur für Efferdland gedacht und gehört nicht in
das Konfigurationsverzeichnis, aus dem Blightmud alle Skripte lädt.

## Welche Fassung von Blightmud?

| | 5.7.1 | Entwicklungsfassung (Zweig `dev`) |
|---|---|---|
| Balken | unten | oben |
| Karte | F11 schreibt sie in den Text | ständig oben |
| Ebenen | die letzten Zeilen unten, F12 zeigt mehr | neben der Karte, F12 öffnet einen Tab zum Blättern |

Das Skript erkennt selbst, was geht. Die Entwicklungsfassung baut man mit
[Rust](https://rustup.rs):

```
cargo install --git https://github.com/Blightmud/Blightmud blightmud
```

Dort braucht die Karte mindestens 43 x 24 Zeichen, das Ebenenfeld daneben
76 Spalten. Ab 30 und ab 42 Zeilen Höhe wird der Ausschnitt größer.

## Tasten

| Taste | auch | |
|---|---|---|
| F1 bis F8 | Alt-1 bis Alt-8 | info, schau, ausgaenge, inv, kwer, nn, wasnun, hilfe |
| F9 | Alt-9 | weiter beim Blättern, im Editor abschicken |
| F10 | Alt-0 | abbrechen, im Editor verwerfen |
| F11 | Alt-k | Karte ein und aus |
| F12 | Alt-e | Ebenen |

Die Alt-Tasten helfen, wenn das Terminal F10 oder F11 selbst benutzt.

## Gut zu wissen

- Anklickbare Wörter gehen nicht, Blightmud gibt Mausklicks nicht weiter. Das
  Mausrad geht nach `/set mouse_enabled on` und einem Neustart.
- Bleibt die Karte weg, hilft im Spiel `webkarte an`.
- `ebenenfenster an` zeigt die Ebenen im Spiel nur noch im Feld.
- Vor dem starken Verkleinern des Fensters die Karte mit F11 ausblenden:
  Blightmud beendet sich, wenn die Kopfzeilen nicht mehr hineinpassen.
- Mit dem Vorlesemodus (`reader_mode`) entfallen Balken, Karte und Ebenen,
  die Tasten bleiben.
