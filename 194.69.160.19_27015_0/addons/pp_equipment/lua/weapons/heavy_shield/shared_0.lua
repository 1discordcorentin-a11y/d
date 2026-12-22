-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/heavy_shield/shared.lua
include( "pp/equipment/modules/shields/sh_config.lua" )
include( "pp/equipment/modules/shields/sh_bs_lang.lua" )

SWEP.PrintName = "Bouclier Lourd"
SWEP.Author	= "D3G"
SWEP.Instructions = "Bouclier lourd"
SWEP.Spawnable = true
SWEP.AdminOnly = true

-- Le moteur ouvre une passe de première personne. Le modèle de référence
-- est remplacé dans cette seule passe par la tenue et le bouclier portés.
SWEP.ViewModel = "models/weapons/c_arms_citizen.mdl"
SWEP.ViewModelFOV = 83
SWEP.UseHands = true
SWEP.WorldModel = "models/bshields/hshield.mdl"

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom	= false

SWEP.Slot = 5
SWEP.SlotPos = 0
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Category = "Projet Patate"
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.HitDistance = 55

local SwingSound = Sound( "WeaponFrag.Throw" )
local HitSound = Sound( "Flesh.ImpactHard" )

function SWEP:Initialize()
	self:SetHoldType("melee2")
end

function SWEP:DrawWorldModel()
end
if CLIENT then
    function SWEP:PreDrawViewModel(vm,weapon,ply,flags)
        if bshields.FirstPerson then return bshields.FirstPerson(self,vm,ply,flags) end
        return true
    end
end

local function bsGetHoldType(ply)
	if (ply:LookupAttachment( "anim_attachment_RH" )>0 and !bshields.config.pmodels[ply:GetModel()] ) then return {1,"anim_attachment_RH"} end
	if (ply:LookupAttachment( "forward" )>0) then return {2,"forward"} end
	return {3, "anim_attachment_head"}
end

function SWEP:DrawHUD() end

function SWEP:Deploy()

	if SERVER then
		local owner = self.Owner
		local holdtype = bsGetHoldType(owner)
		bshield_remove(owner)
		owner.bs_type = 2
		owner.bs_shield = ents.Create("bs_hshield")
		owner.bs_shield:SetCollisionGroup( COLLISION_GROUP_DEBRIS  )
		owner.bs_shield:SetMoveType( MOVETYPE_NONE )
		owner.bs_shield:SetPos(owner:GetPos())
		owner.bs_shield:SetParent( owner, owner:LookupAttachment(holdtype[2]))
		owner.bs_shield:SetLocalAngles( bshields.shields[holdtype[1]][1].angles )
		owner.bs_shield:SetLocalPos( bshields.shields[holdtype[1]][1].position )
		bshields.MarkShield(owner.bs_shield,owner)
		owner.bs_shield:Spawn()
		net.Start( "bs_shield_info" )
		net.WriteUInt( owner.bs_shield:EntIndex(), 16 )
		net.Send( owner )
	end
end
local function canRam(ply)
	return true
end

-- Le bouclier lourd n'offre aucune interaction avec les portes.
function SWEP:PrimaryAttack() end

function SWEP:SecondaryAttack() end

if CLIENT then return end

function SWEP:Holster()
	bshield_remove(self.Owner)
	return true
end
function SWEP:OnRemove()
	bshield_remove(self.Owner)
	return true
end
function SWEP:OnDrop()
	bshield_remove(self.Owner)
	return true
end

