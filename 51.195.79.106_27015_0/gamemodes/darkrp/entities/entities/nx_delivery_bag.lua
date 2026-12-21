-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_delivery_bag.lua
if SERVER then AddCSLuaFile() end

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = DarkRP.getPhrase("delivery_bag_name")
ENT.Spawnable = false
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.USED = true

if CLIENT then return end

function ENT:Initialize()
	self:SetModel("models/props_junk/garbage_bag001a.mdl")
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_BBOX)
	self:SetCollisionBounds(Vector(-12, -12, 0), Vector(12, 12, 24))
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	self:SetUseType(SIMPLE_USE)
end

function ENT:Use(pl)
	DarkRP.Hits.takeParcel(pl, self)
end

