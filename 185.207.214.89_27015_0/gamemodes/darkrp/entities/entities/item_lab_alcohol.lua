-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/item_lab_alcohol.lua
AddCSLuaFile()

ENT.Type 		= 'anim'
ENT.Base 		= 'lab_base'
ENT.PrintName 	= 'Alcohol Lab'

ENT.LeftDock3D2D = -1510
ENT.RightDock3D2D = 1510

ENT.WantReason = 'Black Market Item (Alcohol Lab)'

ENT.MetalPrice = 50

ENT.MainModel = "models/props/CS_militia/table_shed.mdl"

function ENT:CanCraftEntity(pl, tblEnt)
	return self.BaseClass.CanCraftEntity(self, pl, tblEnt) and tblEnt.IsDrug and tblEnt.AllowedTeams and tblEnt.AllowedTeams[TEAM_BARTENDER]
end

function ENT:GetCraftables()
	return rp.Alcohols
end

if (SERVER) then
concommand.Add("beerlabme", function(p)
		if (!p:IsRoot()) then return end

		local pos = p:GetEyeTrace().HitPos
		local e = ents.Create("item_lab_alcohol")
		e:SetPos(pos + Vector(0, 0, 45))
		e:Spawn()
		e:CPPISetOwner(p)
		e.ItemOwner = p
	end)
	return end

/*
	1: Model Path
	2: Position
	3: Angle
	4: Scale
*/
ENT.AccessoryModels = {
	{
		"models/props/de_nuke/wall_light.mdl",
		Vector(-20, 0, 34.5),
		Angle(-90, 0, 0),
		1
	},
	{
		"models/props/cs_office/trash_can.mdl",
		Vector(16, 30, 9.8),
		Angle(0, -20, 0),
		.75
	},
	{
		"models/props_junk/metalbucket01a.mdl",
		Vector(12, -30, 16.5),
		Angle(0, 0, 0),
		.85
	},
	{
		"models/props/cs_office/coffee_mug.mdl",
		Vector(12, 35, 35),
		Angle(0, -30, 0),
		1.5
	},
	{
		"models/props/CS_militia/mountedfish01.mdl",
		Vector(20.9, -41, 20),
		Angle(0, 0, 0),
		1
	},
	{
		"models/props/cs_office/Paper_towels.mdl",
		Vector(-12, -35, 44),
		Angle(90, 180, 0),
		1
	},
	{
		"models/weapons/w_shotgun.mdl",
		Vector(14, 0, 33),
		Angle(2, 90, -90),
		1
	}
}

ENT.MetalsPositions = {
	{
		Vector(13.875, -35.843, 35.406),
		Angle(356, 138, 180)
	},
	{
		Vector(12.21, -31.442, 36),
		Angle(0.663, 31.465, -8.632)
	},
	{
		Vector(9.53, -32.849, 36.5),
		Angle(-0.492, -80.824, 0.091)
	}
}

ENT.ProgressModel = {
	"models/props/cs_militia/caseofbeer01.mdl",
	Vector(5, 0, 35.2),
	Angle(0, 45, 0),
	1, -- Scale
	-7, 26 -- Effect minz, maxz
}

function ENT:Get3D2DInfo()
	local pos = self:GetPos()
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)

	return pos + ang:Right() * -22.95 + ang:Up() * 24.1, ang
end
