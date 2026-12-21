-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_fg42.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_fg42")
end


SWEP.PrintName="FG 42"
SWEP.Author="TankNut"

SWEP.Category="M9K Machine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=33


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_rif_fg42.mdl")
SWEP.WorldModel=Model("models/weapons/w_fg42.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=20
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=900
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=33


SWEP.Primary.SpreadHip=0.035
SWEP.Primary.SpreadIronSights=0.01


SWEP.Primary.KickUp=0.5
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.4


SWEP.Primary.Sound="FG42_weapon.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(-0.5,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(1,0,1)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-5.738,-1.803,0)
SWEP.RunSightsAng=Vector(-7.46,-47.624,0)
end

list.Add("NPCUsableWeapons",{class="m9k_fg42",title=SWEP.PrintName,category="M9K"})
