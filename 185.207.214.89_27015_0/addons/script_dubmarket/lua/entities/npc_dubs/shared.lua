-- oink.industries
-- lua source: addons/script_dubmarket/lua/entities/npc_dubs/shared.lua
ENT.Base = 'base_ai'
ENT.Type = 'ai'
ENT.AutomaticFrameAdvance = true
ENT.PrintName = 'Магазин дубликатов'
ENT.Category = 'GmodRP'
ENT.Spawnable = true
ENT.AdminSpawnable = true

function ENT:SetAutomaticFrameAdvance(bUsingAnim)
	self.AutomaticFrameAdvance = bUsingAnim
end

function ENT:Think()
	return self:HoldIdlePose()
end

