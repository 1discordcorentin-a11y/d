-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_sensor_hud.lua
local UI = PP.UI
local H = UI.HUD
local S = UI.Scale

function H.SensorCorners(x, y, w, h, color, alpha)
    if w < 4 or h < 4 then return end
    local left, top = math.floor(x), math.floor(y)
    local right, bottom = math.floor(x + w - 1), math.floor(y + h - 1)
    local arm = math.max(2, math.min(S(13), math.floor(math.min(w, h) * .22)))
    surface.SetDrawColor(UI.Color(color or "accent", alpha or 170))
    surface.DrawLine(left, top, left + arm, top)
    surface.DrawLine(left, top, left, top + arm)
    surface.DrawLine(right, top, right - arm, top)
    surface.DrawLine(right, top, right, top + arm)
    surface.DrawLine(left, bottom, left + arm, bottom)
    surface.DrawLine(left, bottom, left, bottom - arm)
    surface.DrawLine(right, bottom, right - arm, bottom)
    surface.DrawLine(right, bottom, right, bottom - arm)
end

function H.SensorCard(x, y, w, h, color, alpha)
    H.Fill(x, y, w, h, "background", alpha or 210)
    H.SensorCorners(x, y, w, h, color)
end

function H.SensorReticle(x, y, extent, color, long)
    x, y = math.floor(x), math.floor(y)
    local radius = math.max(5, extent)
    H.SensorCorners(x - radius, y - radius, radius * 2 + 1, radius * 2 + 1, "black", 215)
    H.SensorCorners(x - radius - 1, y - radius - 1, radius * 2 + 1, radius * 2 + 1, color, 240)
    local arm = long and S(13) or S(8)
    local gap = S(4)
    surface.SetDrawColor(UI.Color(color or "text", 230))
    surface.DrawLine(x - arm, y, x - gap, y)
    surface.DrawLine(x + gap, y, x + arm, y)
    surface.DrawLine(x, y - arm, x, y - gap)
    surface.DrawLine(x, y + gap, x, y + arm)
end

function H.SensorScale(x, y, length, color, vertical)
    local step = length / 8
    surface.SetDrawColor(UI.Color(color or "accent", 136))
    for i = -4, 4 do
        local mark = i * step
        local size = S(i == 0 and 10 or i % 2 == 0 and 6 or 3)
        if vertical then surface.DrawLine(x, y + mark, x + size, y + mark)
        else surface.DrawLine(x + mark, y, x + mark, y + size) end
    end
end

