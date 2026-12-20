-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_m1a/shared.lua
SWEP.Gun = ("m9k_m1a")
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
DEFINE_BASECLASS("bobs_scoped_base")

sound.Add({
	name = "CG_M1A.Single",
	channel = CHAN_WEAPON,
	volume = 1,
	level = 75,
	pitch = {97, 103},
	sound = "weapons/cg_m1a/m1a_fire_silenced_close1.ogg"
})

SWEP.Category				= "M9K Sniper Rifles"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1"
SWEP.ShellEjectAttachment			= "2"
SWEP.PrintName				= "M1A"
SWEP.Slot				= 3
SWEP.SlotPos				= 46
SWEP.DrawAmmo				= true
SWEP.DrawWeaponInfoBox		= false
SWEP.BounceWeaponIcon   	= false
SWEP.DrawCrosshair			= false
SWEP.XHair					= false
SWEP.Weight				= 50
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.BoltAction				= false
SWEP.HoldType 				= "rpg"

SWEP.ViewModelFOV			= 62
SWEP.ViewModelFlip			= false
SWEP.UseHands				= true
SWEP.ViewModel				= "models/weapons/cg_m1a/c_m1a.mdl"
SWEP.WorldModel				= "models/weapons/w_snip_m14sp.mdl"
SWEP.Base 				= "bobs_scoped_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

SWEP.Primary.Sound			= Sound("CG_M1A.Single")
SWEP.Primary.RPM				= 500
SWEP.Primary.ClipSize			= 8
SWEP.Primary.DefaultClip			= 8
SWEP.Primary.KickUp				= 1.5
SWEP.Primary.KickDown			= 1.5
SWEP.Primary.KickHorizontal		= 0.5
SWEP.Primary.Automatic			= false
SWEP.Primary.Ammo			= "ar2"

SWEP.Secondary.ScopeZoom			= 3
SWEP.Secondary.UseACOG			= false
SWEP.Secondary.UseMilDot		= true
SWEP.Secondary.UseSVD			= false
SWEP.Secondary.UseParabolic		= false
SWEP.Secondary.UseElcan			= false
SWEP.Secondary.UseGreenDuplex	= false
SWEP.Secondary.UseAimpoint		= false
SWEP.Secondary.UseMatador		= false

SWEP.data 				= {}
SWEP.data.ironsights		= 1
SWEP.ScopeScale 			= 0.7
SWEP.ReticleScale 			= 0.6

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 95
SWEP.Primary.Spread		= 0.01
SWEP.Primary.IronAccuracy = 0.0001

SWEP.IronSightsPos = Vector(-3.71, -5.9, 1.24)
SWEP.IronSightsAng = Vector(0, 0, 0)
SWEP.SightsPos = Vector(-3.71, -5.9, 1.24)
SWEP.SightsAng = Vector(0, 0, 0)
SWEP.RunSightsPos = Vector(-1.1, -4, -2.53)
SWEP.RunSightsAng = Vector(-22.42, 35.3, -50.87)

SWEP.BodyGroups = {
	[1] = 1,
	[2] = 1,
	[3] = 1,
	[4] = 1,
	[7] = 1,
}

local function Part(model, bone, pos)
	return {
		type = "Model",
		model = model,
		bone = bone,
		rel = "",
		pos = pos,
		angle = Angle(0, -90, 0),
		size = Vector(1, 1, 1),
		color = Color(255, 255, 255, 255),
		surpresslightning = false,
		material = "",
		skin = 0,
		bodygroup = {}
	}
end

SWEP.VElements = {
	["mag"] = Part("models/weapons/cg_m1a/mag_20.mdl", "mod_magazine", Vector(0, 0, 0)),
	["gas_lock"] = Part("models/weapons/cg_m1a/gas_lock.mdl", "mod_barrel", Vector(0, 16.55, 0.225)),
	["front_sight"] = Part("models/weapons/cg_m1a/front_sight.mdl", "mod_barrel", Vector(0, 16.89, 0.885)),
	["suppressor"] = Part("models/weapons/cg_m1a/suppressor.mdl", "mod_barrel", Vector(0, 17.25, 0.225)),
	["rings"] = Part("models/weapons/cg_m1a/rings.mdl", "mod_mount", Vector(-0.8, -1, 1.1)),
	["scope"] = Part("models/weapons/cg_m1a/scope.mdl", "mod_mount", Vector(-0.8, 1.5, 2.685)),
}

local ACTIVE_POS = Vector(-0.7, -3.1, -0.35)
local WORLD_POS = Vector(-12, 5.5, -4.5)
local WORLD_ANG = Angle(-7, 0, 180)
local SOUND_PATH = "weapons/cg_m1a/"

local RELOAD_SOUNDS = {
	[ACT_VM_RELOAD] = {
		{0.48, "m1a_magrelease_button.ogg"},
		{0.62, "m1a_mag_out.ogg"},
		{1.97, "m1a_mag_in.ogg"},
	},
	[ACT_VM_RELOAD_EMPTY] = {
		{0.4, "m1a_magrelease_button.ogg"},
		{0.45, "m1a_mag_out.ogg"},
		{1.46, "m1a_mag_in.ogg"},
		{2.37, "ak_jam_stuckbolt_in3.ogg"},
		{2.61, "m1a_slider_down.ogg"},
	},
}

local EMPTY_RELOAD_MAG_HIDE = {0.8, 1.1}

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
		SWEP.Primary.DefaultClip = 8
	end
end

if GetConVar("M9KUniqueSlots") != nil then
	if not (GetConVar("M9KUniqueSlots"):GetBool()) then
		SWEP.SlotPos = 2
	end
end

