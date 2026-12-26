-- Mapper: zeichnet die Karte aus GMCP Room.Info.
-- Room.Info liefert num (feste Raumnummer), name, area, exits
-- ({Richtung = Raumnummer des Ziels, 0 = unbekannt}) und offsets
-- ({Richtung = {x, y, z}}). Die Raumnummer des Servers ist der Hash
-- des Mudlet-Raums (setRoomIDbyHash), die Mudlet-IDs bleiben lokal.

mudlet = mudlet or {}
mudlet.mapper_script = true

EL.map = EL.map or {}
local M = EL.map

-- deutsche Richtung -> Mudlet-Richtung
M.dirs = {
  norden = "n", nordosten = "ne", osten = "e", suedosten = "se",
  sueden = "s", suedwesten = "sw", westen = "w", nordwesten = "nw",
  oben = "up", unten = "down", rein = "in", raus = "out",
}
-- Mudlet-Richtung -> Befehl im Spiel (fuer Speedwalk)
M.cmds = {}
for long, short in pairs(M.dirs) do
  M.cmds[short] = long
end
-- Abkuerzungen, die Spieler tippen (wie QueryDestinationString in
-- EL_mudlib std/thing/language.c)
M.abbrev = {
  n = "norden", s = "sueden", w = "westen", o = "osten",
  no = "nordosten", sw = "suedwesten", nw = "nordwesten", so = "suedosten",
  un = "unten", u = "unten", ob = "oben",
  nun = "nordunten", sun = "suedunten", wun = "westunten", oun = "ostunten",
  nu = "nordunten", su = "suedunten", wu = "westunten", ou = "ostunten",
  wob = "westoben", sob = "suedoben", oob = "ostoben", nob = "nordoben",
  noob = "nordostoben", swob = "suedwestoben", nwob = "nordwestoben",
  soob = "suedostoben",
  nou = "nordostunten", swu = "suedwestunten", nwu = "nordwestunten",
  sou = "suedostunten",
  noun = "nordostunten", swun = "suedwestunten", nwun = "nordwestunten",
  soun = "suedostunten",
}

-- Ausgaenge zu Raeumen, die noch nicht auf der Karte sind:
-- pending[Zielnummer] = { {from = Mudlet-ID, dir = Richtung}, ... }
function M.loadPending()
  local raw = getMapUserData("el_pending")
  local ok, t = pcall(yajl.to_value, raw ~= "" and raw or "{}")
  M.pending = (ok and type(t) == "table") and t or {}
end

function M.savePending()
  setMapUserData("el_pending", yajl.to_string(M.pending))
end

-- Lage von Inseln (P_MAP_POS): anchors["Raum-ID"] = ID des Bezugsraums.
-- Beide gelten als verbunden, auch wenn kein Ausgang dazwischen liegt.
function M.loadAnchors()
  local raw = getMapUserData("el_anchors") or ""
  local ok, t = pcall(yajl.to_value, raw ~= "" and raw or "{}")
  return (ok and type(t) == "table") and t or {}
end

-- Ab Version 20 liegt die ganze Welt in einem Gebiet, damit Uebergaenge
-- zwischen Regionen (z.B. /d/... -> /gilden/...) ohne Sprung bleiben.
-- Das Gebiet vom Server (info.area) wird nicht mehr genutzt.
M.area = "Efferdland"

local function areaId(name)
  name = M.area
  local id = getAreaTable()[name]
  if not id then
    id = addAreaName(name)
  end
  return id
end

local function free(area, x, y, z)
  local rooms = getRoomsByPosition(area, x, y, z)
  return not rooms or next(rooms) == nil
end

-- freien Platz nahe (x,y,z) in Richtung (dx,dy,dz) suchen
local function findSpot(area, x, y, z, dx, dy, dz)
  if dx == 0 and dy == 0 and dz == 0 then
    dx, dy = 1, -1
  end
  for k = 1, 10 do
    local nx, ny, nz = x + dx * k, y + dy * k, z + dz * k
    if free(area, nx, ny, nz) then
      return nx, ny, nz
    end
  end
  return x + dx, y + dy, z + dz
end

-- Platz fuer einen Raum ohne bekannten Vorgaenger im selben Gebiet.
-- Kennt das Gebiet schon einen Nachbarn (ueber einen Ausgang), kommt der
-- Raum daneben, notfalls ein paar Felder weiter. Sonst beginnt ein neuer Teil rechts neben allem, was im
-- Gebiet schon steht, damit er nicht in einen anderen Teil (z.B. die
-- Insel) hineingezeichnet wird.
local function newPartSpot(area, info, from, off)
  local nearX, nearY, nearZ
  for dir, dest in pairs(info.exits or {}) do
    dest = tonumber(dest) or 0
    local nb = dest ~= 0 and getRoomIDbyHash(tostring(dest)) or -1
    local ox, oy, oz = M.offset(info, dir)
    if nb ~= -1 and roomExists(nb) and getRoomArea(nb) == area and ox then
      local nx, ny, nz = getRoomCoordinates(nb)
      local x, y, z = nx - ox, ny - oy, nz - oz
      if free(area, x, y, z) then
        return x, y, z
      end
      if not nearX then
        nearX, nearY, nearZ = findSpot(area, nx, ny, nz, -ox, -oy, -oz)
      end
    end
  end
  if nearX then
    return nearX, nearY, nearZ
  end
  -- ueber einen Befehl gekommen: neben den vorigen Raum
  if from and getRoomArea(from) == area then
    local px, py, pz = getRoomCoordinates(from)
    off = off or { 0, 0, 0 }
    if off[1] ~= 0 or off[2] ~= 0 or off[3] ~= 0 then
      local x, y, z = px + off[1], py + off[2], pz + off[3]
      if free(area, x, y, z) then
        return x, y, z
      end
    end
    local function unit(n)
      return n > 0 and 1 or n < 0 and -1 or 0
    end
    return findSpot(area, px + off[1], py + off[2], pz + off[3],
                    unit(off[1]), unit(off[2]), unit(off[3]))
  end
  local maxX
  for _, rid in pairs(getAreaRooms(area) or {}) do
    local rx = getRoomCoordinates(rid)
    if rx and (not maxX or rx > maxX) then
      maxX = rx
    end
  end
  if not maxX then
    return 0, 0, 0
  end
  return maxX + 20, 0, 0
end

-- Himmelsrichtungen mit Steigung ("nordwestunten", "ostoben", wie im
-- Mapmaster registriert) sind im Spiel dieselbe Richtung wie ohne.
M.slope = {
  nord = "n", nordost = "ne", ost = "e", suedost = "se",
  sued = "s", suedwest = "sw", west = "w", nordwest = "nw",
}

-- Umlaute wie im Spiel schreiben ("suedunten" statt "südunten")
local function plain(dir)
  dir = dir:lower()
  dir = dir:gsub("ü", "ue"):gsub("ö", "oe"):gsub("ä", "ae"):gsub("ß", "ss")
  return dir
end

-- Mudlet-Richtung zu einem Ausgang, nil fuer Sonderausgaenge
function M.short(dir)
  dir = plain(dir)
  if M.dirs[dir] then
    return M.dirs[dir]
  end
  local base = dir:match("^(.-)oben$") or dir:match("^(.-)unten$")
  if base and base ~= "" then
    return M.slope[base] or M.slope[base:gsub("en$", "")]
  end
  return nil
end

-- Versatz je Mudlet-Richtung, falls der Server keinen schickt
M.vec = {
  n = {0, 1, 0}, ne = {1, 1, 0}, e = {1, 0, 0}, se = {1, -1, 0},
  s = {0, -1, 0}, sw = {-1, -1, 0}, w = {-1, 0, 0}, nw = {-1, 1, 0},
  up = {0, 0, 1}, down = {0, 0, -1},
}

-- Versatz eines Ausgangs. Der Server rechnet "nordwestunten" als
-- (-1, 1, -1). Auf der Karte bleibt so ein Weg aber auf derselben Ebene,
-- sonst landet der Raum eine Etage tiefer und die Karte wirkt leer.
function M.offset(info, dir)
  local short = M.short(dir)
  local off = info and info.offsets and info.offsets[dir]
  local dx, dy, dz
  if type(off) == "table" then
    dx, dy, dz = tonumber(off[1]) or 0, tonumber(off[2]) or 0, tonumber(off[3]) or 0
  elseif short and M.vec[short] then
    dx, dy, dz = M.vec[short][1], M.vec[short][2], M.vec[short][3]
  else
    return nil
  end
  if short and short ~= "up" and short ~= "down" then
    dz = 0
  end
  return dx, dy, dz
end

-- Raumtyp-Buchstaben wie auf der EL_Karte, farbig hinterlegt ueber
-- eigene Raumumgebungen (Env-IDs ab 300). Grossbuchstaben (Sehertor)
-- haben dieselbe Farbe, andere Buchstaben (P_MAP_SYMBOL) Violett.
M.symColors = {
  k = { 300, 230, 190, 40 },   -- Kneipe
  l = { 301, 60, 170, 60 },    -- Laden
  p = { 302, 60, 130, 220 },   -- Post
  g = { 303, 200, 60, 60 },    -- Gilde
  h = { 304, 130, 130, 130 },  -- Haus
  a = { 305, 40, 180, 190 },   -- Transporter (Anleger)
}
M.symOther = { 306, 160, 90, 200 }

function M.symEnvs()
  for _, c in pairs(M.symColors) do
    setCustomEnvColor(c[1], c[2], c[3], c[4], 255)
  end
  setCustomEnvColor(M.symOther[1], M.symOther[2], M.symOther[3], M.symOther[4], 255)
end

function M.symbol(id, sym)
  if type(sym) ~= "string" or sym == "" then
    if getRoomEnv(id) >= 300 and getRoomEnv(id) <= 306 then
      setRoomEnv(id, -1)
      setRoomChar(id, "")
    end
    return
  end
  local c = M.symColors[sym:lower()] or M.symOther
  setRoomChar(id, sym)
  setRoomEnv(id, c[1])
end

-- Mudlets lange Namen aus getRoomExits() -> kurze Richtung
M.long2short = {
  north = "n", northeast = "ne", east = "e", southeast = "se",
  south = "s", southwest = "sw", west = "w", northwest = "nw",
  up = "up", down = "down", ["in"] = "in", out = "out",
}

-- Gelernte Wege ueber Befehle ("kletter ueber stamm"), die der Server
-- nicht als Ausgang meldet: { [Befehl] = Versatz "x,y,z" oder "" }
function M.learned(id)
  local raw = getRoomUserData(id, "el_via") or ""
  local ok, t = pcall(yajl.to_value, raw ~= "" and raw or "{}")
  return (ok and type(t) == "table") and t or {}
end

-- Ausgaenge entfernen, die der Server fuer diesen Raum nicht mehr meldet
function M.prune(id, exits)
  local want, wantSpecial = {}, {}
  for dir in pairs(exits or {}) do
    local short = M.short(dir)
    if short then
      want[short] = true
    else
      wantSpecial[dir] = true
    end
  end
  for cmd in pairs(M.learned(id)) do
    local short = M.short(cmd)
    if short then
      want[short] = true
    else
      wantSpecial[cmd] = true
    end
  end
  for long in pairs(getRoomExits(id) or {}) do
    local short = M.long2short[long] or long
    if not want[short] then
      setExit(id, -1, short)
    end
  end
  for _, stub in pairs(getExitStubs1 and getExitStubs1(id) or {}) do
    local short = ({ "n", "ne", "nw", "e", "w", "s", "se", "sw",
                     "up", "down", "in", "out" })[tonumber(stub)]
    if short and not want[short] then
      setExitStub(id, short, false)
    end
  end
  for cmd in pairs(getSpecialExitsSwap(id) or {}) do
    if not wantSpecial[cmd] then
      removeSpecialExit(id, cmd)
    end
  end
end

function M.link(from, dir, to)
  local short = M.short(dir)
  if short then
    pcall(setExitStub, from, short, false)
    setExit(from, to, short)
    -- echten Befehl fuer den Speedwalk merken
    if M.dirs[plain(dir)] ~= short then
      setRoomUserData(from, "cmd_" .. short, dir)
    end
  else
    addSpecialExit(from, to, dir)
  end
end

-- Ausgang merken, dessen Zielraum noch nicht auf der Karte ist
function M.remember(id, dir, dest)
  dest = tonumber(dest) or 0
  if M.short(dir) then
    setExitStub(id, M.short(dir), true)
  end
  if dest == 0 then
    return
  end
  local key = tostring(dest)
  M.pending[key] = M.pending[key] or {}
  for _, w in ipairs(M.pending[key]) do
    if w.from == id and w.dir == dir then
      return
    end
  end
  table.insert(M.pending[key], { from = id, dir = dir })
end

-- Raeume der Anfaengerkarte (Mittwelt) haben feste Plaetze aus dem Paket
local function fixedSet()
  local fixed = {}
  for _, r in ipairs(EL.karte and EL.karte.rooms or {}) do
    local id = getRoomIDbyHash(tostring(r.num))
    if id ~= -1 then
      fixed[id] = r
    end
  end
  return fixed
end

-- Weicht der Versatz eines Ausgangs vom ueblichen ab (EX_OFFSET im Raum),
-- wird er am Raum gemerkt, damit tidy() ihn spaeter kennt
function M.saveOffset(id, info, dir)
  local short = M.short(dir)
  local v = short and M.vec[short]
  if not v then
    return
  end
  local dx, dy, dz = M.offset(info, dir)
  local key, val = "off_" .. short, ""
  if dx ~= v[1] or dy ~= v[2] or dz ~= v[3] then
    val = dx .. "," .. dy .. "," .. dz
  end
  if (getRoomUserData(id, key) or "") ~= val then
    setRoomUserData(id, key, val)
  end
end

-- Versatz eines vorhandenen Ausgangs (kurze Richtung), nil wenn keiner
local function exitVec(id, short)
  local raw = getRoomUserData(id, "off_" .. short) or ""
  local x, y, z = raw:match("^(-?%d+),(-?%d+),(-?%d+)$")
  if x then
    return { tonumber(x), tonumber(y), tonumber(z) }
  end
  return M.vec[short]
end

-- Nachbarn eines Raums: { {to=id, v={dx,dy,dz} oder nil}, ... }
local function neighbours(id)
  local list = {}
  -- P_MAP_EXITS mit einer Richtung als Befehl ("sueden", 24 Felder) steht
  -- in Mudlet als normaler Ausgang: der gelernte Abstand geht vor
  local learned = {}
  for cmd, raw in pairs(M.learned(id)) do
    local short = M.short(cmd)
    local x, y, z = tostring(raw):match("^(-?%d+),(-?%d+),(-?%d+)$")
    if short and x then
      learned[short] = { tonumber(x), tonumber(y), tonumber(z) }
    end
  end
  for long, to in pairs(getRoomExits(id) or {}) do
    local short = M.long2short[long] or long
    local v = learned[short] or exitVec(id, short)
    list[#list + 1] = { to = to, v = v }
  end
  for cmd, to in pairs(getSpecialExitsSwap(id) or {}) do
    to = tonumber(to)
    if to then
      local short = M.short(cmd)
      list[#list + 1] = { to = to, v = short and M.vec[short] or nil }
    end
  end
  return list
end

-- Weiter auseinander als so viele Felder: der Ausgang haelt die Karte
-- nicht zusammen. Muss kleiner sein als der Abstand, mit dem newPartSpot
-- neue Teile beginnt (20).
M.maxGap = 12

-- Abstand zweier Raeume in Feldern (groesster Wert der drei Achsen)
local function gap(a, b)
  local ax, ay, az = getRoomCoordinates(a)
  local bx, by, bz = getRoomCoordinates(b)
  return math.max(math.abs(ax - bx), math.abs(ay - by), math.abs(az - bz))
end

-- Welche Raeume haengen auf der Karte zusammen? { [id] = { Nachbar, ... } }
-- in beide Richtungen, auch bei Einbahnwegen. Ausgaenge, deren Raeume weit
-- auseinander liegen, zaehlen nicht, ausser der Abstand ist gewollt
-- (P_MAP_EXITS, siehe M.attach). Der Schritt a <-> b wird ausgelassen.
local function linksWithout(area, a, b)
  local links = {}
  local function add(from, to)
    links[from] = links[from] or {}
    table.insert(links[from], to)
  end
  for _, id in pairs(getAreaRooms(area) or {}) do
    for _, n in ipairs(neighbours(id)) do
      local to = n.to
      if to ~= id and not (id == a and to == b) and not (id == b and to == a)
         and roomExists(to) and getRoomArea(to) == area
         and (gap(id, to) <= M.maxGap
              or getRoomUserData(id, "el_near_" .. to) == "2") then
        add(id, to)
        add(to, id)
      end
    end
  end
  for id, to in pairs(M.loadAnchors()) do
    id, to = tonumber(id), tonumber(to)
    if id and to and not (id == a and to == b) and not (id == b and to == a)
       and roomExists(id) and roomExists(to)
       and getRoomArea(id) == area and getRoomArea(to) == area then
      add(id, to)
      add(to, id)
    end
  end
  return links
end

-- Kartenteil, zu dem id gehoert, und die Anzahl seiner Raeume
local function component(id, links)
  local seen, queue = { [id] = true }, { id }
  local pos = 1
  while pos <= #queue do
    for _, to in ipairs(links[queue[pos]] or {}) do
      if not seen[to] then
        seen[to] = true
        queue[#queue + 1] = to
      end
    end
    pos = pos + 1
  end
  return seen, #queue
end

-- Die beiden Kartenteile eines Schritts prev -> id, ohne diesen Schritt
-- betrachtet. Liefert die Raeume, die verschoben werden (der kleinere
-- Teil, aber nie feste Plaetze), und das Vorzeichen (1: die Seite von id,
-- -1: die Seite von prev). nil, wenn beide Raeume schon im selben Teil
-- liegen oder beide Teile feste Plaetze haben.
local function movable(prevId, id)
  local links = linksWithout(getRoomArea(id), prevId, id)
  local part, partSize = component(id, links)
  if part[prevId] then
    return nil
  end
  local other, otherSize = component(prevId, links)
  local partFixed, otherFixed = false, false
  for rid in pairs(fixedSet()) do
    partFixed = partFixed or part[rid] == true
    otherFixed = otherFixed or other[rid] == true
  end
  if partFixed and otherFixed then
    return nil
  end
  if partFixed or (not otherFixed and otherSize < partSize) then
    return other, -1
  end
  return part, 1
end

local function shift(move, sx, sy, sz)
  for rid in pairs(move) do
    local rx, ry, rz = getRoomCoordinates(rid)
    setRoomCoordinates(rid, rx + sx, ry + sy, rz + sz)
  end
end

-- Moegliche Plaetze (Versatz zum Vorgaenger), der beste zuerst: in der
-- angegebenen Richtung immer weiter weg, ohne Richtung ringsum
local function candidates(off)
  local list = {}
  if off then
    local function unit(n)
      return n > 0 and 1 or n < 0 and -1 or 0
    end
    for k = 0, 8 do
      list[#list + 1] = { off[1] + unit(off[1]) * k,
                          off[2] + unit(off[2]) * k,
                          off[3] + unit(off[3]) * k }
    end
    return list
  end
  local around = { {1, -1}, {1, 1}, {-1, -1}, {-1, 1},
                   {1, 0}, {-1, 0}, {0, -1}, {0, 1} }
  for k = 1, 8 do
    for _, v in ipairs(around) do
      list[#list + 1] = { v[1] * k, v[2] * k, 0 }
    end
  end
  return list
end

-- Die Kartenteile von prev und id aneinanderschieben. off: Versatz
-- {x,y,z} von prev zu id oder nil, wenn die Lage unbekannt ist. Genommen
-- wird der naechste Platz, an dem nichts ueberdeckt wird; gibt es in der
-- Naehe keinen, der mit den wenigsten Ueberdeckungen.
-- Liefert true, wenn der Teil jetzt daneben liegt.
local function place(prevId, id, off)
  local move, sign = movable(prevId, id)
  if not move then
    return false
  end
  local px, py, pz = getRoomCoordinates(prevId)
  local x, y, z = getRoomCoordinates(id)
  local used = {}
  for _, rid in pairs(getAreaRooms(getRoomArea(id)) or {}) do
    if not move[rid] then
      local rx, ry, rz = getRoomCoordinates(rid)
      used[rx .. ":" .. ry .. ":" .. rz] = true
    end
  end
  local best, bestHits
  for _, c in ipairs(candidates(off)) do
    local sx = sign * (px + c[1] - x)
    local sy = sign * (py + c[2] - y)
    local sz = sign * (pz + c[3] - z)
    local hits = 0
    for rid in pairs(move) do
      local rx, ry, rz = getRoomCoordinates(rid)
      if used[(rx + sx) .. ":" .. (ry + sy) .. ":" .. (rz + sz)] then
        hits = hits + 1
      end
    end
    if not best or hits < bestHits then
      best, bestHits = { sx, sy, sz }, hits
    end
    if hits == 0 then
      break
    end
  end
  shift(move, best[1], best[2], best[3])
  return true
end

-- Den Teil der Karte mit dem Raum id neben den Raum prev schieben, wenn
-- der Weg dorthin keine uebliche Richtung hat. off wie bei place(). Das
-- Paar wird gemerkt, damit der Rueckweg nicht wieder etwas verschiebt;
-- force (Lage aus P_MAP_EXITS geaendert) setzt sich darueber hinweg.
-- (Merker "1" stammt aus Version 29 und zaehlt nicht mehr.)
function M.attach(prevId, id, off, force)
  if prevId == id or getRoomArea(prevId) ~= getRoomArea(id) then
    return
  end
  if not force and getRoomUserData(prevId, "el_near_" .. id) == "2" then
    return
  end
  local px, py, pz = getRoomCoordinates(prevId)
  local x, y, z = getRoomCoordinates(id)
  local dx, dy, dz = x - px, y - py, z - pz
  local done
  if off then
    done = dx == off[1] and dy == off[2] and dz == off[3]
  else
    -- schon daneben, aber nicht auf demselben Feld
    done = dz == 0 and math.abs(dx) <= 2 and math.abs(dy) <= 2
           and (dx ~= 0 or dy ~= 0)
  end
  if done or place(prevId, id, off) then
    setRoomUserData(prevId, "el_near_" .. id, "2")
    setRoomUserData(id, "el_near_" .. prevId, "2")
  end
end

-- Kommt man ueber einen Ausgang in einen Raum, der zu einem anderen,
-- bisher nicht verbundenen Teil der Karte gehoert (z.B. die Startkarte
-- von Erahamn), wird dieser Teil an die richtige Stelle neben den
-- Vorgaenger geschoben, statt ihn mit einer langen Linie zu verbinden.
-- Die Mittwelt bleibt fest, dann rueckt die andere Seite.
function M.join(prevId, prevInfo, via, id)
  local dx, dy, dz = M.offset(prevInfo, via)
  if not dx or (dx == 0 and dy == 0 and dz == 0) then
    -- Ausgang ohne Richtung ("haus", "raus"): irgendwo daneben
    M.attach(prevId, id)
    return
  end
  -- Lage schon durch einen Befehlsweg festgelegt (z.B. mit Abstand aus
  -- P_MAP_EXITS): der Rueckweg verschiebt nichts mehr
  if getRoomUserData(prevId, "el_near_" .. id) == "2" then
    return
  end
  local px, py, pz = getRoomCoordinates(prevId)
  local x, y, z = getRoomCoordinates(id)
  if px + dx == x and py + dy == y and pz + dz == z then
    return
  end
  place(prevId, id, { dx, dy, dz })
end

-- Lage aus P_MAP_POS (Room.Info "pos"): die Insel mit dem Raum id an ihren
-- Platz ruecken, gemessen vom ersten Bezugsraum, der auf der Karte ist
function M.anchor(id, list)
  local anchors = M.loadAnchors()
  local key = tostring(id)
  local to, off
  for _, p in ipairs(type(list) == "table" and list or {}) do
    local rid = getRoomIDbyHash(tostring(tonumber(p.num) or 0))
    if rid ~= -1 and rid ~= id and roomExists(rid)
       and getRoomArea(rid) == getRoomArea(id)
       and type(p.offset) == "table" then
      to = rid
      off = { tonumber(p.offset[1]) or 0, tonumber(p.offset[2]) or 0,
              tonumber(p.offset[3]) or 0 }
      break
    end
  end
  if tonumber(anchors[key]) ~= to then
    -- zuerst eintragen: ein alter Bezugsraum darf die Insel nicht halten
    anchors[key] = to
    setMapUserData("el_anchors",
                   next(anchors) and yajl.to_string(anchors) or "{}")
  end
  if not to then
    return
  end
  local offRaw = table.concat(off, ",")
  if getRoomUserData(id, "el_anchor_off") ~= offRaw then
    setRoomUserData(id, "el_anchor_off", offRaw)
  end
  local ax, ay, az = getRoomCoordinates(to)
  local x, y, z = getRoomCoordinates(id)
  if x - ax ~= off[1] or y - ay ~= off[2] or z - az ~= off[3] then
    place(to, id, off)
  end
end

-- Weg ueber einen Befehl aus Room.Info ("via"): Mudlet-ID des vorigen
-- Raums und Versatz (nil, wenn die Lage unbekannt ist). nil, wenn der
-- vorige Raum nicht auf der Karte ist.
function M.viaFrom(info)
  local via = info.via
  if type(via) ~= "table" or type(via.cmd) ~= "string" then
    return nil
  end
  local from = getRoomIDbyHash(tostring(tonumber(via.from) or 0))
  if from == -1 or not roomExists(from) then
    return nil
  end
  local off
  if type(via.offset) == "table" then
    off = { tonumber(via.offset[1]) or 0, tonumber(via.offset[2]) or 0,
            tonumber(via.offset[3]) or 0 }
    -- wie in M.offset: "westunten" bleibt auf derselben Etage
    if off[1] ~= 0 or off[2] ~= 0 then
      off[3] = 0
    elseif off[3] == 0 then
      off = nil
    end
  end
  return from, off
end

-- Den Weg from -> id ueber einen Befehl eintragen und den neuen Teil der
-- Karte an die richtige Stelle ruecken
function M.learnVia(from, id, via, off)
  local fest = tonumber(via.fest) == 1
  local known = M.learned(from)
  local val = off and table.concat(off, ",") or ""
  -- schon ein anderer Befehl auf demselben Weg bekannt? Der aus
  -- P_MAP_EXITS ersetzt ihn, sonst bleibt der erste.
  local special = getSpecialExitsSwap(from) or {}
  for cmd in pairs(known) do
    if cmd ~= via.cmd and tonumber(special[cmd]) == id then
      if not fest then
        return
      end
      removeSpecialExit(from, cmd)
      known[cmd] = nil
    end
  end
  M.attach(from, id, off, fest and off ~= nil and known[via.cmd] ~= val)
  M.link(from, via.cmd, id)
  known[via.cmd] = val
  setRoomUserData(from, "el_via", yajl.to_string(known))
  -- Befehle koennen misslingen (Klettern): der Speedwalk nimmt sie nur,
  -- wenn es keinen anderen Weg gibt
  pcall(setExitWeight, from, M.short(via.cmd) or via.cmd, 1000)
end

-- Raeume zurechtruecken, die neben ihrem Platz liegen, weil dieser beim
-- ersten Betreten belegt war. Ein Raum rueckt nur auf ein freies Feld, an
-- dem mehr seiner Ausgaenge genau passen als vorher. Danach sind seine
-- Nachbarn dran. ids: Liste der Raeume, mit denen begonnen wird.
function M.tidy(ids)
  local queue, queued, moves = {}, {}, {}
  local fixed
  local function add(id)
    if not queued[id] and roomExists(id) then
      queued[id] = true
      queue[#queue + 1] = id
    end
  end
  for _, id in ipairs(ids) do
    add(id)
  end
  local pos, moved = 1, 0
  while pos <= #queue do
    local id = queue[pos]
    pos = pos + 1
    queued[id] = nil
    local area = getRoomArea(id)
    local x, y, z = getRoomCoordinates(id)
    -- Plaetze, die sich aus den Nachbarn ergeben, mit Anzahl der Treffer
    local spots, near = {}, neighbours(id)
    for _, n in ipairs(near) do
      if n.v and n.to ~= id and roomExists(n.to)
         and getRoomArea(n.to) == area then
        local nx, ny, nz = getRoomCoordinates(n.to)
        local sx, sy, sz = nx - n.v[1], ny - n.v[2], nz - n.v[3]
        local key = sx .. ":" .. sy .. ":" .. sz
        spots[key] = spots[key] or { x = sx, y = sy, z = sz, hits = 0 }
        spots[key].hits = spots[key].hits + 1
      end
    end
    local here = spots[x .. ":" .. y .. ":" .. z]
    local best, hits = nil, here and here.hits or 0
    for _, s in pairs(spots) do
      if s.hits > hits and free(area, s.x, s.y, s.z) then
        best, hits = s, s.hits
      end
    end
    -- hoechstens dreimal je Raum, damit widerspruechliche Ausgaenge
    -- keine Endlosschleife ergeben
    if best and (moves[id] or 0) < 3 then
      fixed = fixed or fixedSet()
      if not fixed[id] then
        setRoomCoordinates(id, best.x, best.y, best.z)
        moves[id] = (moves[id] or 0) + 1
        moved = moved + 1
        for _, n in ipairs(near) do
          add(n.to)
        end
      end
    end
  end
  if moved > 0 then
    updateMap()
  end
  return moved
end

-- Versatz "x,y,z" aus den Benutzerdaten, nil wenn leer oder 0,0,0
local function parseVec(raw)
  local x, y, z = (raw or ""):match("^(-?%d+),(-?%d+),(-?%d+)$")
  if not x then
    return nil
  end
  x, y, z = tonumber(x), tonumber(y), tonumber(z)
  if x == 0 and y == 0 and z == 0 then
    return nil
  end
  return { x, y, z }
end

-- Alle Verbindungen eines Raums fuer relayout(): normale Ausgaenge,
-- Befehlswege mit dem Abstand aus P_MAP_EXITS (el_via) und Inseln
-- (P_MAP_POS). v ist nil, wenn der Weg keine Richtung hat ("hinein").
local function layoutLinks(id)
  local list = {}
  local learned = M.learned(id)
  for _, n in ipairs(neighbours(id)) do
    list[#list + 1] = n
  end
  -- Befehlswege: den gelernten Abstand statt eines Schritts nehmen
  for cmd, to in pairs(getSpecialExitsSwap(id) or {}) do
    to = tonumber(to)
    local v = to and parseVec(learned[cmd])
    if v then
      for _, n in ipairs(list) do
        if n.to == to then
          n.v = v
        end
      end
    end
  end
  return list
end

-- Die ganze Karte neu anordnen. Von der Mittwelt (feste Plaetze) aus
-- kommt zuerst jeder Raum genau dorthin, wo ihn die Ausgaenge mit
-- Richtung hinstellen, auch ueber Abstaende aus P_MAP_EXITS und
-- P_MAP_POS. Dabei weicht niemand aus, damit sich kein Versatz durch die
-- ganze Karte zieht. Erst danach kommen Raeume, die nur ueber Wege ohne
-- Richtung ("hinein", Befehle) erreichbar sind, auf ein freies Feld
-- daneben. Teile ohne Verbindung kommen rechts neben alles andere.
function M.relayout()
  local area = areaId()
  local fixed = fixedSet()
  local placed, used = {}, {}
  local function key(x, y, z) return x .. ":" .. y .. ":" .. z end
  local function put(id, x, y, z)
    placed[id] = true
    used[key(x, y, z)] = true
    setRoomCoordinates(id, x, y, z)
  end
  local function spot(x, y, z)
    for k = 1, 10 do
      for _, v in ipairs({ { 1, -1 }, { 1, 0 }, { 0, -1 }, { -1, -1 },
                           { 1, 1 }, { -1, 0 }, { 0, 1 }, { -1, 1 } }) do
        local nx, ny = x + v[1] * k, y + v[2] * k
        if not used[key(nx, ny, z)] then
          return nx, ny, z
        end
      end
    end
    return x + 1, y - 1, z
  end

  -- Verbindungen in beide Richtungen sammeln: links[id] = { {to, v}, ... }
  local rooms = getAreaRooms(area) or {}
  local inArea = {}
  for _, id in pairs(rooms) do
    inArea[id] = true
  end
  local links = {}
  local function add(a, b, v)
    links[a] = links[a] or {}
    table.insert(links[a], { to = b, v = v })
  end
  for _, id in pairs(rooms) do
    for _, n in ipairs(layoutLinks(id)) do
      if n.to ~= id and inArea[n.to] then
        local v = n.v
        if v and v[1] == 0 and v[2] == 0 and v[3] == 0 then
          v = nil
        end
        add(id, n.to, v)
        add(n.to, id, v and { -v[1], -v[2], -v[3] } or nil)
      end
    end
  end
  -- Inseln: Abstand wie gemerkt, sonst so, wie sie jetzt liegen
  for sid, sto in pairs(M.loadAnchors()) do
    local id, to = tonumber(sid), tonumber(sto)
    if id and to and inArea[id] and inArea[to] then
      local v = parseVec(getRoomUserData(id, "el_anchor_off"))
      if not v then
        local ax, ay, az = getRoomCoordinates(to)
        local x, y, z = getRoomCoordinates(id)
        v = { x - ax, y - ay, z - az }
      end
      add(to, id, v)
      add(id, to, { -v[1], -v[2], -v[3] })
    end
  end

  local maxX = 0
  local function grow(queue)
    local pos, scan = 1, 1
    while true do
      -- zuerst nur Wege mit Richtung, ohne Ausweichen
      while pos <= #queue do
        local cur = queue[pos]
        pos = pos + 1
        local cx, cy, cz = getRoomCoordinates(cur)
        if cx > maxX then maxX = cx end
        for _, n in ipairs(links[cur] or {}) do
          if n.v and not placed[n.to] then
            put(n.to, cx + n.v[1], cy + n.v[2], cz + n.v[3])
            queue[#queue + 1] = n.to
          end
        end
      end
      -- dann ein Raum hinter einem Weg ohne Richtung, und weiter
      local nextId
      for i = scan, #queue do
        local cur = queue[i]
        for _, n in ipairs(links[cur] or {}) do
          if not placed[n.to] then
            local cx, cy, cz = getRoomCoordinates(cur)
            put(n.to, spot(cx, cy, cz))
            nextId = n.to
            break
          end
        end
        if nextId then
          break
        end
        -- alle Nachbarn liegen: diesen Raum nie wieder durchsehen
        scan = i + 1
      end
      if not nextId then
        return
      end
      queue[#queue + 1] = nextId
    end
  end
  local queue = {}
  for id, r in pairs(fixed) do
    if inArea[id] then
      put(id, r.x, r.y, r.z)
      queue[#queue + 1] = id
    end
  end
  grow(queue)
  for _, id in pairs(rooms) do
    if not placed[id] then
      put(id, maxX + 20, 0, 0)
      maxX = maxX + 20
      grow({ id })
    end
  end
  updateMap()
end

-- Richtung, in die man vom alten Raum aus in den neuen kam
local function cameVia(prevInfo, num)
  if not prevInfo or not prevInfo.exits then
    return nil
  end
  local cmd = M.lastCmd and (M.abbrev[M.lastCmd] or M.lastCmd)
  if cmd and prevInfo.exits[cmd] ~= nil then
    local dest = tonumber(prevInfo.exits[cmd])
    if dest == num or dest == 0 then
      return cmd
    end
  end
  for dir, dest in pairs(prevInfo.exits) do
    if tonumber(dest) == num then
      return dir
    end
  end
  return nil
end

-- Platzhalter fuer Orte ohne Karte: ein einzelner Raum in einem eigenen
-- Gebiet. So zeigt die Karte dort nicht mehr den zuletzt besuchten Ort.
function M.showNowhere(neu)
  local hash = "el_unkartiert"
  local id = getRoomIDbyHash(hash)
  if id == -1 then
    local area = getAreaTable()["Unkartiert"] or addAreaName("Unkartiert")
    id = createRoomID()
    addRoom(id)
    setRoomIDbyHash(id, hash)
    setRoomArea(id, area)
    setRoomCoordinates(id, 0, 0, 0)
  end
  if neu then
    setRoomName(id, "Hier gibt es keine Karte. Neu hier? "
                    .. "'frag mupfelinchen nach park'")
  else
    setRoomName(id, "Hier gibt es keine Karte")
  end
  centerview(id)
end

function M.update()
  local info = gmcp.Room and gmcp.Room.Info
  if not info then
    return
  end
  -- Raum mit P_NOMAP: nicht kartieren und den letzten Raum vergessen,
  -- damit beim Verlassen keine falsche Verbindung entsteht
  if tonumber(info.nomap) == 1 or not info.num then
    local neu = tonumber(info.neu) == 1
    if neu then
      -- Neue Spieler: nur der Weg in den Park, einmal pro Sitzung
      if not M.parkHint then
        M.parkHint = true
        cecho("\n<yellow>[Efferdland] Neu hier? Mupfelinchen bringt dich in den "
              .. "Anfaengerpark: 'frag mupfelinchen nach park'\n")
      end
    elseif tonumber(info.kartiert) == 0 then
      -- noch nicht mit der EL_Karte kartiert: erst "kartiere" (oder
      -- "autokarte an") traegt den Raum ein, dann kommt Room.Info neu
      cecho("\n<grey>[Efferdland] Dieser Raum ist noch nicht kartiert. "
            .. "Mit 'kartiere' traegst du ihn ein.\n")
    elseif M.roomId then
      cecho("\n<grey>[Efferdland] Hier kann nicht kartiert werden.\n")
    end
    M.roomId, M.info = nil, nil
    M.showNowhere(neu)
    return
  end
  if not M.pending then
    M.loadPending()
  end
  local num = tonumber(info.num)
  local hash = tostring(num)
  local id = getRoomIDbyHash(hash)
  local prevId, prevInfo = M.roomId, M.info
  local via = cameVia(prevInfo, num)
  local viaId, viaOff
  if not via then
    viaId, viaOff = M.viaFrom(info)
  end

  if id == -1 then
    id = createRoomID()
    addRoom(id)
    setRoomIDbyHash(id, hash)
    local area = areaId(info.area)
    setRoomArea(id, area)

    local x, y, z = 0, 0, 0
    -- nur neben den Vorgaenger, wenn man ueber einen Ausgang kam (nicht
    -- nach Teleport oder Login)
    if via and prevId and roomExists(prevId) and getRoomArea(prevId) == area then
      local px, py, pz = getRoomCoordinates(prevId)
      local dx, dy, dz = 0, 0, 0
      if via then
        dx, dy, dz = M.offset(prevInfo, via)
        dx, dy, dz = dx or 0, dy or 0, dz or 0
      end
      x, y, z = findSpot(area, px, py, pz, dx, dy, dz)
    else
      x, y, z = newPartSpot(area, info, viaId, viaOff)
    end
    setRoomCoordinates(id, x, y, z)
  elseif via and prevId and roomExists(prevId)
         and getRoomArea(prevId) == getRoomArea(id) then
    M.join(prevId, prevInfo, via, id)
    -- Raum aus aelterer Version auf falscher Etage (Wege "...unten"/
    -- "...oben" zaehlten als Etagenwechsel): bei jedem waagerechten
    -- Schritt auf die Etage des Vorgaengers holen
    local short = M.short(via)
    if short and short ~= "up" and short ~= "down" then
      local px, py, pz = getRoomCoordinates(prevId)
      local x, y, z = getRoomCoordinates(id)
      if z ~= pz and free(getRoomArea(id), x, y, pz) then
        setRoomCoordinates(id, x, y, pz)
      end
    end
  end
  setRoomName(id, info.name or "")
  M.symbol(id, info.symbol)
  M.prune(id, info.exits)

  -- eigene Ausgaenge verbinden oder als Stummel merken
  for dir, dest in pairs(info.exits or {}) do
    M.saveOffset(id, info, dir)
    dest = tonumber(dest) or 0
    local target = dest ~= 0 and getRoomIDbyHash(tostring(dest)) or -1
    if target ~= -1 then
      M.link(id, dir, target)
    else
      M.remember(id, dir, dest)
    end
  end

  -- Ausgaenge anderer Raeume, die hierher fuehren
  local waiting = M.pending[hash]
  if waiting then
    for _, w in ipairs(waiting) do
      if roomExists(w.from) then
        M.link(w.from, w.dir, id)
      end
    end
    M.pending[hash] = nil
  end

  -- Ausgang mit unbekanntem Ziel (z.B. Tuer mit Funktion), durch den man
  -- gerade gekommen ist
  if prevId and via and prevId ~= id and roomExists(prevId)
     and tonumber(prevInfo.exits[via]) == 0 then
    M.link(prevId, via, id)
  end

  -- ueber einen Befehl gekommen, der kein Ausgang ist
  if viaId and viaId ~= id then
    M.learnVia(viaId, id, info.via, viaOff)
  end

  -- Lage der Insel, wenn der Raum eine angibt
  M.anchor(id, info.pos)

  -- diesen Raum und seine Nachbarn zurechtruecken
  local around = { id }
  for _, n in ipairs(neighbours(id)) do
    around[#around + 1] = n.to
  end
  M.tidy(around)

  M.savePending()
  M.roomId, M.info = id, info
  centerview(id)
end

EL.on("gmcp.Room.Info", M.update)

-- EL.karte.frei: frei kartierte Raeume um den Startpunkt (nach dem Login).
-- Fehlende Raeume werden vom Startraum aus ueber die Richtungen der
-- Ausgaenge angelegt; den Namen bekommen sie beim ersten Betreten.
-- Vorhandene Raeume bleiben, wo sie sind.
function M.karteFrei()
  local data = gmcp.EL and gmcp.EL.karte and gmcp.EL.karte.frei
  if not (data and data.rooms and data.start) then
    return
  end
  local byNum = {}
  for _, r in ipairs(data.rooms) do
    byNum[tonumber(r.num)] = r
  end
  local start = tonumber(data.start)
  local startInfo = byNum[start]
  if not startInfo then
    return
  end
  local function ensure(r, x, y, z)
    local hash = tostring(tonumber(r.num))
    local id = getRoomIDbyHash(hash)
    if id ~= -1 then
      return id, false
    end
    id = createRoomID()
    addRoom(id)
    setRoomIDbyHash(id, hash)
    local area = areaId(r.area)
    setRoomArea(id, area)
    if not x then
      x, y, z = newPartSpot(area, r)
    end
    setRoomCoordinates(id, x, y, z)
    setRoomName(id, "(noch nicht besucht)")
    return id, true
  end

  -- Breitensuche vom Startraum, neue Raeume neben ihren Vorgaenger
  local ids = {}
  ids[start] = ensure(startInfo)
  local queue, seen = { start }, { [start] = true }
  while #queue > 0 do
    local num = table.remove(queue, 1)
    local r, id = byNum[num], ids[num]
    for dir, dest in pairs(r.exits or {}) do
      dest = tonumber(dest)
      local nr = byNum[dest]
      if nr and not seen[dest] then
        seen[dest] = true
        local area = areaId(nr.area)
        local x, y, z
        if getRoomArea(id) == area then
          local px, py, pz = getRoomCoordinates(id)
          local dx, dy, dz = M.offset(r, dir)
          if dx then
            x, y, z = findSpot(area, px, py, pz, dx, dy, dz)
          end
        end
        ids[dest] = ensure(nr, x, y, z)
        table.insert(queue, dest)
      end
    end
  end
  for num, r in pairs(byNum) do
    if ids[num] then
      M.symbol(ids[num], r.symbol)
    end
  end

  -- Ausgaenge eintragen (nur zwischen diesen Raeumen)
  for num, r in pairs(byNum) do
    local id = ids[num]
    if id then
      for dir, dest in pairs(r.exits or {}) do
        local target = ids[tonumber(dest)]
        if target then
          M.link(id, dir, target)
        end
      end
    end
  end
  if M.roomId and roomExists(M.roomId) then
    centerview(M.roomId)
  end
end

EL.on("gmcp.EL.karte.frei", M.karteFrei)

EL.on("sysDataSendRequest", function(_, cmd)
  M.lastCmd = cmd and cmd:lower():match("^%s*(.-)%s*$")
end)

-- Speedwalk aus der Karte: Mudlet-Richtungen in Spielbefehle uebersetzen
-- Modusbefehle des MUDs (EL.modus brief: 0 lang, 1 kurz, 2 ultrakurz)
M.briefCmd = { [0] = "lang", [1] = "kurz", [2] = "ultrakurz" }

-- Beide Bestaetigungen "Du bist nun im ...modus." beim Speedwalk
-- ausblenden (ein Trigger, der nach zwei Zeilen verfaellt)
local function gagModus()
  tempRegexTrigger('^Du bist nun im "(Lang|Kurz|Ultrakurz)"modus\\.$',
                   function() deleteLine() end, 2)
end

-- Speedwalk: vorher in den Kurzmodus (schont das MUD), danach den
-- vorherigen Modus wiederherstellen und den Zielraum zeigen
function doSpeedWalk()
  local from = getPlayerRoom()
  local m = gmcp.EL and gmcp.EL.modus
  local brief = m and tonumber(m.brief)
  -- nur aus dem Langmodus umschalten (kurz/ultrakurz bleiben)
  local switch = brief == 0 and #speedWalkDir > 1
  if switch then
    gagModus()
    send("kurz", false)
  end
  for i, dir in ipairs(speedWalkDir) do
    local cmd = from and getRoomUserData(from, "cmd_" .. dir)
    if not cmd or cmd == "" then
      cmd = M.cmds[dir] or dir
    end
    send(cmd, false)
    from = tonumber(speedWalkPath[i])
  end
  if switch then
    send(M.briefCmd[brief] or "lang", false)
    -- Zielraum im gewohnten Modus zeigen
    send("schau", false)
  end
end
