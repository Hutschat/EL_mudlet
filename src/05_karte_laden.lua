-- Traegt die Karte des Anfaengergebiets (EL.karte aus 04_karte.lua) in die
-- Mudlet-Karte ein. Vorhandene Raeume bleiben, wie sie sind; nur fehlende
-- kommen dazu. Laeuft bei jeder Installation und jedem Update des Pakets.

function EL.map.loadKarte()
  local k = EL.karte
  if not k then
    return
  end
  local M = EL.map
  local area = getAreaTable()[k.area] or addAreaName(k.area)
  local created = 0

  for _, r in ipairs(k.rooms) do
    local hash = tostring(r.num)
    if getRoomIDbyHash(hash) == -1 then
      local id = createRoomID()
      addRoom(id)
      setRoomIDbyHash(id, hash)
      setRoomArea(id, area)
      setRoomCoordinates(id, r.x, r.y, r.z)
      setRoomName(id, r.name)
      created = created + 1
    end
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
    cecho(string.format(
      "\n<green>[Efferdland] Karte des Anfaengergebiets eingetragen (%d Raeume).\n",
      created))
  end
end
