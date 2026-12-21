-- oink.industries
-- lua source: lua/entities/fishing_rod_hook/shared.lua
ENT.Type = "anim"
ENT.Base = "fishing_mod_base"
ENT.PrintName = "#fishingmod.hook_name"

function ENT:SetupDataTables()
	self:DTVar("Entity", 0, "hooked")
	self:DTVar("Entity", 1, "bait")
end

function ENT:GetHookedEntity()
	return IsValid(self.dt.hooked) and self.dt.hooked
end

ENT.PhysgunDisabled = true
function ENT:CanTool()
	return false
end

