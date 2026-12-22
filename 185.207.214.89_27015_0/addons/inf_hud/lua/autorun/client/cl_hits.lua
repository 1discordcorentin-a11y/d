-- oink.industries
-- lua source: addons/inf_hud/lua/autorun/client/cl_hits.lua
local BACK = Color(29, 28, 26, 210)
local GOLD = Color(250, 197, 103)
local GREEN = Color(74, 255, 113)
local orders = {}
local nextUpdate = 0

local function scale(value)
    return value * math.min(ScrW() / 1920, ScrH() / 1080)
end

local function createFonts()
    surface.CreateFont('GmodRP.HUD.Hits', {font = 'GmodRP HUD Medium', size = math.max(14, math.Round(scale(18))), weight = 500, extended = true})
    surface.CreateFont('GmodRP.HUD.HitsTitle', {font = 'GmodRP HUD Bold', size = math.max(16, math.Round(scale(20))), weight = 700, extended = true})
end

createFonts()
hook.Add('OnScreenSizeChanged', 'gmodrp.hud.hits', createFonts)

hook.Add('HUDPaint', 'gmodrp.hud.hits', function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsHitman() then return end

    if CurTime() >= nextUpdate then
        nextUpdate = CurTime() + 0.5
        orders = {}
        for _, target in ipairs(player.GetAll()) do
            if target ~= ply and target:HasHit() then
                orders[#orders + 1] = target
            end
        end
    end

    local x, y = scale(20), scale(350)
    local width = math.max(260, scale(340))
    local header = math.max(32, scale(44))
    local row = math.max(38, scale(48))
    local limit = math.max(1, math.min(6, math.floor((ScrH() - y - scale(140) - header) / row)))
    local count = math.min(#orders, limit)
    local height = header + math.max(count, 1) * row + (#orders > limit and row / 2 or 0)
    draw.RoundedBox(scale(8), x, y, width, height, BACK)
    draw.SimpleText('Заказы: ' .. #orders, 'GmodRP.HUD.HitsTitle', x + scale(12), y + header / 2, GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    if #orders == 0 then
        draw.SimpleText('Нет активных заказов', 'GmodRP.HUD.Hits', x + scale(12), y + header + row / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return
    end

    for i = 1, count do
        local target = orders[i]
        if IsValid(target) then
            local top = y + header + (i - 1) * row
            local price = rp.FormatMoney(target:GetHitPrice() or 0)
            surface.SetFont('GmodRP.HUD.Hits')
            local nameWidth = width - scale(36) - surface.GetTextSize(price)
            local name = target:Nick()
            if surface.GetTextSize(name) > nameWidth then
                repeat
                    name = string.utf8sub(name, 1, -2)
                until surface.GetTextSize(name .. '...') <= nameWidth or name == ''
                name = name .. '...'
            end
            draw.SimpleText(name, 'GmodRP.HUD.Hits', x + scale(12), top + row / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(price, 'GmodRP.HUD.Hits', x + width - scale(12), top + row / 2, GREEN, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    if #orders > limit then
        draw.SimpleText('Ещё заказов: ' .. (#orders - limit), 'GmodRP.HUD.Hits', x + scale(12), y + header + count * row, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end)

