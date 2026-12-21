-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_scar.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_scar")
end


SWEP.PrintName="SCAR"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=37


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_fnscarh.mdl")
SWEP.WorldModel=Model("models/weapons/w_fn_scar_h.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=625
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.01


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="Wep_fnscarh.single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,0,-0.5)
SWEP.SightsAng=Vector(2,0,0)

SWEP.RunSightsPos=Vector(6.063,-1.969,0)
SWEP.RunSightsAng=Vector(-11.655,57.597,3.582)
end

list.Add("NPCUsableWeapons",{class="m9k_scar",title=SWEP.PrintName,category="M9K"})
