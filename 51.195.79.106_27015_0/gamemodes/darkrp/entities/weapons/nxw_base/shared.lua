-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_base/shared.lua
AddCSLuaFile()
AddCSLuaFile("sh_shooting.lua")
AddCSLuaFile("sh_render.lua")
AddCSLuaFile("cl_hud.lua")
AddCSLuaFile("sh_effects.lua")
AddCSLuaFile("sh_sound.lua")
AddCSLuaFile("sh_attachments.lua")
AddCSLuaFile("cl_gui.lua")
AddCSLuaFile("gui/CustomizationMenu.lua")

include("sh_shooting.lua")
include("sh_render.lua")
include("sh_effects.lua")
include("sh_sound.lua")
include("sh_attachments.lua")

if CLIENT then
	include("cl_hud.lua")
	include("cl_gui.lua")
else
	include("sv_attachments.lua")
	include("sv_slash.lua")
end

do -- config
	SWEP.PrintName = "Base Weapon"
	SWEP.Slot = 3
	SWEP.SlotPos = nil
	SWEP.DrawAmmo = true
	SWEP.DrawCrosshair = true

	SWEP.Author 	= "Noiwex"
	SWEP.Instructions = ""
	SWEP.Contact = ""
	SWEP.Purpose = ""

	SWEP.Category  = "Blue (Weapons)"
	SWEP.Spawnable = false
	SWEP.AdminOnly = false

	SWEP.CSMuzzleFlashes = false
	SWEP.CSMuzzleX = false

	SWEP.ViewModelFOV = 62
	SWEP.ViewModelFlip = false
	SWEP.ViewModel = "models/weapons/tfa_csgo/c_galil.mdl"
	SWEP.WorldModel = "models/weapons/w_rif_m4a1.mdl"

	SWEP.SwayScale = 0
	SWEP.BobScale = 0

	SWEP.RenderGroup = RENDERGROUP_BOTH

	SWEP.UseHands = true

	SWEP.Weight= 5

	SWEP.Primary.ClipSize = 30
	SWEP.Primary.DefaultClip = 60
	SWEP.Primary.Automatic = true
	SWEP.Primary.Ammo = "5.56x45MM"

	SWEP.Primary.Sound = Sound("TFA_CSGO_GALIL.1")
	SWEP.Primary.Recoil = 0.5
	SWEP.Primary.Damage = 20
	SWEP.Primary.DamageMin = 0
	SWEP.Primary.NumShots = 1
	SWEP.Primary.Cone = 0.005
	SWEP.Primary.Delay = 2/16

	SWEP.Secondary.ClipSize = -1
	SWEP.Secondary.DefaultClip = -1
	SWEP.Secondary.Automatic = false
	SWEP.Secondary.Ammo = ""

	SWEP.HipHoldType = "shotgun"
	SWEP.IronHoldType = "ar2"
	SWEP.ReloadHoldType = "ar2"
	SWEP.PassiveHoldType = "passive"

	SWEP.FalloffBegin = 2048
	SWEP.FalloffEnd = 8192
	SWEP.TerminationDistance = 8192
end

local function applyPhysicsMaterial(wep)
	timer.Simple(0, function()
		if not IsValid(wep) then return end

		local phys = wep:GetPhysicsObject()
		if IsValid(phys) then phys:SetMaterial("Weapon") end
	end)
end

function SWEP:Initialize()
	self:SetHoldType(self.HipHoldType)
	self:SetDeploySpeed(1)
	self.Tired = 0
	self:SetChargeTimer(-1)
	self.Cone = self.ConeMoveHip
	applyPhysicsMaterial(self)
end

function SWEP:OnDrop()
	applyPhysicsMaterial(self)
end

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Ironsights")
	self:NetworkVar("Bool", 1, "Passive")
	self:NetworkVar("Bool", 2, "IsReloading")
	self:NetworkVar("Bool", 3, "Suppressed")
	self:NetworkVar("Bool", 4, "Laser")

	self:NetworkVar("Float", 0, "ReloadTimer")
	self:NetworkVar("Float", 1, "StatefulPosLock")
	self:NetworkVar("Float", 2, "ChargeTimer")
	--self:NetworkVar("Float", 1, "")

	self:NetworkVar("Int", 0, "Sights")
	self:NetworkVar("Int", 1, "Mags")
end


function SWEP:Think()
	if self.NeedsApplyBG then
		self:ApplyBGs()
		self.NeedsApplyBG = nil
	end

	if not self:GetOwner():KeyDown(IN_ATTACK) and (CurTime() - self:LastShootTime()) > 0.5 then
		if self.debugnumshots and self.Tired > 0 then print(SERVER, CurTime(), 0) end
		self.Tired = 0
	end

	local vel = self:GetOwner():GetVelocity():Length()

	if self:IsRunning() then
		self:SetIronsights(false)
		self:ProcChargeTimer()
		self:GetOwner():SetFOV(0, 0)
		self:SetHoldType(self.PassiveHoldType)

		self:SetNextPrimaryFire(math.max(self:GetNextPrimaryFire(), CurTime() + 0.2))
		self:SetNextSecondaryFire(math.max(self:GetNextSecondaryFire(), CurTime() + 0.2))
	elseif not self:GetPassive() and self:GetHoldType() == self.PassiveHoldType then
		self:SetHoldType(self:GetIronsights() and self.IronHoldType or self.HipHoldType)
	end

	if self:GetClass() == "nxw_m3s90" then
		self:ShottyReloadThink()
	elseif self:GetClass() == "nxw_ragingbull" then

	elseif self:GetClass() == "nxw_mp5" then
		self:MP5ReloadThink()
	end

	local base = vel > 20 and (self:GetIronsights() and self.ConeMoveAim or self.ConeMoveHip) or (self:GetIronsights() and self.ConeStayAim or self.ConeStayHip)
	if CurTime() > self:LastShootTime() + self.Primary.Delay + FrameTime() then
		self.Cone = math.max(base, self.Cone - self.ConeRecoverySpeed * FrameTime())
	else
		self.Cone = math.max(base, self.Cone)
	end

	--[[ genius formitting attempt
	self.Cone = math.max(
			vel > 20 and (self:GetIronsights() and self.ConeMoveAim or self.ConeMoveHip) or (self:GetIronsights() and self.ConeStayAim or self.ConeStayHip)
		,
			CurTime() > self:LastShootTime() + self.Primary.Delay + FrameTime()
			and
				self.Cone - self.ConeRecoverySpeed * FrameTime()
			or
				self.Cone
	)
	]]
end

SWEP.IronFOV = 85--70
SWEP.AimTime = 0.2
SWEP.AimOutTime = 0.2

local AimSounds = {"weapons/weapon_sightlower.wav", "weapons/weapon_sightlower2.wav"}
local BackToHipSounds = {"weapons/weapon_sightraise.wav", "weapons/weapon_sightraise2.wav"}
function SWEP:SecondaryAttack()
	if self.Owner:KeyDown(IN_ZOOM) then return end

	if self:GetPassive() then
		self:SetPassive(false)
	end

	self:SetIronsights(not self:GetIronsights())
	self:ProcChargeTimer()

	self:GetOwner():SetFOV(self:GetIronsights() and self:GetIronFOV() or 0, 0)
	self:SetHoldType(self:GetIronsights() and self.IronHoldType or self.HipHoldType)

	local aimTime = self:GetIronsights() and self.AimTime or self.AimOutTime
	self:SetNextPrimaryFire(math.max(self:GetNextPrimaryFire(), CurTime() + aimTime))
	self:SetNextSecondaryFire(CurTime() + aimTime)
	self:SetReloadTimer(math.max(self:GetReloadTimer(), CurTime() + aimTime))

	if self:GetIronsights() then
		self:EmitSound(table.iRandom(AimSounds), 50, 100)
	else
		self:EmitSound(table.iRandom(BackToHipSounds), 50, 100)
	end
end

function SWEP:GetIronFOV()
	if self:HasSniperScope() then
		return 10
	end

	if self:GetSights() == 1 then
		return 80
	end

	return self.IronFOV or 0
end

function SWEP:BaseReload()
	--[[
	if self.lastReload and (CurTime() - self.lastReload) < 0.4 and IsFirstTimePredicted() then
		return
	end

	self.lastReload = CurTime()
	]]

	if self:GetIsReloading() then
		return
	end

	if self:GetReloadTimer() > CurTime() then
		return
	end

	self:SetIronsights(false)
	self:ProcChargeTimer()
	self:GetOwner():SetFOV(0, 0)

	if self:GetOwner():KeyDown(IN_USE) then
		self:SetPassive(not self:GetPassive())

		self:SetHoldType(self:GetPassive() and self.PassiveHoldType or self.HipHoldType)

		if IsFirstTimePredicted() then
			if self:GetPassive() then
				self:GetOwner():EmitSound("weapons/weapon_holster" .. math.random(1, 3) .. ".wav", 50, 100)
			else
				self:GetOwner():EmitSound("weapons/weapon_deploy" .. math.random(1, 3) .. ".wav", 50, 100)
			end
		end

		self:SetReloadTimer(CurTime() + 0.5)

		return
	end

	if self:GetPassive() then
		return
	end

	return true
end

function SWEP:SendAnim(name)
	local seq = self:GetOwner():GetViewModel():LookupSequence(name)
	if seq > -1 then
		self:GetOwner():GetViewModel():SendViewModelMatchingSequence(seq)
	end
	return seq
end

function SWEP:Reload()
	if not self:BaseReload() then return end

	--if SERVER then self:GetOwner():GiveAmmo(60, self:GetPrimaryAmmoType(), true) end
	--[[
	if	SERVER
		and
		(self:Clip1() + self:GetOwner():GetAmmoCount(self.Primary.Ammo)) < self:GetMaxClip1()
		and
		fn.Head(fn.Filter(function(x) return x.ammoType == self.Primary.Ammo end, GAMEMODE.AmmoTypes))
	then
		DarkRP.chatCommands.buyammo.callback(self:GetOwner(), self.Primary.Ammo)
	end
	]]

	if (self:Clip1() + self:GetOwner():GetAmmoCount(self.Primary.Ammo)) <= 0 then
		local seq = self:GetOwner():GetViewModel():LookupSequence("lookat01")
		if seq > -1 then
			self:GetOwner():GetViewModel():SendViewModelMatchingSequence(seq)
			self:SetReloadTimer(CurTime() + self:SequenceDuration(seq))
		else
			self:SetReloadTimer(CurTime() + 2)
		end

		if SERVER then PainReaction.DoSay(self:GetOwner(), "fall") end
		return
	end

	--self:SetHoldType(self.ReloadHoldType)

	local didReload
	if self:GetClass() == "nxw_m3s90" then
		didReload = self:ShottyReload()
	elseif self:GetClass() == "nxw_ragingbull" then
		didReload = self:MagnumReload()
	elseif self:GetClass() == "nxw_m24" then
		didReload = self:M24Reload()
	elseif self:GetClass() == "nxw_sks" then
		didReload = self:SKSReload()
	else
	 	didReload = self:GenericReload(ACT_VM_RELOAD)
	 	--didReload = self:DefaultReload(ACT_VM_RELOAD)
	end

	if didReload then
		--print("didReload?", didReload)
		self:SetStatefulPosLock(CurTime() + self:GetOwner():GetViewModel():SequenceDuration())
	end

	--self:SendWeaponAnim(ACT_VM_RELOAD)
	if CLIENT then
		--self:GetOwner():GetViewModel():SendViewModelMatchingSequence(self:SelectWeightedSequenceSeeded(ACT_VM_RELOAD, CurTime()))
	end

	--self:SetHoldType(self.HipHoldType)

	--[[
	if SERVER and didReload and not self:GetOwner():IsAdmin() then
		PainReaction.DoSay(self:GetOwner(), "reloading")
	end
	]]

	--self:EmitSound"weapons/smg1/smg1_reload.wav"
end

function SWEP:Unload()
	self:GetOwner():GetViewModel():SendViewModelMatchingSequence(0)
	self:SendWeaponAnim(ACT_VM_RELOAD)
	self:SetStatefulPosLock(CurTime() + self:GetOwner():GetViewModel():SequenceDuration())
	if SERVER then
		local clip = self:Clip1()
		self:GetOwner():GiveAmmo(clip, self.Primary.Ammo)
	end
	self:SetClip1(0)
end

function SWEP:ShottyReload()
	if self:Clip1() < self:GetMaxClip1() then
		self:SetIsReloading(true)

		self:GetOwner():SetAnimation(PLAYER_RELOAD)
		--self:SendWeaponAnim(ACT_SHOTGUN_RELOAD_START)
		local seq = self:GetOwner():GetViewModel():LookupSequence("reload_start")
		self:GetOwner():GetViewModel():SendViewModelMatchingSequence(seq)

		self:SetReloadTimer(CurTime() + self:SequenceDuration() + 0.2)
		self:SetNextPrimaryFire(CurTime() + self:SequenceDuration() + 0.2)

		return true
	end

	return false
end

function SWEP:ShottyReloadThink()
	if not self:GetIsReloading() then return end

	if self:GetReloadTimer() < CurTime() then
		if self:Clip1() >= self:GetMaxClip1() or self:GetOwner():GetAmmoCount(self.Primary.Ammo) <= 0 then
			--self:SendWeaponAnim(ACT_SHOTGUN_RELOAD_FINISH)
			local seq = self:GetOwner():GetViewModel():LookupSequence("reload_abort")
			self:GetOwner():GetViewModel():SendViewModelMatchingSequence(seq)

			self:SetIsReloading(false)

			self:SetReloadTimer(CurTime() + self:SequenceDuration())
			self:SetNextPrimaryFire(CurTime() + self:SequenceDuration())

			return
		end

		local ammo = self:GetOwner():GetAmmoCount(self.Primary.Ammo)
		local mag = self:Clip1()
		local amt = math.Clamp(math.Clamp(self.Primary.ClipSize - mag, 0, 4), 0, ammo)

		--self:SendWeaponAnim(ACT_VM_RELOAD)
		local seq = self:GetOwner():GetViewModel():LookupSequence("reload_load" .. amt)
		self:GetOwner():GetViewModel():SendViewModelMatchingSequence(seq)
		self:SetReloadTimer(CurTime() + self:SequenceDuration() + 1)

		--[[
		self:GetOwner():RemoveAmmo(1, self.Primary.Ammo)
		self:SetClip1(self:Clip1() + 1)
		]]
	end
end

function SWEP:MP5ReloadThink()
	if not self:GetIsReloading() then return end

	if self:GetReloadTimer() - 1 < CurTime() then
		self:SetIsReloading(false)
		self:FireAnimationEvent(nil, nil, 3018, nil)
	end
end

function SWEP:MagnumReload()
	if self:Clip1() < self:GetMaxClip1() then
		self:GetOwner():AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RELOAD_REVOLVER, true)

		local ammo = self:GetOwner():GetAmmoCount(self.Primary.Ammo)
		local mag = self:Clip1()

		local seq
		if ammo >= 5 - mag then
			seq = self:GetOwner():GetViewModel():LookupSequence("Reload" .. 5 - mag .. "_nomen")
		else
			seq = self:GetOwner():GetViewModel():LookupSequence("Reload" .. ammo .. "_nomen")
		end
		self:GetOwner():GetViewModel():SendViewModelMatchingSequence(seq)

		self:SetReloadTimer(CurTime() + self:SequenceDuration(seq))
		self:SetNextPrimaryFire(CurTime() + self:SequenceDuration(seq))

		return true
	end

	return false
end

function SWEP:M24Reload()
	if self:GetOwner():GetAmmoCount(self.Primary.Ammo) <= 0 then return false end

	if self:Clip1() < self:GetMaxClip1() then
		self:GetOwner():AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RELOAD_REVOLVER, true)

		local ammo = self:GetOwner():GetAmmoCount(self.Primary.Ammo)
		local mag = self:Clip1()

		local seq
		if mag == 0 then
			if ammo >= 5 then
				seq = self:GetOwner():GetViewModel():LookupSequence("reload_empty_nomen")
			else
				seq = self:GetOwner():GetViewModel():LookupSequence("reload_empty_" .. ammo .. "_nomen")
			end
		else
			if ammo >= (5 - mag) then
				seq = self:GetOwner():GetViewModel():LookupSequence("reload_" .. (5 - mag))
			else
				seq = self:GetOwner():GetViewModel():LookupSequence("reload_" .. ammo .. "")
			end
		end

		self:GetOwner():GetViewModel():SendViewModelMatchingSequence(seq)

		self:SetReloadTimer(CurTime() + self:SequenceDuration(seq))
		self:SetNextPrimaryFire(CurTime() + self:SequenceDuration(seq))

		return true
	end

	return false
end

local hoh = {
	Reload_10 = "Reload5",
	Reload_10_Nomen = "Reload5_nmc",
	Reload_Empty_10 = "Reload_empty",
	Reload_Empty_10_Nomen = "Reload_empty_nmc",
	Reload_20 = "Reload_20_add",
	Reload_20_Nomen = "Reload_20_add_nmc",
	Reload_Empty_20 = "Reload_20_empty",
	Reload_Empty_20_Nomen = "Reload_20_empty_nmc",
	Reload_30 = "Reload_30",
	Reload_30_Nomen = "Reload_30_nmc",
	Reload_Empty_30 = "Reload_30_empty",
	Reload_Empty_30_Nomen = "Reload_30_empty_nmc",
}

function SWEP:SKSReload()
	if self:Clip1() < self:GetMaxClip1() then
		self:GetOwner():AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RELOAD_REVOLVER, true)

		local ammo = self:GetOwner():GetAmmoCount(self.Primary.Ammo)
		local mag = self:Clip1()

		if mag >= self.Primary.ClipSize or (self.Primary.ClipSize < 30 and ammo < 10) or ammo == 0 then
			return false
		end

		self.ReloadAmount = nil

		local seq
		if self.Primary.ClipSize == 20 then
			if mag > 10 then
				return false
			elseif mag < 10 and mag > 0 then
				self.ReloadAmount = 10
			elseif mag == 0 and ammo < 20 then
				seq = self:GetOwner():GetViewModel():LookupSequence("Reload_empty_nmc")

				self.ReloadAmount = 10
			end
		elseif self.Primary.ClipSize == 10 then
			self:SetClip1(0)
		end

		if not seq then
			if mag > 0 then
				seq = self:GetOwner():GetViewModel():LookupSequence(hoh["Reload_" .. self.Primary.ClipSize .. "_Nomen"])
			else
				seq = self:GetOwner():GetViewModel():LookupSequence(hoh["Reload_Empty_" .. self.Primary.ClipSize .. "_Nomen"])
			end
		end

		self:GetOwner():GetViewModel():SendViewModelMatchingSequence(seq)

		self:SetReloadTimer(CurTime() + self:SequenceDuration(seq))
		self:SetNextPrimaryFire(CurTime() + self:SequenceDuration(seq))

		return true
	end

	return false
end

function SWEP:GenericReload()
	if self:Clip1() < self:GetMaxClip1() and self:GetOwner():GetAmmoCount(self.Primary.Ammo) > 0 then
		self:SetIsReloading(true)

		self:GetOwner():AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, self.ReloadHoldType == "pistol" and ACT_HL2MP_GESTURE_RELOAD_PISTOL or ACT_HL2MP_GESTURE_RELOAD_AR2, true)

		if SERVER or not GetViewEntity():IsPlayer() then
			if self.ReloadHoldType == "pistol" then
				self:EmitSound("weapons/pistol/pistol_reload1.wav")
			else
				self:EmitSound("weapons/smg1/smg1_reload.wav")
			end
		end

		local seq = self:GetOwner():GetViewModel():SelectWeightedSequence(ACT_VM_RELOAD)

		self:GetOwner():GetViewModel():SendViewModelMatchingSequence(seq)

		self:SetReloadTimer(CurTime() + self:SequenceDuration(seq))
		self:SetNextPrimaryFire(CurTime() + self:SequenceDuration(seq))

		return true
	end

	return false
end

function SWEP:PlayAnimation(sequence)
	if SERVER and game.SinglePlayer() then self:CallOnClient("PlayAnimation", sequence) end

	local pl = self:GetOwner()
	if not IsValid(pl) then return end

	local vm = pl:GetViewModel()
	if not IsValid(vm) then return end

	vm:SendViewModelMatchingSequence(vm:LookupSequence(sequence))
end

function SWEP:Deploy()
	if IsFirstTimePredicted() then
		self:GetOwner():EmitSound("weapons/weapon_deploy" .. math.random(1, 3) .. ".wav", 50, 100)
	end

	self:ApplyBGs()
	self.NeedsApplyBG = true
	self:ApplyClipSize()
	self.Cone = self.ConeMoveHip
end

function SWEP:Holster()
	self:NullBGs()
	self:SetIronsights(false)
	self:ProcChargeTimer()
	self.fFOV = nil
	self:GetOwner():SetFOV(0, 0)
	self:SetHoldType(self.HipHoldType)

	self:SetIsReloading(false)
	self:SetReloadTimer(0)

	if IsFirstTimePredicted() then
		self:GetOwner():EmitSound("weapons/weapon_holster" .. math.random(1, 3) .. ".wav", 50, 100)
	end

	return true
end


function SWEP:IsRunning()
	local vel = self:GetOwner():GetVelocity():Length()

	return self:GetOwner():KeyDown(IN_SPEED) and vel >= self:GetOwner():GetWalkSpeed() * 1.3
end

function SWEP:ProcChargeTimer()
	if self.ScopeCharging then
		self:SetChargeTimer(self:GetIronsights() and (CurTime() + self.ChargeTime) or -1)
	end
end

function SWEP:GetCharge()
	local t = self:GetChargeTimer()

	if t == -1 then
		return 0
	end

	return math.Clamp(1 - (t - CurTime())/self.ChargeTime, 0, 1)
end

function SWEP:GetDamage()
	if self.ScopeCharging then
		return self.Primary.DamageNoCharge + (self.Primary.Damage - self.Primary.DamageNoCharge) * self:GetCharge()
	else
		return self.Primary.Damage
	end
end

function SWEP:GetDamageMin()
	if self.ScopeCharging then
		return self.Primary.DamageMinNoCharge + (self.Primary.DamageMin - self.Primary.DamageMinNoCharge) * self:GetCharge()
	else
		return self.Primary.DamageMin
	end
end

function SWEP:AdjustMouseSensitivity()
	if CLIENT and not self:IsFirstPersonView() then return 1 end
	return self:GetOwner():GetFOV() / 90
end

function DarkRP.calcWeaponPrice(class, explain)
	do return error"disabled" end
	local self = weapons.Get(class)
	local print = print
	if not explain then
		print = function() end
	end

	local price = 2000

	print("==================")
	print("")

	print("each weapon begins at", price)

	price = price + self.Primary.Damage * self.Primary.NumShots * 60
	print("giving points for damage", price)

	price = price + 1/self.Primary.Delay * 250
	print("here goes fire delay", price)

	price = price + 1/math.max(0.0001, self.Primary.AimCone or self.Primary.Cone) * 3
	print("here goes cone", price)

	print("")

	local dmg = self.Primary.Damage * self.Primary.NumShots
	print("dmg", dmg)
	local absorb = math.min(dmg * 0.8, 50)
	print("will be absorbed by armor", absorb)
	local hl2 = dmg - absorb
	print("rest dmg after armor", hl2)
	print("armor after shot", 50 - absorb)
	print("hp after shot", 100 - hl2)

	print("")

	local inhead = dmg * 2.5
	print("in head", inhead)
	local absorb = math.min(inhead * 0.8, 50)
	print("will be absorbed by armor", absorb)
	local hl2 = inhead - absorb
	print("rest dmg after armor", hl2)
	print("armor after shot", 50 - absorb)
	print("hp after shot", 100 - hl2)

	--[[
	if inhead >= 100 then
		price = price * 1.2
		print("headshot! price is ", price)
	end

	if hl2 >= 100 then
		price = price * 1.2
		print("armor piercing headshot! impressive!", price)
	end
	]]

	if self.Primary.Automatic and class ~= "nxw_glock" then
		price = price  * 1.5
		print("automatic", price)
	end

	--[[
	price = 2000 / (
		(math.max(1, math.ceil(100 / (self.Primary.Damage * self.Primary.NumShots)) - 1)) * self.Primary.Delay
	)

	if self.Primary.Damage * self.Primary.NumShots * 2.5 >= 100 then -- can one hit kill on headshot
		price = price * 1.5
	end
	if self.Primary.Automatic then
		price = price * 1.8
	elseif false then
		price = price * 1.2
	end
	]]

	price = math.Round(1 * price / 100) * 100

	print("")

	print("total price", price)

	return price
end

function SWEP:HasSniperScope()
	return self.SniperScope or self:GetSights() == 6 or self:GetSights() == 5 or self:GetSights() == 4
end

hook.Add("StartCommand", "NoZoomInSights", function(pl, cmd)
	local wep = pl:GetActiveWeapon()

	if wep.NXVMPOS2 and wep:GetIronsights() then
		cmd:RemoveKey(IN_ZOOM)
	end
end)

