-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m24.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m24")
end


SWEP.PrintName="M24"
SWEP.Author="TankNut"

SWEP.Category="M9K Sniper Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=43


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_dmg_m24s.mdl")
SWEP.WorldModel=Model("models/weapons/w_snip_m24_6.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="SniperPenetratedRound"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=5
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=40
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=97


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.000115


SWEP.Primary.KickUp=0.6
SWEP.Primary.KickDown=0.6
SWEP.Primary.KickHorizontal=0.6


SWEP.Primary.Sound="Dmgfok_M24SN.Single"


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

SWEP.SightsPos=Vector(2.894,0,1.7624)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-2.3095,-2.0514,1)
SWEP.RunSightsAng=Vector(-19.8471,-33.9181,10)
end

list.Add("NPCUsableWeapons",{class="m9k_m24",title=SWEP.PrintName,category="M9K"})
