-- Mudlet installiert in neuen Profilen den "generic_mapper". Der liest
-- Raeume aus dem Spieltext und meldet bei Efferdland nur Fehler
-- ("Prompt not auto-detected"). Unser Mapper arbeitet mit GMCP und
-- ersetzt ihn, deshalb wird er entfernt.

function EL.map.removeGenericMapper()
  if table.contains(getPackages(), "generic_mapper") then
    tempTimer(0, function()
      uninstallPackage("generic_mapper")
    end)
  end
end
