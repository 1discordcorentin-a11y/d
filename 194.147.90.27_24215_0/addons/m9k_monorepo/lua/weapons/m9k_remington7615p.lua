-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_remington7615p.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_remington7615p")
end


SWEP.PrintName="Remington 7615P"
SWEP.Author="TankNut"

SWEP.Category="M9K Sniper Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=46


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_remington_7615p.mdl")
SWEP.WorldModel=Model("models/weapons/w_remington_7615p.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="SniperPenetratedRound"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=10
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=50
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=80


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.001


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=1
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="7615p_remington.Single"


SWEP.Secondary.ScopeZoom=10
SWEP.Secondary.UseMilDot=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.BoltAction=true

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(3.079,-1.333,0.437)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-2.3095,0.0514,0)
SWEP.RunSightsAng=Vector(-15.8471,-33.9181,10)
end

list.Add("NPCUsableWeapons",{class="m9k_remington7615p",title=SWEP.PrintName,category="M9K"})
