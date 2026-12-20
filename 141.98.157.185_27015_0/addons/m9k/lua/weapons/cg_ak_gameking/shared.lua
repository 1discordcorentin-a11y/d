-- oink.industries
-- lua source: addons/m9k/lua/weapons/cg_ak_gameking/shared.lua
SWEP.Gun = ("cg_ak_gameking")
SWEP.Category				= "Cloud Gaming"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.PrintName				= "AK47 | Game King"

SWEP.Slot				= 2
SWEP.SlotPos				= 3
SWEP.DrawAmmo				= true
SWEP.DrawWeaponInfoBox		= false
SWEP.BounceWeaponIcon   	= false
SWEP.DrawCrosshair			= true
SWEP.Weight					= 43
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.HoldType 				= "ar2"

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/v_ak_gameking.mdl"
SWEP.UseHands				= true
SWEP.WorldModel				= "models/w_ak_gameking.mdl"
SWEP.ShowWorldModel			= true
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("gc/gk_fire_combo.wav")
SWEP.SoundLevel			= 100
SWEP.Primary.SilencedSound 	= Sound("")
SWEP.Primary.TickDelay			= 2
SWEP.Primary.ClipSize			= 25
SWEP.Primary.DefaultClip		= 25
SWEP.Primary.KickUp				= 0.15
SWEP.Primary.KickDown			= 0.2
SWEP.Primary.KickHorizontal		= 0.3
SWEP.Primary.Automatic			= true
SWEP.Primary.Ammo			= "ar2"

SWEP.SelectiveFire		= true
SWEP.CanBeSilenced		= false

SWEP.Secondary.IronFOV			= 55
SWEP.data 				= {}
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots   = 1
SWEP.Primary.Damage		= 33
SWEP.Primary.Spread		= 0.02
SWEP.Primary.IronAccuracy = 0.015

SWEP.DeployDelay = 0.5

SWEP.SightsPos = Vector(0, 1, -0.05)
SWEP.SightsAng = Vector(0, 0, 0)
SWEP.AdsInTime = 0.3
SWEP.AdsOutTime = 0.3
SWEP.RunSightsPos = Vector(0.804, -9.648, -1)
SWEP.RunSightsAng = Vector(-12.664, 49.245, -15.478)

SWEP.SeqIdle = "idle"
SWEP.SeqDraw = "draw"
SWEP.DrawFps = 24
SWEP.DrawSeqTime = 0.5
SWEP.DrawSound = "gc/Power_on.WAV"
SWEP.HolsterSound = "gc/pause.WAV"
SWEP.SeqFire = "fire"
SWEP.FireFps = 60
SWEP.SeqReload = "reload_empty_mw2"
SWEP.ReloadFps = 24
SWEP.ReloadTime = 3.25
SWEP.SeqReloadEmpty = "reload_empty_mw2"
SWEP.ReloadEmptyFps = 24
SWEP.ReloadEmptyTime = 3.25

SWEP.ReloadSoundEvents = {
	{0.54, "545/p04_ar_akilo105_inspect_maghit.wav"},
	{0.7, "545/p04_ar_akilo105_reload_magout.wav"},
	{1.2, "545/p04_ar_akilo105_inspect_maghit.wav"},
	{1.39, "545/p04_ar_akilo105_reload_magin.wav"},
	{2.01, "545/p04_ar_akilo105_reload_empty_boltpull.wav"},
	{2.17, "545/p04_ar_akilo105_reload_empty_boltrelease.wav"},
	{2.32, {"gc/powerup.wav", "gc/item_box.wav", "gc/pipe.wav"}, 95},
	{2.52, "545/p04_ar_akilo105_reload_end.wav", 85},
}

SWEP.ReloadEmptySoundEvents = SWEP.ReloadSoundEvents

SWEP.VMSkin = 5
SWEP.VMBodygroups = {["tag_screen"] = 1}

SWEP.MagModel = "models/mag/ak_gk_mag.mdl"

SWEP.WorldModelOffsets = {
	Bone = "tag_sling",
	Angles = Angle(0, 95, -90),
	Pos = Vector(-5, 0, 10)
}

SWEP.GripPoseParameters = {"grip_ang_offset", "grip_smg_pose_offset", "grip_vert_offset", "grip_vert_smg_offset",
"grip_vert_pro_offset", "grip_vert_pro_smg_offset", "grip_smg_anggrip_offset"}

SWEP.VMIdleOffsets = {
	Angles = Angle(0, 0, -2),
	Pos = Vector(0, 1, -0.5)
}

SWEP.VMAimOffsets = {
	Pos = Vector(0, 1, -0.05)
}

CG_MWM9K_Setup(SWEP)

