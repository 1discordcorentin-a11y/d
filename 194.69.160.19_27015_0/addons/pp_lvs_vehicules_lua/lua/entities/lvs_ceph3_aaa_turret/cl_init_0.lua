-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ceph3_aaa_turret/cl_init.lua
include("shared.lua")
include("cl_tankview.lua")
include("sh_turret.lua")
include("cl_optics.lua")

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

