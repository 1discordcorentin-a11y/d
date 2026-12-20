-- oink.industries
-- lua source: addons/tfa_ray_gun_cold_war/lua/weapons/tfa_cd_bocw_raygun/shared.lua
SWEP.TFADataVersion             = 1

SWEP.Base                       = "tfa_gun_base"

SWEP.Category                   = "TFA COD Black Ops Cold War"
SWEP.SubCategory                = "Wonder Weapons"

SWEP.Manufacturer               = "Treyarch"
SWEP.Author                     = "Chtidino"

SWEP.Spawnable                  = true

if CLIENT then
	killicon.Add( "tfa_cd_bocw_raygun", "models/weapons/chtidino/bocw/c_raygun/icon_raygun_kill.vmt", Color( 255, 255, 255, 255 ) )
	SWEP.WepSelectIcon		= surface.GetTextureID( "models/weapons/chtidino/bocw/c_raygun/icon_raygun_selection.vmt" )
end

SWEP.DrawCrosshairIronSights    = false

SWEP.PrintName                  = "Ray Gun"

SWEP.Slot                       = 3
SWEP.SlotPos                    = 4
SWEP.Weight                     = 115

SWEP.Type                       = "Pistol"

SWEP.Primary.RPM                = 181
SWEP.Primary.Damage             = 50
SWEP.Primary.Automatic          = true

SWEP.Primary.Projectile         = "tfa_cd_bocw_raygun_projectile"
SWEP.Primary.ProjectileVelocity = 5000

SWEP.Primary.FiresUnderwater    = true

SWEP.Primary.Sound              = Sound("tfa_cd_bocw_raygun.shoot")
SWEP.LowAmmoSound               = Sound("tfa_cd_bocw_raygun.low_ammo")
SWEP.LastAmmoSound              = Sound("tfa_cd_bocw_raygun.last_ammo")

SWEP.CanJam                     = false

SWEP.Primary.ClipSize           = 20
SWEP.Primary.DefaultClip        = 160
SWEP.Primary.Ammo               = "GaussEnergy"
SWEP.Primary.DisableChambering  = true

SWEP.MuzzleFlashEffect          = "tfa_cd_muzzleflash_bocw_raygun"

SWEP.Primary.Spread             = .05
SWEP.Primary.IronAccuracy       = .0

SWEP.Primary.DisplayFalloff     = false

SWEP.ViewModel          = "models/weapons/chtidino/bocw/c_raygun.mdl"
SWEP.ViewModelFOV       = 75
SWEP.UseHands           = true

SWEP.ViewModelPosition  = Vector(0.5, 0, 0)
SWEP.ViewModelAngle     = Vector(0, 0, 0)

SWEP.SprintViewModelPosition    = Vector(0, 0, 0)
SWEP.SprintViewModelAngle       = Vector(-20, 15, -20)

SWEP.CrouchViewModelPosition    = Vector(0, 0, 1)
SWEP.CrouchViewModelAngle       = Vector(0, 0, -10)

SWEP.IronSightsPosition         = Vector(-4.9, 0, -0.62)
SWEP.IronSightsAngle            = Vector(2, 0, 0)

SWEP.InspectPos                 = Vector(8, -12, 4)
SWEP.InspectAng                 = Vector(7.5, 60, 10)

SWEP.Secondary.OwnerFOV         = 65

SWEP.WorldModel                 = "models/weapons/chtidino/bocw/w_raygun.mdl"
SWEP.HoldType = "pistol"

function SWEP:PreSpawnProjectile(ent)
	ent.NZ_IsPaped = self.NZ_IsPaped
end

function SWEP:PostSpawnProjectile(ent)
	local ang = self:GetOwner():GetAimVector():Angle()
	local dir = ang:Forward()
	dir:Mul((self:GetStatL("Primary.ProjectileVelocity")/FrameTime()) * FrameTime())
	ent.Dir = dir
end

SWEP.StatusLengthOverride = {
	[ACT_VM_RELOAD] = 3.00,
}

SWEP.Sprint_Mode                = TFA.Enum.LOCOMOTION_ANI
SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "sprint_loop", -- Number for act, String/Number for sequence
		["is_idle"] = true
	}, -- looping animation
}

SWEP.EventTable = {
	[ACT_VM_RELOAD] = {
		{ ["time"] = 15 / 30, ["type"] = "sound", ["value"] = Sound("tfa_cd_bocw_raygun.open") },
		{ ["time"] = 17 / 30, ["type"] = "lua", ["value"] = function(wep, viewmodel, ifp) wep.Skin = 1 wep:ClearStatCache("Skin") end, ["client"] = true, ["server"] = true},
		{ ["time"] = 36 / 30, ["type"] = "sound", ["value"] = Sound("tfa_cd_bocw_raygun.out") },
		{ ["time"] = 58 / 30, ["type"] = "sound", ["value"] = Sound("tfa_cd_bocw_raygun.in") },
		{ ["time"] = 87 / 30, ["type"] = "sound", ["value"] = Sound("tfa_cd_bocw_raygun.in") },
		{ ["time"] = 105 / 30, ["type"] = "sound", ["value"] = Sound("tfa_cd_bocw_raygun.close") },
		{ ["time"] = 107 / 30, ["type"] = "lua", ["value"] = function(wep, viewmodel, ifp) wep.Skin = 0 wep:ClearStatCache("Skin") end, ["client"] = true, ["server"] = true},
	},
	[ACT_VM_DRAW_DEPLOYED] = {
		{ ["time"] = 1 / 30, ["type"] = "lua", ["value"] = function(wep, viewmodel, ifp) wep.Skin = 1 wep:ClearStatCache("Skin") end, ["client"] = true, ["server"] = true},
		{ ["time"] = 17 / 30, ["type"] = "sound", ["value"] = Sound("tfa_cd_bocw_raygun.first_draw_1") },
		{ ["time"] = 19 / 30, ["type"] = "lua", ["value"] = function(wep, viewmodel, ifp) wep.Skin = 2 wep:ClearStatCache("Skin") end, ["client"] = true, ["server"] = true},
		{ ["time"] = 32 / 30, ["type"] = "sound", ["value"] = Sound("tfa_cd_bocw_raygun.first_draw_2") },
		{ ["time"] = 32 / 30, ["type"] = "lua", ["value"] = function(wep, viewmodel, ifp) wep.Skin = 0 wep:ClearStatCache("Skin") end, ["client"] = true, ["server"] = true},
	},
	[ACT_VM_FIDGET] = {
		{ ["time"] = 6 / 30, ["type"] = "sound", ["value"] = Sound("tfa_cd_bocw_raygun.inspect_1") },
		{ ["time"] = 44 / 30, ["type"] = "sound", ["value"] = Sound("tfa_cd_bocw_raygun.inspect_2") },
	},
	[ACT_VM_HOLSTER] = {
		{ ["time"] = 1 / 30, ["type"] = "lua", ["value"] = function(wep, viewmodel, ifp) wep.Skin = 0 wep:ClearStatCache("Skin") end, ["client"] = true, ["server"] = true},
	},
	[ACT_VM_DRAW] = {
		{ ["time"] = 1 / 30, ["type"] = "lua", ["value"] = function(wep, viewmodel, ifp) wep.Skin = 0 wep:ClearStatCache("Skin") end, ["client"] = true, ["server"] = true},
	},
}

--NZombies--
SWEP.NZPaPName = "Porter's X2 Ray Gun"
SWEP.Primary.MaxAmmo = 160
SWEP.NZ_IsPaped = false
SWEP.NZ_Rarity = "unique"
--SWEP.NZ_Rarity = "unique"
--SWEP.NZ_Base_Price = 5000

SWEP.Advance_camo_v = true
SWEP.Advance_camo_1_v_mats = {1}
SWEP.Advance_camo_2_v_mats = {}
SWEP.Advance_camo_3_v_mats = {}
SWEP.v_old_camo_1 = {}
SWEP.v_old_camo_2 = {}
SWEP.v_old_camo_3 = {}
SWEP.Advance_camo_w = true
SWEP.Advance_camo_1_w_mats = {1}
SWEP.Advance_camo_2_w_mats = {}
SWEP.Advance_camo_3_w_mats = {}
SWEP.w_old_camo_1 = {}
SWEP.w_old_camo_2 = {}
SWEP.w_old_camo_3 = {}

function SWEP:NZMaxAmmo()

	local ammo_type = self:GetPrimaryAmmoType() or self.Primary.Ammo

    if SERVER then
        self.Owner:SetAmmo( self.Primary.MaxAmmo, ammo_type )
		self:SetClip1( self.Primary.ClipSize )
    end
end

function SWEP:OnPaP()

	self.NZ_IsPaped = true

	self.Primary_TFA.Damage = 80
	self.Primary_TFA.ClipSize = 40
	self.Primary_TFA.MaxAmmo = 200
	
	self.MuzzleFlashEffect = "tfa_cd_muzzleflash_bocw_raygun_pap"
	
	if nzWeps and !nzWeps.rarity_data then
		if nzMapping.Settings.papcamo and nzMapping.Settings.papcamo != "weapon camo" then
			self.Weapon:SetMaterial(nzMapping.Settings.papcamo)
		else
			self.Weapon:SetMaterial("models/xqm/lightlinesred_tool.vmt")
		end
	end
	
	self:ClearStatCache()
	
	return true
	
end

function SWEP:PreDrawViewModel( vm, wep, ply )
	if nzWeps and !nzWeps.rarity_data then
		if self.NZ_IsPaped and nzMapping.Settings.papcamo and nzMapping.Settings.papcamo != "weapon camo" then
			self.Owner:GetViewModel():SetSubMaterial(0, nzMapping.Settings.papcamo)
		elseif self.NZ_IsPaped then
			self.Owner:GetViewModel():SetSubMaterial(0, "models/xqm/lightlinesred_tool.vmt")
		else
			self.Owner:GetViewModel():SetSubMaterial(0, nil)
		end
	end
end

function SWEP:PostDrawViewModel( vm, wep, ply )
	self.Holster = function()
		if wep:GetClass() != "nz_perk_bottle" then 
			vm:SetMaterial("")
		end
	end
end

