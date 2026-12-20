-- oink.industries
-- lua source: addons/m9k/lua/weapons/mac_bo2_svu/shared.lua
SWEP.BlowbackEnabled = true --Enable Blowback?
SWEP.BlowbackVector = Vector(0,-1,0) --Vector to move bone <or root> relative to bone <or view> orientation.
SWEP.BlowbackCurrentRoot = 0 --Amount of blowback currently, for root
SWEP.BlowbackCurrent = 0 --Amount of blowback currently, for bones
SWEP.BlowbackBoneMods = nil --Viewmodel bone mods via SWEP Creation Kit
SWEP.Blowback_Only_Iron = true --Only do blowback on ironsights
SWEP.Blowback_PistolMode = false --Do we recover from blowback when empty?
SWEP.Blowback_Shell_Enabled = true
SWEP.Blowback_Shell_Effect = "RifleShellEject"-- ShotgunShellEject shotgun or ShellEject for a SMG    
SWEP.RTOpaque = true
SWEP.NZPaPName = "Shadowy Veil Utilizer"
SWEP.UseHands	= true
SWEP.LuaShellEject	= true
SWEP.Type	= "Designated Marksman Rifle"
SWEP.Category				= "M9K TFA BO2"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "SVU-AS"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 3				-- Slot in the weapon selection menu
SWEP.SlotPos				= 21			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "rpg"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles
SWEP.ScopeLegacyOrientation = true

SWEP.SelectiveFire		= false
SWEP.CanBeSilenced		= false
SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/c_bo2_svu.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_bo2_svu.mdl"	-- Weapon world model
SWEP.Base				= "bobs_scoped_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("mac_bo2_svu.Single")		-- Script that calls the primary fire sound
SWEP.Primary.SilencedSound = Sound("mac_bo2_sniper.Silenced")		-- Script that calls the primary fire sound
SWEP.CanBeSilenced		= true
SWEP.Primary.TickDelay = 6
SWEP.Primary.ClipSize			= 10
SWEP.Primary.ClipSize_XM			= 5		-- Size of a clip
SWEP.Primary.DefaultClip		= 10
SWEP.Primary.KickUp				= 1.5
SWEP.Primary.KickDown			= 0.5
SWEP.Primary.KickHorizontal		= 0.5
SWEP.Primary.Automatic			= false		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "SniperPenetratedRound"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.UseSVD			= true	-- If you choose more than one, your scope will not show up at all

SWEP.Secondary.IronFOV			= 70		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1
SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 80
SWEP.Primary.Spread		= 0.01
SWEP.Primary.IronAccuracy = 0.0001

-- Enter iron sight info and bone mod info below
SWEP.SightsPos = Vector(-3.34, -7.995, 0.119)
SWEP.SightsAng = Vector(0.4, 0.2, 0)
SWEP.RunSightsPos = Vector ()
SWEP.RunSightsAng = Vector ()
SWEP.InspectPos = Vector(8.559, -4.093, -0.524)
SWEP.InspectAng = Vector(18.43, 39.099, 14.8)
SWEP.IronSightsPos_ACOG = Vector(-3.362, -8.995, 0.34)
SWEP.IronSightsAng_ACOG = Vector(0.5, 0, 0)
SWEP.IronSightsPos_DB = Vector(-3.444, -8.745, 0)
SWEP.IronSightsAng_DB = Vector(2.299, -1.3, 0)
SWEP.Silenced = true

SWEP.SilencerModel = { type = "Model", model = "models/weapons/_bo2_attach/mac_bo2_snipersil.mdl", bone = "tag_weapon", rel = "", pos = Vector(23.315, 0.085, 1.072), angle = Angle(0, 0, 0), size = Vector(0.349, 0.349, 0.349), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},active = false }

SWEP.VElements = {
	//["original_rtcircle"] = { type = "Model", model = "models/rtcircle.mdl", bone = "tag_weapon", rel = "", pos = Vector(-1.721, -0.03, 5.497), angle = Angle(0, 180, 0), size = Vector(0.303, 0.303, 0.303), color = Color(255, 255, 255, 255), surpresslightning = false, material = "!tfa_rtmaterial", skin = 0, bodygroup = {},active = true },
	//["bo2_acog_sprite"] = { type = "Sprite", sprite = "scope/gdcw_acog", bone = "tag_weapon", rel = "bo2_acog", pos = Vector(-1.928, -0.11, 1.21), size = { x = 1, y = 1 }, color = Color(255, 255, 255, 255), nocull = true, additive = true, vertexalpha = true, vertexcolor = true, ignorez = false,active = false},
	//["bo2_acog"] = { type = "Model", model = "models/weapons/_bo2_attach/mac_bo2_acog.mdl", bone = "tag_weapon", rel = "", pos = Vector(2.153, 0.079, 4.081), angle = Angle(0, 0, 0), size = Vector(0.398, 0.398, 0.398), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},active = false },
	["silencer"] = { type = "Model", model = "models/weapons/_bo2_attach/mac_bo2_snipersil.mdl", bone = "tag_weapon", rel = "", pos = Vector(23.315, 0.085, 1.072), angle = Angle(0, 0, 0), size = Vector(0.349, 0.349, 0.349), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},active = false }
	//["bo2_dualband_rtcircle"] = { type = "Model", model = "models/rtcircle.mdl", bone = "tag_weapon", rel = "bo2_dualband", pos = Vector(-1.757, -0.12, 1.039), angle = Angle(0, 180, 0), size = Vector(0.231, 0.231, 0.231), color = Color(255, 255, 255, 255), surpresslightning = false, material = "!tfa_rtmaterial", skin = 0, bodygroup = {},active = false },
	//["bo2_dualband"] = { type = "Model", model = "models/weapons/_bo2_attach/mac_bo2_dualband.mdl", bone = "tag_weapon", rel = "", pos = Vector(1.335, 0.079, 4.432), angle = Angle(0, 0, 0), size = Vector(0.398, 0.398, 0.398), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},active = false },
	//["bo2_cpu"] = { type = "Model", model = "models/weapons/_bo2_attach/mac_bo2_balcpu.mdl", bone = "tag_weapon", rel = "", pos = Vector(-0.299, 0.085, 5.855), angle = Angle(0, 0, 0), size = Vector(0.252, 0.252, 0.252), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},active = false },
	//["bo2_sil"] = { type = "Model", model = "models/weapons/_bo2_attach/mac_bo2_snipersil.mdl", bone = "tag_weapon", rel = "", pos = Vector(23.315, 0.085, 1.072), angle = Angle(0, 0, 0), size = Vector(0.349, 0.349, 0.349), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},active = false }
}

-- SWEP.BodyGroups = {
-- 	[1] = 1,
-- 	[2] = 1,
-- }

SWEP.Attachments = {
	[3] = {
		header = "Sight",
		offset = {0, 0},
		atts = {"bo2_acog","bo2_dualband","bo2_cpu"}
	},
	[4] = {
		header = "Silencer",
		offset = {0, 0},
		atts = {"bo2_sil","bo2_quickdraw","bo2_stock"}
	},
	[5] = {
		header = "Other",
		offset = {0, 0},
		atts = {"bo2_bigammo_nomdl","bo2_fastmag"}
	},
	[6] = {
		header = "Ammo",
		offset = {0, 0},
		atts = {"am_match","bo2_fmj"}
	}
}
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI -- ANI = mdl, HYBRID = ani + lua, Lua = lua only

SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "sprint", --Number for act, String/Number for sequence
		["is_idle"] = true
	}
}
SWEP.Offset = {
        Pos = {
        Up = 0,
        Right = 1,
        Forward = -2,
        },
        Ang = {
        Up = 0,
        Right = -9,
        Forward = 180,
        },
		Scale = 1.0
}
SWEP.ScopeReticule = ("scope/scope_xpr50")

local ceedee = {}

SWEP.RTMaterialOverride = -1 --the number of the texture, which you subtract from GetAttachment

SWEP.RTOpaque = true

local g36
if surface then
	g36 = surface.GetTextureID("scope/gdcw_scopesight") --the texture you vant to use
end
SWEP.Secondary.ScopeZoom = 8 --IMPORTANT BIT
SWEP.RTScopeAttachment = 0
SWEP.ScopeAngleTransforms = {}
SWEP.ScopeOverlayTransformMultiplier = 1
SWEP.ScopeOverlayTransforms = {0, 0}

SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_R_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(-2, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(2, 0, 0), angle = Angle(0, 0, 0) }
}
