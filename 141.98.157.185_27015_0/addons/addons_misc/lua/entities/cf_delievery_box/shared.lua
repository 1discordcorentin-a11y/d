-- oink.industries
-- lua source: addons/addons_misc/lua/entities/cf_delievery_box/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Cigarette export box"
ENT.Category = "Cigarette Factory"

ENT.Spawnable = true
ENT.DisableDuplicator = false

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "CigsStored" )
	self:NetworkVar( "Int", 1, "MaxCigs" )
end

function ENT:GetAmount()
	return self:GetCigsStored()
end

function ENT:SetAmount(num)
	return self:SetCigsStored(num)
end

