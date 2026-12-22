-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_proj_crossbow_energy.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "arc9_cod2019_proj_arrow_base"
ENT.Model = "models/weapons/cod2019/attachs/weapons/crossbow/attachment_vm_sn_crossbow_mag_stunbolt_phys.mdl"
ENT.CanPickup = false
ENT.ImpactDamage = 0
ENT.PrintName = "Carreau IEM"
ENT.Spawnable = false

if SERVER then
	include("pp/arsenal/modules/progression/sv_payload.lua")(ENT, true)
end

