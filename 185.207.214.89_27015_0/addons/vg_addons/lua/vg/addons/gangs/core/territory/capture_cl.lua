-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/territory/capture_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config
local territory = gangs.territory

local sh = vg.screenScale

local roundedBox = vg.roundedBox

territory.captures = territory.captures or {}

net.Receive('vg.gangs.territory.capture', function()
    local id = net.ReadUInt(11)

    if not net.ReadBool() then
        territory.captures[id] = nil

        return
    end

    local remaining = net.ReadUInt(12)
    local duration = net.ReadUInt(12)

    local count = net.ReadUInt(11)
    local board = {}

    for i = 1, count do
        board[i] = { id = net.ReadUInt(11), amount = net.ReadUInt(32) }
    end

    table.sort(board, function(a, b)
        return a.amount > b.amount
    end)

    territory.captures[id] = {
        barStart = CurTime() + remaining - duration,
        barEnd = CurTime() + remaining,
        board = board,
    }
end)

local function relevant(zone)
    local me = LocalPlayer()

    if zone:IsInside(me:GetPos()) then return true end

    local gang = gangs.getMyGang()
    if not gang then return false end

    if zone.owner == gang.id then return true end

    local capture = territory.captures[zone.id]
    for i = 1, #capture.board do
        if capture.board[i].id == gang.id then return true end
    end

    return false
end

local flag = vg.material('gangs/material-symbols_flag-rounded')

local function fit(text, font, width)
    if vg.getTextSize(text, font) <= width then return text end

    local len = vg.utf8.len(text)
    while len > 1 and vg.getTextSize(vg.utf8.sub(text, 1, len) .. '…', font) > width do
        len = len - 1
    end

    return vg.utf8.sub(text, 1, len) .. '…'
end

local function drawCapture(zone, x, y)
    local capture = territory.captures[zone.id]

    local w = sh(340)
    local pad = sh(20)
    local header = sh(38)
    local iconSize = sh(24)
    local rowH = sh(30)
    local rowGap = sh(6)

    local rows = math.min(#capture.board, 4)
    local h = pad + header + sh(14) + sh(6) + pad

    if rows > 0 then
        h = h + sh(14) + rows * rowH + (rows - 1) * rowGap
    end

    local bx = x - w * 0.5
    local left = bx + pad
    local right = bx + w - pad
    local inner = w - pad * 2

    vg.drawBlur(20, bx, y, w, h)
    vg.mask(function()
        roundedBox(20, bx, y, w, h, vg.color('202020', 60))
    end, function()
        vg.drawCircle(bx + w, y, w * 0.7, h * 0.75, { vg.color('34AAFF', 6), vg.color('34AAFF', 0) })
    end)
    vg.drawOutline(20, bx, y, w, h, vg.color('FFFFFF', 5), 1)

    local top = y + pad

    surface.SetMaterial(flag)
    surface.SetDrawColor(vg.color('34AAFF'))
    surface.DrawTexturedRect(left, top + (header - iconSize) * 0.5, iconSize, iconSize)

    local label = vg.font('Actay', 'Light', 12)
    local value = vg.font('Actay Wide', 'Bd', 16)

    local remaining = math.max(0, math.ceil(capture.barEnd - CurTime())) .. ' сек.'
    local timeW = math.max(vg.getTextSize('Осталось', label), vg.getTextSize(remaining, value))

    local textX = left + iconSize + sh(12)

    draw.SimpleText('Захват территории', label, textX, top, vg.color('FFFFFF', 50), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(fit(zone:GetName(), value, right - timeW - sh(16) - textX), value, textX, top + header, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

    draw.SimpleText('Осталось', label, right, top, vg.color('FFFFFF', 50), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(remaining, value, right, top + header, vg.color('34AAFF'), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

    local barY = top + header + sh(14)
    local frac = math.Clamp((CurTime() - capture.barStart) / math.max(1, capture.barEnd - capture.barStart), 0, 1)

    roundedBox(3, left, barY, inner, sh(6), vg.color('FFFFFF', 6))
    roundedBox(3, left, barY, inner * (1 - frac), sh(6), vg.color('34AAFF'))

    local max = capture.board[1] and capture.board[1].amount or 0
    local rowFont = vg.font('Actay Wide', 'Bd', 13)
    local dmgFont = vg.font('Actay', 'Light', 13)

    for i = 1, rows do
        local entry = capture.board[i]
        local gang = gangs.getGang(entry.id)
        local hex = gang and gang:GetColor() or 'FFFFFF'

        local ry = barY + sh(6) + sh(14) + (i - 1) * (rowH + rowGap)
        local cy = ry + rowH * 0.5

        roundedBox(8, left, ry, inner, rowH, vg.color('FFFFFF', 3))

        if max > 0 then
            roundedBox(8, left, ry, inner * entry.amount / max, rowH, vg.color(hex, 12))
        end

        local damage = string.Comma(math.floor(entry.amount), ' ') .. ' урона'
        local damageW = vg.getTextSize(damage, dmgFont)
        local nameX = left + sh(12)

        draw.SimpleText(fit(gang and gang:GetName() or '-', rowFont, right - sh(12) - damageW - sh(12) - nameX), rowFont, nameX, cy, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(damage, dmgFont, right - sh(12), cy, vg.color('FFFFFF', 50), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    return h
end

gangs:Hook('HUDPaint', function()
    if not next(territory.captures) then return end

    local x = ScrW() * 0.5
    local y = sh(190)

    for id in pairs(territory.captures) do
        local zone = territory.get(id)
        if not zone or not relevant(zone) then continue end

        y = y + drawCapture(zone, x, y) + sh(10)
    end
end, 'territory.captureHUD')

gangs:Hook('PostDrawTranslucentRenderables', function(_, skybox, skybox3d)
    if skybox or skybox3d then return end
    if not next(territory.captures) then return end
    if not territory.drawWalls then return end

    for id in pairs(territory.captures) do
        local zone = territory.get(id)
        if not zone or #zone.points < 3 then continue end

        territory.drawWalls(zone.points, config.territory.wallHeight, vg.color(zone:GetColor()))
    end
end, 'territory.captureWalls')

