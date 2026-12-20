-- oink.industries
-- lua source: addons/pulse_hide_fpp/lua/autorun/client/cl_pulse_hide_fpp.lua
if SERVER then return end

-- Groupes qui NE verront PAS le propriétaire des props
-- (tous les autres groupes le verront normalement)
local HIDDEN_GROUPS = {
    ["user"] = true,
    ["vip"]  = true,
}

local function PatchFPP()
    local hooks = hook.GetTable()["HUDPaint"]
    local original = hooks and hooks["FPP_HUDPaint"]
    if not original then return end

    hook.Add("HUDPaint", "FPP_HUDPaint", function(...)
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        if HIDDEN_GROUPS[ply:GetUserGroup()] then return end

        return original(...)
    end)
end

hook.Add("InitPostEntity", "Pulse_HideFPPOwner", function()
    timer.Simple(5, PatchFPP)
end)
