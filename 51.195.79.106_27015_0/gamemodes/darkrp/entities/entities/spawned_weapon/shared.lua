-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/spawned_weapon/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Spawned Weapon"
ENT.CanPocket = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "WeaponID")
end

function ENT:GetWeaponClass()
	return util.NetworkIDToString(self:GetWeaponID())
end

function ENT:GetWeaponTable()
	return weapons.GetStored(self:GetWeaponClass())
end

function ENT:Getamount()
	return 1
end
