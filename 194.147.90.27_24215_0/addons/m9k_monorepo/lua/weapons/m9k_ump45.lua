-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_ump45.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_ump45")
end


SWEP.PrintName="HK UMP45"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=55


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_hk_ump_45.mdl")
SWEP.WorldModel=Model("models/weapons/w_hk_ump45.mdl")

SWEP.HoldType="smg"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=25
SWEP.Primary.DefaultClip=50

SWEP.Primary.RPM=600
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=20


SWEP.Primary.SpreadHip=0.028
SWEP.Primary.SpreadIronSights=0.018


SWEP.Primary.KickUp=0.2
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.45


SWEP.Primary.Sound="m9k_hk_ump45.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(1,0,0.5)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-3.386,-4.488,1.18)
SWEP.RunSightsAng=Vector(-17.362,-48.78,0)
end

list.Add("NPCUsableWeapons",{class="m9k_ump45",title=SWEP.PrintName,category="M9K"})
