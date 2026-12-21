-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_dragunov.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_dragunov")
end


SWEP.PrintName="SVD Dragunov"
SWEP.Author="TankNut"

SWEP.Category="M9K Sniper Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=4
SWEP.SlotPos=41


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_dragunov02.mdl")
SWEP.WorldModel=Model("models/weapons/w_svd_dragunov.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="SniperPenetratedRound"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=10
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=400
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=90


SWEP.Primary.SpreadHip=0.01
SWEP.Primary.SpreadIronSights=0.00012


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.6
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weapon_svd01.Single"


SWEP.Secondary.ScopeZoom=9
SWEP.Secondary.UseSVD=true

SWEP.ScopeScale=0.7
SWEP.ReticleScale=0.6


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(1,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1.241,-1.476,0)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(3.934,-0.41,-1)
SWEP.RunSightsAng=Vector(-11.476,35,0)
end

list.Add("NPCUsableWeapons",{class="m9k_dragunov",title=SWEP.PrintName,category="M9K"})
