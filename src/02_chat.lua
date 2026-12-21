-- Ebenen-Fenster mit Reitern. Gefuellt ueber Comm.Channel.Text.
-- Reiter "Alle" zeigt alles, fuer jede Ebene entsteht beim ersten
-- Text ein eigener Reiter.

EL.chat = EL.chat or {}
local C = EL.chat

C.styleOn  = "background-color: rgb(70,70,110); color: white; border: 1px solid grey;"
C.styleOff = "background-color: rgb(30,30,40); color: silver; border: 1px solid grey;"

function C.build(parent)
  if C.bar then
    return
  end
  C.tabs, C.order, C.active = {}, {}, "Alle"
  C.box = Geyser.VBox:new({
    name = "EL.chat.box", x = 0, y = 0, width = "100%", height = "100%",
  }, parent)
  C.bar = Geyser.HBox:new({
    name = "EL.chat.bar", height = 24, v_policy = Geyser.Fixed,
  }, C.box)
  C.area = Geyser.Container:new({ name = "EL.chat.area" }, C.box)
  C.addTab("Alle")
end

function C.addTab(name)
  if C.tabs[name] then
    return C.tabs[name]
  end
  local tab = {}
  tab.label = Geyser.Label:new({
    name = "EL.chat.tab." .. name,
    message = "<center>" .. name .. "</center>",
  }, C.bar)
  tab.label:setClickCallback(function() C.switch(name) end)
  tab.console = Geyser.MiniConsole:new({
    name = "EL.chat.con." .. name,
    x = 0, y = 0, width = "100%", height = "100%",
    autoWrap = true, color = "black", fontSize = 10,
  }, C.area)
  C.tabs[name] = tab
  C.order[#C.order + 1] = name
  C.switch(C.active)
  return tab
end

function C.switch(name)
  if not C.tabs[name] then
    return
  end
  C.active = name
  for n, tab in pairs(C.tabs) do
    if n == name then
      tab.console:show()
      tab.label:setStyleSheet(C.styleOn)
    else
      tab.console:hide()
      tab.label:setStyleSheet(C.styleOff)
    end
  end
end

function C.receive()
  local m = gmcp.Comm and gmcp.Comm.Channel and gmcp.Comm.Channel.Text
  if not (C.tabs and m and m.text) then
    return
  end
  local text = m.text
  if text:sub(-1) ~= "\n" then
    text = text .. "\n"
  end
  local channel = m.channel or "?"
  C.tabs["Alle"].console:echo(text)
  C.addTab(channel).console:echo(text)
end

EL.on("gmcp.Comm.Channel.Text", C.receive)
