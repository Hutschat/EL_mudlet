-- Efferdland (frueher AnderLand) - Grundgeruest des Pakets.
-- Alle Teile haengen an der Tabelle EL. Event-Handler laufen ueber EL.on(),
-- damit sie beim Neuladen oder Deinstallieren sauber entfernt werden.

EL = EL or {}
EL.packageName = "Efferdland"

if EL.handlers then
  for _, id in ipairs(EL.handlers) do
    killAnonymousEventHandler(id)
  end
end
EL.handlers = {}

function EL.on(event, fn)
  EL.handlers[#EL.handlers + 1] = registerAnonymousEventHandler(event, fn)
end

-- Der Server sagt mit EL.gui, ob der Spieler die Oberflaeche will
-- ("gui an" / "gui aus" im Spiel).
EL.on("gmcp.EL.gui", function()
  local g = gmcp.EL and gmcp.EL.gui
  if g and tonumber(g.aktiv) == 0 then
    cecho("\n<yellow>[Efferdland] Die Oberflaeche wird entfernt (\"gui an\" holt sie zurueck).\n")
    tempTimer(0, function() uninstallPackage(EL.packageName) end)
  end
end)

EL.on("sysUninstallPackage", function(_, name)
  if name ~= EL.packageName then
    return
  end
  if EL.gui and EL.gui.remove then
    EL.gui.remove()
  end
  for _, id in ipairs(EL.handlers) do
    killAnonymousEventHandler(id)
  end
  EL.handlers = {}
end)
