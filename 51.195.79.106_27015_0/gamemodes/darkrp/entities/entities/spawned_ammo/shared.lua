-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/spawned_ammo/shared.lua
ENT.Type = "anim"
ENT.Base = "spawned_weapon"
ENT.PrintName = "Spawned Ammo"
ENT.CanPocket = true

function ENT:SetupDataTables()
	self.BaseClass.SetupDataTables(self)
	self:NetworkVar("Int", 1, "amount")
end
