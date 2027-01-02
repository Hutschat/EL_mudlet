plugin = {
  id = "efferdland",
  name = "Efferdland",
  version = "1.1.0",
  description = "Status, Knopfleiste und Ebenen für Efferdland",
}

-- Aufbau der drei Fenster, build.py setzt hier seite.html ein
local SEITE = "@SEITE@"

local MAX_ZEILEN = 300
local vitals, exp, zeilen = nil, nil, {}
local eingabe = nil        -- letzte Antwort auf EL.eingabe
local leiste = "normal"
local schrift = 14
local fenster = {}

-- Manche GMCP-Daten kommen mit den Namen davor an: { Char = { Vitals = ... } }
local function auspacken(data, pfad)
  if type(data) ~= "table" then
    return nil
  end
  for start = 1, #pfad do
    local teil = data
    for i = start, #pfad do
      local naechster
      for key, value in pairs(teil) do
        if type(key) == "string" and key:lower() == pfad[i]:lower() then
          naechster = value
          break
        end
      end
      if type(naechster) ~= "table" then
        break
      end
      teil = naechster
      if i == #pfad then
        return teil
      end
    end
  end
  return data
end

local function zahl(value)
  return tonumber(value) or 0
end

-- ---- Fenster -------------------------------------------------------------

-- Was vor "ready" gesendet wird, geht verloren. Danach zeichnet f.alles().
local function an(name, nachricht)
  local f = fenster[name]
  if f and f.bereit then
    sendWidgetMessage(f.id, json.encode(nachricht))
  end
end

local function oeffnen(name, titel, x, y, breite, hoehe, leistenform)
  local f = fenster[name]
  f.id = createWidget({
    type = "html", name = name, title = titel,
    position = { x = x, y = y }, size = { width = breite, height = hoehe },
    minHeight = leistenform and 36 or nil,
    appearance = leistenform
      and { showTitleBar = false, autoHideSettingsCog = true } or nil,
  })
  registerWidgetEvent(f.id, "luamsg", function(nachricht)
    local data = type(nachricht.data) == "table" and nachricht.data or {}
    if nachricht.event == "ready" then
      f.bereit = true
      f.alles()
    elseif f.hoere then
      f.hoere(nachricht.event, data)
    end
  end)
  setWidgetProperty(f.id, "content", (SEITE:gsub("@ART@", name)))
end

-- Geht am Alias-System von MudForge vorbei, wenn es das gibt
local function schicke(text)
  (sendDirect or send)(text)
end

-- ---- Statuszeile ---------------------------------------------------------

-- Texte wie in der Statuszeile des Mudlet-Pakets
local function epTexte()
  if not exp then
    return nil
  end
  local ep, bis, stufe = zahl(exp.ep), zahl(exp.bis), zahl(exp.stufe)
  local kurz = string.format("EP %.0f", ep)
  local kopf = string.format("Stufe %.0f", stufe)
  if zahl(exp.max) == 1 then
    return kopf, kurz .. ", höchste Stufe", kurz
  elseif bis > ep then
    kurz = kurz .. string.format(", noch %.0f", bis - ep)
    return kopf, kurz .. string.format(" bis Stufe %.0f", stufe + 1), kurz
  elseif zahl(exp.aufstieg) > 0 then
    local ziel = zahl(exp.aufstieg)
    return kopf, kurz .. string.format(", Aufstieg bis Stufe %.0f möglich", ziel),
           kurz .. string.format(", bis Stufe %.0f", ziel)
  end
  return kopf, kurz .. ", Punkte reichen", kurz
end

local function zeigeStatus()
  local v = vitals or {}
  local stufe, lang, kurz = epTexte()
  an("status", {
    t = "status", da = vitals ~= nil,
    hp = zahl(v.hp), maxhp = zahl(v.maxhp),
    sp = zahl(v.sp), maxsp = zahl(v.maxsp),
    gift = zahl(v.poison), maxgift = zahl(v.maxpoison),
    ep = exp ~= nil, stufe = stufe, lang = lang, kurz = kurz,
  })
end

fenster.status = { alles = zeigeStatus }

-- ---- Knopfleiste ---------------------------------------------------------

local wechsle, frage

local function abbrechen()
  schicke(eingabe and eingabe.abbruch or "q")
end

-- Beschriftung, kurze Beschriftung, Befehl oder Funktion. Beim Blättern und
-- im Editor stehen nur die passenden Knöpfe da.
local LEISTEN = {
  normal = {
    { "Info",         "Info",     "info" },
    { "Schau",        "Schau",    "schau" },
    { "Ausgänge",     "Ausg.",    "ausgaenge" },
    { "Inventar",     "Inv.",     "inv" },
    { "Wer ist da?",  "Wer?",     "kwer" },
    { "Neue Artikel", "Artikel",  "nn" },
    { "Was nun?",     "Was nun?", "wasnun" },
    { "Hilfe",        "Hilfe",    "hilfe" },
    { "Weiter",       "Weiter",   "" },
    { "Abbrechen",    "Abbruch",  abbrechen },
  },
  more = {
    { "Weiter",    "Weiter",  "" },
    { "Abbrechen", "Abbruch", abbrechen },
  },
  editor = {
    { "Text abschicken", "Abschicken",
      function() schicke(eingabe and eingabe.fertig or "**") end },
    { "Text verwerfen", "Verwerfen", function() wechsle("verwerfen") end },
  },
  -- Rückfrage, denn der Text ist danach weg
  verwerfen = {
    { "Wirklich verwerfen", "Verwerfen!", abbrechen },
    { "Weiterschreiben", "Weiter", function() wechsle("editor") end },
  },
}

local function zeigeKnoepfe()
  local knoepfe = {}
  for i, k in ipairs(LEISTEN[leiste]) do
    knoepfe[i] = { lang = k[1], kurz = k[2] }
  end
  an("knoepfe", { t = "knoepfe", art = leiste, knoepfe = knoepfe })
end

function wechsle(art)
  if art ~= leiste then
    leiste = art
    zeigeKnoepfe()
  end
end

-- Worauf wartet das Spiel gerade? Die Antwort kommt als EL.eingabe.
function frage()
  if vitals and sendGMCP then
    sendGMCP("EL.eingabe")
  end
end

fenster.knoepfe = {
  alles = zeigeKnoepfe,
  hoere = function(event, data)
    -- Ein Klick auf eine Leiste, die schon gewechselt hat, zählt nicht
    local k = event == "knopf" and data.art == leiste
              and LEISTEN[leiste][tonumber(data.nr)]
    if not k then
      return
    end
    if type(k[3]) == "function" then
      k[3]()
    else
      schicke(k[3])
    end
    addTimer(300, frage, false)
  end,
}

local function neueEingabe(data)
  data = auspacken(data, { "EL", "eingabe" })
  if not data then
    return
  end
  eingabe = data
  if data.art == "editor" and leiste == "verwerfen" then
    return   -- Rückfrage stehen lassen
  end
  wechsle((data.art == "more" or data.art == "editor") and data.art or "normal")
end

-- ---- Ebenen --------------------------------------------------------------

local function zeigeSchrift()
  an("ebenen", { t = "schrift", px = schrift })
end

local function zeigeEbenen()
  zeigeSchrift()
  an("ebenen", { t = "alles", zeilen = #zeilen > 0 and zeilen or nil })
end

fenster.ebenen = {
  alles = zeigeEbenen,
  hoere = function(event, data)
    if event == "schrift" then
      schrift = math.max(8, math.min(30, schrift + zahl(data.schritt)))
      saveTable("einstellungen", { schrift = schrift })
      zeigeSchrift()
    elseif event == "ebene" then
      local text = tostring(data.text or ""):gsub("%c+", " ")
      -- Emotes hängen direkt am Namen der Ebene ("-allgemein:lacht")
      if text:sub(1, 1) ~= "-" then
        text = "-" .. tostring(data.ebene)
               .. (text:find("^[:;]") and "" or " ") .. text
      end
      schicke(text)
    end
  end,
}

local function neueMeldung(data)
  data = auspacken(data, { "Comm", "Channel", "Text" })
  if not data or type(data.text) ~= "string" then
    return
  end
  local ebene = type(data.channel) == "string" and data.channel or "?"
  local name = type(data.name) == "string" and data.name or ebene
  local wer = type(data.talker) == "string" and data.talker or ""
  local zeile = { ebene = ebene }
  if type(data.message) == "string" then
    local wann = os.date("%d.%m.%Y %H:%M", tonumber(data.zeit) or os.time())
    if zahl(data.emote) == 1 then
      zeile.kopf = "[" .. name .. "] " .. wann
      zeile.text = wer .. " " .. data.message
    else
      zeile.kopf = "[" .. name .. ":" .. wer .. "] " .. wann
      zeile.text = data.message
    end
  else
    zeile.text = data.text
  end
  zeile.text = zeile.text:gsub("%s+$", "")
  zeilen[#zeilen + 1] = zeile
  if #zeilen > MAX_ZEILEN then
    table.remove(zeilen, 1)
  end
  an("ebenen", { t = "zeile", zeile = zeile })
end

-- ---- Start ---------------------------------------------------------------

local function neueWerte(data)
  data = auspacken(data, { "Char", "Vitals" })
  if data then
    vitals = data
    zeigeStatus()
  end
end

local function neueErfahrung(data)
  data = auspacken(data, { "EL", "char", "exp" })
  if data then
    exp = data
    zeigeStatus()
  end
end

local function leeren()
  vitals, exp, eingabe = nil, nil, nil
  zeigeStatus()
  wechsle("normal")
end

function init()
  local gespeichert = loadTable("einstellungen")
  if type(gespeichert) == "table" then
    schrift = tonumber(gespeichert.schrift) or schrift
  end
  -- Plätze ohne die Anordnung aus dem Paket, etwa nach einem Zurücksetzen
  local g = getWindowSize and getWindowSize() or { width = 1280, height = 800 }
  local links = math.floor(g.width * 0.68)
  oeffnen("status", "Efferdland: Status", 0, 0, links, 46, true)
  oeffnen("knoepfe", "Efferdland: Knopfleiste", 0, math.max(g.height - 50, 0),
          links, 46, true)
  oeffnen("ebenen", "Efferdland: Ebenen", links + 4,
          math.floor(g.height * 0.6), math.max(g.width - links - 4, 280),
          math.floor(g.height * 0.37))

  onGMCPUpdate("Char.Vitals", neueWerte)
  onGMCPUpdate("EL.char.exp", neueErfahrung)
  onGMCPUpdate("EL.eingabe", neueEingabe)
  onGMCPUpdate("Comm.Channel.Text", neueMeldung)
  neueWerte(getGMCPData("Char.Vitals"))
  neueErfahrung(getGMCPData("EL.char.exp"))
  -- MudForge sagt dem Plugin nicht, wann etwas eingegeben wurde
  addTimer(2000, frage, true)
end

function onConnect()
  zeilen = {}
  leeren()
  zeigeEbenen()
end

function onDisconnect()
  leeren()
end
