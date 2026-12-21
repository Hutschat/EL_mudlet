-- Oberflaeche aufbauen und Anfaengerkarte eintragen, sobald das Paket
-- geladen ist.
EL.gui.build()
EL.map.removeGenericMapper()
EL.map.fixAreas()
EL.map.loadKarte()
-- Nach Installation oder Update kam die Raum-Info schon vor dem Paket an.
-- Den aktuellen Raum deshalb gleich einmal auswerten.
EL.map.update()
