-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_bomb_emp/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "Timer")
end

