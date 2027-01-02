local fenster, handlers, timers, gespeichert = {}, {}, {}, {}
local stored, befehle, gmcp = {}, {}, {}

-- Nachrichten bleiben Lua-Tabellen, damit der Test sie direkt lesen kann
json = { encode = function(value) return value end }

function createWidget(config)
  fenster[config.name] = { config = config, post = {} }
  return config.name
end

function registerWidgetEvent(id, event, callback)
  assert(event == "luamsg")
  fenster[id].sag = function(name, data)
    callback({ event = name, data = data })
  end
end

function setWidgetProperty(id, name, value)
  fenster[id][name] = value
end

function sendWidgetMessage(id, nachricht)
  table.insert(fenster[id].post, nachricht)
end

function onGMCPUpdate(name, callback) handlers[name] = callback end
function getGMCPData(name) return stored[name] end
function addTimer(ms, callback, again)
  timers[#timers + 1] = { ms = ms, callback = callback, again = again }
end
function saveTable(name, data) gespeichert[name] = data end
function loadTable(name) return gespeichert[name] end
function sendDirect(text) befehle[#befehle + 1] = text end
function sendGMCP(text) gmcp[#gmcp + 1] = text end

local function letzte(name)
  return fenster[name].post[#fenster[name].post]
end

stored["Char.Vitals"] = { hp = "45", maxhp = "90", sp = 3, maxsp = 10 }
dofile("mudforge/efferdland.lua")
init()
assert(#fenster.status.post == 0)   -- vor "ready" geht nichts hinaus
for _, name in ipairs({ "status", "knoepfe", "ebenen" }) do
  fenster[name].sag("ready")
end

-- Statuszeile
assert(letzte("status").hp == 45 and letzte("status").maxhp == 90)
handlers["Char.Vitals"]({ Char = { Vitals = { hp = 8, poison = 2, maxpoison = 5 } } })
assert(letzte("status").hp == 8 and letzte("status").gift == 2)
handlers["EL.char.exp"]({ EL = { char = { exp = { ep = 80, bis = 100, stufe = 4 } } } })
assert(letzte("status").stufe == "Stufe 4")
assert(letzte("status").lang == "EP 80, noch 20 bis Stufe 5")
handlers["EL.char.exp"]({ ep = 110, bis = 100, stufe = 4, aufstieg = 5 })
assert(letzte("status").lang == "EP 110, Aufstieg bis Stufe 5 möglich")
handlers["EL.char.exp"]({ ep = 110, stufe = 4, max = 1 })
assert(letzte("status").lang == "EP 110, höchste Stufe")

-- Knopfleiste
assert(#letzte("knoepfe").knoepfe == 10)
fenster.knoepfe.sag("knopf", { art = "normal", nr = 1 })
assert(befehle[#befehle] == "info")
timers[#timers].callback()
assert(gmcp[#gmcp] == "EL.eingabe")
handlers["EL.eingabe"]({ art = "editor", abbruch = "~q", fertig = "**" })
assert(letzte("knoepfe").art == "editor")
fenster.knoepfe.sag("knopf", { art = "normal", nr = 1 })
assert(#befehle == 1)               -- veralteter Klick
fenster.knoepfe.sag("knopf", { art = "editor", nr = 2 })
assert(#befehle == 1 and letzte("knoepfe").art == "verwerfen")
handlers["EL.eingabe"]({ art = "editor", abbruch = "~q", fertig = "**" })
assert(letzte("knoepfe").art == "verwerfen")
fenster.knoepfe.sag("knopf", { art = "verwerfen", nr = 1 })
assert(befehle[#befehle] == "~q")
handlers["EL.eingabe"]({ art = "normal" })
assert(letzte("knoepfe").art == "normal")

-- Ebenen
local chat = handlers["Comm.Channel.Text"]
chat({ channel = "allgemein", name = "Allgemein", talker = "Ada",
       text = "Original", message = "Hallo", zeit = 1 })
assert(letzte("ebenen").zeile.text == "Hallo")
assert(letzte("ebenen").zeile.kopf:find("[Allgemein:Ada]", 1, true))
fenster.ebenen.sag("ebene", { ebene = "allgemein", text = "Hallo" })
assert(befehle[#befehle] == "-allgemein Hallo")
fenster.ebenen.sag("ebene", { ebene = "allgemein", text = ":lacht" })
assert(befehle[#befehle] == "-allgemein:lacht")
fenster.ebenen.sag("schrift", { schritt = 1 })
assert(gespeichert.einstellungen.schrift == 15)
for i = 1, 301 do
  chat({ channel = "gilde", text = "Meldung " .. i })
end
fenster.ebenen.sag("ready")
assert(#letzte("ebenen").zeilen == 300)

onDisconnect()
assert(letzte("status").da == false)
onConnect()
assert(letzte("ebenen").zeilen == nil)
print("MudForge-Tests erfolgreich")
