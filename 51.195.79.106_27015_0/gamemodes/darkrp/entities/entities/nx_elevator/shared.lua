-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_elevator/shared.lua
AddCSLuaFile()
ENT.Type = "anim"

ENT.PrintName = "Elevator"
ENT.PhysgunDisabled = true
ENT.LinkSearchSkip = true

function ENT:IsPointInside( v )
	local bmin,bmax = self:GetModelBounds()
	v = self:WorldToLocal( v )
	return v.x > bmin.x and v.y > bmin.y and v.z > bmin.z and v.x < bmax.x and v.y < bmax.y and v.z < bmax.z
end

function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "DoorsOpen" )
	self:NetworkVar( "Int", 0, "LevelsCount" )
	self:NetworkVar( "Int", 1, "Direction" )
	self:NetworkVar( "Int", 2, "ButtonMask" )
	self:NetworkVar( "Float", 0, "CurrentLevel" )
	self:NetworkVar( "Float", 1, "Height" )
end

