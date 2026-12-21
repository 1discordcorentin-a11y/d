-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_glock.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_colt1911")
end


SWEP.PrintName="Glock 18"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=22


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_dmg_glock.mdl")
SWEP.WorldModel=Model("models/weapons/w_dmg_glock.mdl")

SWEP.HoldType="pistol"


SWEP.Primary.Ammo="pistol"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=32
SWEP.Primary.DefaultClip=64

SWEP.Primary.RPM=1200
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=12


SWEP.Primary.SpreadHip=0.03
SWEP.Primary.SpreadIronSights=0.02


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="Dmgfok_glock.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(-1,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(1,2,0.5)
SWEP.SightsAng=Vector()

SWEP.RunSightsPos=Vector(0.4751,0,1.8442)
SWEP.RunSightsAng=Vector(-17.6945,-1.4012,0)
end

list.Add("NPCUsableWeapons",{class="m9k_glock",title=SWEP.PrintName,category="M9K"})
