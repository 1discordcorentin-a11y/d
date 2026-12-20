-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_vector_km/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("m9k_vector_km") -- must be the name of your swep but NO CAPITALS!
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
SWEP.Category				= "M9K Submachine Guns"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "KRISS Vector KM"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 59			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "smg"		-- how others view you carrying the weapon
SWEP.UseHands				= true
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV			= 64
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/v_vector_km.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/w_vector_km.mdl"	-- Weapon world model
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("Vector_km_fire")		-- Script that calls the primary fire sound
SWEP.Primary.RPM			= 700			-- This is in Rounds Per Minute
SWEP.Primary.TickDelay = 1
SWEP.Primary.ClipSize			= 32
SWEP.Primary.DefaultClip		= 32
SWEP.Primary.KickUp				= 0.6
SWEP.Primary.KickDown			= 0.2
SWEP.Primary.KickHorizontal		= 0.2
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "smg1"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.SelectiveFire		= true

SWEP.Secondary.IronFOV			= 70		-- How much you 'zoom' in. Less is more!

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 25
SWEP.Primary.Spread		= 0.014
SWEP.Primary.IronAccuracy = 0.014
SWEP.Primary.PenetrationMultiplier = 0.9

-- Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector(0, 2, -0.08)
SWEP.IronSightsAng = Vector(0, 0, 0)
SWEP.SightsPos = Vector(0, 2, -0.08)
SWEP.SightsAng = Vector(0, 0, 0)
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(0, 0, 0)

SWEP.ReloadSound = true
SWEP.EventTable = {
	[ACT_VM_RELOAD] = {
		{type = "sound", time = 0, value = Sound("wfoly_plr_sm_victor_reload_01")},
		{type = "sound", time = 0.433, value = Sound("wfoly_plr_sm_victor_reload_02")},
		{type = "sound", time = 0.767, value = Sound("wfoly_plr_sm_victor_reload_03")},
		{type = "sound", time = 1.433, value = Sound("wfoly_plr_sm_victor_reload_04")},
		{type = "sound", time = 1.767, value = Sound("wfoly_plr_sm_victor_reload_05")},
		{type = "sound", time = 2.2, value = Sound("wfoly_plr_sm_victor_reload_06")},
		{type = "sound", time = 2.467, value = Sound("wfoly_plr_sm_victor_reload_07")},
	}
}

function SWEP:StartReload()
	local vm = self.Owner:GetViewModel()
	local empty = self.Weapon:Clip1() <= 0
	self.Weapon:DefaultReload(ACT_VM_RELOAD)
	local waitdammit = 2.6
	if IsValid(vm) then
		local seq = vm:LookupSequence(empty && "reload_empty" || "reload")
		if seq && seq > -1 then
			vm:SendViewModelMatchingSequence(seq)
			waitdammit = vm:SequenceDuration()
		end
	end
	if self:GetIronsights() then
		self:AimOut()
	end
	self:SetReloading(true)
	if CLIENT then
		LocalPlayer():DrawViewModel(true)
	end
	self.ResetSights = CurTime() + waitdammit
	timer.Simple(waitdammit + .1, function()
		if IsValid(self) then
			self:FinishReload()
		end
	end)
end

function SWEP:DrawWorldModel()
	local bone = self:LookupBone("tag_sling")
	if bone && bone > 0 then
		if IsValid(self:GetOwner()) then
			self:ManipulateBoneAngles(bone, Angle(0, 100, -90))
			self:ManipulateBonePosition(bone, Vector(4, -4, -2.5))
		else
			self:ManipulateBoneAngles(bone, angle_zero)
			self:ManipulateBonePosition(bone, vector_origin)
		end
		self:SetupBones()
	end
	self:DrawModel()
	if !IsValid(self.WMMagModel) then
		self.WMMagModel = self:CreateMagModel(self, RENDERGROUP_OPAQUE)
	end
	if IsValid(self.WMMagModel) then
		self.WMMagModel:DrawModel()
	end
end

DEFINE_BASECLASS("bobs_gun_base")

function SWEP:PrimaryAttack()
	local clip = self:Clip1()
	BaseClass.PrimaryAttack(self)
	if self:Clip1() < clip then
		local now = CurTime()
		if now - (self.LastShotTime || 0) > 0.25 then
			self.Weapon:EmitSound("weap_victor_fire_first_plr")
		end
		self.LastShotTime = now
		self.Weapon:EmitSound("Atmo_AR4.Outside")
		self.Weapon:EmitSound("Reflection_AR.Outside")
		local vm = IsValid(self.Owner) && self.Owner:GetViewModel()
		if IsValid(vm) then
			local seq = vm:LookupSequence("fire")
			if seq && seq > -1 then
				vm:SendViewModelMatchingSequence(seq)
			end
		end
	end
end

local HIP_POS = Vector(1, 2.5, -0.75)
local HIP_ANG = Angle(-0.7, 0.75, 0)

function SWEP:GetViewModelPosition(pos, ang)
	pos, ang = BaseClass.GetViewModelPosition(self, pos, ang)
	local target = (self:GetIronsights() && !self.Owner:IsSprinting()) && 0 || 1
	local frac = self.HipFrac || 1
	frac = frac + (target - frac) * math.Clamp(FrameTime() * 10, 0, 1)
	self.HipFrac = frac
	if IsValid(self.Owner) then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			vm:SetPoseParameter("aim_offset", 1 - frac)
		end
	end
	if frac > 0.001 then
		ang = ang * 1
		ang:RotateAroundAxis(ang:Right(), HIP_ANG.p * frac)
		ang:RotateAroundAxis(ang:Up(), HIP_ANG.y * frac)
		pos = pos + ang:Right() * (HIP_POS.x * frac) + ang:Forward() * (HIP_POS.y * frac) + ang:Up() * (HIP_POS.z * frac)
	end
	return pos, ang
end

if CLIENT then
	SWEP.MagModel = "models/mag/vector_mag_km.mdl"

	function SWEP:CreateMagModel(parent, rendergroup)
		local mag = ClientsideModel(self.MagModel, rendergroup)
		if !IsValid(mag) then return end
		mag:AddEffects(EF_BONEMERGE)
		mag:AddEffects(EF_BONEMERGE_FASTCULL)
		mag:SetParent(parent)
		mag:SetNoDraw(true)
		return mag
	end

	function SWEP:PostDrawViewModel(vm)
		if !IsValid(self.VMMagModel) then
			self.VMMagModel = self:CreateMagModel(vm, RENDERGROUP_VIEWMODEL)
		end
		if IsValid(self.VMMagModel) then
			self.VMMagModel:DrawModel()
		end
	end

	function SWEP:Holster()
		if IsValid(self.VMMagModel) then
			self.VMMagModel:Remove()
		end
		return BaseClass.Holster(self)
	end

	function SWEP:OnRemove()
		if IsValid(self.VMMagModel) then
			self.VMMagModel:Remove()
		end
		if IsValid(self.WMMagModel) then
			self.WMMagModel:Remove()
		end
		return BaseClass.OnRemove(self)
	end
end

