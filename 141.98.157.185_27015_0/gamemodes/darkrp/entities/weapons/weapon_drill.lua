-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_drill.lua
AddCSLuaFile()

if CLIENT then
	SWEP.WepSelectIcon = surface.GetTextureID("weapons/swep")
	killicon.Add("weapon_drill", "weapons/swep", Color(255, 128, 128, 128))
end

SWEP.PrintName = "Drill"
SWEP.Category = "CG"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Instructions = "Left click on a vault door to place the drill!"

SWEP.Slot = 2
SWEP.SlotPos = 5
SWEP.DrawCrosshair = true
SWEP.DrawAmmo = false
SWEP.BounceWeaponIcon = false
SWEP.DrawWeaponInfoBox = true

SWEP.HoldType = "slam"
SWEP.ViewModelFlip = false
SWEP.UseHands = true
SWEP.ViewModel = Model("models/dannio/cloudgaming/minidrill_c_hands.mdl")
SWEP.WorldModel = Model("models/dannio/cloudgaming/minidrillentity.mdl")

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Base = "weapon_base"

SWEP.HandsModel = Model("models/dannio/cloudgaming/minidrill_c_hands.mdl")

function SWEP:Initialize()
	self:SetWeaponHoldType(self.HoldType)
end

function SWEP:RemoveHandsModel()
	if IsValid(self.HandsEnt) then
		self.HandsEnt:Remove()
	end
	self.HandsEnt = nil
end

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()
	if !IsValid(owner) then
		self:RemoveHandsModel()
		self:DrawModel()
		return
	end

	if !IsValid(self.HandsEnt) then
		self.HandsEnt = ClientsideModel(self.HandsModel)
		if !IsValid(self.HandsEnt) then return end
		self.HandsEnt:AddEffects(EF_BONEMERGE)
	end

	if self.HandsEnt:GetParent() != owner then
		self.HandsEnt:SetParent(owner)
	end
end

function SWEP:Holster()
	self:RemoveHandsModel()
	return true
end

function SWEP:OnRemove()
	self:RemoveHandsModel()
end

function SWEP:PlayViewSequence(name)
	local owner = self:GetOwner()
	if !IsValid(owner) then return 0 end
	local vm = owner:GetViewModel()
	if !IsValid(vm) then return 0 end
	local seq = vm:LookupSequence(name)
	if !seq || seq == -1 then return 0 end
	vm:SendViewModelMatchingSequence(seq)
	return vm:SequenceDuration(seq)
end

function SWEP:Deploy()
	self:SetWeaponHoldType(self.HoldType)
	local dur = self:PlayViewSequence("deploy")
	self:SetNextPrimaryFire(CurTime() + math.max(dur, 0.5))
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	self:PlayViewSequence("place")

	if CLIENT then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local tr = owner:GetEyeTrace()
	local ent = tr.Entity
	if not IsValid(ent) or ent:GetClass() != "bank_vault_door" then
		DarkRP.NotifyWithID(owner, "You can only use the drill on a vault door!", "Printer")
		return
	end
	if owner:GetPos():DistToSqr(ent:GetPos()) > 12500 then
		DarkRP.NotifyWithID(owner, "Get closer to the vault!", "Printer")
		return
	end
	ent:StartDrill(owner, tr)
end

function SWEP:SecondaryAttack()
	return
end

function SWEP:Reload()
	return
end

Crafting.RegisterRecipe("weapon_drill", {
	["bronze_ore"] = 8,
	["silver_ore"] = 6,
	["gold_ore"] = 4,
	["platinum_ore"] = 3,
}, "Bank Drill", "Drills open the bank vault door.", "weapon_drill", "weapon_drill", "models/dannio/cloudgaming/minidrillentity.mdl", "Tools")

