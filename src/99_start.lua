-- Oberflaeche aufbauen und Anfaengerkarte eintragen, sobald das Paket
-- geladen ist.
EL.gui.build()
EL.map.removeGenericMapper()
EL.map.fixAreas()
EL.map.loadKarte()
