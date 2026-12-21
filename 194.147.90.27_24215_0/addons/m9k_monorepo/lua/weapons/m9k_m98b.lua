-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m98b.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m98b")
end


SWEP.PrintName="Barret M98B"
SWEP.Author="TankNut"

SWEP.Category="M9K Sniper Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=44


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_m98bravo.mdl")
SWEP.WorldModel=Model("models/weapons/w_barrett_m98b.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="SniperPenetratedRound"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=10
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=50
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=90


SWEP.Primary.SpreadHip=0.001
SWEP.Primary.SpreadIronSights=0.0001


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=1
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="M98.Single"


SWEP.Secondary.ScopeZoom=9
SWEP.Secondary.UseParabolic=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.BoltAction=true

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-2.196,-2,1)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(3.714,-2.714,-0.5)
SWEP.RunSightsAng=Vector(-7,43,0)
end

list.Add("NPCUsableWeapons",{class="m9k_m98b",title=SWEP.PrintName,category="M9K"})
