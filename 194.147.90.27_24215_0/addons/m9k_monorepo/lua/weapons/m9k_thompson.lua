-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_thompson.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_thompson")
end


SWEP.PrintName="Tommy Gun"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=54


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_tommy_g.mdl")
SWEP.WorldModel=Model("models/weapons/w_tommy_gun.mdl")

SWEP.HoldType="smg"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=75
SWEP.Primary.DefaultClip=150

SWEP.Primary.RPM=575
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=22


SWEP.Primary.SpreadHip=0.03
SWEP.Primary.SpreadIronSights=0.019


SWEP.Primary.KickUp=0.7
SWEP.Primary.KickDown=0.6
SWEP.Primary.KickHorizontal=0.65


SWEP.Primary.Sound="Weapon_tmg.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-2)
SWEP.CustomIdleAng=Vector(0,-5,0)

SWEP.SightsPos=Vector(2,0,-1)
SWEP.SightsAng=Vector(0,-5,0)

SWEP.RunSightsPos=Vector(-2.3095,0,0)
SWEP.RunSightsAng=Vector(-19.8471,-33.9181,10)
end

list.Add("NPCUsableWeapons",{class="m9k_thompson",title=SWEP.PrintName,category="M9K"})
