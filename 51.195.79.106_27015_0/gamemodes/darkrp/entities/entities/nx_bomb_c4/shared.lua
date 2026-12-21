-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_bomb_c4/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

game.AddParticles("particles/fire_css.pcf")
PrecacheParticleSystem("explosion_huge")

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "Timer")
end
