-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/cp_locker/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "CP Locker"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.AdminOnly = true

ENT.IsLocker = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Bool", 0, "Carried")
end

function ENT:CanCarry(ply)
	return ply:isTerrorist()
end
