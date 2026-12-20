-- oink.industries
-- lua source: addons/m9k/lua/weapons/plank/shared.lua
-- Plank (Ultragamer) -- converted to the M9K base (bobs_gun_base), configured as a melee weapon.
-- Original model and all four plank impact sounds are kept.
-- Moveset ported from m9k_sledge_hammer: normal swing, chargeable heavy swing, reload-to-heal, double-tap-reload-to-leap.
SWEP.Gun = ("plank")
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end

SWEP.Category				= "Ultragamer's SWEPs"
SWEP.Author					= "Ultragamer"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions			= "Left click for normal swing\nRight click to begin charge\nRight click again to attack with charge\nReload to heal, double tap reload to leap"
SWEP.PrintName				= "Plank"
SWEP.Slot					= 0
SWEP.SlotPos				= 21
SWEP.DrawAmmo				= true
SWEP.DrawWeaponInfoBox		= true
SWEP.BounceWeaponIcon		= false
SWEP.DrawCrosshair			= false
SWEP.Weight					= 30
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.HoldType				= "melee"	-- kept as Plank's own idle hold type (sledgehammer's is "melee2"); charge still swaps to "melee2" and back

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/plankswep_models/v_plank.mdl"
SWEP.WorldModel				= "models/weapons/plankswep_models/w_plank.mdl"
SWEP.ShowWorldModel			= true
SWEP.Base					= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater		= false

SWEP.Melee					= true		-- tells the M9K base this is a melee weapon
SWEP.SprintFire				= true		-- don't let sprinting interrupt/cancel an in-progress charge

SWEP.Primary.RPM			= 250
SWEP.Primary.ClipSize		= 30
SWEP.Primary.DefaultClip	= 60
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= ""
SWEP.Primary.NumShots		= 1
SWEP.Primary.Damage			= 78
SWEP.Primary.Delay			= 1			-- seconds between normal swings
SWEP.Primary.Spread			= .02
SWEP.Primary.IronAccuracy	= .01
SWEP.Primary.KickUp			= 0.4
SWEP.Primary.KickDown		= 0.3
SWEP.Primary.KickHorizontal	= 0.3
SWEP.Automatic				= true
SWEP.NoSecondaryDelay		= true
SWEP.DeployDelay				= 1.75
SWEP.DeploySlowAnim			= true
SWEP.Slash					= 1

SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= ""
SWEP.Secondary.IronFOV		= 0

SWEP.Primary.MissSound		= Sound("Weapon_crowbar.Single")
SWEP.Primary.GrateSound		= Sound("ChainLink.ImpactHard")
SWEP.Primary.HitSound		= Sound("Wood_Plank.BulletImpact")
SWEP.Primary.HitWorldSound	= Sound("Wood_Plank.ImpactHard")

-- // Charge-attack tuning: reproduces m9k_sledge_hammer's exact formula, (charge * 16) + math.random(15, 30)
SWEP.ChargeTickTime			= 0.6		-- seconds per charge level
SWEP.ChargeMaxLevel			= 10		-- charge levels before it auto-releases
SWEP.ChargeDamagePerLevel	= 16		-- damage added per charge level
SWEP.ChargeDamageRandomMin	= 15		-- minimum random damage added on release
SWEP.ChargeDamageRandomMax	= 30		-- maximum random damage added on release

-- // Reload (heal / leap) tuning
SWEP.HealAmount				= 20		-- HP restored per heal
SWEP.HealPowerCost			= 20		-- power consumed per heal
SWEP.HealCooldownTime		= 1			-- seconds between heals
SWEP.HealPowerRegenTime		= 60		-- seconds for a spent heal's power to regenerate
SWEP.LeapPowerRegenTime		= 40		-- seconds for power to regenerate after a leap
SWEP.LeapForwardForce		= 1.75		-- forward velocity multiplier (x jump power)
SWEP.LeapUpForce				= 2.5		-- upward velocity multiplier (x jump power)

-- // Power is networked on the owner so the client-side HUD bar can read it.
-- // Shares the same "SwepPower" pool as m9k_sledge_hammer/m9k_machete/weapon_shook/weapon_rebel_axe
-- // (registered by weapon_lightsaber) so switching between charge-melee weapons can't be used to bypass the cooldown.
function SWEP:GetPower()
	return self.Owner and self.Owner:GetNetVar("SwepPower") or 0
end

function SWEP:SetPower(val)
	val = math.Clamp(val, 0, 100)
	return self.Owner and self.Owner:SetNetVar("SwepPower", val)
end

function SWEP:OnInit()
	self:SetHoldType(self.HoldType)
	if SERVER then
		timer.Simple(1, function()
			if not IsValid(self) or not IsValid(self.Owner) then return end
			self.Owner:SetNetVar("SwepPower", 100)
		end)
	end
end

function SWEP:PrimaryAttack()
	if self.Charging then return end
	if self.Weapon:GetNextPrimaryFire() > CurTime() then return end
	if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end

	self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self.Weapon:SetNextPrimaryFire(CurTime() + self.Primary.Delay)

	timer.Simple(0.85, function()
		if IsValid(self) and IsValid(self.Owner) then
			self:MeleeStrike()
		end
	end)
end

-- // Shared hit-detection for both the normal swing and the charged swing.
function SWEP:MeleeStrike(dmg)
	dmg = dmg or self.Primary.Damage

	self.Owner:ViewPunch(Angle(math.Rand(1, 2), math.Rand(-0.5, 0.5), math.Rand(-0.2, 0.2)))

	local pos = self.Owner:GetShootPos()
	local dir = self.Owner:GetAimVector()

	self.Owner:LagCompensation(true)
	local tr = util.TraceLine({
		start	= pos,
		endpos	= pos + (dir * 150),
		filter	= self.Owner
	})
	self.Owner:LagCompensation(false)

	if not tr.Hit then
		self.Weapon:EmitSound(self.Primary.MissSound)
		return
	end

	if tr.MatType == MAT_GRATE then
		self.Weapon:EmitSound(self.Primary.GrateSound)
	elseif tr.HitWorld then
		self.Weapon:EmitSound(self.Primary.HitWorldSound)
	else
		self.Weapon:EmitSound(self.Primary.HitSound)
	end

	if SERVER and IsValid(tr.Entity) then
		local info = DamageInfo()
		info:SetDamage(dmg)
		info:SetAttacker(self.Owner)
		info:SetInflictor(self.Weapon)
		info:SetDamageType(DMG_CLUB)
		info:SetDamageForce(dir * 30000)
		info:SetDamagePosition(tr.HitPos)
		tr.Entity:TakeDamageInfo(info)
	end
end

function SWEP:StopCharge()
	timer.Remove("Plank.Charge."..self.Owner:SteamID64())
	self.Charged = false
	self.Charge = 0
	self.Charging = false
	self:SetHoldType(self.HoldType)
	self.Weapon:SendWeaponAnim(ACT_VM_IDLE)
	if SERVER and IsValid(self.Owner) then
		DarkRP.PreviousSpeeds(self.Owner)
	end
end

-- // Right click: first press begins the charge, second press (or auto-trigger at max charge) releases it.
function SWEP:SecondaryAttack(called)
	if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
	if not (IsFirstTimePredicted() or called) then return end

	if not self.Charging and not self.Charged then
		self.Charging = true
		self.Charge = 1
		self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		self:SetHoldType("melee2")

		local timerName = "Plank.Charge."..self.Owner:SteamID64()
		timer.Create(timerName, self.ChargeTickTime, self.ChargeMaxLevel, function()
			if not IsValid(self) or not IsValid(self.Owner) or not self.Owner:Alive() then
				timer.Remove(timerName)
				return
			end

			if timer.RepsLeft(timerName) > 0 then
				self.Charge = self.Charge + 1
				if SERVER then
					self.Owner:SetWalkSpeed(180 + (self.Charge * 20))
					self.Owner:SetRunSpeed(GAMEMODE.Config.runspeed + (self.Charge * 8))
				end
			else
				self.Charge = self.Charge + 1
				self.Charging = false
				self.Charged = true
				self:SecondaryAttack(true)
				timer.Remove(timerName)
			end
		end)
		return
	end

	local charge = self.Charge
	self:StopCharge()
	self.Weapon:SetNextSecondaryFire(CurTime() + 1)

	if not self.Owner:KeyDown(IN_RELOAD) and not self.Owner:KeyDown(IN_ATTACK) then
		if SERVER and IsValid(self.Owner) then
			timer.Simple(0, function()
				self.Owner:SetAnimation(PLAYER_ATTACK1)
			end)
			local dmg = (charge * self.ChargeDamagePerLevel) + math.random(self.ChargeDamageRandomMin, self.ChargeDamageRandomMax)
			self:MeleeStrike(dmg)
		end
		self.Weapon:SetNextSecondaryFire(CurTime() + 2)
	end
end

function SWEP:Heal()
	if not IsValid(self.Owner) then return end

	local power = self:GetPower()
	local health = self.Owner:Health()

	if power >= self.HealPowerCost and CurTime() > (self.NextHeal or 0) and health < 100 then
		self.Owner:EmitSound("items/smallmedkit1.wav")
		self.Owner:SetHealth(math.min(100, health + self.HealAmount))
		self.NextHeal = CurTime() + self.HealCooldownTime
		self:SetPower(power - self.HealPowerCost)

		timer.Create("Plank.HealthRegen."..self.Owner:SteamID64()..CurTime(), self.HealPowerRegenTime, 1, function()
			if IsValid(self) then
				self:SetPower(self:GetPower() + self.HealPowerCost)
			end
		end)
	end
end

function SWEP:LeapOwner()
	if CLIENT then return end
	if not IsValid(self.Owner) then return end
	if not self.Owner:IsOnGround() then return end
	if self:GetPower() < 100 then return end

	self:SetPower(0)
	local power = self.Owner:GetJumpPower()
	self.Owner:SetVelocity(self.Owner:GetAimVector() * (power * self.LeapForwardForce) + Vector(0, 0, power * self.LeapUpForce))
	self:CallOnClient("ForceJumpAnim", "")
	self.Owner:EmitSound("npc/antlion_guard/foot_heavy1.wav")

	timer.Simple(self.LeapPowerRegenTime, function()
		if IsValid(self) then
			self:SetPower(100)
			if IsValid(self.Owner) then
				self.Owner:EmitSound("HL1/fvox/power_restored.wav")
			end
		end
	end)
end

-- // Single tap: heal. Double tap (within 0.2s): leap.
function SWEP:Reload()
	if CLIENT then return end
	if not IsValid(self.Owner) then return end

	if self.NextReload and self.NextReload > CurTime() then return end
	self.NextReload = CurTime() + 0.1

	local timerName = "Plank.Reload."..self.Owner:SteamID64()
	if timer.Exists(timerName) then
		timer.Remove(timerName)
		if self.FinishDeploy and self.FinishDeploy < CurTime() then
			self:LeapOwner()
		end
		return
	end

	timer.Create(timerName, 0.2, 1, function()
		if IsValid(self) then
			self:Heal()
		end
	end)
end

function SWEP:Holster()
	self:StopCharge()
	if CLIENT and IsValid(self.Owner) and not self.Owner:IsNPC() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end
	return true
end

local plank_hud_blue		= Color(60, 60, 158, 250)
local plank_hud_red		= Color(220, 65, 65, 220)
local plank_hud_yellow	= Color(243, 211, 122, 250)
local plank_hud_grey		= Color(20, 20, 20, 150)

function SWEP:DrawHUD()
	local powerW = self:GetPower() * 3
	local w, h = 300, 30
	local x, y = math.floor(ScrW() / 2 - w / 2), ScrH() - h - 30
	draw.RoundedBox(0, x, y, w, h, plank_hud_grey)
	draw.RoundedBox(0, x + 1, y + 1, powerW - 2, h - 2, plank_hud_blue)
	draw.SimpleText(math.floor(powerW / 3), "Trebuchet24", ScrW() / 2, y + 3, powerW > 50 and color_white or plank_hud_red, TEXT_ALIGN_CENTER)

	y = y - 50

	if not self.Charge then self.Charge = 0 end
	local charge_w = (w / 10) * self.Charge
	draw.RoundedBox(0, x, y, w, h, plank_hud_grey)
	draw.RoundedBox(0, x + 1, y + 1, charge_w - 2, h - 2, plank_hud_yellow)
	draw.SimpleText(self.Charge, "Trebuchet24", ScrW() / 2, y + 3, self.Charge < 8 and color_white or plank_hud_red, TEXT_ALIGN_CENTER)
end

