-- Oberflaeche aufbauen und Anfaengerkarte eintragen, sobald das Paket
-- geladen ist.
EL.gui.build()
EL.map.removeGenericMapper()
EL.map.fixAreas()
EL.map.resetExplored()
EL.map.resetAll()
EL.map.loadKarte()
EL.map.relayoutOnce()
EL.map.tidyOnce()
EL.map.symEnvs()
-- Nach Installation oder Update kam die Raum-Info schon vor dem Paket an.
-- Freie Startkarte, aktuellen Raum und Balken deshalb gleich auswerten.
EL.map.karteFrei()
EL.map.update()
EL.gui.vitalsUpdate()
