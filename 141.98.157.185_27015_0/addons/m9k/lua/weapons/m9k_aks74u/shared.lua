-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_aks74u/shared.lua
SWEP.Gun = ("m9k_aks74u")
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
DEFINE_BASECLASS("bobs_gun_base")

sound.Add({
	name = "CG_AKS74U.Single",
	channel = CHAN_USER_BASE+10,
	volume = 1.0,
	sound = "weapons/cg_aks74u/aks74u_fire.ogg"
})

SWEP.Category				= "M9K Assault Rifles"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1"
SWEP.ShellEjectAttachment			= "2"
SWEP.PrintName				= "AKS-74U"
SWEP.Slot				= 2
SWEP.SlotPos				= 24
SWEP.DrawAmmo				= true
SWEP.DrawWeaponInfoBox		= false
SWEP.BounceWeaponIcon   	= false
SWEP.DrawCrosshair			= true
SWEP.Weight				= 30
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.HoldType 				= "ar2"

SWEP.ViewModelFOV			= 62
SWEP.ViewModelFlip			= false
SWEP.UseHands				= true
SWEP.ViewModel				= "models/weapons/cg_aks74u/c_aks74u.mdl"
SWEP.WorldModel				= "models/weapons/w_tct_ak47.mdl"
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("CG_AKS74U.Single")
SWEP.Primary.RPM			= 900
SWEP.Primary.ClipSize			= 32
SWEP.Primary.DefaultClip		= 32
SWEP.Primary.KickUp				= 0.6
SWEP.Primary.KickDown			= 0.2
SWEP.Primary.KickHorizontal		= 0.2
SWEP.Primary.Automatic			= true
SWEP.Primary.Ammo			= "smg1"

SWEP.Secondary.IronFOV			= 60

SWEP.data 				= {}
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 23
SWEP.Primary.Spread		= 0.02
SWEP.Primary.IronAccuracy = 0.014

SWEP.IronSightsPos = Vector(-3.472, -0.12, 0.66)
SWEP.IronSightsAng = Vector(0, 0, 0)
SWEP.SightsPos = Vector(-3.472, -0.12, 0.66)
SWEP.SightsAng = Vector(0, 0, 0)
SWEP.RunSightsPos = Vector(-1.1, -2.6, -2.88)
SWEP.RunSightsAng = Vector(-22.42, 35.3, -50.87)

SWEP.BodyGroups = {
	[2] = 1,
	[3] = 3,
}

local MODEL_PATH = "models/weapons/cg_aks74u/"

local function Part(model, bone, pos, ang)
	return {
		type = "Model",
		model = MODEL_PATH .. model,
		bone = bone,
		rel = "",
		pos = pos,
		angle = ang,
		size = Vector(1, 1, 1),
		color = Color(255, 255, 255, 255),
		surpresslightning = false,
		material = "",
		skin = 0,
		bodygroup = {}
	}
end

SWEP.VElements = {
	["muzzle"] = Part("muzzle.mdl", "mod_muzzle", Vector(0, 0.1, 0), Angle(0, -90, 0)),
	["grip"] = Part("grip.mdl", "mod_pistol_grip", Vector(0, 0, 0), Angle(0, 0, 0)),
	["handguard"] = Part("handguard.mdl", "mod_gas_block", Vector(0, -0.475, -0.45), Angle(0, 0, 0)),
	["mag"] = Part("mag_30.mdl", "mod_magazine", Vector(0, 0, -0.2), Angle(0, 0, 0)),
	["okp7"] = Part("okp7.mdl", "mod_reciever", Vector(0, -5, -0.18), Angle(0, -90, 0)),
}

local ACTIVE_POS = Vector(-0.7, -4.5, 0)
local WORLD_POS = Vector(-8.3, 5.5, -6)
local WORLD_ANG = Angle(-7, 0, 180)
local SOUND_PATH = "weapons/cg_aks74u/"

local RELOAD_SOUNDS = {
	[ACT_VM_RELOAD] = {
		{0.41, "ak74_magrelease_button.ogg"},
		{0.67, "ak74_magout_plastic.ogg"},
		{2.11, "ak74_magin_plastic.ogg"},
	},
	[ACT_VM_RELOAD_EMPTY] = {
		{0.22, "ak74_magrelease_button.ogg"},
		{0.3, "ak74_magout_plastic.ogg"},
		{1.7, "ak74_magin_plastic.ogg"},
		{3.07, "ak74_slider_up.ogg"},
		{3.33, "ak74_slider_down.ogg"},
	},
}

local EMPTY_RELOAD_MAG_HIDE = {0.7, 1.02}

local function OffsetFrom(pos, ang, offsetPos, offsetAng)
	local newPos = pos + ang:Forward() * offsetPos.x + ang:Right() * offsetPos.y + ang:Up() * offsetPos.z
	local newAng = Angle(ang.p, ang.y, ang.r)
	newAng:RotateAroundAxis(newAng:Up(), offsetAng.y)
	newAng:RotateAroundAxis(newAng:Right(), offsetAng.p)
	newAng:RotateAroundAxis(newAng:Forward(), offsetAng.r)
	return newPos, newAng
end

function SWEP:IsStillReloading()
	return IsValid(self) && IsValid(self.Owner) && self.Owner:GetActiveWeapon() == self && self:GetReloading()
end

function SWEP:PlayReloadSounds(act)
	for _, event in ipairs(RELOAD_SOUNDS[act]) do
		timer.Simple(event[1], function()
			if !self:IsStillReloading() then return end
			self:EmitSound(SOUND_PATH .. event[2], 65)
		end)
	end
end

function SWEP:HideMagDuringEmptyReload()
	local mag = self.VElements && self.VElements["mag"]
	if !mag then return end
	timer.Simple(EMPTY_RELOAD_MAG_HIDE[1], function()
		if IsValid(self) then mag.hide = true end
	end)
	timer.Simple(EMPTY_RELOAD_MAG_HIDE[2], function()
		if IsValid(self) then mag.hide = false end
	end)
end

function SWEP:StartReload()
	local act = self.Weapon:Clip1() == 0 && ACT_VM_RELOAD_EMPTY || ACT_VM_RELOAD
	BaseClass.StartReload(self)

	if SERVER then
		self:PlayReloadSounds(act)
	elseif act == ACT_VM_RELOAD_EMPTY && IsFirstTimePredicted() then
		self:HideMagDuringEmptyReload()
	end
end

function SWEP:ResetViewModelBodygroups()
	local owner = self.Owner
	local vm = IsValid(owner) && owner:IsPlayer() && owner:GetViewModel()
	if !IsValid(vm) then return end
	for id in pairs(self.BodyGroups) do
		vm:SetBodygroup(id, 0)
	end
end

function SWEP:Holster(...)
	self:ResetViewModelBodygroups()
	return BaseClass.Holster(self, ...)
end

function SWEP:OnRemove()
	self:ResetViewModelBodygroups()
	if CLIENT && IsValid(self.WorldRifle) then
		self.WorldRifle:Remove()
	end
	return BaseClass.OnRemove(self)
end

function SWEP:GetViewModelPosition(pos, ang)
	pos, ang = BaseClass.GetViewModelPosition(self, pos, ang)
	return pos + ang:Right() * ACTIVE_POS.x + ang:Forward() * ACTIVE_POS.y + ang:Up() * ACTIVE_POS.z, ang
end

if CLIENT then
	local RETICLE = Material("models/weapons/cg_aks74u/okp7_reticle")
	local RETICLE_DISTANCE = 100
	local RETICLE_SIZE = 385 * RETICLE_DISTANCE / 9000
	local STENCIL_REF = 77

	function SWEP:Initialize()
		BaseClass.Initialize(self)
		self:CreateWorldRifle()
	end

	function SWEP:CreateWorldRifle()
		local rifle = ClientsideModel(self.ViewModel, RENDER_GROUP_OPAQUE_ENTITY)
		if !IsValid(rifle) then return end
		rifle:SetNoDraw(true)
		for id, value in pairs(self.BodyGroups) do
			rifle:SetBodygroup(id, value)
		end
		rifle:ResetSequence(rifle:LookupSequence("idle"))
		self.WorldRifle = rifle
	end

	function SWEP:DrawReticle()
		local element = self.VElements["okp7"]
		local sight = element && element.modelEnt
		if !IsValid(sight) then return end

		render.SetStencilEnable(true)
		render.SetStencilWriteMask(255)
		render.SetStencilTestMask(255)
		render.SetStencilReferenceValue(STENCIL_REF)
		render.SetStencilCompareFunction(STENCIL_ALWAYS)
		render.SetStencilPassOperation(STENCIL_REPLACE)
		render.SetStencilFailOperation(STENCIL_KEEP)
		render.SetStencilZFailOperation(STENCIL_REPLACE)
		render.SetBlend(0)
		sight:DrawModel()
		render.SetBlend(1)
		render.SetStencilCompareFunction(STENCIL_EQUAL)
		render.SetStencilPassOperation(STENCIL_KEEP)
		render.SetStencilZFailOperation(STENCIL_KEEP)

		local ang = sight:GetAngles()
		local center = EyePos() + ang:Forward() * RETICLE_DISTANCE
		local up = ang:Up() * (RETICLE_SIZE / 2)
		local right = ang:Right() * (RETICLE_SIZE / 2)
		cam.IgnoreZ(true)
		render.SetMaterial(RETICLE)
		render.DrawQuad(center + up - right, center + up + right, center - up + right, center - up - right, color_white)
		cam.IgnoreZ(false)
		render.SetStencilEnable(false)
	end

	function SWEP:ViewModelDrawn(vm)
		BaseClass.ViewModelDrawn(self, vm)
		if self:GetIronsights() then
			self:DrawReticle()
		end
	end

	function SWEP:DrawWorldModel()
		local owner = self.Owner
		local rifle = self.WorldRifle
		local hand = IsValid(owner) && owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local handMatrix = hand && owner:GetBoneMatrix(hand)
		if !handMatrix || !IsValid(rifle) then
			self:DrawModel()
			return
		end

		local pos, ang = OffsetFrom(handMatrix:GetTranslation(), handMatrix:GetAngles(), WORLD_POS, WORLD_ANG)
		rifle:SetPos(pos)
		rifle:SetAngles(ang)
		rifle:SetupBones()
		rifle:DrawModel()

		for _, element in pairs(self.VElements) do
			local part = element.modelEnt
			local bone = !element.hide && IsValid(part) && rifle:LookupBone(element.bone)
			local boneMatrix = bone && rifle:GetBoneMatrix(bone)
			if boneMatrix then
				local partPos, partAng = OffsetFrom(boneMatrix:GetTranslation(), boneMatrix:GetAngles(), element.pos, element.angle)
				part:SetPos(partPos)
				part:SetAngles(partAng)
				part:DrawModel()
			end
		end
	end
end

if GetConVar("M9KDefaultClip") == nil then
	print("M9KDefaultClip is missing! You may have hit the lua limit!")
else
	if GetConVar("M9KDefaultClip"):GetInt() != -1 then
		SWEP.Primary.DefaultClip = 32
	end
end

if GetConVar("M9KUniqueSlots") != nil then
	if not (GetConVar("M9KUniqueSlots"):GetBool()) then
		SWEP.SlotPos = 2
	end
end

