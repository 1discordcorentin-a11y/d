-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_psg1.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_psg1")
end


SWEP.PrintName="PSG-1"
SWEP.Author="TankNut"

SWEP.Category="M9K Sniper Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=45


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_psg1_snipe.mdl")
SWEP.WorldModel=Model("models/weapons/w_hk_psg1.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="SniperPenetratedRound"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=10
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=500
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=90


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.0001


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=1
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="Weapon_psg_1.Single"


SWEP.Secondary.ScopeZoom=9
SWEP.Secondary.UseMilDot=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(1,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(5.2,0,1.16)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(0.3095,-0.0514,0.3965)
SWEP.RunSightsAng=Vector(-19.8471,-33.9181,10)
end

list.Add("NPCUsableWeapons",{class="m9k_psg1",title=SWEP.PrintName,category="M9K"})
