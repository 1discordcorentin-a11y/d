-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/entities/fishing_rod_hook/shared.lua
ENT.Type = "anim"
ENT.Base = "fishing_mod_base"
ENT.PrintName = "Bobber"

function ENT:SetupDataTables()
	self:DTVar("Entity", 0, "hooked")
	self:DTVar("Entity", 1, "bait")
end
