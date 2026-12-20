-- oink.industries
-- lua source: addons/m9k/lua/weapons/weapon_lightsaber/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("weapon_lightsaber") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Roast's SWEPs"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ("Left click to slash".."\n".."Right mouse to leap and heal.")
SWEP.PrintName				= "Magic Sword"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 0				-- Slot in the weapon selection menu
SWEP.SlotPos				= 21			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= true		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= false		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "melee2"		-- how others view you carrying the weapon
SWEP.Melee = true
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
SWEP.HasNoIcon = true

SWEP.ViewModelFOV			= 70 
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_dmascus.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_damascus_sword.mdl"	-- Weapon world model
SWEP.ShowWorldModel			= true
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.IsMagicMelee = true 

SWEP.Primary.RPM			= 250			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 30		-- Size of a clip
SWEP.Primary.DefaultClip		= 60		-- Bullets you start with
SWEP.Primary.KickUp				= 0.4		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.3		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.3		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= ""			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.NoSecondaryDelay = true
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 0		-- How much you 'zoom' in. Less is more! 	


SWEP.Primary.Damage		= 78	-- Base damage per bullet
SWEP.Primary.Spread		= .02	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .01 -- Ironsight accuracy, should be the same for shotguns

SWEP.Slash = 1

SWEP.Primary.Sound	= Sound("weapons/blades/woosh.mp3") //woosh
SWEP.KnifeShink = Sound("weapons/blades/hitwall.mp3")
SWEP.KnifeSlash = Sound("weapons/blades/slash.mp3")
SWEP.KnifeStab = Sound("weapons/blades/nastystab.mp3")

SWEP.SwordChop = Sound("weapons/blades/swordchop.mp3")
SWEP.SwordClash = Sound("weapons/blades/clash.mp3")
SWEP.cooldown = 0

if nw and nw.Register then
	nw.Register "SwepPower"
		:Write(net.WriteUInt, 7)
		:Read(net.ReadUInt, 7)
		:SetLocalPlayer()
end

function SWEP:GetPower()
	local owner = self:GetOwner()
	return IsValid(owner) and owner.GetNetVar and (owner:GetNetVar("SwepPower") or 0) or 0
end

function SWEP:SetPower(val)
	val = math.Clamp(val, 0, 100)
	local owner = self:GetOwner()
	return IsValid(owner) and owner.SetNetVar and owner:SetNetVar("SwepPower", val)
end

function SWEP:OnInit()
	if SERVER then
		timer.Simple(1, function()
			if not IsValid(self) then return end
			local owner = self:GetOwner()
			if IsValid(owner) and owner.SetNetVar then
				owner:SetNetVar("SwepPower", 100)
			end
		end)
	end
end

-- Do not override Initialize here. bobs_gun_base:Initialize already calls OnInit();
-- calling BaseClass.Initialize from this SWEP can recurse (stack overflow) on some setups.

function SWEP:Deploy()
	self.FinishDeploy = CurTime() + 0.25

	if self.Primary.Attacks and #self.Primary.Attacks > 0 then
		if self.UseHands then
			local owner = self:GetOwner()
			if IsValid(owner) then
				local vm = owner:GetViewModel()
				if IsValid(vm) then
					local seq = vm:LookupSequence("fists_draw")
					if seq and seq >= 0 then
						vm:SendViewModelMatchingSequence(seq)
					end
				end
			end
		else
			local owner = self:GetOwner()
			if IsValid(owner) then
				self.Owner = owner
				self:GetWeaponEntity():SendWeaponAnim(ACT_VM_DRAW)
			end
		end
	elseif self.MeleeStyle == "rust" and self.UseHands then
		local owner = self:GetOwner()
		if IsValid(owner) then
			local vm = owner:GetViewModel()
			if IsValid(vm) then
				local seq = vm:LookupSequence("fists_draw")
				if seq and seq >= 0 then
					vm:SendViewModelMatchingSequence(seq)
				end
			end
		end
	end

	return true
end

function SWEP:CancelAttackTimers()
	if not self._AttackTimerIds then return end

	for _, timerName in ipairs(self._AttackTimerIds) do
		timer.Remove(timerName)
	end

	self._AttackTimerIds = {}
end

function SWEP:ScheduleAttackTimer(name, delay, fn)
	self._AttackTimerIds = self._AttackTimerIds or {}

	local timerName = "MagicMeleeAttack_" .. self:EntIndex() .. "_" .. name .. "_" .. CurTime()
	table.insert(self._AttackTimerIds, timerName)

	timer.Create(timerName, delay, 1, function()
		if not IsValid(self) then return end

		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:Alive() then return end

		local activeWep = owner:GetActiveWeapon()
		local wepClass = self.Gun or self:GetClass()
		if not IsValid(activeWep) or activeWep:GetClass() ~= wepClass then return end

		fn()
	end)
end

function SWEP:ChoosePrimaryAttack()
	local attacks = self.Primary.Attacks
	if not attacks or #attacks == 0 then return end

	self._AttackCombo = (self._AttackCombo or 0) + 1
	if self._AttackCombo > #attacks then
		self._AttackCombo = 1
	end

	return self._AttackCombo, attacks[self._AttackCombo]
end

function SWEP:GetWeaponEntity()
	return self.Weapon or self
end

function SWEP:PrimaryFireReady()
	return self:GetWeaponEntity():GetNextPrimaryFire() <= CurTime()
end

function SWEP:SetPrimaryFireDelay(delay)
	local fireTime = CurTime() + delay
	self:SetNextPrimaryFire(fireTime)

	local wep = self.Weapon
	if IsValid(wep) and wep ~= self then
		wep:SetNextPrimaryFire(fireTime)
	end
end

function SWEP:CanPrimaryAttack()
	if self.Primary.Attacks and #self.Primary.Attacks > 0 then
		return self:PrimaryFireReady()
	end

	if self.MeleeStyle == "rust" or self.MeleeStyle == "mc" then
		return self:PrimaryFireReady()
	end

	if self.Primary.ClipSize >= 0 and self:Clip1() <= 0 then
		return false
	end

	return self:PrimaryFireReady()
end

function SWEP:IsBladeMeleeDamage(damageType)
	return damageType == DMG_SLASH
end

function SWEP:GetMeleeHitFleshSound(attack, damageType)
	if attack and attack.hitflesh and attack.hitflesh ~= "" then
		return attack.hitflesh
	end

	if self:IsBladeMeleeDamage(damageType) then
		return self.SwordChop or "weapons/blades/swordchop.mp3"
	end

	return "Flesh.ImpactHard"
end

function SWEP:GetMeleeHitWorldSound(attack, damageType)
	if attack and attack.hitworld and attack.hitworld ~= "" then
		return attack.hitworld
	end

	if self:IsBladeMeleeDamage(damageType) then
		return self.KnifeShink or "weapons/blades/hitwall.mp3"
	end

	return "Concrete.Impact"
end

function SWEP:GetMeleeHitDecal(attack, damageType)
	if attack and attack.hitdecal == false then
		return nil
	end

	if attack and attack.hitdecal and attack.hitdecal ~= "" then
		return attack.hitdecal
	end

	if self:IsBladeMeleeDamage(damageType) then
		return "ManhackCut"
	end

	return "Impact.Concrete"
end

function SWEP:PerformMeleeDamage(damage, trace, damageType)
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return false end

	damageType = damageType or DMG_CLUB
	damage = damage or self.Primary.Damage or 78
	local wep = self:GetWeaponEntity()

	local function damageTarget(target, forceNormal)
		if not IsValid(target) or not (target:IsPlayer() or target:IsNPC()) then return false end

		local paininfo = DamageInfo()
		paininfo:SetDamage(damage)
		paininfo:SetDamageType(damageType)
		paininfo:SetAttacker(owner)
		paininfo:SetInflictor(wep)
		paininfo:SetDamageForce((forceNormal or owner:GetAimVector()) * 35000)
		target:TakeDamageInfo(paininfo)
		return true
	end

	if trace and trace.Hit and IsValid(trace.Entity) then
		if damageTarget(trace.Entity, trace.Normal) then
			return true
		end
	end

	local eyeTrace = owner:GetEyeTrace()
	if eyeTrace.HitPos:Distance(owner:GetShootPos()) > 75 then
		return false
	end

	if damageTarget(eyeTrace.Entity, eyeTrace.Normal) then
		return true
	end

	owner:FireBullets({
		Num = 1,
		Src = owner:GetShootPos(),
		Dir = owner:GetAimVector(),
		Spread = Vector(0, 0, 0),
		Tracer = 0,
		Force = 3,
		Damage = damage,
		DamageType = damageType,
	})

	return true
end

function SWEP:MeleeAttackTrace(attack)
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	local meleeRange = attack.len or 75
	local startPos = owner:GetShootPos()
	local aim = owner:GetAimVector()
	local endPos = startPos + aim * meleeRange
	local hullHalf = attack.hull or 12

	local slash = {
		start = startPos,
		endpos = endPos,
		filter = owner,
		mask = MASK_SHOT_HULL,
		mins = Vector(-hullHalf, -math.floor(hullHalf * 0.66), 0),
		maxs = Vector(hullHalf, math.floor(hullHalf * 0.66), 5),
	}

	local trace = util.TraceHull(slash)

	if not trace.Hit or not IsValid(trace.Entity) then
		trace = util.TraceLine({
			start = startPos,
			endpos = endPos,
			filter = owner,
			mask = MASK_SHOT_HULL,
		})
	end

	return trace
end

function SWEP:PlayMeleeAttackAnim(attack, didHit)
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	self.Owner = owner

	if attack.seq and attack.seq ~= "" then
		local vm = owner:GetViewModel()
		if IsValid(vm) then
			self:SendWeaponAnim(ACT_VM_IDLE)
			local namedSeq = vm:LookupSequence(attack.seq)
			if namedSeq >= 0 then
				vm:SetSequence(namedSeq)
			end
		end
		return
	end

	local act = didHit and (attack.act_hit or attack.act or ACT_VM_SWINGHIT) or (attack.act_miss or ACT_VM_SWINGMISS)
	self:SendWeaponAnim(act)
end

function SWEP:PerformAttackStrike(attack)
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	owner:LagCompensation(true)

	local damage = attack.dmg or self.Primary.Damage or 78
	local damageType = attack.dmgtype or DMG_CLUB
	local trace = self:MeleeAttackTrace(attack)

	if not trace then
		owner:LagCompensation(false)
		return
	end

	local function isMeleeTarget(ent)
		return IsValid(ent) and (ent:IsPlayer() or ent:IsNPC())
	end

	local eyeTrace = owner:GetEyeTrace()
	local meleeRange = attack.len or 75
	local eyeInRange = eyeTrace.HitPos:Distance(owner:GetShootPos()) <= meleeRange
	local aim = owner:GetAimVector()
	local hitFlesh = false

	if eyeInRange and isMeleeTarget(eyeTrace.Entity) then
		owner:FireBullets({
			Num = 1,
			Src = owner:GetShootPos(),
			Dir = aim,
			Spread = Vector(0, 0, 0),
			Tracer = 0,
			Force = 3,
			Damage = damage,
			DamageType = damageType,
		})
		hitFlesh = true
	elseif trace.Hit and isMeleeTarget(trace.Entity) then
		local paininfo = DamageInfo()
		paininfo:SetDamage(damage)
		paininfo:SetDamageType(damageType)
		paininfo:SetAttacker(owner)
		paininfo:SetInflictor(self:GetWeaponEntity())
		paininfo:SetDamageForce((trace.Normal or aim) * 35000)
		trace.Entity:TakeDamageInfo(paininfo)
		hitFlesh = true
	end

	if trace.Hit then
		local target = trace.Entity

		if hitFlesh and isMeleeTarget(target or eyeTrace.Entity) then
			self:EmitSound(self:GetMeleeHitFleshSound(attack, damageType))
		elseif IsValid(target) and target:GetClass() == "func_breakable_surf" then
			target:Fire("Shatter")
			self:EmitSound(self:GetMeleeHitWorldSound(attack, damageType))
		elseif trace.HitWorld then
			self:EmitSound(self:GetMeleeHitWorldSound(attack, damageType))

			local decal = self:GetMeleeHitDecal(attack, damageType)
			if decal then
				util.Decal(decal, trace.HitPos + trace.Normal, trace.HitPos - trace.Normal)
			end
		end
	elseif not hitFlesh and (not attack or not attack.snd or attack.snd == "") then
		self:EmitSound("Zombie.AttackMiss")
	end

	owner:LagCompensation(false)
end

function SWEP:PrimaryAttackAttacksStyle()
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end
	if not self:CanPrimaryAttack() then return end
	if owner:KeyDown(IN_RELOAD) or owner:KeyDown(IN_ATTACK2) then return end

	local comboIndex, attack = self:ChoosePrimaryAttack()
	if not attack then return end

	if not attack.spr and not self.SprintFire and owner:KeyDown(IN_SPEED) then return end

	self:SetPrimaryFireDelay(attack["end"] or 1)

	local strikeTrace = self:MeleeAttackTrace(attack)
	self:PlayMeleeAttackAnim(attack, strikeTrace and strikeTrace.Hit or false)

	owner:SetAnimation(PLAYER_ATTACK1)

	local viewpunch = attack.viewpunch
	if viewpunch and (viewpunch.p ~= 0 or viewpunch.y ~= 0 or viewpunch.r ~= 0) then
		owner:ViewPunch(viewpunch)
	end

	if SERVER then
		self:CancelAttackTimers()
	end

	local swingSound = attack.snd or self.RustSwingSound
	if swingSound and swingSound ~= "" then
		local soundDelay = attack.snd_delay or 0
		if soundDelay <= 0 then
			self:EmitSound(swingSound)
		elseif SERVER then
			self:ScheduleAttackTimer("swing", soundDelay, function()
				self:EmitSound(swingSound)
			end)
		else
			timer.Simple(soundDelay, function()
				if not IsValid(self) then return end
				local activeWep = IsValid(owner) and owner:GetActiveWeapon() or nil
				local wepClass = self.Gun or self:GetClass()
				if IsValid(owner) and IsValid(activeWep) and activeWep:GetClass() == wepClass then
					self:EmitSound(swingSound)
				end
			end)
		end
	end

	if SERVER then
		owner:DoAttackEvent()

		local strikeDelay = attack.delay or 0
		if strikeDelay > 0 then
			self:ScheduleAttackTimer("strike", strikeDelay, function()
				self:PerformAttackStrike(attack)
			end)
		else
			self:PerformAttackStrike(attack)
		end
	end
end

function SWEP:PrimaryAttackMCStyle()
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	self.Weapon:SetNextPrimaryFire(CurTime() + (self.Primary.Delay or 0.5))

	local spos = owner:GetShootPos()
	local sdest = spos + (owner:GetAimVector() * 70)

	local kmins = Vector(1, 1, 1) * -10
	local kmaxs = Vector(1, 1, 1) * 10

	local tr = util.TraceHull({
		start = spos,
		endpos = sdest,
		filter = owner,
		mask = MASK_SHOT_HULL,
		mins = kmins,
		maxs = kmaxs
	})

	-- Hull might hit environment stuff that line does not hit
	if not IsValid(tr.Entity) then
		tr = util.TraceLine({start = spos, endpos = sdest, filter = owner, mask = MASK_SHOT_HULL})
	end

	local hitEnt = tr.Entity

	-- effects
	if IsValid(hitEnt) then
		self.Weapon:SendWeaponAnim(ACT_VM_HITCENTER)

		local edata = EffectData()
		edata:SetStart(spos)
		edata:SetOrigin(tr.HitPos)
		edata:SetNormal(tr.Normal)
		edata:SetEntity(hitEnt)

		if hitEnt:IsPlayer() or hitEnt:GetClass() == "prop_ragdoll" then
			util.Effect("BloodImpact", edata)
		end
	else
		self.Weapon:SendWeaponAnim(ACT_VM_MISSCENTER)
	end

	if SERVER then
		owner:SetAnimation(PLAYER_ATTACK1)
	end

	self.Weapon:SetNextPrimaryFire(CurTime() + 0.43)

	local trace = owner:GetEyeTrace()
	if trace.HitPos:Distance(owner:GetShootPos()) <= 75 then
		local bullet = {}
		bullet.Num = 1
		bullet.Src = owner:GetShootPos()
		bullet.Dir = owner:GetAimVector()
		bullet.Spread = Vector(0, 0, 0)
		bullet.Tracer = 0
		bullet.Force = 3
		bullet.Damage = self.Primary.Damage or 60
		owner:DoAttackEvent()
		owner:FireBullets(bullet)
		self.Weapon:EmitSound("Weapon_Crowbar.Melee_Hit")
	else
		self.Weapon:EmitSound("Zombie.AttackMiss")
		owner:DoAttackEvent()
	end
end

function SWEP:RunRustMeleeStrike()
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	owner:DoAttackEvent()
	owner:LagCompensation(true)

	local pos = owner:GetShootPos()
	local ang = owner:GetAimVector()
	local damage = (self.Primary.Damage or 78) * math.Rand(.85, 1.25)
	local endPos = pos + ang * 75
	local damageType = self.RustMeleeDamageType or DMG_SLASH

	local slash = {
		start = pos,
		endpos = endPos,
		filter = owner,
		mask = MASK_SHOT_HULL,
		mins = Vector(-12, -8, 0),
		maxs = Vector(12, 8, 5)
	}
	local slashtrace = util.TraceHull(slash)

	if not slashtrace.Hit or not IsValid(slashtrace.Entity) then
		slashtrace = util.TraceLine({
			start = pos,
			endpos = endPos,
			filter = owner,
			mask = MASK_SHOT_HULL
		})
	end

	local function isMeleeTarget(ent)
		return IsValid(ent) and (ent:IsPlayer() or ent:IsNPC())
	end

	local eyeTrace = owner:GetEyeTrace()
	local eyeInRange = eyeTrace.HitPos:Distance(pos) <= 75
	local hitFlesh = false

	if eyeInRange and isMeleeTarget(eyeTrace.Entity) then
		owner:FireBullets({
			Num = 1,
			Src = pos,
			Dir = ang,
			Spread = Vector(0, 0, 0),
			Tracer = 0,
			Force = 3,
			Damage = damage,
			DamageType = damageType,
		})
		hitFlesh = true
	elseif slashtrace.Hit and isMeleeTarget(slashtrace.Entity) then
		local paininfo = DamageInfo()
		paininfo:SetDamage(damage)
		paininfo:SetDamageType(damageType)
		paininfo:SetAttacker(owner)
		paininfo:SetInflictor(self:GetWeaponEntity())
		paininfo:SetDamageForce((slashtrace.Normal or ang) * 35000)
		slashtrace.Entity:TakeDamageInfo(paininfo)
		hitFlesh = true
	end

	if slashtrace.Hit then
		local targ = slashtrace.Entity
		if hitFlesh and isMeleeTarget(targ or eyeTrace.Entity) then
			self:EmitSound(self:GetMeleeHitFleshSound(nil, damageType))
		elseif IsValid(targ) and targ:GetClass() == "func_breakable_surf" then
			targ:Fire("Shatter")
			self:EmitSound(self:GetMeleeHitWorldSound(nil, damageType))
		elseif slashtrace.HitWorld then
			self:EmitSound(self:GetMeleeHitWorldSound(nil, damageType))

			local decal = self:GetMeleeHitDecal(nil, damageType)
			if decal then
				util.Decal(decal, slashtrace.HitPos + slashtrace.Normal, slashtrace.HitPos - slashtrace.Normal)
			end
		end
	elseif not hitFlesh then
		self:EmitSound("Zombie.AttackMiss")
	end

	owner:LagCompensation(false)
end

function SWEP:PrimaryAttackHandsStyle()
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end
	if not self:CanPrimaryAttack() then return end
	if (not self.SprintFire and owner:KeyDown(IN_SPEED)) or owner:KeyDown(IN_RELOAD) or owner:KeyDown(IN_ATTACK2) then return end

	if SERVER then
		self:CancelAttackTimers()
	end

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

	owner:SetAnimation(PLAYER_ATTACK1)

	local swingSound = self.RustSwingSound or self.Primary.Sound or "weapons/blades/woosh.mp3"
	local soundDelay = self.RustSwingSoundDelay or 0
	if soundDelay <= 0 then
		self:EmitSound(swingSound)
	elseif SERVER then
		self:ScheduleAttackTimer("swing", soundDelay, function()
			self:EmitSound(swingSound)
		end)
	else
		timer.Simple(soundDelay, function()
			if not IsValid(self) then return end
			local activeWep = IsValid(owner) and owner:GetActiveWeapon() or nil
			local wepClass = self.Gun or self:GetClass()
			if IsValid(owner) and IsValid(activeWep) and activeWep:GetClass() == wepClass then
				self:EmitSound(swingSound)
			end
		end)
	end

	self:SetPrimaryFireDelay(self.RustMeleeDelay or 0.43)

	if not SERVER then return end

	local strikeDelay = self.RustStrikeDelay or 0
	if strikeDelay > 0 then
		self:ScheduleAttackTimer("strike", strikeDelay, function()
			self:RunRustMeleeStrike()
		end)
	else
		self:RunRustMeleeStrike()
	end
end

function SWEP:PrimaryAttack()
	if self.Primary.Attacks and #self.Primary.Attacks > 0 then
		return self:PrimaryAttackAttacksStyle()
	end

	if self.MeleeStyle == "mc" then
		return self:PrimaryAttackMCStyle()
	end

	if self.MeleeStyle == "rust" then
		return self:PrimaryAttackHandsStyle()
	end

	if not self.Owner:IsPlayer() then return end
	pos = self.Owner:GetShootPos()
	ang = self.Owner:GetAimVector()
	vm = self.Owner:GetViewModel()
	damagedice = math.Rand(.85,1.25)
	pain = self.Primary.Damage * damagedice
	if self:CanPrimaryAttack() and self.Owner:IsPlayer() then
		self.Weapon:SendWeaponAnim( ACT_VM_IDLE )
		if !self.Owner:KeyDown(IN_SPEED) and !self.Owner:KeyDown(IN_RELOAD) and !self.Owner:KeyDown(IN_ATTACK2)  then
			if self.Slash == 1 then
				--if CLIENT then return end
				vm:SetSequence(vm:LookupSequence("midslash1"))
				self.Slash = 2
			else
				--if CLIENT then return end
				vm:SetSequence(vm:LookupSequence("midslash2"))
				self.Slash = 1
			end --if it looks stupid but works, it aint stupid!
			self.Weapon:EmitSound(self.Primary.Sound)--slash in the wind sound here
				if SERVER and IsValid(self.Owner) then
					if self.Owner:Alive() then
						local wep = self.Owner:GetActiveWeapon()
						if IsValid(wep) and wep == self then
						local slash = {}
						slash.start = pos
						slash.endpos = pos + (ang * 52)
						slash.filter = self.Owner
						slash.mins = Vector(-15, -5, 0)
						slash.maxs = Vector(15, 5, 5)
						local slashtrace = util.TraceHull(slash)
						if slashtrace.Hit then
							targ = slashtrace.Entity
							if targ:IsPlayer() or targ:IsNPC() then
									self.Weapon:EmitSound(self.SwordChop)
								paininfo = DamageInfo()
								paininfo:SetDamage(pain)
								paininfo:SetDamageType(DMG_SLASH)
								paininfo:SetAttacker(self.Owner)
								paininfo:SetInflictor(self.Weapon)
								paininfo:SetDamageForce(slashtrace.Normal *35000)
								if SERVER then targ:TakeDamageInfo(paininfo) end
							elseif IsValid(slashtrace.Entity) and slashtrace.Entity:GetClass() == "func_breakable_surf" then
								slashtrace.Entity:Fire("Shatter")
							else
								self.Weapon:EmitSound(self.KnifeShink)//SHINK!
								look = self.Owner:GetEyeTrace()
								util.Decal("ManhackCut", look.HitPos + look.HitNormal, look.HitPos - look.HitNormal )
							end
						end
					end
				end
			end
			self.Owner:SetAnimation( PLAYER_ATTACK1 )
			self.Weapon:SetNextPrimaryFire(CurTime()+.4)
		end
	end
end

function SWEP:Holster()
	self:CancelAttackTimers()

	if CLIENT and IsValid(self.Owner) and not self.Owner:IsNPC() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end
	return true
end

local blue = Color( 60, 60, 158, 250 )
local red = Color(220, 65, 65, 220)
local grey = Color( 20, 20, 20, 150 )
function SWEP:DrawHUD()
	local powerW = self:GetPower() * 3
	local w, h = 300, 30
	local x, y = math.floor( ScrW() / 2 - w / 2 ), ScrH() - h - 30
	draw.RoundedBox( 0, x, y, w, h, grey )
	draw.RoundedBox( 0, x + 1, y + 1, powerW - 2, h - 2, blue )
	draw.SimpleText( powerW / 3, "Trebuchet24", ScrW() / 2, y + 3, powerW > 50 and color_white or red, TEXT_ALIGN_CENTER )
end

local LEAP_REGEN_TIME = 42
function SWEP:LeapOwner()
	if (!self.Owner:IsOnGround() || CLIENT || self:GetPower() < 100 ) then return end
	self:SetPower(0)
	local power = self.Owner:GetJumpPower()
	self.Owner:SetVelocity( self.Owner:GetAimVector() * (power * 1.75) + Vector( 0, 0, power * 2.5 ) )
	self:CallOnClient( "ForceJumpAnim", "" )
	self.Owner:EmitSound("npc/antlion_guard/foot_heavy1.wav")

	local time = hook.Run("Cloud.MagicSwordRegen", self.Owner, LEAP_REGEN_TIME) || LEAP_REGEN_TIME 
	timer.Simple(time, function()
		if !IsValid(self) then return end
		self:SetPower(100)
		self.Owner:EmitSound("HL1/fvox/power_restored.wav")	
	end)
end

local HEALTH_REGEN_TIME = 64
function SWEP:Reload()
	if CLIENT then return end
	local power = self:GetPower()
	local health = self.Owner:Health()
	if power >= 20 and CurTime() > self.cooldown and health < 100 then
		self.Owner:EmitSound("items/smallmedkit1.wav")
		if (health + 20) >= 100 then
			self.Owner:SetHealth(100)
		else
			self.Owner:SetHealth(health + 20)
		end
		self.cooldown = CurTime() + 1
		self:SetPower(power - 20)

		local time = hook.Run("Cloud.MagicSwordRegen", self.Owner, HEALTH_REGEN_TIME) || HEALTH_REGEN_TIME
		timer.Create("health_"..self.Owner:UniqueID()..CurTime(), time, 1, function()
			if !IsValid(self) then return end
			self:SetPower(self:GetPower() + 20)
		end)
	end
end

function SWEP:SecondaryAttack()
	if self.FinishDeploy && self.FinishDeploy < CurTime() then
		self:LeapOwner()
	end
end

if SERVER then
	hook.Add( "GetFallDamage", "magic_sword_fall_damage", function( ply, speed )
		if IsValid( ply ) && IsValid(ply:GetActiveWeapon()) && (ply:GetActiveWeapon().IsMagicMelee) then
			ply:ViewPunch( Angle( -10, 0, 0 ) )
			return 0
		end
	end)
end

if CLIENT then
	function SWEP:DrawWorldModel()
		if self.ShowWorldModel == nil or self.ShowWorldModel then
			if self.Offset then
				self:ApplyWorldModelOffset()
			end

			self:DrawModel()
		end
	end
end
