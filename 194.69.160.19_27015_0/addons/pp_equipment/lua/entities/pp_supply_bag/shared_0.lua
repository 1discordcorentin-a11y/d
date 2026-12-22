-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/pp_supply_bag/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Author = "Projet Patate"
ENT.PrintName = "Sac de ravitaillement"
ENT.Category = "Projet Patate"
ENT.Spawnable = false
ENT.DisableDuplicator = true
ENT.Capacity = 500
ENT.HoldDuration = 2
ENT.HoldProgressChannel = "projetpatate/supply-bags/progress"

local USE_RANGE = 96
local USE_RANGE_SQR = USE_RANGE ^ 2

function ENT:HasSupplyLineOfSight(ply)
	local origin = ply:GetShootPos()
	if origin:DistToSqr(self:WorldSpaceCenter()) > USE_RANGE_SQR then return false end

	local trace = util.TraceLine({
		start = origin,
		endpos = origin + ply:GetAimVector() * USE_RANGE,
		filter = ply,
		mask = MASK_SOLID,
	})

	return not trace.StartSolid and trace.Entity == self
end

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Stock")
	self:NetworkVar("String", 0, "SupplyKind")
	self:NetworkVar("Entity", 0, "SupplyOwner")
end

