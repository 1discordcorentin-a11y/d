-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_mp9.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_mp9")
end


SWEP.PrintName="MP9"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=49


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_b_t_mp9.mdl")
SWEP.WorldModel=Model("models/weapons/w_brugger_thomet_mp9.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=900
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=20


SWEP.Primary.SpreadHip=0.023
SWEP.Primary.SpreadIronSights=0.014


SWEP.Primary.KickUp=0.2
SWEP.Primary.KickDown=0.1
SWEP.Primary.KickHorizontal=0.2


SWEP.Primary.Sound="Weapon_mp9.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false
SWEP.AlwaysSilenced=true

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,1,0)

SWEP.SightsPos=Vector(2,0,0.5)
SWEP.SightsAng=Vector(0,1,0)

SWEP.RunSightsPos=Vector(-3.708,-6.172,0)
SWEP.RunSightsAng=Vector(-7.661,-62.523,0)
end

list.Add("NPCUsableWeapons",{class="m9k_mp9",title=SWEP.PrintName,category="M9K"})
