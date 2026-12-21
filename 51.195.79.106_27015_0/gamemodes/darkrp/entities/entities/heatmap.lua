-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/heatmap.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")

ENT.PrintName = "Heatmap Package"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanPocket = true

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/beer/wiremod/gps.mdl")
		self:SetColor(Color(255,128,0))
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		self:Activate()
		self:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER)
		gamestate.AddEntity(self)
	end

	function ENT:Use(pl, caller)
		if self.territoryStorage then return end
		if pl ~= caller or not IsValid(pl) or not pl:IsPlayer() or not pl:Alive() then return end
		if pl:IsDisabled(2) or not pl:CouldUse(self) then return end

		if pl:HasEquipment(self:GetClass()) then
			DarkRP.notify(pl, 1, 4, DarkRP.getPhrase("heatmap_already"))
			return
		end

		pl:equipment():addEntity(self, pl)
	end
end

function ENT:GetOverlayText()
	return "Heatmap"
end

