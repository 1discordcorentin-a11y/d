-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/spawned_food/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Spawned Food"
ENT.Spawnable = false
ENT.CanPocket = true

function ENT:SetupDataTables()
	--self:NetworkVar("Entity",1,"owning_ent")
	self:NetworkVar("Int",0,"ContentId")
end

