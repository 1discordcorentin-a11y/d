-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_proxy_mine.lua
AddCSLuaFile()

SWEP.m_WeaponDeploySpeed=10

 do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_proxy_mine")
end

SWEP.BounceWeaponIcon=false
SWEP.DrawWeaponInfoBox=false

SWEP.PrintName="Prox Mine"
SWEP.Author="TankNut"

SWEP.Category="M9K Specialties"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=4
SWEP.SlotPos=26

SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70
SWEP.ViewModel=Model("models/weapons/v_px.mdl")
SWEP.WorldModel=Model("models/weapons/w_px.mdl")

SWEP.Primary.Ammo="ProxMine"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=1

SWEP.Secondary.Ammo=""
SWEP.Secondary.Automatic=false
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=0

function SWEP:Initialize()
self:SetHoldType("slam")
end

function SWEP:SetupDataTables()
self:NetworkVar("Float","FinishPlant")
end

function SWEP:Deploy()
self:SetHoldType("slam")
self:SendWeaponAnim(ACT_VM_DRAW)
self:SetNextPrimaryFire(CurTime()+self:SequenceDuration())

return true
end

function SWEP:Holster()
self:SetFinishPlant(0)

return true
end

function SWEP:PrimaryAttack()
self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

self:SetFinishPlant(CurTime()+self:SequenceDuration())
self:SetNextPrimaryFire(math.huge)
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:PlantMine()
self:TakePrimaryAmmo(1)

local ply=self:GetOwner()

ply:SetAnimation(PLAYER_ATTACK1)

self:SendWeaponAnim(ACT_VM_DRAW)
self:SetNextPrimaryFire(CurTime()+self:SequenceDuration())
self:SetNextSecondaryFire(CurTime())








































end

function SWEP:Think()
local time=self:GetFinishPlant()
local ct=CurTime()

if time>0&&time<=ct then
 self:SetFinishPlant(0)
self:PlantMine()
end
end

function SWEP:OnReloaded()
self:SetWeaponHoldType(self:GetHoldType())
end
