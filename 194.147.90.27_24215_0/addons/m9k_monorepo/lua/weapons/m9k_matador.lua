-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_matador.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_scoped_base")

SWEP.Base="m9k_scoped_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_matador")
end


SWEP.PrintName="Matador"
SWEP.Author="TankNut"

SWEP.Category="M9K Specialties"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=4
SWEP.SlotPos=33


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_MAT.mdl")
SWEP.WorldModel=Model("models/weapons/w_GDCW_MATADOR_RL.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="RPG_Round"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=1
SWEP.Primary.DefaultClip=4

SWEP.Primary.RPM=60


SWEP.Primary.KickUp=2
SWEP.Primary.KickDown=1
SWEP.Primary.KickHorizontal=1


SWEP.Primary.Sound="MATADORF.single"


SWEP.Secondary.ScopeZoom=4
SWEP.Secondary.UseMatador=true

SWEP.ScopeScale=1
SWEP.ReticleScale=0.5


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.BoltAction=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-3.0556,-8.6664,1.4751)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(1.4946,0,-0.5)
SWEP.RunSightsAng=Vector(-20.1104,35.1164,-12.959)
end

function SWEP:FireWeapon()













self:AddRecoil()
end

list.Add("NPCUsableWeapons",{class="m9k_matador",title=SWEP.PrintName,category="M9K"})
