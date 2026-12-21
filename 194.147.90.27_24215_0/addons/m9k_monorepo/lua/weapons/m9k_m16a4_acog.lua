-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m16a4_acog.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m16a4_acog")
end

SWEP.DrawCrosshair=true


SWEP.PrintName="M16A4 ACOG"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=35


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_M16_acog.mdl")
SWEP.WorldModel=Model("models/weapons/w_dmg_m16ag.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=850
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.015
SWEP.Primary.SpreadIronSights=0.01


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.6


SWEP.Primary.Sound="Dmgfok_M16A4.Single"


SWEP.Secondary.ScopeZoom=4
SWEP.Secondary.UseACOG=true

SWEP.ScopeScale=0.5
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2.275,-2.9708,0.5303)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-3.0328,0,0)
SWEP.RunSightsAng=Vector(-20.2146,-36.522,10)
end

list.Add("NPCUsableWeapons",{class="m9k_m16a4_acog",title=SWEP.PrintName,category="M9K"})
