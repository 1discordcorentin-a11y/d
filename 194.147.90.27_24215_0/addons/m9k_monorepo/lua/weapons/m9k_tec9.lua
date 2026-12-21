-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_tec9.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_tec9")
end


SWEP.PrintName="TEC-9"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=53


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_tec_9_smg.mdl")
SWEP.WorldModel=Model("models/weapons/w_intratec_tec9.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=32
SWEP.Primary.DefaultClip=64

SWEP.Primary.RPM=825
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=17


SWEP.Primary.SpreadHip=0.029
SWEP.Primary.SpreadIronSights=0.019


SWEP.Primary.KickUp=0.2
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.1


SWEP.Primary.Sound="Weapon_Tec9.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(1,0,-1)
SWEP.CustomIdleAng=Vector(0,-1,0)

SWEP.SightsPos=Vector(2.5,0,0)
SWEP.SightsAng=Vector(0,-1,0)

SWEP.RunSightsPos=Vector(-5.434,-1.181,-1)
SWEP.RunSightsAng=Vector(-6.89,-42.166,0)
end

list.Add("NPCUsableWeapons",{class="m9k_tec9",title=SWEP.PrintName,category="M9K"})
