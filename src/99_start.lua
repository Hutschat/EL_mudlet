-- Oberflaeche aufbauen und Anfaengerkarte eintragen, sobald das Paket
-- geladen ist.
EL.gui.build()
EL.map.removeGenericMapper()
EL.map.fixAreas()
EL.map.resetExplored()
EL.map.loadKarte()
-- Nach Installation oder Update kam die Raum-Info schon vor dem Paket an.
-- Aktuellen Raum und Balken deshalb gleich einmal auswerten.
EL.map.update()
EL.gui.vitalsUpdate()
