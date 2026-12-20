-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/mining_drill_planted/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Planted Mining Drill"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.Model = "models/cg/mining_drill/w_mining_drill.mdl"
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.UprightAngle = Angle(82.147, 180, 0)
ENT.TipOffset = Vector(40.216, -1.7, -6.48)
ENT.SinkDepth = 5
ENT.SinkLift = 7

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "SinkEnd")
	self:NetworkVar("Float", 1, "BlastAt")
	self:NetworkVar("Entity", 0, "Planter")
end

function ENT:Charge()
	local sinkEnd = self:GetSinkEnd()
	return math.Clamp((CurTime() - sinkEnd) / math.max(self:GetBlastAt() - sinkEnd, 0.01), 0, 1)
end

function ENT:GroundPos()
	return LocalToWorld(self.TipOffset, angle_zero, self:GetPos(), self:GetAngles()) + Vector(0, 0, self.SinkDepth)
end

