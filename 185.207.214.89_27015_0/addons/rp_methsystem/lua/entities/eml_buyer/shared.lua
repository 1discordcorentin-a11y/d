-- oink.industries
-- lua source: addons/rp_methsystem/lua/entities/eml_buyer/shared.lua
ENT.Base = "base_ai"
ENT.Type = "ai"

ENT.PrintName = "Buyer"
ENT.Author = "EnnX49"
ENT.Contact = ""
ENT.Category	= "EML"

ENT.PressKeyText 			= 'Поговорить'

ENT.AutomaticFrameAdvance = true
   
ENT.Spawnable = true
ENT.AdminSpawnable = true

function ENT:PhysicsCollide( data, physobj )
end

function ENT:PhysicsUpdate( physobj )
end

function ENT:SetAutomaticFrameAdvance( bUsingAnim )
	self.AutomaticFrameAdvance = bUsingAnim
end 
