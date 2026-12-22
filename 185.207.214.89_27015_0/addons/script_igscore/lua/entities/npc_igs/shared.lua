-- oink.industries
-- lua source: addons/script_igscore/lua/entities/npc_igs/shared.lua
ENT.Base      = "base_ai"
ENT.Type      = "ai"
ENT.AutomaticFrameAdvance = true
ENT.PrintName = "Донат NPC"
ENT.Author    = "GMDonate"
ENT.Category  = "IGS"
ENT.Spawnable = true

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:Think()
	return self:HoldIdlePose()
end

