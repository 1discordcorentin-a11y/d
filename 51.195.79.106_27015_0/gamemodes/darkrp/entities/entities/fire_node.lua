-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/fire_node.lua
ENT.Type = "anim"

ENT.PrintName = "Fire Node"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.PhysgunDisabled = true

AddCSLuaFile()

if not SERVER then return end

function ENT:Initialize()
	self:SetNoDraw(true)
	self:SetSolid(SOLID_NONE)
	self:SetMoveType(MOVETYPE_NONE)
	self:DrawShadow(false)
	if self.IsFireManager then return end

	-- Legacy direct spawns become grid cells, not persistent fire entities.
	timer.Simple(0, function()
		if not IsValid(self) then return end

		DarkRP.spawnFire(self:GetPos(), self.SpreadDist, self.Power, self.Decay, self.Owner)
		self:Remove()
	end)
end

function ENT:UpdateTransmitState()
	return TRANSMIT_NEVER
end

function ENT:SpawnFunction(pl, tr)
	if not tr.Hit or tr.HitSky then return end
	local ent = tr.Entity
	local static = tr.HitWorld or IsValid(ent) and ent:GetMoveType() == MOVETYPE_NONE and not IsValid(ent:GetParent())
	DarkRP.spawnFire(tr.HitPos, nil, nil, nil, pl, static and tr.HitNormal or nil)
end

function ENT:OnRemove()
	if DarkRP.FireGrid and DarkRP.FireGrid.manager == self then DarkRP.FireGrid.manager = nil end
end

