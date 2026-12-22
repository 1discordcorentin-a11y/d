-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_thrown_soporifique.lua
AddCSLuaFile()
ENT.Base = "arc9_cod2019_throwngas"
ENT.Type = "anim"
ENT.Model = "models/weapons/cod2019/w_eq_gas_thrown.mdl"
ENT.PrintName = "Grenade soporifique"
ENT.FuseTime = 2
ENT.Spawnable = false

if SERVER then
	include("pp/arsenal/modules/progression/sv_payload.lua")(ENT, false, true)
end

