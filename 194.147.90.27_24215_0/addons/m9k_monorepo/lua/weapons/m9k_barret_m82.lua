-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_barret_m82.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_barret_m82")
end


SWEP.PrintName="Barret M82"
SWEP.Author="TankNut"

SWEP.Category="M9K Sniper Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=51


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_50calm82.mdl")
SWEP.WorldModel=Model("models/weapons/w_barret_m82.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="SniperPenetratedRound"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=10
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=200
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=110


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.00001


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=1
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="BarretM82.Single"


SWEP.Secondary.ScopeZoom=9
SWEP.Secondary.UseParabolic=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2.894,0,1.7624)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-2.3095,-1.0514,0.3965)
SWEP.RunSightsAng=Vector(-19.8471,-33.9181,10)
end

list.Add("NPCUsableWeapons",{class="m9k_barret_m82",title=SWEP.PrintName,category="M9K"})
