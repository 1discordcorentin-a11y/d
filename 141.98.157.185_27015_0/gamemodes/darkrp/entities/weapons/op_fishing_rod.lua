-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/op_fishing_rod.lua
AddCSLuaFile()

DEFINE_BASECLASS("fishing_rod")

SWEP.Author                     = "Roast"
SWEP.Category                   = "Roast's SWEPs"
SWEP.Contact                    = ""
SWEP.DrawAmmo				    = false
SWEP.Spawnable                  = true
SWEP.ViewModel				= "models/oldprops/fishing_rod.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/oldprops/fishing_rod.mdl"	-- Weapon world model
SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false

SWEP.Base = "fishing_rod"
SWEP.PrintName 		            = "OP Fishing Rod"
SWEP.Delay = 2

SWEP.Material = "phoenix_storms/wire/pcb_red"

if CLIENT then
	local WorldModel = ClientsideModel(SWEP.WorldModel, RENDERGROUP_BOTH)
	WorldModel:SetNoDraw(true)
	function SWEP:DrawWorldModel()
		local _Owner = self:GetOwner()

		if (IsValid(_Owner)) then
			-- Specify a good position
			local offsetVec = Vector(4, -2, 5)
			local offsetAng = Angle(-180, -180, 0)
			
			local boneid = _Owner:LookupBone("ValveBiped.Bip01_R_Hand") -- Right Hand
			if !boneid then return end

			local matrix = _Owner:GetBoneMatrix(boneid)
			if !matrix then return end

			local newPos, newAng = LocalToWorld(offsetVec, offsetAng, matrix:GetTranslation(), matrix:GetAngles())

			WorldModel:SetPos(newPos)
			WorldModel:SetAngles(newAng)

			WorldModel:SetupBones()
		else
			WorldModel:SetPos(self:GetPos())
			WorldModel:SetAngles(self:GetAngles())
		end
		if self.Material then
			WorldModel:SetMaterial(self.Material)
		end

		WorldModel:DrawModel()
	end
end

Crafting.RegisterRecipe("op_fishing_rod", {
    ["junk"] = 10,
    ["plastic"] = 10,
    ["silver_ore"] = 20,
    ["carbon"] = 2,
    ["minnow_fish"] = 2,
    ["parrot_fish"] = 2,
    ["fishing_rod"] = 1
}, "OP Fishing Rod", "A fishing rod that is faster to use.", "spawned_weapon", "op_fishing_rod", "models/oldprops/fishing_rod.mdl", "Tools")
