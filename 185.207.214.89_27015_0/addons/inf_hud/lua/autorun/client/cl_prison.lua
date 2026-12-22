-- oink.industries
-- lua source: addons/inf_hud/lua/autorun/client/cl_prison.lua
local background = Color(0, 0, 0, 120)
local gold = Color(250, 197, 103)
local border = Color(250, 197, 103, 50)

local function scale(value)
    return value * math.min(ScrW() / 1920, ScrH() / 1080)
end

hook.Add('HUDPaint', 'GmodRP_Prison', function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local info = ply:GetArrestInfo()
    if not info then return end

    local remaining = math.max(0, math.ceil(info.Release - CurTime()))
    local text = string.format('До освобождения: %02d:%02d', math.floor(remaining / 60), remaining % 60)
    local titleFont = vg.font('Montserrat', 'Bold', 20)
    local timerFont = vg.font('Montserrat', 'SemiBold', 18)
    surface.SetFont(titleFont)
    local titleWidth = surface.GetTextSize('Вы в тюрьме')
    surface.SetFont(timerFont)
    local textWidth = surface.GetTextSize(text)
    local width = math.max(titleWidth, textWidth) + scale(88)
    local height = scale(80)
    local x, y = (ScrW() - width) / 2, scale(184)

    RNDX.Draw(scale(10), x, y, width, height, background, RNDX.SHAPE_FIGMA)
    RNDX.DrawOutlined(scale(10), x, y, width, height, border, scale(1), RNDX.SHAPE_FIGMA)

    surface.SetDrawColor(gold)
    local iconX, iconY = x + scale(20), y + scale(24)
    surface.DrawRect(iconX, iconY, scale(26), scale(2))
    surface.DrawRect(iconX, iconY + scale(30), scale(26), scale(2))
    for i = 0, 2 do
        surface.DrawRect(iconX + scale(4 + i * 8), iconY, scale(2), scale(32))
    end

    draw.SimpleText('Вы в тюрьме', titleFont, x + scale(64), y + scale(25), gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(text, timerFont, x + scale(64), y + scale(55), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)

