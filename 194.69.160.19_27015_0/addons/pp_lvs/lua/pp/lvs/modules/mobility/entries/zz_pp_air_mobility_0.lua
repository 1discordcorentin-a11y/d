-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/mobility/entries/zz_pp_air_mobility.lua
local project=include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then project.RequirePhase("critical") end
if SERVER then
    AddCSLuaFile("pp/lvs/modules/mobility/entries/zz_pp_air_mobility.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/sh_config.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/sh_parachute.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/sh_rope.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/sh_lvs_weapon.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/cl_hud.lua")
    resource.AddFile("materials/pp_air_mobility/rope.png")
    resource.AddFile("models/props_survival/parachute/chute.mdl")
    resource.AddFile("materials/models/props_survival/parachute/parachute_color.vmt")
    resource.AddFile("materials/models/props_survival/parachute/parachute_color.vtf")
    resource.AddFile("materials/models/props_survival/parachute/parachute_normal.vtf")
    resource.AddFile("sound/profiteers/para_open.wav")
    resource.AddFile("sound/profiteers/para_close.wav")
end
PPAirMobility=PPAirMobility or {}
include("pp/lvs/modules/mobility/sh_config.lua")
include("pp/lvs/modules/mobility/sh_parachute.lua")
include("pp/lvs/modules/mobility/sh_rope.lua")
include("pp/lvs/modules/mobility/sh_lvs_weapon.lua")
if SERVER then include("pp/lvs/modules/mobility/sv_actor.lua") include("pp/lvs/modules/mobility/sv_rope.lua")
else include("pp/lvs/modules/mobility/cl_hud.lua") end

return true

