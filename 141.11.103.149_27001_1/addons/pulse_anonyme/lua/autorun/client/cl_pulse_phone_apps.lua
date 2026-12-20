-- oink.industries
-- lua source: addons/pulse_anonyme/lua/autorun/client/cl_pulse_phone_apps.lua
--[[---------------------------------------------------------
    PULSE - Téléphone (CLIENT) : apps supplémentaires
    Appareil photo, Photos (galerie), Notes, Calculatrice
    + bruitages synthétisés (sonnerie, touches, tri-tone, obturateur...)
-----------------------------------------------------------]]

local PP  = PulsePhone
local cfg = PP.Config
local UI  = PP.UI
if not UI then print("[PulsePhone] cl_pulse_phone.lua doit être chargé avant cl_pulse_phone_apps.lua") return end

local u, F, C = UI.u, UI.F, UI.C
local Text, Btn, ListButton, Entry, Scroll = UI.Text, UI.Btn, UI.ListButton, UI.Entry, UI.Scroll
local NavBar, LargeTitle, PlusPaint = UI.NavBar, UI.LargeTitle, UI.PlusPaint
local Circle, GradRounded, Wrap, Ellip = UI.Circle, UI.GradRounded, UI.Wrap, UI.Ellip
local RBox, RBoxEx, Ring = UI.RBox, UI.RBoxEx, UI.Ring

local S = PP.State
local MAX_PHOTOS = 60
local MAX_NOTES  = 100
local MAX_NOTE_LEN = 1500

---------------------------------------------------------
-- Stockage local (garrysmod/data/pulse_phone/<steamid64>/)
---------------------------------------------------------
local function Dir()
    local lp = LocalPlayer()
    return "pulse_phone/" .. ((IsValid(lp) and lp:SteamID64()) or "0")
end

local function EnsureDirs()
    file.CreateDir("pulse_phone")
    file.CreateDir(Dir())
    file.CreateDir(Dir() .. "/photos")
    file.CreateDir(Dir() .. "/cache")
end

local function LoadJSON(path, default)
    local raw = file.Read(path, "DATA")
    local t = raw and util.JSONToTable(raw)
    return istable(t) and t or default
end

local function SaveJSON(path, t)
    EnsureDirs()
    file.Write(path, util.TableToJSON(t))
end

---------------------------------------------------------
-- BRUITAGES : sons générés une fois (fichiers .wav dans data/)
---------------------------------------------------------
local RATE = 22050
local SND_DIR = "pulse_phone/snd"
local SND_VER = "v1"

local function le16(n) return string.char(n % 256, math.floor(n / 256) % 256) end
local function le32(n) return string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216) % 256) end

local function SndPath(name) return SND_DIR .. "/" .. name .. "_" .. SND_VER .. ".wav" end

local function WriteWav(name, buf)
    local n = #buf
    local parts = {}
    for i = 1, n do
        local v = math.floor(math.Clamp(buf[i], -1, 1) * 30000)
        if v < 0 then v = v + 65536 end
        parts[i] = le16(v)
    end
    local pcm = table.concat(parts)
    local head = "RIFF" .. le32(36 + #pcm) .. "WAVEfmt " .. le32(16) .. le16(1) .. le16(1)
        .. le32(RATE) .. le32(RATE * 2) .. le16(2) .. le16(16) .. "data" .. le32(#pcm)
    file.CreateDir("pulse_phone")
    file.CreateDir(SND_DIR)
    file.Write(SndPath(name), head .. pcm)
end

local function NewBuf(sec)
    local b = {}
    for i = 1, math.floor(sec * RATE) do b[i] = 0 end
    return b
end

-- Note de type marimba / cloche : sinus + harmoniques, attaque courte, décroissance exponentielle
local function AddNote(b, t0, dur, f, amp, tau, bright)
    local s0 = math.floor(t0 * RATE) + 1
    local n = math.floor(dur * RATE)
    bright = bright or 0.5
    for i = 0, n - 1 do
        local t = i / RATE
        local env = math.exp(-t / tau) * math.min(1, i / (RATE * 0.004))
        local ph = 2 * math.pi * f * t
        local v = math.sin(ph)
            + bright * 0.5 * math.sin(2 * ph) * math.exp(-t / (tau * 0.5))
            + bright * 0.25 * math.sin(3.01 * ph) * math.exp(-t / (tau * 0.3))
        local idx = s0 + i
        if b[idx] then b[idx] = b[idx] + v * env * amp end
    end
end

-- Bip continu (avec petits fondus)
local function AddBeep(b, t0, dur, freqs, amp)
    local s0 = math.floor(t0 * RATE) + 1
    local n = math.floor(dur * RATE)
    local fade = math.floor(RATE * 0.008)
    for i = 0, n - 1 do
        local env = math.min(1, i / fade, (n - i) / fade)
        local v = 0
        for _, f in ipairs(freqs) do v = v + math.sin(2 * math.pi * f * i / RATE) end
        local idx = s0 + i
        if b[idx] then b[idx] = b[idx] + v / #freqs * env * amp end
    end
end

local function AddClick(b, t0, dur, amp, tau)
    local s0 = math.floor(t0 * RATE) + 1
    local n = math.floor(dur * RATE)
    for i = 0, n - 1 do
        local t = i / RATE
        local idx = s0 + i
        if b[idx] then b[idx] = b[idx] + (math.random() * 2 - 1) * math.exp(-t / tau) * amp end
    end
end

local DTMF = {
    ["1"] = { 697, 1209 }, ["2"] = { 697, 1336 }, ["3"] = { 697, 1477 },
    ["4"] = { 770, 1209 }, ["5"] = { 770, 1336 }, ["6"] = { 770, 1477 },
    ["7"] = { 852, 1209 }, ["8"] = { 852, 1336 }, ["9"] = { 852, 1477 },
    ["0"] = { 941, 1336 },
}

local GENERATORS = {}

-- Sonnerie : arpège de marimba (style "Réflexion"), 4 s, se répète
GENERATORS.ring = function()
    local b = NewBuf(4.0)
    local seq = { 659.3, 784.0, 880.0, 987.8, 1174.7, 987.8, 880.0, 784.0 }
    for rep = 0, 1 do
        for i, f in ipairs(seq) do
            AddNote(b, rep * 1.15 + (i - 1) * 0.13, 0.9, f, 0.30, 0.22, 0.7)
        end
    end
    AddNote(b, 2.35, 1.4, 1318.5, 0.30, 0.45, 0.6)
    AddNote(b, 2.35, 1.4, 659.3, 0.22, 0.45, 0.6)
    return b
end

-- Tonalité d'appel sortant (440 Hz, 1,5 s puis silence)
GENERATORS.ringback = function()
    local b = NewBuf(5.0)
    AddBeep(b, 0, 1.5, { 440 }, 0.35)
    return b
end

-- Tri-tone de notification
GENERATORS.notif = function()
    local b = NewBuf(1.1)
    AddNote(b, 0.00, 0.9, 1318.5, 0.32, 0.30, 0.9)
    AddNote(b, 0.12, 0.9, 1568.0, 0.32, 0.30, 0.9)
    AddNote(b, 0.24, 0.9, 2093.0, 0.32, 0.38, 0.9)
    return b
end

-- Message envoyé : petit balayage montant
GENERATORS.sent = function()
    local b = NewBuf(0.3)
    local n = #b
    local ph = 0
    for i = 1, n do
        local t = i / n
        local f = 500 + 1500 * t * t
        ph = ph + 2 * math.pi * f / RATE
        b[i] = math.sin(ph) * math.sin(math.pi * t) * 0.25 + (math.random() * 2 - 1) * 0.03 * (1 - t)
    end
    return b
end

-- Obturateur
GENERATORS.shutter = function()
    local b = NewBuf(0.25)
    AddClick(b, 0.00, 0.03, 0.9, 0.006)
    AddNote(b, 0.00, 0.05, 180, 0.35, 0.01, 0.2)
    AddClick(b, 0.07, 0.06, 0.7, 0.012)
    AddNote(b, 0.07, 0.08, 140, 0.3, 0.015, 0.2)
    return b
end

-- Fin d'appel : deux bips courts
GENERATORS["end"] = function()
    local b = NewBuf(0.5)
    AddBeep(b, 0.00, 0.14, { 480, 620 }, 0.3)
    AddBeep(b, 0.22, 0.14, { 480, 620 }, 0.3)
    return b
end

-- Touche de calculatrice / bouton
GENERATORS.tick = function()
    local b = NewBuf(0.04)
    AddClick(b, 0, 0.04, 0.35, 0.004)
    AddNote(b, 0, 0.04, 1400, 0.18, 0.006, 0.1)
    return b
end

-- Verrouillage / rangement
GENERATORS.lock = function()
    local b = NewBuf(0.08)
    AddClick(b, 0, 0.05, 0.5, 0.008)
    AddNote(b, 0, 0.06, 420, 0.28, 0.012, 0.2)
    return b
end

-- Touches du clavier : DTMF (0-9)
for d, fr in pairs(DTMF) do
    GENERATORS["dtmf" .. d] = function()
        local b = NewBuf(0.16)
        AddBeep(b, 0, 0.14, fr, 0.3)
        return b
    end
end

-- Génération au premier lancement (étalée pour ne pas figer le jeu)
local function GenerateSounds()
    local todo = {}
    for name in pairs(GENERATORS) do
        if not file.Exists(SndPath(name), "DATA") then todo[#todo + 1] = name end
    end
    for i, name in ipairs(todo) do
        timer.Simple(i * 0.15, function() WriteWav(name, GENERATORS[name]()) end)
    end
end
hook.Add("InitPostEntity", "PulsePhone_GenSounds", function() timer.Simple(4, GenerateSounds) end)

local live = {}
function PP.PlaySynth(name)
    local path = SndPath(name)
    if not file.Exists(path, "DATA") then return false end
    sound.PlayFile("data/" .. path, "", function(ch)
        if not IsValid(ch) then return end
        local st = PP.Call and PP.Call.state
        if (name == "ring" and st ~= "in") or (name == "ringback" and st ~= "out") then ch:Stop() return end
        ch:SetVolume(name == "ring" and 1 or 0.8)
        ch:Play()
        live[#live + 1] = ch -- garde une référence le temps du son
        if name == "ring" or name == "ringback" then PP.RingChan = ch end
        timer.Simple(6, function() table.RemoveByValue(live, ch) end)
    end)
    return true
end

function PP.StopRing()
    if IsValid(PP.RingChan) then PP.RingChan:Stop() end
    PP.RingChan = nil
end

---------------------------------------------------------
-- PHOTOS : index local + matériaux
---------------------------------------------------------
local function PhotoIndex()
    PP.Photos = PP.Photos or LoadJSON(Dir() .. "/photos.json", {})
    return PP.Photos
end
local function SavePhotoIndex() SaveJSON(Dir() .. "/photos.json", PhotoIndex()) end
local function PhotoFile(id, small) return Dir() .. "/photos/" .. id .. (small and "_s" or "") .. ".jpg" end

local mats = {}
local function MatFor(path)
    if mats[path] == nil then
        if file.Exists(path, "DATA") then
            local m = Material("../data/" .. path, "smooth mips") -- mips : miniatures nettes
            mats[path] = (m and not m:IsError()) and m or false
        else
            mats[path] = false
        end
    end
    return mats[path] or nil
end

local function PhotoMatLocal(e)
    return MatFor(PhotoFile(e.id)) or MatFor(PhotoFile(e.id, true))
end

local function DeletePhotoFiles(e)
    for _, small in ipairs({ false, true }) do
        local p = PhotoFile(e.id, small)
        file.Delete(p)
        mats[p] = nil
    end
end

-- Photos reçues par message : cache local + téléchargement à la demande
local reqNext = 0
function PP.PhotoMat(id)
    local path = Dir() .. "/cache/" .. id .. ".jpg"
    local m = MatFor(path)
    if m then return m end
    PP.PhotoState = PP.PhotoState or {}
    local last = PP.PhotoState[id]
    if CurTime() >= reqNext and (not last or CurTime() - last > 8) then
        PP.PhotoState[id] = CurTime()
        reqNext = CurTime() + 0.35
        net.Start("PulsePhone_GetPhoto")
        net.WriteString(id)
        net.SendToServer()
    end
    return nil
end

net.Receive("PulsePhone_PhotoData", function()
    local id = net.ReadString()
    local len = net.ReadUInt(16)
    local data = net.ReadData(len)
    if not data or #data ~= len then return end
    EnsureDirs()
    local path = Dir() .. "/cache/" .. id .. ".jpg"
    file.Write(path, data)
    mats[path] = nil
end)

function PP.SendPhoto(sid, number, e)
    local data = file.Read(PhotoFile(e.id, true), "DATA") or file.Read(PhotoFile(e.id), "DATA")
    if not data or #data > 60000 then
        PP.Notify("Photos", "Cette photo est trop lourde pour être envoyée.", "photos")
        return false
    end
    net.Start("PulsePhone_SendPhoto")
    net.WriteString(sid or "")
    net.WriteString(number or "")
    net.WriteUInt(#data, 16)
    net.WriteData(data, #data)
    net.SendToServer()
    PP.Snd("sent")
    return true
end

---------------------------------------------------------
-- Icônes des nouvelles apps
---------------------------------------------------------
PP.Icons.camera = function(x, y, s, r)
    local cx = x + s / 2
    GradRounded(x, y, s, s, r, Color(200, 202, 208), Color(120, 122, 130))
    RBox(s * 0.05, x + s * 0.36, y + s * 0.22, s * 0.28, s * 0.12, Color(38, 38, 42))
    RBox(s * 0.08, x + s * 0.13, y + s * 0.30, s * 0.74, s * 0.48, Color(38, 38, 42))
    Circle(cx, y + s * 0.54, s * 0.19, Color(225, 225, 232))
    Circle(cx, y + s * 0.54, s * 0.14, Color(25, 25, 30))
    Circle(cx - s * 0.04, y + s * 0.50, s * 0.04, Color(110, 120, 150))
    RBox(s * 0.015, x + s * 0.72, y + s * 0.35, s * 0.08, s * 0.05, Color(255, 204, 0))
end

PP.Icons.photos = function(x, y, s, r)
    local cx, cy = x + s / 2, y + s / 2
    GradRounded(x, y, s, s, r, Color(255, 255, 255), Color(236, 236, 242))
    local cols = {
        Color(255, 59, 48, 190), Color(255, 149, 0, 190), Color(255, 204, 0, 190), Color(52, 199, 89, 190),
        Color(90, 200, 250, 190), Color(10, 132, 255, 190), Color(175, 82, 222, 190), Color(255, 45, 85, 190),
    }
    for i = 0, 7 do
        local a = math.rad(i * 45 - 90)
        Circle(cx + math.cos(a) * s * 0.17, cy + math.sin(a) * s * 0.17, s * 0.165, cols[i + 1])
    end
end

PP.Icons.notes = function(x, y, s, r)
    GradRounded(x, y, s, s, r, Color(255, 224, 90), Color(255, 204, 0))
    RBoxEx(r, x, y + s * 0.26, s, s * 0.74, Color(252, 252, 250), false, false, true, true)
    surface.SetDrawColor(215, 215, 220)
    for i = 0, 3 do
        surface.DrawRect(x + s * 0.14, y + s * (0.42 + i * 0.14), s * 0.72, math.max(1, s * 0.012))
    end
    surface.SetDrawColor(255, 204, 0)
    surface.DrawRect(x + s * 0.14, y + s * 0.13, s * 0.30, math.max(2, s * 0.035))
end

PP.Icons.calculator = function(x, y, s, r)
    GradRounded(x, y, s, s, r, Color(72, 72, 76), Color(28, 28, 30))
    local cell, gap = s * 0.16, s * 0.045
    local x0, y0 = x + (s - (cell * 4 + gap * 3)) / 2, y + s * 0.2
    for row = 0, 3 do
        for col = 0, 3 do
            local colr = Color(88, 88, 92)
            if col == 3 then colr = Color(255, 149, 0) elseif row == 0 then colr = Color(165, 165, 165) end
            RBox(cell * 0.3, x0 + col * (cell + gap), y0 + row * (cell + gap), cell, cell, colr)
        end
    end
end

---------------------------------------------------------
-- Éditeur de texte multiligne (fenêtre classique, comme la saisie du reste du téléphone)
---------------------------------------------------------
function PP.EditMulti(title, initial, maxlen, cb)
    PP.Editing = true
    local fr = vgui.Create("DFrame")
    fr:SetTitle(title)
    fr:SetSize(540, 380)
    fr:Center()
    fr:MakePopup()
    fr:SetDeleteOnClose(true)
    fr.OnClose = function() timer.Simple(0.25, function() PP.Editing = false end) end

    local bar = vgui.Create("DPanel", fr)
    bar:Dock(BOTTOM)
    bar:SetTall(32)
    bar.Paint = function() end

    local te = vgui.Create("DTextEntry", fr)
    te:Dock(FILL)
    te:SetMultiline(true)
    te:SetText(initial or "")
    te.AllowInput = function(s, ch) return (utf8.len(s:GetText()) or 0) >= maxlen end

    local ok = vgui.Create("DButton", bar)
    ok:SetText("OK")
    ok:Dock(RIGHT)
    ok:SetWide(100)
    ok.DoClick = function()
        local txt = te:GetText()
        if (utf8.len(txt) or #txt) > maxlen then
            txt = string.sub(txt, 1, (utf8.offset(txt, maxlen + 1) or (#txt + 1)) - 1)
        end
        cb(txt)
        fr:Close()
    end

    local cancel = vgui.Create("DButton", bar)
    cancel:SetText("Annuler")
    cancel:Dock(RIGHT)
    cancel:SetWide(100)
    cancel.DoClick = function() fr:Close() end

    te:RequestFocus()
end

---------------------------------------------------------
-- NOTES
---------------------------------------------------------
local BuildNotes, BuildNote
local NOTE_YELLOW = Color(255, 204, 0)
local NOTE_YELLOW_D = Color(200, 160, 0)

local function NotesList()
    PP.NotesData = PP.NotesData or LoadJSON(Dir() .. "/notes.json", {})
    return PP.NotesData
end
local function SaveNotes() SaveJSON(Dir() .. "/notes.json", NotesList()) end

local function NoteTitle(n)
    local first = string.match(n.body or "", "[^\n]+")
    return first and string.Trim(first) ~= "" and string.Trim(first) or "Nouvelle note"
end
local function NotePreview(n)
    local second = string.match(n.body or "", "[^\n]+\n+([^\n]+)")
    return second and string.Trim(second) or "Pas de texte supplémentaire"
end

local function TrashPaint(s, w, h)
    local col = s:IsDown() and Color(10, 132, 255, 140) or C.blue
    local cx, cy = w / 2, h / 2
    surface.SetDrawColor(col)
    surface.DrawRect(cx - u(8), cy - u(8), u(16), u(2))
    surface.DrawRect(cx - u(3), cy - u(11), u(6), u(3))
    RBox(u(2), cx - u(6), cy - u(5), u(12), u(16), col)
    surface.SetDrawColor(C.bar)
    surface.DrawRect(cx - u(3), cy - u(2), u(1.5), u(10))
    surface.DrawRect(cx + u(1.5), cy - u(2), u(1.5), u(10))
end

BuildNotes = function(c, scr)
    c.Bg = C.bg
    scr.StatusCol = C.black
    LargeTitle(c, "Notes")

    Btn(c, 362, 52, 44, 44, function(s, w, h)
        local col = s:IsDown() and Color(200, 160, 0, 140) or NOTE_YELLOW_D
        surface.SetDrawColor(col)
        surface.DrawRect(w / 2 - u(1.5), h / 2 - u(9), u(3), u(18))
        surface.DrawRect(w / 2 - u(9), h / 2 - u(1.5), u(18), u(3))
    end, function()
        local list = NotesList()
        if #list >= MAX_NOTES then PP.Notify("Notes", "Nombre maximum de notes atteint.", "notes") return end
        local n = { id = os.time() .. math.random(100, 999), body = "", t = os.time() }
        table.insert(list, 1, n)
        scr:Go(BuildNote, n, true)
    end)

    local list = NotesList()
    local sp = Scroll(c, 0, 104, 414, 896 - 104 - 34)

    if #list == 0 then
        Text(c, "Aucune note", 0, 300, 414, 30, 20, C.grey, 600, TEXT_ALIGN_CENTER)
        Text(c, "Appuyez sur + pour en créer une.", 0, 332, 414, 24, 14, C.grey, 400, TEXT_ALIGN_CENTER)
    end

    for _, n in ipairs(list) do
        local row = sp:Add("DButton")
        row:SetText("")
        row.PPFocus = true
        row:Dock(TOP)
        row:SetTall(u(66))
        row.Paint = function(s, w, h)
            surface.SetDrawColor(s:IsDown() and Color(226, 226, 232) or C.white)
            surface.DrawRect(0, 0, w, h)
            local ft = F(u(17), 700)
            draw.SimpleText(Ellip(NoteTitle(n), ft, w - u(40)), ft, u(18), h / 2 - u(11), C.black, 0, 1)
            local fs = F(u(14))
            draw.SimpleText(UI.TimeLabel(n.t) .. "   " .. Ellip(NotePreview(n), fs, w - u(150)), fs, u(18), h / 2 + u(12), C.grey, 0, 1)
            draw.SimpleText("›", F(u(22), 400), w - u(16), h / 2, Color(200, 200, 206), 2, 1)
            surface.SetDrawColor(C.sep)
            surface.DrawRect(u(18), h - 1, w - u(18), 1)
        end
        row.DoClick = function() scr:Go(BuildNote, n) end
    end

    c.OnSync = function() end
end

BuildNote = function(c, scr, note, startEditing)
    c.Bg = C.white
    scr.StatusCol = C.black

    local function Leave()
        if string.Trim(note.body or "") == "" then
            table.RemoveByValue(NotesList(), note)
        end
        SaveNotes()
        scr:Go(BuildNotes)
    end
    PP.BackFn = Leave

    NavBar(c, "", "Notes", Leave)

    Btn(c, 358, 48, 44, 40, TrashPaint, function()
        table.RemoveByValue(NotesList(), note)
        SaveNotes()
        scr:Go(BuildNotes)
    end)

    Text(c, function() return os.date("%d/%m/%Y à %H:%M", note.t or os.time()) end, 0, 98, 414, 22, 12, C.grey, 500, TEXT_ALIGN_CENTER)

    local sp = Scroll(c, 0, 124, 414, 896 - 124 - 34)
    local body = sp:Add("DButton")
    body:SetText("")
    body.PPFocus, body.PPDefault, body.PPNoOutline = true, true, false
    body:Dock(TOP)

    local lines, totalH = {}, 0
    local fTitle, fBody = F(u(26), 700), F(u(17))
    local function Layout()
        lines, totalH = {}, u(14)
        local first = true
        for par in string.gmatch((note.body or "") .. "\n", "(.-)\n") do
            local f = first and fTitle or fBody
            local lh = first and u(34) or u(23)
            for _, l in ipairs(Wrap(par, f, u(372))) do
                lines[#lines + 1] = { t = l, f = f, y = totalH, lh = lh, bold = first }
                totalH = totalH + lh
            end
            first = false
        end
        body:SetTall(math.max(u(640), totalH + u(40)))
    end
    Layout()

    body.Paint = function(s, w, h)
        surface.SetDrawColor(C.white)
        surface.DrawRect(0, 0, w, h)
        if (note.body or "") == "" then
            draw.SimpleText("Appuyez sur Entrée pour écrire…", fBody, u(21), u(30), Color(190, 190, 196), 0, 1)
            return
        end
        for _, l in ipairs(lines) do
            draw.SimpleText(l.t, l.f, u(21), l.y + l.lh / 2, C.black, 0, 1)
        end
    end

    local function Edit()
        PP.EditMulti("Note", note.body, MAX_NOTE_LEN, function(txt)
            note.body, note.t = txt, os.time()
            SaveNotes()
            if IsValid(body) then Layout() end
        end)
    end
    body.DoClick = Edit

    c.OnSync = function() end
    if startEditing then timer.Simple(0.3, function() if IsValid(body) then Edit() end end) end
end

---------------------------------------------------------
-- CALCULATRICE
---------------------------------------------------------
local BuildCalc

BuildCalc = function(c, scr)
    c.Bg = C.black
    scr.StatusCol = C.white

    local st = { raw = "0", acc = nil, op = nil, fresh = true, hot = nil, lastOp = nil, lastVal = nil }

    local function RawOf(n)
        if n ~= n or n == math.huge or n == -math.huge then return "Erreur" end
        if n == 0 then return "0" end
        local s = string.format("%.9g", n)
        if string.find(s, "e") then s = string.format("%.5e", n) end
        return s
    end

    local function Show(raw)
        if raw == "Erreur" then return raw end
        if string.find(raw, "e") then return (string.gsub(raw, "%.", ",")) end
        local neg = string.sub(raw, 1, 1) == "-"
        if neg then raw = string.sub(raw, 2) end
        local int, frac = string.match(raw, "^(%d*)(%.?%d*)$")
        int = string.reverse(string.gsub(string.reverse(int), "(%d%d%d)", "%1 "))
        int = string.Trim(int)
        return (neg and "-" or "") .. int .. string.gsub(frac, "%.", ",")
    end

    local function Num() return tonumber(st.raw) or 0 end

    local function Calc(a, op, b)
        if op == "+" then return a + b end
        if op == "-" then return a - b end
        if op == "×" then return a * b end
        if op == "÷" then if b == 0 then return math.huge end return a / b end
        return b
    end

    local function Digit(d)
        if st.raw == "Erreur" then st.raw, st.fresh = "0", true end
        if st.fresh then st.raw, st.fresh, st.hot = "0", false, nil end
        if d == "." then
            if not string.find(st.raw, ".", 1, true) then st.raw = st.raw .. "." end
        elseif st.raw == "0" then
            st.raw = d
        elseif st.raw == "-0" then
            st.raw = "-" .. d
        elseif #string.gsub(st.raw, "[%-%.]", "") < 9 then
            st.raw = st.raw .. d
        end
    end

    local function Equals()
        if st.raw == "Erreur" then return end
        if st.op and st.acc ~= nil then
            local b = Num()
            if st.fresh then b = st.acc end
            st.lastOp, st.lastVal = st.op, b
            st.raw = RawOf(Calc(st.acc, st.op, b))
        elseif st.lastOp then
            st.raw = RawOf(Calc(Num(), st.lastOp, st.lastVal))
        end
        st.op, st.acc, st.fresh, st.hot = nil, nil, true, nil
    end

    local function Op(o)
        if st.raw == "Erreur" then return end
        if st.op and st.fresh then st.op, st.hot = o, o return end
        if st.op and not st.fresh then
            st.raw = RawOf(Calc(st.acc, st.op, Num()))
            if st.raw == "Erreur" then st.op, st.acc, st.hot = nil, nil, nil return end
        end
        st.acc, st.op, st.fresh, st.hot, st.lastOp = Num(), o, true, o, nil
    end

    local function Clear()
        if st.raw ~= "0" and not st.fresh then
            st.raw, st.fresh = "0", true
        else
            st.raw, st.acc, st.op, st.fresh, st.hot, st.lastOp = "0", nil, nil, true, nil, nil
        end
    end

    local function Neg()
        if st.raw == "Erreur" then return end
        if string.sub(st.raw, 1, 1) == "-" then st.raw = string.sub(st.raw, 2) else st.raw = "-" .. st.raw end
    end

    local function Percent()
        if st.raw == "Erreur" then return end
        st.raw = RawOf(Num() / 100)
        st.fresh = true
    end

    local function Back()
        if st.fresh or st.raw == "Erreur" then return end
        st.raw = string.sub(st.raw, 1, -2)
        if st.raw == "" or st.raw == "-" then st.raw = "0" end
    end

    -- Clavier du PC : chiffres via DigitHandler, opérateurs via le pavé numérique
    PP.DigitHandler = {
        add = function(d) PP.Snd("tick") Digit(d) end,
        del = Back,
        empty = function() return st.raw == "0" and not st.op end,
    }
    PP.ExtraKeys = function(KeyEdge)
        if KeyEdge(KEY_PAD_PLUS) then PP.Snd("tick") Op("+") end
        if KeyEdge(KEY_PAD_MINUS) then PP.Snd("tick") Op("-") end
        if KeyEdge(KEY_PAD_MULTIPLY) then PP.Snd("tick") Op("×") end
        if KeyEdge(KEY_PAD_DIVIDE) then PP.Snd("tick") Op("÷") end
        if KeyEdge(KEY_PAD_DECIMAL) or KeyEdge(KEY_COMMA) then PP.Snd("tick") Digit(".") end
        if KeyEdge(KEY_EQUAL) then PP.Snd("tick") Equals() end
        if KeyEdge(KEY_DELETE) then PP.Snd("tick") Clear() end
    end

    -- Affichage
    local disp = vgui.Create("DPanel", c)
    disp:SetPos(0, u(150))
    disp:SetSize(u(414), u(170))
    disp:SetMouseInputEnabled(false)
    disp.Paint = function(_, w, h)
        local txt = Show(st.raw)
        local size = 88
        local n = #txt
        if n > 6 then size = math.max(36, 88 * 6.2 / n) end
        draw.SimpleText(txt, F(u(size), 300), w - u(26), h - u(36), C.white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local GREY, DARK, ORANGE = Color(165, 165, 165), Color(51, 51, 51), Color(255, 149, 0)
    local function Key(x, y, w, label, kind, fn, labelFn)
        local b = Btn(c, x, y, w, 84, function(s, bw, bh)
            local col = kind == "fn" and GREY or kind == "op" and ORANGE or DARK
            local tcol = kind == "fn" and C.black or C.white
            local hot = kind == "op" and st.hot == label
            if PP.Focus == s then
                RBox(bh / 2, -u(3), -u(3), bw + u(6), bh + u(6), C.blue)
            end
            if hot then col, tcol = C.white, ORANGE end
            if s:IsDown() then
                col = kind == "fn" and Color(215, 215, 215) or kind == "op" and Color(255, 190, 110) or Color(115, 115, 115)
            end
            RBox(bh / 2, 0, 0, bw, bh, col)
            local txt = labelFn and labelFn() or label
            local f = F(u(kind == "num" and 38 or 34), 400)
            if w > 100 then
                draw.SimpleText(txt, f, u(34), bh / 2, tcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(txt, f, bw / 2, bh / 2, tcol, 1, 1)
            end
        end, function() PP.Snd("tick") fn() end)
        b.PPNoOutline = true
        return b
    end

    local X = { 18, 116, 214, 312 }
    local Y = { 330, 428, 526, 624, 722 }
    Key(X[1], Y[1], 84, "C", "fn", Clear, function() return (st.raw ~= "0" and not st.fresh) and "C" or "AC" end)
    Key(X[2], Y[1], 84, "±", "fn", Neg)
    Key(X[3], Y[1], 84, "%", "fn", Percent)
    Key(X[4], Y[1], 84, "÷", "op", function() Op("÷") end)

    local rows = { { "7", "8", "9", "×" }, { "4", "5", "6", "-" }, { "1", "2", "3", "+" } }
    for r, row in ipairs(rows) do
        for col, lab in ipairs(row) do
            local isOp = col == 4
            local b = Key(X[col], Y[r + 1], 84, lab, isOp and "op" or "num", function()
                if isOp then Op(lab) else Digit(lab) end
            end, lab == "-" and function() return "−" end or nil)
            if lab == "5" then b.PPDefault = true end
        end
    end

    Key(X[1], Y[5], 182, "0", "num", function() Digit("0") end)
    Key(X[3], Y[5], 84, ",", "num", function() Digit(".") end)
    Key(X[4], Y[5], 84, "=", "op", Equals)

    c.OnSync = function() end
end

---------------------------------------------------------
-- APPAREIL PHOTO
---------------------------------------------------------
local BuildCamera, BuildPhotos, BuildPhotoView, BuildPhotoSend, BuildPhotoPicker

-- Viseur / photo HD : 3:4, jusqu'à 1080 x 1440 (4K), limité à la hauteur de l'écran
local CAM_W, CAM_H = 480, 640
local SM_W, SM_H = 270, 360
local rtHi, rtSm, matCam
local function InitCam()
    if rtHi then return end
    CAM_H = math.Clamp(math.floor(ScrH() / 8) * 8, 640, 1440)
    CAM_W = CAM_H * 3 / 4
    rtHi = GetRenderTargetEx("PulsePhone_CamHD_" .. CAM_W .. "x" .. CAM_H, CAM_W, CAM_H,
        RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_RGBA8888)
    rtSm = GetRenderTarget("PulsePhone_CamSm_v1", SM_W, SM_H)
    matCam = CreateMaterial("PulsePhone_CamMatHD_" .. CAM_W .. "x" .. CAM_H, "UnlitGeneric", {
        ["$basetexture"] = rtHi:GetName(), ["$ignorez"] = 1, ["$nolod"] = 1,
    })
    matCam:SetTexture("$basetexture", rtHi)
end

local rendering = false
hook.Add("ShouldDrawLocalPlayer", "PulsePhone_CamSelfie", function()
    if rendering and PP.CamSelfie then return true end
end)

local function SavePhoto(hi, small)
    if not hi then
        PP.Notify("Appareil photo", "Impossible de prendre la photo.", "camera")
        return
    end
    EnsureDirs()
    local id = "g" .. os.time() .. math.random(100, 999)
    file.Write(PhotoFile(id), hi)
    if small then file.Write(PhotoFile(id, true), small) end

    local idx = PhotoIndex()
    table.insert(idx, 1, { id = id, t = os.time() })
    while #idx > MAX_PHOTOS do DeletePhotoFiles(table.remove(idx)) end
    SavePhotoIndex()
    PP.CamFlash = RealTime()
    PP.Snd("shutter")
end

hook.Add("PostRender", "PulsePhone_Cam", function()
    if rendering or not PP.CamActive or not IsValid(PP.Root) or (PP.ScreenOn or 0) < 0.5 then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    InitCam()
    rendering = true

    local depth = 0
    local function Render(rt, w, h)
        local pos, ang = lp:EyePos(), lp:EyeAngles()
        local view = { x = 0, y = 0, w = w, h = h, aspect = w / h, fov = 75, drawviewmodel = false, drawmonitors = false, dopostprocess = false, drawhud = false }
        if PP.CamSelfie then
            local tr = util.TraceLine({ start = pos, endpos = pos + ang:Forward() * 70, filter = lp })
            local dist = math.max(18, tr.Fraction * 70 - 8)
            view.origin = pos + ang:Forward() * dist
            view.angles = (pos - view.origin):Angle()
        else
            view.origin, view.angles = pos, ang
        end
        render.PushRenderTarget(rt)
        depth = depth + 1
        render.Clear(0, 0, 0, 255, true, true)
        render.RenderView(view)
    end
    local function Pop() render.PopRenderTarget() depth = depth - 1 end

    local ok, err = pcall(function()
        Render(rtHi, CAM_W, CAM_H)
        local hi
        if PP.CamShoot then
            hi = render.Capture({ format = "jpeg", quality = 78, x = 0, y = 0, w = CAM_W, h = CAM_H })
        end
        Pop()

        if PP.CamShoot then
            PP.CamShoot = nil
            Render(rtSm, SM_W, SM_H)
            local small
            for _, q in ipairs({ 60, 45, 32, 22 }) do
                small = render.Capture({ format = "jpeg", quality = q, x = 0, y = 0, w = SM_W, h = SM_H })
                if small and #small <= 58000 then break end
            end
            Pop()
            SavePhoto(hi, small)
        end
    end)
    if not ok then
        while depth > 0 do Pop() end
        PP.CamShoot = nil
        print("[PulsePhone] erreur appareil photo : " .. tostring(err))
    end
    rendering = false
end)

BuildCamera = function(c, scr)
    c.Bg = C.black
    scr.StatusCol = C.white
    PP.CamActive = true
    InitCam()

    local vf = vgui.Create("DPanel", c)
    vf:SetPos(0, u(96))
    vf:SetSize(u(414), u(552))
    vf:SetMouseInputEnabled(false)
    vf.Paint = function(_, w, h)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(matCam)
        surface.DrawTexturedRect(0, 0, w, h)
        local fl = 1 - (RealTime() - (PP.CamFlash or -10)) / 0.3
        if fl > 0 then
            surface.SetDrawColor(255, 255, 255, 255 * fl)
            surface.DrawRect(0, 0, w, h)
        end
    end

    Text(c, function() return PP.CamSelfie and "SELFIE" or "PHOTO" end, 0, 656, 414, 26, 14, Color(255, 204, 0), 700, TEXT_ALIGN_CENTER)

    -- Vignette de la dernière photo -> galerie
    Btn(c, 36, 718, 62, 62, function(s, w, h)
        local e = PhotoIndex()[1]
        local m = e and PhotoMatLocal(e)
        RBox(u(10), 0, 0, w, h, Color(50, 50, 54))
        if m then
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(m)
            surface.DrawTexturedRectUV(u(2), u(2), w - u(4), h - u(4), 0, 0.125, 1, 0.875)
        end
        if PP.Focus == s then
            surface.SetDrawColor(UI.FocusCol)
            for t = 0, u(2) do surface.DrawOutlinedRect(t, t, w - t * 2, h - t * 2) end
        end
    end, function() scr:Go(BuildPhotos) end).PPNoOutline = true

    -- Déclencheur
    local sh = Btn(c, 164, 712, 86, 86, function(s, w, h)
        local cx, cy = w / 2, h / 2
        Circle(cx, cy, w / 2 - u(1), C.white)
        Circle(cx, cy, w / 2 - u(5), C.black)
        Circle(cx, cy, w / 2 - u(8), s:IsDown() and Color(190, 190, 195) or C.white)
        if PP.Focus == s then
            Ring(cx, cy, w / 2 - u(2.5), math.max(2, u(3)), UI.FocusCol)
        end
    end, function() PP.CamShoot = true end)
    sh.PPNoOutline, sh.PPDefault = true, true

    -- Caméra avant / arrière
    Btn(c, 316, 722, 56, 56, function(s, w, h)
        local cx, cy = w / 2, h / 2
        Circle(cx, cy, w / 2 - u(2), s:IsDown() and Color(90, 90, 94) or Color(60, 60, 64))
        Ring(cx, cy, u(9.5), math.max(2, u(2)), C.white)
        UI.Poly({
            { x = cx + u(10), y = cy - u(10) },
            { x = cx + u(16), y = cy - u(2) },
            { x = cx + u(4), y = cy - u(2) },
        }, C.white)
        if PP.Focus == s then
            Ring(cx, cy, w / 2 - u(1), math.max(2, u(2)), UI.FocusCol)
        end
    end, function() PP.CamSelfie = not PP.CamSelfie PP.Snd("tick") end).PPNoOutline = true
end

---------------------------------------------------------
-- PHOTOS (galerie)
---------------------------------------------------------
local function Grid(c, y, onPick)
    local list = PhotoIndex()
    local sp = Scroll(c, 0, y, 414, 896 - y - 34)
    local cell = 137
    for r = 0, math.ceil(#list / 3) - 1 do
        local row = sp:Add("DPanel")
        row:Dock(TOP)
        row:SetTall(u(cell + 1))
        row.Paint = function() end
        for col = 0, 2 do
            local e = list[r * 3 + col + 1]
            if e then
                Btn(row, col * (cell + 1), 0, cell, cell, function(s, w, h)
                    local m = PhotoMatLocal(e)
                    if m then
                        surface.SetDrawColor(255, 255, 255)
                        surface.SetMaterial(m)
                        surface.DrawTexturedRectUV(0, 0, w, h, 0, 0.125, 1, 0.875)
                    else
                        surface.SetDrawColor(205, 205, 212)
                        surface.DrawRect(0, 0, w, h)
                    end
                    if s:IsDown() then
                        surface.SetDrawColor(0, 0, 0, 70)
                        surface.DrawRect(0, 0, w, h)
                    end
                end, function() onPick(e, list) end)
            end
        end
    end
    local pad = sp:Add("DPanel")
    pad:Dock(TOP)
    pad:SetTall(u(16))
    pad.Paint = function() end
    return sp
end

local function EmptyPhotos(c)
    Text(c, "Aucune photo", 0, 300, 414, 30, 20, C.grey, 600, TEXT_ALIGN_CENTER)
    Text(c, "Prenez-en avec l'Appareil photo.", 0, 332, 414, 24, 14, C.grey, 400, TEXT_ALIGN_CENTER)
end

BuildPhotos = function(c, scr)
    c.Bg = C.white
    scr.StatusCol = C.black
    LargeTitle(c, "Photos")
    Btn(c, 362, 52, 44, 44, PlusPaint, function() scr:Go(BuildCamera) end)

    local list = PhotoIndex()
    Text(c, function() return #list .. (#list > 1 and " photos" or " photo") end, 20, 92, 260, 20, 13, C.grey, 500)

    if #list == 0 then EmptyPhotos(c) return end
    Grid(c, 118, function(e, l)
        scr:Go(BuildPhotoView, { kind = "gallery", index = table.KeyFromValue(l, e) or 1 })
    end)
end

BuildPhotoView = function(c, scr, ctx)
    c.Bg = C.black
    scr.StatusCol = C.white
    local list = PhotoIndex()
    local function Cur() return ctx.kind == "gallery" and list[ctx.index] or nil end
    local function Close()
        if ctx.kind == "gallery" then scr:Go(BuildPhotos) else ctx.back() end
    end
    PP.BackFn = Close

    if ctx.kind == "gallery" and not Cur() then Close() return end

    Btn(c, 6, 48, 140, 40, function(s, w, h)
        local col = s:IsDown() and Color(255, 255, 255, 140) or C.white
        draw.SimpleText("‹", F(u(34), 400), u(6), h / 2 - u(2), col, 0, 1)
        draw.SimpleText(ctx.kind == "gallery" and "Photos" or "Messages", F(u(17)), u(22), h / 2, col, 0, 1)
    end, Close)

    Text(c, function()
        local e = Cur()
        return e and os.date("%d/%m/%Y  %H:%M", e.t) or "Photo reçue"
    end, 130, 52, 270, 32, 13, Color(200, 200, 206), 500, TEXT_ALIGN_RIGHT)

    local img = vgui.Create("DPanel", c)
    img:SetPos(0, u(100))
    img:SetSize(u(414), u(552))
    img:SetMouseInputEnabled(false)
    img.Paint = function(_, w, h)
        local m
        if ctx.kind == "gallery" then
            local e = Cur()
            m = e and PhotoMatLocal(e)
        else
            m = PP.PhotoMat(ctx.id)
        end
        if m then
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(m)
            surface.DrawTexturedRect(0, 0, w, h)
        else
            draw.SimpleText("Chargement…", F(u(15)), w / 2, h / 2, C.grey, 1, 1)
        end
    end

    local function ToolBtn(x, w, label, col, fn)
        return Btn(c, x, 786, w, 56, function(s, bw, bh)
            local cc = s:IsDown() and Color(col.r, col.g, col.b, 120) or col
            draw.SimpleText(label, F(u((utf8.len(label) or #label) <= 2 and 38 or 17), 500), bw / 2, bh / 2, cc, 1, 1)
        end, fn)
    end

    if ctx.kind == "gallery" then
        ToolBtn(10, 64, "‹", C.white, function()
            ctx.index = ctx.index > 1 and ctx.index - 1 or #list
        end)
        ToolBtn(84, 122, "Envoyer", C.blue, function()
            scr:Go(BuildPhotoSend, Cur(), ctx.index)
        end).PPDefault = true
        ToolBtn(210, 120, "Supprimer", C.red, function()
            local e = table.remove(list, ctx.index)
            if e then DeletePhotoFiles(e) end
            SavePhotoIndex()
            ctx.index = math.min(ctx.index, #list)
            if #list == 0 then scr:Go(BuildPhotos) end
        end)
        ToolBtn(340, 64, "›", C.white, function()
            ctx.index = ctx.index < #list and ctx.index + 1 or 1
        end)
    else
        ToolBtn(100, 214, "Enregistrer dans Photos", C.blue, function()
            local data = file.Read(Dir() .. "/cache/" .. ctx.id .. ".jpg", "DATA")
            if not data then PP.Notify("Photos", "Photo pas encore chargée.", "photos") return end
            EnsureDirs()
            local id = "g" .. os.time() .. math.random(100, 999)
            file.Write(PhotoFile(id, true), data)
            local idx = PhotoIndex()
            table.insert(idx, 1, { id = id, t = os.time() })
            while #idx > MAX_PHOTOS do DeletePhotoFiles(table.remove(idx)) end
            SavePhotoIndex()
            PP.Notify("Photos", "Photo enregistrée.", "photos")
        end).PPDefault = true
    end
end

BuildPhotoSend = function(c, scr, entry, index)
    c.Bg = C.bg
    scr.StatusCol = C.black
    local function Close() scr:Go(BuildPhotoView, { kind = "gallery", index = index or 1 }) end
    PP.BackFn = Close
    NavBar(c, "Envoyer à", "Retour", Close)

    local sp = Scroll(c, 0, 100, 414, 896 - 100 - 34)
    local seen = {}
    local function Row(name, number, sid)
        local row = sp:Add("DButton")
        row:SetText("")
        row.PPFocus = true
        row:Dock(TOP)
        row:SetTall(u(60))
        row.Paint = function(s, w, h)
            surface.SetDrawColor(s:IsDown() and Color(226, 226, 232) or C.white)
            surface.DrawRect(0, 0, w, h)
            Circle(u(38), h / 2, u(19), Color(190, 192, 200))
            draw.SimpleText(UI.Initials(name), F(u(14), 700), u(38), h / 2, C.white, 1, 1)
            local fn = F(u(16), 600)
            draw.SimpleText(Ellip(name, fn, w - u(90)), fn, u(70), h / 2 - u(9), C.black, 0, 1)
            draw.SimpleText(number, F(u(12)), u(70), h / 2 + u(12), C.grey, 0, 1)
            surface.SetDrawColor(C.sep)
            surface.DrawRect(u(70), h - 1, w - u(70), 1)
        end
        row.DoClick = function()
            if PP.SendPhoto(sid, number, entry) then
                PP.Notify("Photos", "Photo envoyée à " .. name .. ".", "photos")
                Close()
            end
        end
    end

    for _, ct in ipairs(S.contacts) do
        seen[ct.sid] = true
        Row(ct.name, ct.number, ct.sid)
    end
    for _, cv in ipairs(S.convs) do
        if not seen[cv.sid] then Row(cv.number, cv.number, cv.sid) end
    end
    if #S.contacts == 0 and #S.convs == 0 then
        Text(c, "Aucun destinataire", 0, 300, 414, 30, 20, C.grey, 600, TEXT_ALIGN_CENTER)
        Text(c, "Ajoutez un contact ou écrivez à un numéro.", 0, 332, 414, 24, 14, C.grey, 400, TEXT_ALIGN_CENTER)
    end
end

BuildPhotoPicker = function(c, scr, target)
    c.Bg = C.white
    scr.StatusCol = C.black
    local function Close() scr:Go(PP.B.Conversation, target) end
    PP.BackFn = Close
    NavBar(c, "Choisir une photo", "Annuler", Close)

    if #PhotoIndex() == 0 then EmptyPhotos(c) return end
    Grid(c, 100, function(e)
        if PP.SendPhoto(target.sid or "", target.number or "", e) then Close() end
    end)
end

-- Ouvrir une photo reçue / envoyée depuis une conversation
function PP.OpenMessagePhoto(m, target)
    if not IsValid(PP.Screen) then return end
    PP.Screen:Go(BuildPhotoView, {
        kind = "msg", id = m.p,
        back = function() PP.Screen:Go(PP.B.Conversation, target) end,
    })
end

PP.B.PhotoPicker = BuildPhotoPicker

---------------------------------------------------------
-- Enregistrement des apps sur l'écran d'accueil (avant "Services")
---------------------------------------------------------
table.insert(PP.Apps, 1, { id = "camera",     label = "Appareil photo", fn = function(scr) scr:Go(BuildCamera) end })
table.insert(PP.Apps, 2, { id = "photos",     label = "Photos",         fn = function(scr) scr:Go(BuildPhotos) end })
table.insert(PP.Apps, 3, { id = "notes",      label = "Notes",          fn = function(scr) scr:Go(BuildNotes) end })
table.insert(PP.Apps, 4, { id = "calculator", label = "Calculatrice",   fn = function(scr) scr:Go(BuildCalc) end })

