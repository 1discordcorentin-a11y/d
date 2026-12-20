-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/events/cl_events.lua
local active = {}

local translations = {
    ["printer"] = "Printer Event Active",
    ["pickaxe"] = "Pickaxe Event Active",
    ["bhop_swep"] = "Bhop Swep Event Active",
    ["climb_swep2"] = "Climb Swep Event Active",
}

net.Receive("Token.Event.HUD", function()
    active = net.ReadTable()
end)

hook.Add("HUDPaint", "Event.Hud", function()
    if active && table.Count(active) > 0 then
        local count = 0
        for k, v in pairs(active) do 
            draw.SimpleText(translations[k] || k, "ChatFont", ScrW()/2, ScrH() - (20 + count * 20), Color( 255, 0, 0 ), TEXT_ALIGN_CENTER, false)
            count = count + 1
        end
    end
end)
