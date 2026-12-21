-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_kac_pdw.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_kac_pdw")
end


SWEP.PrintName="KAC PDW"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=44


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_kac_pdw1.mdl")
SWEP.WorldModel=Model("models/weapons/w_kac_pdw.mdl")

SWEP.HoldType="smg"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=600
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=15


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=0.1
SWEP.Primary.KickDown=0.1
SWEP.Primary.KickHorizontal=0.2


SWEP.Primary.Sound="KAC_PDW.Single"
SWEP.Primary.SilencedSound="KAC_PDW.SilentSingle"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=true

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(1,0,0)

SWEP.SightsPos=Vector(1,0,-0.5)
SWEP.SightsAng=Vector(2)

SWEP.RunSightsPos=Vector(-4.646,-4.173,0)
SWEP.RunSightsAng=Vector(-10.197,-53.189,0)
end

list.Add("NPCUsableWeapons",{class="m9k_kac_pdw",title=SWEP.PrintName,category="M9K"})
