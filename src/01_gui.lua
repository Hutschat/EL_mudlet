-- Oberflaeche: rechte Spalte mit einer Zeile Balken, einer Knopfzeile,
-- Karte und Ebenen-Fenster. Karte und Ebenen lassen sich tauschen und
-- einzeln in ein eigenes Fenster abkoppeln.

EL.gui = EL.gui or {}
local G = EL.gui

G.width = 0.32   -- Anteil der rechten Spalte am Fenster
-- Bei jeder Aenderung am Aufbau hochzaehlen: EL bleibt beim Paket-Update
-- erhalten, sonst wuerde nur die alte Oberflaeche wieder eingeblendet.
G.layout = 4

function G.resize()
  if G.right and not G.hidden then
    local w = getMainWindowSize()
    setBorderRight(math.floor(w * G.width))
  end
end

local function gauge(name, parent, r, g, b)
  local gg = Geyser.Gauge:new({ name = "EL." .. name }, parent)
  gg.front:setStyleSheet(string.format(
    "background-color: rgb(%d,%d,%d); border-radius: 3px; margin: 1px;", r, g, b))
  gg.back:setStyleSheet(string.format(
    "background-color: rgb(%d,%d,%d); border-radius: 3px; margin: 1px;",
    math.floor(r / 4), math.floor(g / 4), math.floor(b / 4)))
  gg.text:setStyleSheet("color: white; font-weight: bold;")
  return gg
end

-- Legende der Raumbuchstaben unter der Karte (Farben wie EL.map.symColors)
local function legendText()
  local items = {
    { "k", "Kneipe" }, { "l", "Laden" }, { "p", "Post" },
    { "g", "Gilde" }, { "h", "Haus" }, { "a", "Transporter" },
  }
  local parts = {}
  for _, it in ipairs(items) do
    local c = EL.map and EL.map.symColors and EL.map.symColors[it[1]]
    local bg = c and string.format("rgb(%d,%d,%d)", c[2], c[3], c[4]) or "grey"
    parts[#parts + 1] = string.format(
      "<span style='background-color:%s; color:black;'>&nbsp;%s&nbsp;</span> %s",
      bg, it[1], it[2])
  end
  return "<center>" .. table.concat(parts, "&nbsp; ")
         .. "&nbsp; Gross: Sehertor</center>"
end

-- Anordnung, liegt im Mudlet-Profil und uebersteht so auch Paket-Updates:
-- tausch = Ebenen oben, karte/ebenen = in eigenem Fenster
local function stateFile()
  return getMudletHomeDir() .. "/efferdland_fenster.lua"
end

local function loadState()
  local t = {}
  if io.exists(stateFile()) then
    pcall(table.load, stateFile(), t)
  end
  G.state = {
    tausch = t.tausch == true,
    karte  = t.karte == true,
    ebenen = t.ebenen == true,
  }
end

local function saveState()
  pcall(table.save, stateFile(), G.state)
end

-- Unter Balken und Knopfzeile bleiben 93% der Spalte fuer Karte und Ebenen.
local TOP, FULL = 7, 93
local PANES = {
  karte  = { box = "mapBox",  title = "Karte",  share = 57, x = 80,  y = 80 },
  ebenen = { box = "chatBox", title = "Ebenen", share = 36, x = 140, y = 140 },
}

local function place(pane, parent, y, height)
  local box = G[pane.box]
  if box.container ~= parent then
    box:changeContainer(parent)
  end
  box:move(0, y .. "%")
  box:resize("100%", height .. "%")
end

local function floatPane(key)
  local pane = PANES[key]
  G.win = G.win or {}
  if not G.win[key] then
    -- ohne restoreLayout: sonst dockt Mudlet das Fenster rechts an
    G.win[key] = Geyser.UserWindow:new({
      name = "EL.fenster." .. key, titleText = "Efferdland: " .. pane.title,
      x = pane.x, y = pane.y, width = 500, height = 450,
      dockPosition = "floating",
    })
  end
  local win = G.win[key]
  win:show()
  if G[pane.box].container ~= win then
    -- frisch abgekoppelt: immer frei schwebend an der Startposition
    win:setDockPosition("floating")
    win:move(pane.x, pane.y)
    win:resize(500, 450)
  end
  place(pane, win, 0, 100)
end

local function updateButtons()
  local both = not (G.state.karte or G.state.ebenen)
  G.btnSwap:setStyleSheet(both and G.styleBtn or G.styleBtnOff)
  G.btnSwap:echo("<center>Tauschen</center>")
  for key, btn in pairs({ karte = G.btnMap, ebenen = G.btnChat }) do
    btn:setStyleSheet(G.styleBtn)
    btn:echo("<center>" .. PANES[key].title
             .. (G.state[key] and " zurueckholen" or " abkoppeln") .. "</center>")
  end
end

-- Karte und Ebenen nach G.state anordnen
function G.arrange()
  local st = G.state
  for key in pairs(PANES) do
    if st[key] then
      local ok, err = pcall(floatPane, key)
      if not ok then
        st[key] = false
        cecho("\n<red>[Efferdland] Eigenes Fenster nicht moeglich: "
              .. tostring(err) .. "\n")
      end
    end
  end
  local y = TOP
  for _, key in ipairs(st.tausch and { "ebenen", "karte" } or { "karte", "ebenen" }) do
    if not st[key] then
      local other = key == "karte" and "ebenen" or "karte"
      local height = st[other] and FULL or PANES[key].share
      place(PANES[key], G.right, y, height)
      y = y + height
      if G.win and G.win[key] then
        G.win[key]:hide()
      end
    end
  end
  -- nach dem Umhaengen nur den aktiven Reiter zeigen
  if EL.chat and EL.chat.tabs then
    EL.chat.switch(EL.chat.active)
  end
  updateButtons()
end

function G.swap()
  if G.state.karte or G.state.ebenen then
    return   -- nur eins von beiden in der Spalte, nichts zu tauschen
  end
  G.state.tausch = not G.state.tausch
  G.arrange()
  saveState()
end

function G.toggleFloat(key)
  G.state[key] = not G.state[key]
  G.arrange()
  saveState()
end

G.styleBtn    = "background-color: rgb(70,70,110); color: white; border: 1px solid grey; font-size: 8pt;"
G.styleBtnOff = "background-color: rgb(30,30,40); color: grey; border: 1px solid grey; font-size: 8pt;"

local function button(name, callback)
  local b = Geyser.Label:new({ name = "EL.knopf." .. name }, G.buttons)
  b:setClickCallback(callback)
  return b
end

function G.build()
  if G.right and G.builtLayout == G.layout then
    if G.legend then
      G.legend:echo(legendText())
    end
    G.right:show()
    G.hidden = false
    G.arrange()
    G.resize()
    return
  end
  if G.right then
    -- Oberflaeche aus einer aelteren Paketversion: ausblenden und neu bauen
    G.right:hide()
  end
  loadState()
  G.builtLayout = G.layout
  local pct = math.floor(G.width * 100) .. "%"
  local sfx = "." .. G.layout

  G.right = Geyser.Container:new({
    name = "EL.right" .. sfx, x = "-" .. pct, y = 0, width = pct, height = "100%",
  })
  -- LP, MP und Gift nebeneinander in einer Zeile
  G.vitals = Geyser.HBox:new({
    name = "EL.vitalsbar" .. sfx, x = 0, y = 0, width = "100%", height = "4%",
  }, G.right)
  G.hp   = gauge("hp" .. sfx,   G.vitals, 190, 30, 30)
  G.sp   = gauge("sp" .. sfx,   G.vitals, 40, 80, 200)
  G.gift = gauge("gift" .. sfx, G.vitals, 40, 150, 40)

  G.buttons = Geyser.HBox:new({
    name = "EL.knoepfe" .. sfx, x = 0, y = "4%", width = "100%", height = "3%",
  }, G.right)
  G.btnSwap = button("tausch" .. sfx, function() G.swap() end)
  G.btnMap  = button("karte" .. sfx, function() G.toggleFloat("karte") end)
  G.btnChat = button("ebenen" .. sfx, function() G.toggleFloat("ebenen") end)

  -- Karte und Legende stecken in einem Behaelter und wandern zusammen
  G.mapBox = Geyser.Container:new({
    name = "EL.mapbox" .. sfx, x = 0, y = "7%", width = "100%", height = "57%",
  }, G.right)
  G.mapper = Geyser.Mapper:new({
    name = "EL.mapper", x = 0, y = 0, width = "100%", height = "93%",
  }, G.mapBox)

  G.legend = Geyser.Label:new({
    name = "EL.legende" .. sfx, x = 0, y = "93%", width = "100%", height = "7%",
  }, G.mapBox)
  G.legend:setStyleSheet("background-color: rgb(20,20,20); color: white; font-size: 8pt;")
  G.legend:echo(legendText())

  G.chatBox = Geyser.Container:new({
    name = "EL.chatbox" .. sfx, x = 0, y = "64%", width = "100%", height = "36%",
  }, G.right)

  G.hidden = false
  G.resize()
  G.vitalsUpdate()
  if EL.chat and EL.chat.build then
    EL.chat.build(G.chatBox)
  end
  G.arrange()
end

function G.remove()
  if G.right then
    G.right:hide()
  end
  for _, w in pairs(G.win or {}) do
    w:hide()
  end
  G.hidden = true
  setBorderRight(0)
end

local function setGauge(gg, label, cur, max)
  cur = tonumber(cur) or 0
  max = tonumber(max) or 0
  local shown = math.max(math.min(cur, max), 0)
  gg:setValue(shown, math.max(max, 1),
    string.format("<center>%s: %d / %d</center>", label, cur, max))
end

function G.vitalsUpdate()
  local v = gmcp.Char and gmcp.Char.Vitals
  if not (G.hp and v) then
    return
  end
  setGauge(G.hp,   "LP",   v.hp,     v.maxhp)
  setGauge(G.sp,   "MP",   v.sp,     v.maxsp)
  setGauge(G.gift, "Gift", v.poison, v.maxpoison)
end

EL.on("gmcp.Char.Vitals", G.vitalsUpdate)
EL.on("sysWindowResizeEvent", G.resize)
