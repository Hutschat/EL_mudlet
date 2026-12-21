-- Oberflaeche: rechte Spalte mit einer Zeile Balken, Karte und Ebenen-Fenster.

EL.gui = EL.gui or {}
local G = EL.gui

G.width = 0.32   -- Anteil der rechten Spalte am Fenster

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

function G.build()
  if G.right then
    G.right:show()
    G.hidden = false
    G.resize()
    return
  end
  local pct = math.floor(G.width * 100) .. "%"

  G.right = Geyser.Container:new({
    name = "EL.right", x = "-" .. pct, y = 0, width = pct, height = "100%",
  })
  -- LP, MP und Gift nebeneinander in einer Zeile
  G.vitals = Geyser.HBox:new({
    name = "EL.vitalsbar", x = 0, y = 0, width = "100%", height = "4%",
  }, G.right)
  G.hp   = gauge("hp",   G.vitals, 190, 30, 30)
  G.sp   = gauge("sp",   G.vitals, 40, 80, 200)
  G.gift = gauge("gift", G.vitals, 40, 150, 40)

  G.mapper = Geyser.Mapper:new({
    name = "EL.mapper", x = 0, y = "4%", width = "100%", height = "58%",
  }, G.right)

  G.chatBox = Geyser.Container:new({
    name = "EL.chatbox", x = 0, y = "62%", width = "100%", height = "38%",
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
