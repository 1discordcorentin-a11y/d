-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/npc_base/shared.lua
ENT.Base = "base_ai" 
ENT.Type = "ai" 
ENT.AutomaticFrameAdvance = true
ENT.PrintName= "NPC Base"
ENT.Category= "Roast"
ENT.Spawnable = false
ENT.AdminOnly = false 

ENT.Name = "Base"
ENT.Model = "models/Humans/Group01/male_02.mdl"
ENT.IsCGNPC = true

function ENT:SetAutomaticFrameAdvance( bUsingAnim )
	self.AutomaticFrameAdvance = bUsingAnim
end
