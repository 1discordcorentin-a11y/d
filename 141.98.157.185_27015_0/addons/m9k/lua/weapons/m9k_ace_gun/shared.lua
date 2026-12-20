-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_ace_gun/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("m9k_ace_gun") -- must be the name of your swep but NO CAPITALS!
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
SWEP.Category				= "M9K Pistols"
SWEP.Author				= "iron angles and models hexed and converted to gmod my Mr Fokkusu"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "Ace Gun"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 1				-- Slot in the weapon selection menu
SWEP.SlotPos				= 22			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 3			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "pistol"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV			= 100
SWEP.ViewModelFlip			= true
SWEP.ViewModel				= "models/kleiner.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/kleiner.mdl"	-- Weapon world model
SWEP.ShowWorldModel = false
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("vo/k_lab/kl_ahhhh.wav")		-- Script that calls the primary fire sound
SWEP.Primary.TickDelay = 2
SWEP.Primary.ClipSize			= 25
SWEP.Primary.DefaultClip		= 25
SWEP.Primary.KickUp				= 0.226
SWEP.Primary.KickDown			= 0.181
SWEP.Primary.KickHorizontal		= 0.261
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.SoundLevel = 42
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.SelectiveFire		= true

SWEP.Secondary.IronFOV			= 60		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 27
SWEP.Primary.Spread		= 0.022
SWEP.Primary.IronAccuracy = 0.022

-- Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector (0, 0, 0)
SWEP.IronSightsAng = Vector (0, 0, 0)
SWEP.SightsPos = Vector (0, 0, 0)
SWEP.SightsAng = Vector (0, 0, 0)
SWEP.RunSightsPos = Vector (0.4751, 0, 1.8442)
SWEP.RunSightsAng = Vector (-17.6945, -1.4012, 0)
SWEP.AmmoPitch = true

function SWEP:GetViewModelPosition(pos, ang)
	//ang:RotateAroundAxis(ang:Up(), 90)
	//ang:RotateAroundAxis(ang:Right(), 90)
	pos = pos + (ang:Forward() * 40)
	pos = pos - (ang:Right() * 50)
	pos = pos - (ang:Up() * 70)
	return pos, ang
end

SWEP.WElements = {
	["element_name"] = { type = "Model", model = "models/kleiner.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3.6, 1.557, 6), angle = Angle(-180, -180, 0), size = Vector(0.2, 0.2, 0.2), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}



/*


SWEP.Offset = {
Pos = {
Up = 0,
Right = 1,
Forward = 2,
},
Ang = {
Up = 0,
Right = -9,
Forward = 177,
}
}

local WorldModel = ClientsideModel(SWEP.WorldModel)

function SWEP:DrawWorldModel()
		local _Owner = self:GetOwner()

        if IsValid(_Owner) then
			local offsetVec = Vector(5, -2.7, -3.4)
			local offsetAng = Angle(180, 90, 0)
			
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
		WorldModel:DrawModel()
end
*/
