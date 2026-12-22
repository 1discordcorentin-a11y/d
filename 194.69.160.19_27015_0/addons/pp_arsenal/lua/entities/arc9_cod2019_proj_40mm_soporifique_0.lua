-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_proj_40mm_soporifique.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "arc9_cod2019_proj_40mm_hel"
ENT.FlareColor = Color(235, 60, 200)
ENT.ImpactScorch = false
ENT.PrintName = "40 mm soporifique"
ENT.Spawnable = false

if SERVER then
	include("pp/arsenal/modules/progression/sv_payload.lua")(ENT, false)
end

