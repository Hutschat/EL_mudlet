-- Efferdland für Blightmud
--
-- Balken für LP, MP, Gift und EP, die Karte aus dem Spiel, ein Feld für die
-- Ebenen und Knöpfe auf F1 bis F12. Vorbild ist der TinTin++-Webclient.
--
-- Start:  blightmud --script efferdland.lua
--
-- Kopfzeilen und Tabs gibt es nur in neueren Blightmud-Fassungen als 5.7.1.
-- Fehlen sie, stehen Balken, Ebenen und Tasten unten im Statusbereich, und
-- F11 und F12 schreiben Karte und Ebenen in den Text.

local HOST = "efferdland.de"
local PORT = 31416

local function vorhanden(name)
  local ok, wert = pcall(function() return blight[name] end)
  return ok and wert ~= nil
end

local VORLESEN = blight.is_reader_mode()
local KOPF = not VORLESEN and vorhanden("add_top_row") and vorhanden("create_tab")

-- Farben (256 Farben, die kann fast jedes Terminal)
local function fg(n) return "\27[38;5;" .. n .. "m" end
local function bg(n) return "\27[48;5;" .. n .. "m" end

local AUS = "\27[0m"
local TEXT, GOLD, RAHMEN, GRAU, WEISS = fg(252), fg(179), fg(239), fg(242), fg(231)
local GIFTIG = fg(113)
local LP, LP_WENIG, LP_LEER = bg(131), bg(160), bg(52)
local MP, MP_LEER = bg(25), bg(17)
local GIFT, GIFT_LEER = bg(64), bg(235)
local LEER = bg(235)

local KARTE_BREIT = 39
local KARTE_MAX = 19
local EBENEN_MAX = 60

local werte, erf, eingabe
local karte = { an = 0, zeilen = {} }
local karte_da = false
local karte_an = true
local ebenen = {}
local letzter_kopf
local plan = { karte = 0, ebenen = 0 }
local zeichnen

-- --- Text messen und schneiden ---------------------------------------------

local function zahl(x) return math.tointeger(tonumber(x) or 0) or 0 end

local function sauber(s)
  s = tostring(s or "")
  if not utf8.len(s) then
    s = s:gsub("[\128-\255]", "?")
  end
  return s
end

-- Spalten, die ein Zeichen belegt (Emojis aus Discord sind doppelt breit)
local function spalten(c)
  if c == 0x200D or c == 0xFE0F or (c >= 0x300 and c <= 0x36F) then
    return 0
  end
  if (c >= 0x1100 and c <= 0x115F) or (c >= 0x2E80 and c <= 0xA4CF)
      or (c >= 0xAC00 and c <= 0xD7A3) or (c >= 0xFF00 and c <= 0xFF60)
      or (c >= 0x1F300 and c <= 0x1FAFF) then
    return 2
  end
  return 1
end

-- Kürzt auf höchstens n Spalten, Farbcodes zählen nicht mit. Liefert den
-- Text und seine Breite.
local function schneide(s, n)
  local teile, breite, pos = {}, 0, 1
  s = sauber(s)
  while pos <= #s do
    local code = s:match("^\27%[[%d;]*m", pos)
    if code then
      teile[#teile + 1] = code
      pos = pos + #code
    else
      local c = utf8.codepoint(s, pos)
      local laenge = #utf8.char(c)
      local b = spalten(c)
      if breite + b > n then
        break
      end
      if c >= 32 and c ~= 127 then
        teile[#teile + 1] = s:sub(pos, pos + laenge - 1)
        breite = breite + b
      end
      pos = pos + laenge
    end
  end
  return table.concat(teile), breite
end

local function breite_von(s)
  local _, b = schneide(s, math.huge)
  return b
end

local function fuelle(s, n)
  local text, b = schneide(s, n)
  return text .. (" "):rep(n - b)
end

-- Bricht an Leerzeichen um, zu lange Wörter werden geteilt
local function umbruch(s, n)
  local zeilen, zeile, b = {}, "", 0
  for wort in sauber(s):gmatch("%S+") do
    local w = breite_von(wort)
    if b > 0 and b + 1 + w <= n then
      zeile, b = zeile .. " " .. wort, b + 1 + w
    else
      if b > 0 then
        zeilen[#zeilen + 1] = zeile
      end
      while w > n do
        local stueck = schneide(wort, n)
        if stueck == "" then
          break
        end
        zeilen[#zeilen + 1] = stueck
        wort = wort:sub(#stueck + 1)
        w = breite_von(wort)
      end
      zeile, b = wort, w
    end
  end
  if b > 0 then
    zeilen[#zeilen + 1] = zeile
  end
  return zeilen
end

-- --- Balken ----------------------------------------------------------------

local function balken(ist, max, voll, leer, n)
  local text = ist .. "/" .. max
  local rand = math.max(0, (n - #text) // 2)
  text = fuelle((" "):rep(rand) .. text, n)
  local anteil = max > 0 and math.max(0, math.min(n, n * ist // max)) or 0
  if anteil == 0 and ist > 0 then
    anteil = 1
  end
  return WEISS .. voll .. text:sub(1, anteil) .. leer .. text:sub(anteil + 1) .. AUS
end

local function ep_text(lang)
  if not erf then
    return ""
  end
  local stufe, ep = zahl(erf.stufe), zahl(erf.ep)
  local rest = zahl(erf.bis) - ep
  local kopf = GOLD .. "Stufe " .. stufe .. TEXT .. ", EP " .. ep
  if zahl(erf.max) == 1 then
    return kopf .. (lang and ", höchste Stufe" or "")
  end
  if rest > 0 then
    return kopf .. ", noch " .. rest .. (lang and " bis Stufe " .. (stufe + 1) or "")
  end
  local ziel = zahl(erf.aufstieg)
  if ziel > 0 then
    return kopf .. (lang and ", Aufstieg bis Stufe " .. ziel .. " möglich"
                    or ", bis Stufe " .. ziel)
  end
  return kopf .. (lang and ", Punkte reichen" or "")
end

-- Die Zeile mit LP, MP, Gift und EP, höchstens n Spalten. AUS am Anfang,
-- weil Blightmud sonst führende Leerzeichen entfernt.
local function werte_zeile(n)
  if n < 72 then
    if not werte then
      return AUS .. GRAU .. schneide("LP, MP, Gift, EP", n) .. AUS
    end
    return AUS .. TEXT .. schneide(("LP %d/%d MP %d/%d Gift %d "):format(
      zahl(werte.hp), zahl(werte.maxhp), zahl(werte.sp), zahl(werte.maxsp),
      zahl(werte.poison)) .. ep_text(false), n) .. AUS
  end
  local lang = n >= 106
  local gross, klein = lang and 17 or 11, lang and 9 or 7
  local s
  if werte then
    local hp, maxhp, gift = zahl(werte.hp), zahl(werte.maxhp), zahl(werte.poison)
    s = TEXT .. "LP " .. balken(hp, maxhp, hp * 3 < maxhp and LP_WENIG or LP, LP_LEER, gross)
      .. TEXT .. "  MP " .. balken(zahl(werte.sp), zahl(werte.maxsp), MP, MP_LEER, gross)
      .. (gift > 0 and GIFTIG or TEXT) .. "  Gift "
      .. balken(gift, zahl(werte.maxpoison), GIFT, GIFT_LEER, klein)
      .. TEXT .. "  " .. ep_text(lang)
  else
    local function platz(k) return LEER .. (" "):rep(k) .. AUS .. GRAU end
    s = GRAU .. "LP " .. platz(gross) .. "  MP " .. platz(gross)
      .. "  Gift " .. platz(klein) .. "  Stufe und EP"
  end
  return AUS .. schneide(s, n) .. AUS
end

-- --- Ebenen ----------------------------------------------------------------

-- "168" vom MUD: 1 = hell, 2 = normal, danach die ANSI-Farbe
local function ebenen_farbe(code)
  local hell, farbe = tostring(code or ""):match("^([12])([0-7])")
  if not hell then
    return "\27[96m"
  end
  return "\27[" .. (hell == "1" and "9" or "3") .. farbe .. "m"
end

-- Die letzten n Zeilen des Feldes, oben immer die passende Überschrift
local function ebenen_zeilen(n, breite)
  local alle, kopf_zu = {}, {}
  local kopf, wer
  for _, e in ipairs(ebenen) do
    if e.kopf ~= kopf then
      kopf, wer = e.kopf, nil
      alle[#alle + 1] = e.farbe .. e.kopf .. AUS
      kopf_zu[#alle] = alle[#alle]
    end
    local ueberschrift = e.farbe .. e.kopf .. AUS
    local neu = e.wer ~= "" and e.wer ~= wer
    for i, z in ipairs(umbruch((neu and e.wer .. " " or "  ") .. e.text, breite - 2)) do
      if i == 1 and neu and z:sub(1, #e.wer) == e.wer then
        z = WEISS .. e.wer .. TEXT .. z:sub(#e.wer + 1)
      else
        z = TEXT .. "  " .. z
      end
      alle[#alle + 1] = z .. AUS
      kopf_zu[#alle] = ueberschrift
    end
    wer = e.wer
  end
  local zeilen = {}
  local start = math.max(1, #alle - n + 1)
  for i = start, #alle do
    zeilen[#zeilen + 1] = alle[i]
  end
  if start > 1 and n > 1 then
    zeilen[1] = kopf_zu[start]
  end
  return zeilen
end

-- --- Karte -----------------------------------------------------------------

-- Die Karte kommt mit Rahmen ("+---", "| ... |"). Der Rahmen fällt weg, und
-- bei wenig Platz bleibt nur der Ausschnitt um den Spieler.
local function karte_zeilen(n)
  local zeilen = {}
  local quelle = 0
  if tostring(karte.zeilen[1] or ""):find("^%+%-") then
    quelle = 1 + (KARTE_MAX - n) // 2
  end
  for i = 1, n do
    local z = tostring(karte.zeilen[i + quelle] or "")
    zeilen[i] = z:match("^| (.*) |%s*$") or z
  end
  return zeilen
end

-- --- Kopfzeilen (neuere Blightmud-Fassungen) -------------------------------

local WERTE_ZEILE = "host_status"
local gezeigt = {}

local function kopfzeile(name, text, sichtbar)
  local alt = gezeigt[name] or {}
  if alt.text == text and alt.sichtbar == sichtbar then
    return
  end
  gezeigt[name] = { text = text, sichtbar = sichtbar }
  blight.set_top_row(name, { body = text, bar_char = " ", visible = sichtbar })
end

local function kopf_anlegen()
  if settings.get("hide_topbar") or settings.get("tab_indicator_inline") then
    WERTE_ZEILE = "el_werte"
  end
  -- Nach einem Neuladen des Skripts sind die Zeilen und der Tab noch da
  if store.session_read("el_kopf") ~= "1" then
    store.session_write("el_kopf", "1")
    blight.add_top_row({ name = "el_werte", bar_char = " ", visible = false })
    blight.add_top_row({ name = "el_titel", bar_char = " ", visible = false })
    for i = 1, KARTE_MAX do
      blight.add_top_row({ name = "el_karte" .. i, bar_char = " ", visible = false })
    end
    blight.add_top_row({ name = "el_ende", bar_char = " ", visible = false })
    blight.create_tab("ebenen", { label = "Ebenen", shortcut = "F12",
                                  history_lines = 2000 })
  end
end

local function kopf_planen(breite, hoehe)
  plan = { karte = 0, ebenen = 0 }
  if not karte_an or (karte_da and zahl(karte.an) ~= 1) then
    return
  end
  if breite < KARTE_BREIT + 4 or hoehe < 24 then
    return
  end
  plan.karte = hoehe >= 42 and 19 or hoehe >= 30 and 11 or 7
  if breite >= KARTE_BREIT + 37 then
    plan.ebenen = breite - 4 - KARTE_BREIT - 3
  end
end

local function kopf_zeichnen(breite)
  local n = breite - 4
  kopfzeile(WERTE_ZEILE, werte_zeile(n), true)

  local da = plan.karte > 0
  local titel, ende = "", ""
  if da then
    if plan.ebenen > 0 then
      titel = "─ " .. GOLD .. "Karte " .. RAHMEN .. ("─"):rep(KARTE_BREIT - 7) .. "┬─ "
        .. GOLD .. "Ebenen " .. RAHMEN .. ("─"):rep(plan.ebenen - 8)
      ende = ("─"):rep(KARTE_BREIT + 1) .. "┴" .. ("─"):rep(plan.ebenen + 1)
    else
      titel = "─ " .. GOLD .. "Karte " .. RAHMEN .. ("─"):rep(n - 8)
      ende = ("─"):rep(n)
    end
  end
  kopfzeile("el_titel", AUS .. RAHMEN .. titel .. AUS, da)

  local links = da and karte_zeilen(plan.karte) or {}
  local rechts = plan.ebenen > 0 and ebenen_zeilen(plan.karte, plan.ebenen) or {}
  if da and not karte_da then
    links = {}
    links[plan.karte // 2 + 1] = GRAU .. "Sie erscheint nach dem Einloggen."
  end
  if plan.ebenen > 0 and #rechts == 0 then
    rechts[1] = GRAU .. "Hier erscheinen die Ebenen."
  end
  for i = 1, KARTE_MAX do
    local z = ""
    if i <= plan.karte then
      z = AUS .. fuelle(links[i] or "", KARTE_BREIT) .. AUS
      if plan.ebenen > 0 then
        z = z .. RAHMEN .. " │ " .. AUS .. schneide(rechts[i] or "", plan.ebenen) .. AUS
      end
    end
    kopfzeile("el_karte" .. i, z, i <= plan.karte)
  end
  kopfzeile("el_ende", AUS .. RAHMEN .. ende .. AUS, da)
end

-- --- Tastenleiste und Statusbereich ----------------------------------------

local function art()
  return eingabe and eingabe.art or "normal"
end

local function tasten_zeilen(n)
  local a = art()
  local tasten = {
    "F1 Info", "F2 Schau", "F3 Ausgänge", "F4 Inv", "F5 Kwer", "F6 NN",
    "F7 Wasnun", "F8 Hilfe",
    a == "editor" and "F9 Abschicken" or "F9 Weiter",
    a == "editor" and "F10 Verwerfen" or a ~= "normal" and "F10 Abbrechen" or "",
    "F11 Karte", "F12 Ebenen",
  }
  local zeilen, zeile, b = {}, "", 0
  for i, t in ipairs(tasten) do
    if t ~= "" then
      local w = breite_von(t)
      if b > 0 and b + 2 + w > n then
        zeilen[#zeilen + 1] = zeile .. AUS
        zeile, b = "", 0
      end
      local farbe = (i == 9 or i == 10) and a ~= "normal" and WEISS or TEXT
      zeile = zeile .. (b > 0 and "  " or "") .. t:gsub("^(F%d+) ", GOLD .. "%1 " .. farbe)
      b = b + (b > 0 and 2 or 0) + w
    end
  end
  zeilen[#zeilen + 1] = zeile .. AUS
  return zeilen
end

local status_alt = {}

local function status_zeichnen(breite, hoehe, immer)
  local n = breite - 4
  local tasten = tasten_zeilen(n)
  local zeilen = {}
  if KOPF then
    zeilen = { tasten[1], tasten[2] }
  else
    -- Höchstens fünf Zeilen: Balken, letzte Ebenen, Tasten
    local platz = hoehe >= 20 and 5 or 3
    local letzte = math.min(#tasten, 2)
    zeilen[1] = werte_zeile(n)
    local feld = platz - 1 - letzte
    local e = ebenen_zeilen(feld, n)
    for i = 1, feld do
      zeilen[#zeilen + 1] = e[i] or ""
    end
    for i = 1, letzte do
      zeilen[#zeilen + 1] = tasten[i]
    end
  end
  -- Nach einer Größenänderung kann Blightmud Zeilen weggenommen haben
  if immer or blight.status_height() ~= #zeilen then
    blight.status_height(#zeilen)
    status_alt = {}
  end
  for i, z in ipairs(zeilen) do
    if status_alt[i] ~= z then
      status_alt[i] = z
      blight.status_line(i - 1, z)
    end
  end
end

-- --- Fenstergröße ans MUD --------------------------------------------------

-- Blightmud zieht die Kopfzeilen nicht von der gemeldeten Höhe ab, dann
-- wären die Seiten beim Blättern im MUD zu lang.
local NAWS = 31
local naws_an = false
local naws_alt

local function groesse_melden(breite, hoehe, immer)
  if not KOPF or not naws_an then
    return
  end
  local kopf = 2 + (plan.karte > 0 and plan.karte + 2 or 0)
  local zeilen = math.max(5, hoehe - 2 - blight.status_height() - kopf)
  local neu = breite .. "x" .. zeilen
  if neu ~= naws_alt or immer then
    naws_alt = neu
    core.subneg_send(NAWS, { breite // 256, breite % 256, zeilen // 256, zeilen % 256 })
  end
end

zeichnen = function(immer)
  if VORLESEN then
    return
  end
  local breite, hoehe = blight.terminal_dimensions()
  if breite < 20 or hoehe < 10 then
    return
  end
  if KOPF then
    kopf_planen(breite, hoehe)
    kopf_zeichnen(breite)
  end
  status_zeichnen(breite, hoehe, immer)
  groesse_melden(breite, hoehe, immer)
end

-- --- Tasten ----------------------------------------------------------------

-- Nach jeder Eingabe fragen, worauf das MUD wartet (Blättern, Editor)
local fragen = {}

local function frage()
  if werte then
    gmcp.send("EL.eingabe")
  end
end

local function nachfragen()
  if not werte then
    return
  end
  for _, id in ipairs(fragen) do
    timer.remove(id)
  end
  fragen = { timer.add(0.3, 1, frage), timer.add(1.5, 1, frage) }
end

local function hinweis(text)
  blight.output(GOLD .. text .. AUS)
end

local function sende(befehl)
  if not werte then
    hinweis("Die Tasten gehen erst nach dem Einloggen.")
    return
  end
  mud.send(befehl)
  nachfragen()
end

local function weiter()
  if art() == "editor" then
    sende(eingabe.fertig or "**")
  elseif mud.is_connected() then
    mud.send("")
    nachfragen()
  end
end

local function abbrechen()
  if art() == "normal" then
    hinweis("Hier gibt es gerade nichts abzubrechen.")
  else
    sende(eingabe.abbruch or "q")
  end
end

local function karte_taste()
  if KOPF then
    if not karte_an or plan.karte > 0 then
      karte_an = not karte_an
      zeichnen()
    end
    if karte_an and plan.karte == 0 then
      local breite, hoehe = blight.terminal_dimensions()
      if breite < KARTE_BREIT + 4 or hoehe < 24 then
        hinweis("Für die Karte ist das Fenster zu klein (mindestens 43 x 24 Zeichen).")
      else
        hinweis("Die Karte ist im Spiel abgeschaltet. Der Befehl 'webkarte an' zeigt sie wieder.")
      end
    end
  elseif not karte_da or zahl(karte.an) ~= 1 then
    hinweis("Noch keine Karte da. Nach dem Einloggen hilft der Befehl 'webkarte an'.")
  else
    for _, z in ipairs(karte_zeilen(KARTE_MAX)) do
      blight.output(AUS .. z .. AUS)
    end
  end
end

local function ebenen_taste()
  if KOPF then
    blight.switch_tab(blight.active_tab() == "ebenen" and "main" or "ebenen")
  elseif #ebenen == 0 then
    hinweis("Bisher kam keine Meldung auf den Ebenen.")
  else
    local breite = blight.terminal_dimensions()
    for _, z in ipairs(ebenen_zeilen(20, math.min(breite - 1, 78))) do
      blight.output(z)
    end
  end
end

-- F-Tasten, dazu Alt und die Ziffer, falls das Terminal eine F-Taste selbst
-- braucht (F10 und F11 oft), und Alt-k und Alt-e für Karte und Ebenen
local function taste(f, alt, tun)
  blight.bind("f" .. f, tun)
  blight.bind("alt-" .. alt, tun)
end

for i, befehl in ipairs({ "info", "schau", "ausgaenge", "inv", "kwer", "nn",
                          "wasnun", "hilfe" }) do
  taste(i, i, function() sende(befehl) end)
end
taste(9, 9, weiter)
taste(10, 0, abbrechen)
taste(11, "k", karte_taste)
taste(12, "e", ebenen_taste)

mud.add_input_listener(function(line)
  nachfragen()
  return line
end)

-- --- GMCP ------------------------------------------------------------------

local function empfange(modul, tun)
  gmcp.receive(modul, function(daten)
    local ok, wert = pcall(json.decode, daten)
    if ok and type(wert) == "table" then
      tun(wert)
    end
  end)
end

local function ebene(m)
  local name, wer, text = sauber(m.name), sauber(m.wer), sauber(m.text)
  local kopf = name .. " (" .. os.date("%d.%m.%Y") .. ")"
  local farbe = ebenen_farbe(m.farbe)
  ebenen[#ebenen + 1] = { kopf = kopf, farbe = farbe, wer = wer, text = text }
  if #ebenen > EBENEN_MAX then
    table.remove(ebenen, 1)
  end
  local zeile = WEISS .. wer .. TEXT .. (wer ~= "" and " " or "") .. text .. AUS
  if KOPF then
    if kopf ~= letzter_kopf then
      letzter_kopf = kopf
      blight.output_to("ebenen", farbe .. kopf .. AUS)
    end
    blight.output_to("ebenen", zeile)
  end
  zeichnen()
  -- nur = 1: das MUD zeigt die Ebene nicht selbst im Text
  if zahl(m.nur) == 1 and (not KOPF or plan.ebenen == 0) then
    blight.output(farbe .. name .. AUS .. " " .. zeile)
  end
end

if not VORLESEN then
  -- Das MUD schickt Karte und Ebenen nur an TinTin++ und kartiert dort nie
  -- von selbst, das würde Magiepunkte kosten. Muss vor dem Verbinden stehen.
  ttype.set_term("tintin++")

  if KOPF then
    kopf_anlegen()
  end

  empfange("EL.karte", function(d)
    if type(d.zeilen) ~= "table" then
      d.zeilen = {}
    end
    karte, karte_da = d, true
    zeichnen()
  end)
  empfange("EL.ebene", ebene)
  empfange("EL.char.exp", function(d) erf = d; zeichnen() end)
end

-- Kommt nach dem Einloggen keine Karte, ist sie im Spiel abgeschaltet
-- ("webkarte aus"). Dann den Platz nach drei Sekunden freigeben.
empfange("Char.Vitals", function(d)
  if not werte and not karte_da then
    timer.add(3, 1, function()
      if werte and not karte_da then
        karte_da = true
        zeichnen()
      end
    end)
  end
  werte = d
  zeichnen()
end)
empfange("EL.eingabe", function(d) eingabe = d; zeichnen() end)

core.on_protocol_enabled(function(proto)
  if proto == NAWS then
    naws_an = true
    zeichnen(true)
  end
end)

blight.on_dimensions_change(function() zeichnen(true) end)

mud.on_disconnect(function()
  werte, erf, eingabe = nil, nil, nil
  karte, karte_da = { an = 0, zeilen = {} }, false
  naws_an = false
  zeichnen()
end)

zeichnen()

if mud.is_connected() then
  hinweis("Bitte einmal /reconnect eingeben, damit Karte und Ebenen kommen.")
else
  mud.connect(HOST, PORT, true, true)
end
