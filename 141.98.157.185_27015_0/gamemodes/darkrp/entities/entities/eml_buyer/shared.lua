-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/eml_buyer/shared.lua
ENT.Base = "base_ai"
ENT.Type = "ai"

ENT.PrintName = "Buyer"
ENT.Author = "EnnX49"
ENT.Contact = ""
ENT.Category	= "EML"

ENT.AutomaticFrameAdvance = true
   
ENT.Spawnable = true
ENT.AdminSpawnable = true

function ENT:SetAutomaticFrameAdvance( bUsingAnim )
	self.AutomaticFrameAdvance = bUsingAnim
end 
