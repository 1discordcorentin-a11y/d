-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_contender.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_contender")
end


SWEP.PrintName="Thompson Contender G2"
SWEP.Author="TankNut"

SWEP.Category="M9K Sniper Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=40


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_contender2.mdl")
SWEP.WorldModel=Model("models/weapons/w_g2_contender.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="SniperPenetratedRound"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=35
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=85


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.00015


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=1
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="contender_g2.Single"


SWEP.Secondary.ScopeZoom=9
SWEP.Secondary.UseMilDot=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.BoltAction=true

 do

 SWEP.CustomIdlePos=Vector(0,0,-2)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-3,-0.857,0.36)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(0,0,-1)
SWEP.RunSightsAng=Vector(-20,0,0)
end
