-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/announcements/shared/sh_center_messages.lua
if SERVER then AddCSLuaFile("pp/interface/modules/announcements/shared/sh_center_messages.lua") end

PP_CenterMessages = PP_CenterMessages or {}
local M = PP_CenterMessages
local NET = "PP.CenterMessage"
M.Permission = "pp_center_message"
M.MaxDuration = 3600
M.MaxBytes = 255

local names = {
    blanc = {240, 241, 243}, white = {240, 241, 243},
    rouge = {235, 112, 112}, red = {235, 112, 112},
    bleu = {109, 164, 234}, blue = {109, 164, 234},
    vert = {152, 196, 169}, green = {152, 196, 169},
    orange = {235, 161, 92}, ambre = {209, 176, 116},
    jaune = {241, 214, 108}, yellow = {241, 214, 108},
    violet = {183, 158, 220}, purple = {183, 158, 220},
    rose = {230, 150, 188}, pink = {230, 150, 188},
    gris = {168, 172, 180}, grey = {168, 172, 180},
    cyan = {109, 191, 198}, noir = {0, 0, 0}, black = {0, 0, 0}
}

function M.ParseColor(value)
    if not isstring(value) then return end
    value = string.Trim(value):lower()
    local named = names[value]
    if named then return Color(named[1], named[2], named[3]) end
    local hex = value:match("^#(%x%x%x%x%x%x)$")
    if hex then
        return Color(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
    end
    local r, g, b = value:match("^(%d+)%s*,%s*(%d+)%s*,%s*(%d+)$")
    r, g, b = tonumber(r), tonumber(g), tonumber(b)
    if r and r <= 255 and g <= 255 and b <= 255 then return Color(r, g, b) end
end

function M.CleanText(text)
    if not isstring(text) then return end

    text = string.Trim(text:gsub("[%z\1-\31\127]", " "))
    if text == "" then return end
    text = text:sub(1, M.MaxBytes)
    if utf8 and utf8.force then text = utf8.force(text) end

    return text
end

if SERVER then
    util.AddNetworkString(NET)
    M.LastSend = M.LastSend or setmetatable({}, {__mode = "k"})

    function M.Send(caller, targets, kind, color, duration, text)

        if IsValid(caller) then
            if not caller:IsPlayer() or not isfunction(caller.HasPermission)
                or not caller:HasPermission(M.Permission) then return false, "Permission refusée." end
        elseif caller ~= nil and not (sam and sam.isconsole and sam.isconsole(caller)) then
            return false, "Expéditeur invalide."
        end
        if kind ~= "Narration" and kind ~= "Staff" then return false, "Choisissez Narration ou Staff." end
        local rgb = M.ParseColor(color)
        if not rgb then return false, "Couleur invalide : nom, #RRGGBB ou R,G,B." end
        duration = tonumber(duration)
        if not duration or duration ~= duration or duration == math.huge or duration == -math.huge
            or duration < 1 or duration > M.MaxDuration then
            return false, "La durée doit être comprise entre 1 et 3600 secondes."
        end
        text = M.CleanText(text)
        if not text then return false, "Le message ne peut pas être vide." end
        if not istable(targets) then return false, "Aucun joueur ciblé." end
        local recipients, seen = {}, {}
        for _, target in ipairs(targets) do
            if IsValid(target) and target:IsPlayer() and not seen[target] then
                seen[target] = true
                recipients[#recipients + 1] = target
            end
        end
        if #recipients == 0 then return false, "Aucun joueur ciblé." end
        if IsValid(caller) and (M.LastSend[caller] or -math.huge) > CurTime() - 1 then
            return false, "Patientez une seconde entre deux annonces."
        end
        if IsValid(caller) then M.LastSend[caller] = CurTime() end
        net.Start(NET)
        net.WriteBool(kind == "Staff")
        net.WriteUInt(math.floor(duration + .5), 12)
        net.WriteUInt(rgb.r, 8) net.WriteUInt(rgb.g, 8) net.WriteUInt(rgb.b, 8)
        net.WriteString(text)
        net.Send(recipients)
        return true, recipients
    end
    return true
end

local active
net.Receive(NET, function()
    local kind = net.ReadBool() and "STAFF" or "NARRATION"
    local duration = math.Clamp(net.ReadUInt(12), 1, M.MaxDuration)
    local color = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
    local text = M.CleanText(net.ReadString())
    if not text then return end
    local now = RealTime()
    active = {kind = kind, duration = duration, color = color, text = text, start = now, finish = now + duration}
end)

hook.Add("HUDPaint", "PP.CenterMessage", function()
    if not active then return end
    local now = RealTime()
    local hud = PP and PP.HUD
    if hud and hud.IsTabletFocusActive and hud.IsTabletFocusActive() then
        active.hiddenAt = active.hiddenAt or now
        return
    elseif active.hiddenAt then
        local pause = now - active.hiddenAt
        active.start, active.finish = active.start + pause, active.finish + pause
        active.hiddenAt = nil
    end
    if now >= active.finish then active = nil return end
    local UI = PP and PP.UI
    if not UI or not isfunction(UI.Wrap) then return end
    local maxWidth = math.min(UI.Scale(820), ScrW() - UI.Scale(48))
    local padding = UI.Scale(22)
    if maxWidth <= padding * 2 then return end
    local font = UI.Font("title")
    if active.maxWidth ~= maxWidth or active.font ~= font or active.padding ~= padding then
        active.lines, active.lineHeight = UI.Wrap(active.text, "title", maxWidth - padding * 2)
        local contentWidth=UI.Measure(active.kind,"caption")
        for _,line in ipairs(active.lines) do contentWidth=math.max(contentWidth,UI.Measure(line,"title")) end
        active.width=math.min(maxWidth,math.max(UI.Scale(190),contentWidth+padding*2))
        active.maxWidth,active.font,active.padding=maxWidth,font,padding
    end
    local width=active.width
    local titleHeight = UI.Scale(24)
    local height = padding * 2 + titleHeight + #active.lines * active.lineHeight
    local x, y = (ScrW() - width) / 2, math.max(UI.Scale(24),ScrH()*.42-height/2)
    local fade = math.min(1, (now - active.start) / .2, (active.finish - now) / .3)
    local opacity = UI.Ease(math.max(fade, 0))
    UI.Surface(x, y, width, height, "background", 215 * opacity)
    local chosen = Color(active.color.r, active.color.g, active.color.b, 255 * opacity)
    UI.Text(active.kind, "caption", ScrW() / 2, y + padding, chosen, TEXT_ALIGN_CENTER)
    for index, line in ipairs(active.lines) do
        UI.Text(line, "title", ScrW() / 2, y + padding + titleHeight + (index - 1) * active.lineHeight,
            chosen, TEXT_ALIGN_CENTER)
    end
end)

hook.Add("PreCleanupMap", "PP.CenterMessage", function() active = nil end)
return true

