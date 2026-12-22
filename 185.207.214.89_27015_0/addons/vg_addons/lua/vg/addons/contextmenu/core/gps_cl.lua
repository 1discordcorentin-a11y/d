-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/contextmenu/core/gps_cl.lua
local contextmenu = vg.addons.contextmenu

local points = {}

function AddGPSPos(pos, time, text, icon)
    points[text] = {pos = pos, icon = icon}

    timer.Simple(time, function()
        points[text] = nil
    end)
end

local function drawPoint(text, pos, icon)
    local distance = math.floor(LocalPlayer():GetPos():Distance(pos) / 100)
    local screen = pos:ToScreen()

    if screen.x > 0 and screen.x < ScrW() and screen.y > 0 and screen.y < ScrH() then
        local _, h = draw.SimpleText(text, 'ui.22', screen.x + 30, screen.y, color_white)
        draw.SimpleText('Дистанция: ' .. distance .. 'm', 'ui.22', screen.x + 30, screen.y + h, color_white)
    end

    local material, color = icon, color_white

    if istable(icon) then
        material, color = icon[1], icon[2]
    end

    surface.SetDrawColor(color)
    surface.SetMaterial(isstring(material) and WebMaterial(material) or material)
    surface.DrawTexturedRect(math.Clamp(screen.x, 0, ScrW() - 24), math.Clamp(screen.y, 0, ScrH() - 24), 24, 24)
end

contextmenu:Hook('HUDPaint', function()
    local plyPos = LocalPlayer():GetPos()

    for text, data in pairs(points) do
        if plyPos:DistToSqr(data.pos) > 90000 then
            drawPoint(text, data.pos, data.icon)
            continue
        end

        points[text] = nil

        rp.Notify(NOTIFY_SUCCESS, 'Вы пришли к месту назначения!')
        EmitSound(Sound('garrysmod/balloon_pop_cute.wav'), plyPos, 1, CHAN_AUTO, 1, 75, 0, 100)
    end
end)

