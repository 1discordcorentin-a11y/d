-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_mp7.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_mp7")
end

SWEP.DrawCrosshair=true


SWEP.PrintName="HK MP7"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=48


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_mp7_silenced.mdl")
SWEP.WorldModel=Model("models/weapons/w_mp7_silenced.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=950
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=24


SWEP.Primary.SpreadHip=0.023
SWEP.Primary.SpreadIronSights=0.014


SWEP.Primary.KickUp=0.5
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weapon_MP7.single"


SWEP.Secondary.ScopeZoom=4
SWEP.Secondary.UseAimpoint=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false
SWEP.AlwaysSilenced=true
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,-2,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(3,-5,1.5)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-3.1731,-5.3573,1.4608)
SWEP.RunSightsAng=Vector(-18.7139,-48.1596,0)
end

list.Add("NPCUsableWeapons",{class="m9k_mp7",title=SWEP.PrintName,category="M9K"})
