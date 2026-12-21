-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_damascus.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_melee_base")

SWEP.Base="m9k_melee_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_damascus")
end


SWEP.PrintName="Damascus Sword"
SWEP.Author="TankNut"

SWEP.Category="M9K Specialties"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=0
SWEP.SlotPos=21


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_dmascus.mdl")
SWEP.WorldModel=Model("models/weapons/w_damascus_sword.mdl")

SWEP.HoldType="melee2"

SWEP.BaseData={}
SWEP.AttackData={
{
Delay=0.23,
Window=0.15,
Damage=75,
DamageType=DMG_SLASH,
CanBackstab=false,
Sound="weapons/blades/woosh.ogg",
StabSound="weapons/blades/swordchop.ogg",
WallSound="weapons/blades/hitwall.ogg",
Range=62,
Hull=5
}
}

SWEP.BlockInput=IN_ATTACK2
SWEP.BlockTime=0.2
SWEP.BlockAmount=0.8

 do
 SWEP.BlockPos=Vector(-1.267,-15.895,-7.205)
SWEP.BlockAng=Vector(70,-27.234,70)
end

function SWEP:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Bool","AltSlash")
end

function SWEP:PrimaryAttack()
local sequence=self:GetAltSlash()&&"midslash2"||"midslash1"

self:StartAttack(1,sequence,0.4)
self:SetAltSlash(!self:GetAltSlash())
end
