-- oink.industries
-- lua source: addons/inf_hud/lua/autorun/client/cl_handcuffs.lua
local background = Color(0, 0, 0, 120)
local gold = Color(250, 197, 103)
local border = Color(250, 197, 103, 50)

local function scale(value)
    return value * math.min(ScrW() / 1920, ScrH() / 1080)
end

hook.Add('HUDPaint', 'GmodRP_Handcuffs', function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool('isHandcuffed') then return end

    local text = 'Ваши руки связаны за спиной'

    local titleFont = vg.font('Montserrat', 'Bold', 20)
    local textFont = vg.font('Montserrat', 'SemiBold', 18)
    surface.SetFont(titleFont)
    local titleWidth = surface.GetTextSize('Вы в наручниках')
    surface.SetFont(textFont)
    local textWidth = surface.GetTextSize(text)
    local width = math.max(titleWidth, textWidth) + scale(88)
    local height = scale(80)
    local x, y = (ScrW() - width) / 2, scale(ply:GetArrestInfo() and 276 or 184)

    RNDX.Draw(scale(10), x, y, width, height, background, RNDX.SHAPE_FIGMA)
    RNDX.DrawOutlined(scale(10), x, y, width, height, border, scale(1), RNDX.SHAPE_FIGMA)
    local iconX, iconY = x + scale(30), y + height / 2
    RNDX.DrawCircleOutlined(iconX - scale(5), iconY - scale(5), scale(16), gold, scale(2))
    RNDX.DrawCircleOutlined(iconX + scale(7), iconY + scale(6), scale(16), gold, scale(2))
    surface.SetDrawColor(gold)
    surface.DrawLine(iconX - scale(1), iconY, iconX + scale(3), iconY + scale(3))
    draw.SimpleText('Вы в наручниках', titleFont, x + scale(64), y + scale(25), gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(text, textFont, x + scale(64), y + scale(55), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)

