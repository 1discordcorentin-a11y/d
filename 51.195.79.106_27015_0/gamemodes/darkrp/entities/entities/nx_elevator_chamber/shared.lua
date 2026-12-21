-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_elevator_chamber/shared.lua
ENT.Type = "anim"

ENT.PrintName = "Elevator Chamber"
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.LinkSearchSkip = true

function ENT:SetupDataTables()
	self:NetworkVar( "Float", 0, "Height" )
	self:NetworkVar( "Entity", 0, "Elevator" )
end
