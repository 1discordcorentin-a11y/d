-- oink.industries
-- lua source: addons/m9k/lua/weapons/mac_bo2_870/shared.lua
SWEP.UseHands = true
SWEP.NZPaPName = "Refitted-870 Mechanical Cranium Sequencer"
SWEP.Lua_Shell_Effect = "ShotgunShellEject"-- ShotgunShellEject shotgun or ShellEject for a SMG    
SWEP.Gun = "mac_bo2_870"

SWEP.Category				= "M9K TFA BO2"
SWEP.Author				= "Mac Tonight"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "Remington 870 MCS"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 3				-- Slot in the weapon selection menu
SWEP.SlotPos				= 25			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "shotgun"	-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/c_bo2_870.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_bo2_870.mdl"	-- Weapon world model
SWEP.Base 				= "bobs_shotty_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

//SWEP.Primary.Sound			= Sound("mac_bo2_870.Single")		-- script that calls the primary fire sound
SWEP.Primary.Sound			= Sound("mac_bo2_shotgun.Silenced")		-- script that calls the primary fire sound
SWEP.Primary.RPM				= 60 -- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 2
SWEP.Primary.ClipSize_XM			= 6			-- Size of a clip
SWEP.Primary.DefaultClip		= 8
SWEP.Primary.KickUp				= 3
SWEP.Primary.KickDown			= 5
SWEP.Primary.KickHorizontal		= 5
SWEP.Primary.Automatic			= false		-- Automatic/Semi Auto
SWEP.Primary.Ammo			= "buckshot"	-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets
SWEP.Secondary.IronFOV			= 60		-- How much you 'zoom' in. Less is more! 
SWEP.ShellTime			= .4

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1
SWEP.IronSightsMoveSpeed = 1
SWEP.Primary.NumShots	= 7
SWEP.Primary.Damage		= 35
SWEP.Primary.Spread		= 0.15
SWEP.Primary.IronAccuracy = 0.2
-- Because irons don't magically give you less pellet spread!

-- Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector(-2.539, 0, -.25)
SWEP.IronSightsAng = Vector(0.958, -0.021, 0)
SWEP.SightsPos = Vector(-2.549, -2.12, 0)
SWEP.SightsAng = Vector(-0.101, 0, 0)
/*

SWEP.SightsPos = Vector(-2.55, -1.91, 0.579)
SWEP.SightsAng = Vector(0, 0, 0)
*/
SWEP.RunSightsPos = Vector()
SWEP.RunSightsAng = Vector()
SWEP.InspectPos = Vector(8.239, -1.859, -0.931)
SWEP.InspectAng = Vector(12.699, 42.9, 14.899)
/*

SWEP.IronSightsPos_RDS = Vector(-2.549, -2.12, 0)
SWEP.IronSightsAng_RDS = Vector(-0.101, 0, 0)
*/
SWEP.RechamberSeqID = 9
SWEP.SprintSeqID = 5

function SWEP:ShootEffects()
	local trace = self.Owner:GetEyeTrace()

	if trace.HitPos:DistToSqr(self.Owner:GetShootPos()) < 62500 then
		self:BreakDoor(trace)
	end
end

SWEP.VElements = {
	//["bo2_rds_sprite"] = { type = "Sprite", sprite = "sprites/redglow2", bone = "tag_weapon", rel = "bo2_rds", pos = Vector(1.286, -0.12, 1.429), size = { x = 0.151, y = 0.151 }, color = Color(255, 255, 255, 255), nocull = true, additive = true, vertexalpha = true, vertexcolor = true, ignorez = false,active = false},
	["bo2_rds"] = { type = "Model", model = "models/weapons/_bo2_attach/mac_bo2_rds.mdl", bone = "tag_weapon", rel = "", pos = Vector(5.028, 0.119, 3.263), angle = Angle(0, 0, 0), size = Vector(0.386, 0.386, 0.386), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},active = false },
	["bo2_sil"] = { type = "Model", model = "models/weapons/_bo2_attach/mac_bo2_shotgunsil.mdl", bone = "tag_weapon", rel = "", pos = Vector(25.076, 0.119, 1.718), angle = Angle(0, 0, 0), size = Vector(0.367, 0.367, 0.367), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},active = false }

}
SWEP.BodyGroups = {
	[1] = 1,
	[2] = 1,
}



SWEP.Offset = {
        Pos = {
        Up = -1,
        Right = 0,
        Forward = 2,
        },
        Ang = {
        Up = 0,
        Right = -9,
        Forward = 180,
        },
		Scale = 1.0
}

SWEP.Attachments = {
	[3] = {
		header = "Sight",
		offset = {0, 0},
		atts = {"bo2_rds"},
		order = 1,
	},
	[4] = {
		header = "Silencer",
		offset = {0, 0},
		atts = {"bo2_sil","bo2_longbarrel","bo2_quickdraw","bo2_stock"},
		order = 2,
	},
	[5] = {
		header = "Misc",
		offset = {0, 0},
		atts = {"bo2_bigammo_nomdl","bo2_fastmag_shot"},
		order = 3,
	},
	[2] = {
		header = "Ammo",
		offset = {0, 0},
		atts = {"sg_slug","sg_frag"},
		order = 4,
	}

}

SWEP.PumpAction = {
	["type"] = TFA.Enum.ANIMATION_ACT, --Sequence or act
	["value"] = ACT_VM_PULLBACK_LOW, --Number for act, String/Number for sequence
}

SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI -- ANI = mdl, HYBRID = ani + lua, Lua = lua only

SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "sprint", --Number for act, String/Number for sequence
		["is_idle"] = true
	}
}


SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_R_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(-2, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(2, 0, 0), angle = Angle(0, 0, 0) }
}

