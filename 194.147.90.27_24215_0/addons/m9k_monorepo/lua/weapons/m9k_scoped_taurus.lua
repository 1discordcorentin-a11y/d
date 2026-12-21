-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_scoped_taurus.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_scoped_taurus")
end

SWEP.DrawCrosshair=true


SWEP.PrintName="Raging Bull - Scoped"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=32


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_raging_bull_scoped.mdl")
SWEP.WorldModel=Model("models/weapons/w_raging_bull_scoped.mdl")

SWEP.HoldType="revolver"


SWEP.Primary.Ammo="357"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=6
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=115
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=31


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.0001


SWEP.Primary.KickUp=10
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="weapon_r_bull.single"


SWEP.Secondary.ScopeZoom=3
SWEP.Secondary.UseMilDot=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,1,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2.773,0,0.846)
SWEP.SightsAng=Vector(-0.157,0,0)

SWEP.RunSightsPos=Vector(0,2.95,0)
SWEP.RunSightsAng=Vector(-13.197,5.737,0)
end

list.Add("NPCUsableWeapons",{class="m9k_scoped_taurus",title=SWEP.PrintName,category="M9K"})
