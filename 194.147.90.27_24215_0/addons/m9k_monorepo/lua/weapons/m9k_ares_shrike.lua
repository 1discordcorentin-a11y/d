-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_ares_shrike.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_ares_shrike")
end


SWEP.PrintName="Ares Shrike"
SWEP.Author="TankNut"

SWEP.Category="M9K Machine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=39


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_ares_shrike01.mdl")
SWEP.WorldModel=Model("models/weapons/w_ares_shrike.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=200
SWEP.Primary.DefaultClip=400

SWEP.Primary.RPM=650
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.03
SWEP.Primary.SpreadIronSights=0.02


SWEP.Primary.KickUp=0.6
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weapon_shrk.Single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,-1,0)
SWEP.SightsAng=Vector(0.119,-0.019,0)

SWEP.RunSightsPos=Vector(1.639,-3.444,0)
SWEP.RunSightsAng=Vector(-7.46,47.048,0)
end

list.Add("NPCUsableWeapons",{class="m9k_ares_shrike",title=SWEP.PrintName,category="M9K"})
