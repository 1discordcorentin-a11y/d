-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_elevator_floor/shared.lua
ENT.Type = "anim"

ENT.PrintName = "Elevator Floor"
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.LinkSearchSkip = true

function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "Elevator" )
	self:NetworkVar( "Int", 0, "Level" )
	self:NetworkVar( "Bool", 0, "UpButton" )
	self:NetworkVar( "Bool", 1, "DownButton" )
end

function ENT:IsBottom()
	local elevator = self:GetElevator()
	if IsValid(elevator) and elevator:GetLevelsCount() == 1 then return false end
	return self:GetLevel() == 1
end

function ENT:IsTop()
	local elevator = self:GetElevator()
	if IsValid(elevator) and elevator:GetLevelsCount() == 1 then return false end
	return self:GetLevel() == ( IsValid( elevator ) and elevator:GetLevelsCount() or 0 )
end

function ENT:GetButton( activator, modeldt )
	local tr = activator:GetEyeTrace()
	if tr.Entity ~= self then return end
	local pos = self:WorldToLocal( tr.HitPos )
	pos:Sub( modeldt.floor_button_pos )
	if pos:Length() > 12 then return end
	return pos.z > 0
end

