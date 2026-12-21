-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m416.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m416")
end


SWEP.PrintName="HK 416"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=36


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_hk416rif.mdl")
SWEP.WorldModel=Model("models/weapons/w_hk_416.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=800
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.6


SWEP.Primary.Sound="hk416weapon.UnsilSingle"
SWEP.Primary.SilencedSound="hk416weapon.SilencedSingle"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=true

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,0,0)
SWEP.SightsAng=Vector(1)

SWEP.RunSightsPos=Vector(1.125,-0.866,0.5)
SWEP.RunSightsAng=Vector(-18.08,30.59,-5)
end

list.Add("NPCUsableWeapons",{class="m9k_m416",title=SWEP.PrintName,category="M9K"})
