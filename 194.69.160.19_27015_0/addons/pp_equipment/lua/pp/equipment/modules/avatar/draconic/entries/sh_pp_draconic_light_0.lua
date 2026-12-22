-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/avatar/draconic/entries/sh_pp_draconic_light.lua
return function(...)
if SERVER then AddCSLuaFile("pp/equipment/modules/avatar/draconic/entries/sh_pp_draconic_light.lua") end

PPDraconicLight = PPDraconicLight or {}
local S = PPDraconicLight
function S.GetLightLevel(limiter)
    local lower = math.Clamp(tonumber(limiter) or 0, 0, 1)
    local map = istable(StormFox2) and StormFox2.Map
    if not istable(map) or not isfunction(map.GetLight) then return 1 end
    local ok, light = pcall(map.GetLight)
    light = ok and tonumber(light) or nil
    if not light or light ~= light or light == math.huge or light == -math.huge then return 1 end
    return math.Clamp(light * 1.25 / 100, lower, 1)
end
local function install()
    if DRC or GetSF2LightLevel then GetSF2LightLevel = S.GetLightLevel end
end
install()
hook.Add("Initialize", "PPDraconicLight.Ready", install)
hook.Add("InitPostEntity", "PPDraconicLight.Ready", install)
hook.Add("OnReloaded", "PPDraconicLight.Ready", install)

hook.Remove("PreRender", "PPDraconicLight.Ready")

end

