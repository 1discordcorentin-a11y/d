-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/dancer/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Dancer"
ENT.Spawnable = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "RandomSeed")
	self:NetworkVar("Float", 1, "SpeedMod")
end

