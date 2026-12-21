# EL_mudlet
Mudlet-Paket für Efferdland (früher AnderLand): GUI mit Lebens- und Magiepunkten, Mapper, Chat-Tabs und Karte des Anfängergebiets.

## Inhalt
- `src/*.lua`: Skripte des Pakets, in Namensreihenfolge geladen
  - `00_init.lua`: Grundgerüst, Event-Handler, Reaktion auf `gui aus`
  - `01_gui.lua`: rechte Spalte mit Balken (LP, MP, Gift) aus `Char.Vitals`
  - `02_chat.lua`: Ebenen-Fenster mit Reitern aus `Comm.Channel.Text`
  - `03_mapper.lua`: Karte aus `Room.Info`, Speedwalk
  - `99_start.lua`: baut die Oberfläche auf
- `build.py`: baut `Efferdland.mpackage`
- `VERSION`: Paketversion

## Neue Version
1. `VERSION` hochzählen und `python3 build.py` ausführen.
2. `Efferdland.mpackage` mit einchecken.
3. In EL_mudlib `EL_MUDLET_VERSION` in `sys/player/gmcp.h` auf denselben Wert setzen.

Der Server schickt beim Login per GMCP `Client.GUI` mit Version und Adresse
`https://raw.githubusercontent.com/Hutschat/EL_mudlet/main/Efferdland.mpackage`.
Mudlet installiert das Paket, wenn es fehlt, und aktualisiert es, wenn sich die Version ändert.
Im Spiel schaltet `gui aus` das Paket ab, `gui an` holt es zurück.
