-- oink.industries
-- lua source: addons/m9k_monorepo/lua/entities/m9k_thrown_weapon_base.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Spawnable=false
ENT.AdminOnly=true
ENT.DisableDuplicator=true
ENT.CanTool=false
ENT.InFlight=true
ENT.GiveClassType="m9k_harpoon"
ENT.GiveAmmoType="Harpoon"
ENT.WorldModel="models/props_junk/harpoon002a.mdl"
ENT.ExtraPenDepth=25

local hitSounds={"physics/metal/metal_grenade_impact_hard1.wav","physics/metal/metal_grenade_impact_hard2.wav","physics/metal/metal_grenade_impact_hard3.wav"}
local fleshHitSounds={"physics/flesh/flesh_impact_bullet1.wav","physics/flesh/flesh_impact_bullet2.wav","physics/flesh/flesh_impact_bullet3.wav"}


















































































































do
 function ENT:Draw()
self:DrawModel()
end
end
