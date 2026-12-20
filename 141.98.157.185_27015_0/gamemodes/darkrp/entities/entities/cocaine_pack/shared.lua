-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/cocaine_pack/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Cocaine"
ENT.Author = "Crap-Head"
ENT.Category = "The Cocaine Factory"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.SmallEnt = true
ENT.IsCocaine = true 

function ENT:SetupDataTables()	
	self:NetworkVar( "Int", 0, "HP" )
	
	self:NetworkVar( "Entity", 0, "owning_ent" ) -- darkrp owner support

    self:NetworkVar("Int", 1, "Amount")
end

function ENT:GetSeizeReward()
	return math.floor(Prices.CPEffectedPrice("cocaine") / 2)
end
