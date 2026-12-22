-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/item_lab_gun.lua
AddCSLuaFile()

ENT.Type 		= 'anim'
ENT.Base 		= 'lab_base'
ENT.PrintName 	= 'Gunlab'

ENT.LeftDock3D2D = -190
ENT.RightDock3D2D = 1485

ENT.MainModel = "models/props/cs_italy/it_mkt_table3.mdl"

function ENT:CanCraftEntity(pl, tblEnt)
	return self.BaseClass.CanCraftEntity(self, pl, tblEnt) and tblEnt.IsWeapon and tblEnt.AllowedTeams and tblEnt.AllowedTeams[TEAM_GUN]
end

function ENT:GetCraftables()
	return rp.Weapons
end

if (SERVER) then
concommand.Add("gunlabme", function(p)
		if (!p:IsRoot()) then return end

		local pos = p:GetEyeTrace().HitPos
		local e = ents.Create("item_lab_gun")
		e:SetPos(pos)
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
		"models/props_lab/powerbox02d.mdl",
		Vector(13.031250, 29.5, 32.875000),
		Angle(-90, 0, 180),
		1
	},
	{
		"models/props_lab/reciever01b.mdl",
		Vector(-16.60000, 25.65, 31.156250),
		Angle(0, 180, 0),
		1
	},
	{
		"models/maxofs2d/motion_sensor.mdl",
		Vector(16, -5, 29.937500),
		Angle(0, 180, 0),
		1
	}
}

ENT.MetalsPositions = {
	{
		Vector(13.375, 16.843, 30.406),
		Angle(356, 318, 180)
	},
	{
		Vector(14.21, 20.442, 33),
		Angle(29.663, 211.465, 3.032)
	},
	{
		Vector(13.53, 14.849, 33),
		Angle(-11.492, 133.824, -11.091)
	}
}

ENT.ProgressModel = {
	"models/props/de_prodigy/ammo_can_02.mdl",
	Vector(0, -5, 28.968750),
	Angle(0, 180, 0),
	1, -- Scale
	-23, 56 -- Effect minz, maxz
}

function ENT:Get3D2DInfo()
	local pos = self:GetPos()
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), -90)
	ang:RotateAroundAxis(ang:Forward(), 90)

	return pos + ang:Right() * -21.2 + ang:Up() * 22.1 + ang:Forward() * -10, ang
end
