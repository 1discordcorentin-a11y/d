-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_davy_crockett.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_davy_crockett")
end


SWEP.PrintName="Davy Crockett"
SWEP.Author="TankNut"

SWEP.Category="M9K Specialties"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=4
SWEP.SlotPos=31


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_RL7.mdl")
SWEP.WorldModel=Model("models/weapons/w_rl7.mdl")

SWEP.HoldType="rpg"


SWEP.Primary.Ammo="Nuclear_Warhead"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=1
SWEP.Primary.DefaultClip=1

SWEP.Primary.RPM=20


SWEP.Primary.KickUp=0
SWEP.Primary.KickDown=0
SWEP.Primary.KickHorizontal=0


SWEP.Primary.Sound="RPGF.single"


SWEP.Secondary.IronFOV=40


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(3,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(3,-3,0.5)
SWEP.SightsAng=Vector(0,0,-5)

SWEP.RunSightsPos=Vector(2.4946,-1.5644,1.699)
SWEP.RunSightsAng=Vector(-20.1104,35.1164,-12.959)
end

SWEP.VElements={{
Model="models/Failure/MK6/m62.mdl",
Bone="Rocket",
Pos=Vector(-0.093,7.412,-0.005),
Ang=Angle(-45,0,90),
Scale=Vector(0.449,0.449,0.449)
}}

SWEP.WElements={{
Model="models/failure/mk6/m62.mdl",
Bone="ValveBiped.Bip01_R_Hand",
Pos=Vector(28.054,-1,-5.1),
Ang=Angle(90,0,0),
Scale=Vector(0.504,0.504,0.504)
}}

local cvar_Allowed=GetConVar("DavyCrockettAllowed")
local cvar_AdminOnly=GetConVar("DavyCrocketAdminOnly")
local cvar_Timer=GetConVar("M9K_Davy_Crockett_Timer")

function SWEP:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Bool","Bricked")
self:NetworkVar("Float","DeployTimer")
end

function SWEP:Deploy()
BaseClass.Deploy(self)

























return true
end

function SWEP:CanPrimaryAttack()
if self:GetBricked()||self:GetDeployTimer()>CurTime()then
 return false
 end

 return BaseClass.CanPrimaryAttack(self)
end

function SWEP:Think()
BaseClass.Think(self)





















end

function SWEP:SetWeaponAnim(act,time)
if act==ACT_VM_IDLE then return end

 return BaseClass.SetWeaponAnim(self,act,time)
end

function SWEP:FireWeapon()











self:AddRecoil()
end

list.Add("NPCUsableWeapons",{class="m9k_davy_crockett",title=SWEP.PrintName,category="M9K"})
