-- Traegt die Karte des Anfaengergebiets (EL.karte aus 04_karte.lua) in die
-- Mudlet-Karte ein. Vorhandene Raeume bleiben, wie sie sind; nur fehlende
-- kommen dazu. Laeuft bei jeder Installation und jedem Update des Pakets.

-- Bis Version 4 meldete der Server als Gebiet fuer alle Regionen "D" (bzw.
-- "unbekannt"). Diese Sammelgebiete einmalig entfernen; die Raeume
-- entstehen beim naechsten Betreten im richtigen Gebiet neu.
function EL.map.fixAreas()
  if getMapUserData("el_gebiete_v5") == "1" then
    return
  end
  local removed = 0
  for _, name in ipairs({ "D", "unbekannt" }) do
    if getAreaTable()[name] then
      deleteArea(name)
      removed = removed + 1
    end
  end
  setMapUserData("el_gebiete_v5", "1")
  if removed > 0 then
    EL.map.pending = {}
    EL.map.savePending()
  end
end

-- Bis Version 8 kam ein Raum ohne Vorgaenger im Gebiet immer an den
-- Nullpunkt und landete so mitten in anderen Teilen (z.B. der Insel).
-- Bis Version 12 kamen Wege wie "nordostunten" eine Etage tiefer.
-- Einmalig alle selbst erkundeten Gebiete leeren, sie entstehen beim
-- naechsten Besuch richtig neu. Mittwelt wird ohnehin neu eingetragen.
function EL.map.resetExplored()
  if getMapUserData("el_gebiete_v14") == "1" then
    return
  end
  local keep = { Mittwelt = true, Unkartiert = true, ["Default Area"] = true }
  local names = {}
  for name in pairs(getAreaTable()) do
    if not keep[name] then
      names[#names + 1] = name
    end
  end
  for _, name in ipairs(names) do
    deleteArea(name)
  end
  setMapUserData("el_gebiete_v14", "1")
  if #names > 0 then
    EL.map.pending = {}
    EL.map.savePending()
  end
end

-- Version 20: ganze Welt in einem Gebiet "Efferdland". Einmalig alle
-- alten Teilgebiete (auch Mittwelt) loeschen; Mittwelt kommt gleich
-- danach mit loadKarte() ins neue Gebiet, der Rest beim Laufen.
function EL.map.resetAll()
  if getMapUserData("el_gesamt_v20") == "1" then
    return
  end
  local keep = { Unkartiert = true, ["Default Area"] = true }
  local names = {}
  for name in pairs(getAreaTable()) do
    if not keep[name] then
      names[#names + 1] = name
    end
  end
  for _, name in ipairs(names) do
    deleteArea(name)
  end
  setMapUserData("el_gesamt_v20", "1")
  EL.map.pending = {}
  EL.map.savePending()
  EL.map.roomId, EL.map.info = nil, nil
end

-- Version 34: einmal die ganze Karte neu anordnen (nach loadKarte, damit
-- die Mittwelt fest steht). Zuerst nur ueber Ausgaenge mit Richtung, ohne
-- Ausweichen, damit sich kein alter Versatz durch die Karte zieht.
-- (Vorher Version 32 ohne die Abstaende aus P_MAP_EXITS bei Befehlen wie
-- "sueden", Merker el_layout_v32.)
function EL.map.relayoutOnce()
  if getMapUserData("el_layout_v34") == "1" then
    return
  end
  EL.map.relayout()
  setMapUserData("el_layout_v34", "1")
end

-- Version 28: einmal alle Raeume zurechtruecken, die beim Anlegen auf ein
-- Nachbarfeld ausgewichen sind (nach relayoutOnce).
function EL.map.tidyOnce()
  if getMapUserData("el_tidy_v28") == "1" then
    return
  end
  local ids = {}
  for _, id in pairs(getAreaRooms(getAreaTable()[EL.map.area]) or {}) do
    ids[#ids + 1] = id
  end
  EL.map.tidy(ids)
  setMapUserData("el_tidy_v28", "1")
end

function EL.map.loadKarte()
  local k = EL.karte
  if not k then
    return
  end
  local M = EL.map
  local area = getAreaTable()[M.area] or addAreaName(M.area)
  local created = 0

  for _, r in ipairs(k.rooms) do
    local hash = tostring(r.num)
    local id = getRoomIDbyHash(hash)
    if id == -1 then
      id = createRoomID()
      addRoom(id)
      setRoomIDbyHash(id, hash)
      setRoomName(id, r.name)
      created = created + 1
    end
    -- Gebiet und Lage der Anfaengerkarte gelten immer, auch fuer Raeume,
    -- die der Mapper vorher schon (womoeglich falsch) angelegt hat
    setRoomArea(id, area)
    setRoomCoordinates(id, r.x, r.y, r.z)
  end

  if not M.pending then
    M.loadPending()
  end
  for _, r in ipairs(k.rooms) do
    local id = getRoomIDbyHash(tostring(r.num))
    for dir, dest in pairs(r.exits) do
      local target = getRoomIDbyHash(tostring(dest))
      if target ~= -1 then
        M.link(id, dir, target)
      else
        M.remember(id, dir, dest)
      end
    end
  end
  -- schon frueher gemerkte Ausgaenge, deren Ziel jetzt auf der Karte ist
  for key, waiting in pairs(M.pending) do
    local target = getRoomIDbyHash(key)
    if target ~= -1 then
      for _, w in ipairs(waiting) do
        if roomExists(w.from) then
          M.link(w.from, w.dir, target)
        end
      end
      M.pending[key] = nil
    end
  end
  M.savePending()

  if created > 0 then
    updateMap()
  end
end
