# Efferdland für MudForge

Das Paket gibt [MudForge](https://mudforge.org) eine Oberfläche wie das
Mudlet-Paket:

- **Statuszeile** über dem Text: Balken für Lebenspunkte, Magiepunkte und
  Gift, dazu Stufe und Erfahrungspunkte.
- **Knopfleiste** unter dem Text: dieselben Knöpfe wie in Mudlet. Beim
  Blättern und im Editor von Post und Zeitung stehen dort nur die passenden.
- **Ebenen** rechts unten: ein Reiter je Ebene, Eingabezeile und Knöpfe für die
  Schriftgröße (A-, A+). Im Reiter einer Ebene geht der Text auf diese Ebene,
  im Reiter „Alle“ gibst du sie an (`-allgemein Hallo`). Gemerkt werden die
  letzten 300 Meldungen der aktuellen Verbindung.
- **Karte** rechts oben: die eigene Karte von MudForge. Das Spiel schickt ihr
  englische Richtungen. Steigungen zählen wie die normale Richtung,
  `nordwestoben` also wie `nw`.

## Installation

Verbindung: `efferdland.de`, Port `31415`; für TLS Port `31416`. Beim Login
bietet das Spiel das Paket an, und MudForge fragt, ob es installiert werden
soll. Das Paket bringt eine eigene Anordnung der Fenster mit. Deine bisherige
stellt MudForge beim Deinstallieren wieder her. Nach einem Update MudForge neu
starten oder die Seite im Browser neu laden.

## Unterschiede zu Mudlet

- Die Karte zeichnet MudForge selbst. Den Versatz von Sonderwegen und die Lage
  von Inseln wertet sie nicht aus, und die Buchstaben für Kneipe, Laden usw.
  fehlen.
- `u` heißt im Spiel „unten“, in MudForge „oben“. Hat ein Raum beide Ausgänge,
  gilt `u` als „unten“.
- MudForge sagt dem Paket nicht, wann du etwas eingibst. Die Knopfleiste fragt
  deshalb alle zwei Sekunden beim Spiel nach und wechselt etwas verzögert.

## Aufbau

`efferdland.lua` ist das Plugin, `seite.html` zeichnet die drei Fenster.
`build.py` setzt die Seite in das Plugin ein und legt die Anordnung
(`layout.json`) dazu.

MudForge-Doku: [GMCP](https://docs.mudvault.org/api-reference/protocol-functions/),
[Widgets](https://docs.mudvault.org/api-reference/widget-functions/),
[Paketformat](https://mudforge.org/docs/client-package-spec.md). Was dort fehlt
(HTML-Fenster, `sendGMCP`, `layout.json`), ist dem
[Paket von StickMUD](https://github.com/StickMUD/StickMUDMudForgeGUI)
abgeschaut.

## Paket veröffentlichen

Die folgenden Befehle als normaler Benutzer im Repository ausführen:

1. `mudforge/VERSION` und die Version in `efferdland.lua` gleichsetzen.
2. `python3 mudforge/build.py` erzeugt `Efferdland.mfp` und `offer.json`.
3. Beide Dateien mit den Quellen veröffentlichen und denselben Stand als
   Branch `paket-mudforge-v<Version>` pushen, bevor die Paket-URL aufgerufen
   wird. Die Version nicht nachträglich überschreiben.
4. In EL_mudlib in `mudlib/secure/misc/mudforge.c` Version und `sha256` aus
   `offer.json` eintragen.
