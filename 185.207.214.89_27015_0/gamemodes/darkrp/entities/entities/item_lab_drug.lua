-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/item_lab_drug.lua
AddCSLuaFile()

ENT.Type 		= 'anim'
ENT.Base 		= 'lab_base'
ENT.PrintName 	= 'Drug Lab'

ENT.LeftDock3D2D = -1110
ENT.RightDock3D2D = 1110

ENT.MetalPrice = 50

ENT.WantReason = 'Drug Manufacture (Drug Lab)'

ENT.MainModel = "models/props_c17/furnituretable002a.mdl"

function ENT:CanCraftEntity(pl, tblEnt)
	return self.BaseClass.CanCraftEntity(self, pl, tblEnt) and tblEnt.IsDrug and tblEnt.AllowedTeams and tblEnt.AllowedTeams[TEAM_DRUGDEALER]
end

function ENT:GetCraftables()
	return rp.Drugs
end

if (SERVER) then
concommand.Add("druglabme", function(p)
		if (!p:IsRoot()) then return end

		local pos = p:GetEyeTrace().HitPos
		local e = ents.Create("item_lab_drug")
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
		"models/props_junk/garbage128_composite001a.mdl",
		Vector(-5, 15, 20.45),
		Angle(0, -30, 0),
		0.35
	},
	{
		"models/props/CS_militia/fertilizer.mdl",
		Vector(-22, -22, -18),
		Angle(0, 45, 0),
		0.5
	},
	{
		"models/props_junk/garbage_plasticbottle001a.mdl",
		Vector(-15, -28, 26.25),
		Angle(0, 0, 0),
		0.75
	},
	{
		"models/props_junk/garbage_plasticbottle002a.mdl",
		Vector(-12.5, -22, 25),
		Angle(0, 45, 0),
		0.75
	}
}

ENT.MetalsPositions = {
	{
		Vector(13.875, -29.843, 18.406),
		Angle(356, 138, 180)
	},
	{
		Vector(12.21, -25.442, 19),
		Angle(0.663, 31.465, -8.632)
	},
	{
		Vector(9.53, -26.849, 19.5),
		Angle(-0.492, -80.824, 0.091)
	}
}

ENT.ProgressModel = {
	"models/props/cs_office/Cardboard_box03.mdl",
	Vector(5, 0, 18.5),
	Angle(0, 0, 0),
	1, -- Scale
	-13, 42 -- Effect minz, maxz
}

function ENT:Get3D2DInfo()
	local pos = self:GetPos()
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)

	return pos + ang:Right() * -6 + ang:Up() * 19.85, ang
end
