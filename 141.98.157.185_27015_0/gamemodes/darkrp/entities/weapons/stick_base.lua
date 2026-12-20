-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/stick_base.lua
AddCSLuaFile()

if CLIENT then
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

DEFINE_BASECLASS("weapon_darkrp_base")

SWEP.Author = "roast"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.IconLetter = ""

SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.AnimPrefix = "stunstick"

SWEP.AdminOnly = true

SWEP.StickColor = Color(255, 255, 255)

SWEP.ViewModel = Model("models/weapons/v_stunbaton.mdl")
SWEP.WorldModel = Model("models/weapons/w_stunbaton.mdl")

SWEP.Primary.Sound = Sound("weapons/stunstick/stunstick_swing1.wav")

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

local stunstickMaterials
function SWEP:Initialize()
    self:SetHoldType("melee")
	if CLIENT then
		stunstickMaterials = stunstickMaterials or {}
		local materialName = "darkrp/" .. self:GetClass()
		if stunstickMaterials[materialName] then return end

		CreateMaterial(materialName, "VertexLitGeneric", {
			["$basetexture"] = "models/debug/debugwhite",
			["$surfaceprop"] = "metal",
			["$envmap"] = "env_cubemap",
			["$envmaptint"] = "[ .5 .5 .5 ]",
			["$selfillum"] = 0,
			["$model"] = 1
		}):SetVector("$color2", self.StickColor:ToVector())

		stunstickMaterials[materialName] = true
	end
end

function SWEP:Deploy()
	if !IsValid(self.Owner) then return false end

    if SERVER then
        self:SetMaterial("!darkrp/" .. self:GetClass())
    end

	local vm = self.Owner:GetViewModel()
	if IsValid(vm) then
		vm:SendViewModelMatchingSequence(vm:LookupSequence('idle01'))
	end

    return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:GetOwner():SetAnimation(PLAYER_ATTACK1)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self.Weapon:EmitSound(self.Primary.Sound)
	self.Weapon:SendWeaponAnim(ACT_VM_HITCENTER)
end

function SWEP:PreDrawViewModel(vm)
    for i = 9, 15 do
        vm:SetSubMaterial(i, "!darkrp/" .. self:GetClass())
    end
end

function SWEP:ViewModelDrawn(vm)
    if not IsValid(vm) then return end
    vm:SetSubMaterial() -- clear sub-materials
end

function SWEP:OnRemove(wep)
	if not IsValid(self.Owner) then return true end
	
	if IsValid(wep) and string.find(wep:GetClass(), "stick", 0, true) then return true end
	
	self:SetMaterial('')
end

function SWEP:Holster(wep)
	self:OnRemove(wep)
	return true
end
