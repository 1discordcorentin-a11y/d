-- oink.industries
-- lua source: lua/entities/fishing_rod_bobber/shared.lua
ENT.Type = "anim"
ENT.Base = "fishing_mod_base"
ENT.PrintName = "#fishingmod.bobber_name"
ENT.TopOffset = Vector(0,0,4)
ENT.BottomOffset = Vector(0,0,-5)

function ENT:SetupDataTables()
	self:DTVar("Entity", 0, "hook")
end

ENT.PhysgunDisabled = true
function ENT:CanTool()
	return false
end

