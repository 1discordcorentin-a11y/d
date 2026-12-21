-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m60.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m60")
end


SWEP.PrintName="M60 Machine Gun"
SWEP.Author="TankNut"

SWEP.Category="M9K Machine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=34


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_m60machinegun.mdl")
SWEP.WorldModel=Model("models/weapons/w_m60_machine_gun.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=200
SWEP.Primary.DefaultClip=400

SWEP.Primary.RPM=575
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=33


SWEP.Primary.SpreadHip=0.035
SWEP.Primary.SpreadIronSights=0.025


SWEP.Primary.KickUp=0.6
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weapon_M_60.Single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(-1,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-2,0,1.5)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(3,-3,-0.82)
SWEP.RunSightsAng=Vector(0,44.18,0)
end

list.Add("NPCUsableWeapons",{class="m9k_m60",title=SWEP.PrintName,category="M9K"})
