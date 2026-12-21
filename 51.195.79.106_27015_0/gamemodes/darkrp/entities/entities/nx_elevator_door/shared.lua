-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_elevator_door/shared.lua
ENT.Type = "anim"

ENT.PrintName = "Elevator Door"
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.LinkSearchSkip = true

function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "Elevator" )
end
