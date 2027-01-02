# Efferdland für TinTin++

Ein Skript für [TinTin++](https://tintin.mudhalla.net), das Efferdland (früher
AnderLand) im eigenen Terminal so zeigt wie der Webclient auf
[efferdland.de](https://efferdland.de):

- **Balken** für LP, MP und Gift, dazu Stufe und Erfahrungspunkte
- **Karte** aus dem Spiel. Es wird nie von selbst kartiert.
- **Ebenen** in einem eigenen Feld unter der Karte, mit dem Mausrad zu blättern
- **Anklickbare Wörter** und **Tasten** F1 bis F11
- **elupdate** holt die neueste Fassung

## Installation

```
curl -fsS -o ~/efferdland.tin https://raw.githubusercontent.com/Efferdland/EL_clients/main/tintin/efferdland.tin
tt++ ~/efferdland.tin
```

Das Skript verbindet sich mit `efferdland.de`, Port 31416 (TLS). Ist TinTin++
ohne TLS gebaut, verbindet `eltelnet` über Port 31415.

Karte und Ebenen stehen rechts ab 118 Spalten (ab 100, wenn das Fenster weniger
als 40 Zeilen hat). In schmaleren Fenstern steht nur die Karte, und zwar oben.

## Befehle und Tasten

| | |
|---|---|
| `elupdate` | neue Fassung holen und laden |
| `elhilfe` | Tasten und Befehle zeigen |
| `elverbinden`, `eltelnet` | verbinden mit und ohne TLS |
| F1 bis F8 | info, schau, ausgaenge, inv, kwer, nn, wasnun, hilfe |
| F9 | weiter beim Blättern, im Editor abschicken |
| F10 | abbrechen, im Editor verwerfen |
| F11 | Karte ein und aus |

Manche Terminals benutzen F1, F10 oder F11 selbst. Dann muss man das dort
abschalten.

## Update

`elupdate` läuft nur, wenn du es eingibst, und die Verbindung zum Spiel bleibt
bestehen. Es braucht `curl` und lädt per HTTPS immer von der Adresse oben. Erst
wenn die Datei vollständig da ist, ersetzt sie `~/efferdland.tin`. Die vorige
Fassung liegt danach in `~/efferdland.tin.alt`.

Eigene Aliase und Trigger gehören deshalb nicht in `efferdland.tin`, sondern in
eine eigene Datei, zum Beispiel `~/meins.tin`, mit dieser letzten Zeile:

```
#read efferdland.tin
```

Gestartet wird dann mit `cd; tt++ meins.tin`.

## Gut zu wissen

- Das Skript schaltet die Maus für TinTin++ ein. Zum Markieren von Text beim
  Ziehen die Umschalttaste halten.
- Bleibt die Karte weg, hilft im Spiel `webkarte an`.
- `ebenenfenster an` zeigt die Ebenen im Spiel nur noch im Feld.

## Aufbau

- `el.tin` ist das Skript des Webclients und wird so auf den Server kopiert.
- `eigen.tin` enthält, was nur das eigene TinTin++ braucht: Tasten, TLS, Update.
- `build.py` setzt beide zu `efferdland.tin` zusammen.

Nach jeder Änderung `VERSION` erhöhen und `python3 tintin/build.py` aufrufen.
Sobald das in `main` ist, bekommen es die Spieler mit `elupdate`.
