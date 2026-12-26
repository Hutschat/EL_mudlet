<p align="center">
  <img src="logo/EL_Logo_512x512.png" width="256" alt="Logo von Efferdland: ein Segelschiff vor einer Burg und einem Leuchtturm">
</p>

# Efferdland – Mudlet-Paket

**Deutsch** · [English](README.en.md)

**Efferdland** (früher **AnderLand**) ist ein deutschsprachiges Fantasy-MUD: ein textbasiertes Online-Rollenspiel, in dem du mit anderen Spielern eine große Welt erkundest, Quests löst, Gilden beitrittst und Abenteuer erlebst. Dieses Repository enthält das offizielle Paket für den MUD-Client [Mudlet](https://www.mudlet.org).

## So kommst du ins Spiel

| | |
|---|---|
| Webseite | https://www.efferdland.de |
| Server | `efferdland.de` |
| Telnet-Port | `31415` |
| TLS-Port (verschlüsselt) | `31416` |
| Discord | https://discord.gg/8YE3bb6Kz |
| Kontakt | mudgott@gmail.com |

In Mudlet einfach ein neues Profil mit Server `efferdland.de` und Port `31415` anlegen (oder `31416` mit „Secure“). Den Rest erledigt das Spiel.

## Was das Paket mitbringt

Beim ersten Login mit Mudlet installiert sich das Paket automatisch und hält sich selbst aktuell:

- **Balken** für Lebenspunkte, Magiepunkte und Gift
- **Karte**, die sich beim Laufen selbst zeichnet. Mittwelt und bis zu zehn Räume am eigenen Rassenstartpunkt sind von Anfang an kartiert; der Rest wächst mit dem Kartierskill deines Charakters. Die ganze Welt ist eine zusammenhängende Karte, auch Gilden hängen direkt an ihrem Eingang.
- **Ebenen-Fenster** mit einem Reiter je Ebene, damit kein Gespräch im Spieltext untergeht
- **Anordnung nach Wunsch**: Mit den Knöpfen über der Karte tauschst du Karte und Ebenen oder koppelst sie in eigene Fenster ab. Mudlet merkt sich deine Wahl.
- **Raumtypen** wie auf der EL_Karte: k Kneipe (gelb), l Laden (grün), p Post (blau), g Gilde (rot), h Haus (grau), a Transporter-Anleger (türkis). Großbuchstabe = Sehertor (für Seher).
- **Speedwalk**: Doppelklick auf einen Raum der Karte und dein Charakter läuft hin

Du hast deine eigene Oberfläche? Mit `gui aus` im Spiel entfernst du das Paket, mit `gui an` kommt es zurück. `autokarte aus` schaltet das automatische Kartieren ab.

## Was Efferdland sonst bietet

- Einstellbare ANSI-Farben
- Eine eigene Karte im Spiel zum Kartieren der Welt
- Discord-Brücke: Eine Ebene des Spiels wird auf Discord gespiegelt
- Intermud 2 und 3: Plaudern mit Spielern anderer MUDs
- GMCP und TLS-Verschlüsselung

## Für Entwickler

Aufbau des Pakets, neue Versionen bauen und die Anfängerkarte neu erzeugen: siehe [ENTWICKLUNG.md](ENTWICKLUNG.md).

Lizenz: MIT, siehe [LICENSE](LICENSE).
