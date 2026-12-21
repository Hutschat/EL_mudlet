-- Oberflaeche: rechte Spalte mit einer Zeile Balken, Karte und Ebenen-Fenster.

EL.gui = EL.gui or {}
local G = EL.gui

G.width = 0.32   -- Anteil der rechten Spalte am Fenster
-- Bei jeder Aenderung am Aufbau hochzaehlen: EL bleibt beim Paket-Update
-- erhalten, sonst wuerde nur die alte Oberflaeche wieder eingeblendet.
G.layout = 3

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

function G.build()
  if G.right and G.builtLayout == G.layout then
    if G.legend then
      G.legend:echo(legendText())
    end
    G.right:show()
    G.hidden = false
    G.resize()
    return
  end
  if G.right then
    -- Oberflaeche aus einer aelteren Paketversion: ausblenden und neu bauen
    G.right:hide()
  end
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

  G.mapper = Geyser.Mapper:new({
    name = "EL.mapper", x = 0, y = "4%", width = "100%", height = "54%",
  }, G.right)

  G.legend = Geyser.Label:new({
    name = "EL.legende" .. sfx, x = 0, y = "58%", width = "100%", height = "4%",
  }, G.right)
  G.legend:setStyleSheet("background-color: rgb(20,20,20); color: white; font-size: 8pt;")
  G.legend:echo(legendText())

  G.chatBox = Geyser.Container:new({
    name = "EL.chatbox" .. sfx, x = 0, y = "62%", width = "100%", height = "38%",
  }, G.right)

  G.hidden = false
  G.resize()
  G.vitalsUpdate()
  if EL.chat and EL.chat.build then
    EL.chat.build(G.chatBox)
  end
end

function G.remove()
  if G.right then
    G.right:hide()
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
