-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_base/sh_shooting.lua
SWEP.PunchAng = Angle()

function SWEP:CanPrimaryAttack()

	if self:GetPassive() then
		self:SetPassive(false)
		self:SetNextPrimaryFire( CurTime() + 0.1 )
		return false
	end

	if ( self:Clip1() <= 0 ) then

		self:EmitSound( self.EmptySound or "Weapon_Pistol.Empty" )
		self:SetNextPrimaryFire( CurTime() + 0.2 )
		--self:Reload()
		return false

	end

	return true

end

--SWEP.ViewKick = 0.5
SWEP.Recoil = 1
--SWEP.HorizKick = {0, 0}
SWEP.HorizRecoil = {0, 0}
SWEP.FirstShotRecoilMul = 1

SWEP.ConeStayHip = 0.02
SWEP.ConeStayAim = 0.01
SWEP.ConeMoveHip = 0.08
SWEP.ConeMoveAim = 0.04
SWEP.ConeIncrease = 0.002
SWEP.ConeRecoverySpeed = 1
--SWEP.ConeLimit = 1

SWEP.Cone = 0

local cockanim = {"cock01", "cock02", "cock03"}
function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end

	self.wasReloading = self:GetIsReloading()
	self:SetIsReloading(false)

	self:EmitSound(self:GetSuppressed() and (self.FireSound_Suppressed or "NXW_SILENCE") or (self.FireSound or self.Primary.Sound))

	--[[
	for i = 1, self.Primary.NumShots do
		self:ShootBullet(self.Primary.Damage, 1, self.Primary.Cone)
	end
	]]

	--print("Cone: " .. self.Cone)
	self:ShootBullet(self:GetDamage(), self.Primary.NumShots, self.Cone)

	--local tempHoriz = util.SharedRandom("nxwnxwnxw", self.HorizKick[1], self.HorizKick[2], self:EntIndex())
	local permHoriz = util.SharedRandom("wnxwnxwnx", self.HorizRecoil[1], self.HorizRecoil[2], self:EntIndex())

	if SERVER or IsFirstTimePredicted() then
		self.Tired = self.Tired + 1
		if self.debugnumshots then print(SERVER, CurTime(), self.Tired) end
		--print(SERVER, self.Tired, noises[self.Tired])

		--self.Cone = math.min(self.Cone + self.ConeIncrease, self.ConeLimit)
		self.Cone = self.Cone + self.ConeIncrease
	end

	--local tempPunch = Angle(-self.ViewKick, -tempHoriz, 0)
	local permPunch = Angle(-self.Recoil, -permHoriz, 0) * (self.Tired == 1 and self.FirstShotRecoilMul or 1)

	self:GetOwner():ViewPunch(permPunch * 0.1)

	if CLIENT and IsFirstTimePredicted() then
		self:GetOwner().AccumulatedPunchAng = (self:GetOwner().AccumulatedPunchAng or Angle()) + permPunch
		self.KickBack = 1
	end

	self:TakePrimaryAmmo(1 or self.Primary.NumShots)

	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:SetReloadTimer(CurTime() + self.Primary.Delay)

	if self:GetIronsights() and self:HasSniperScope() then
		self:SetNextSecondaryFire(CurTime() + 0.2)
	end

	if self:GetClass() == "nxw_m24" then
		--self:SendAnim(table.iRandom(cockanim))
	end
	self:SendAnim(table.iRandom(cockanim))

	self:ProcChargeTimer()
end

function SWEP:ApplyDamageFalloff(ent, tr, dmg)
	local dist = tr.StartPos:Distance(tr.HitPos)

	if dist > self.FalloffBegin then
		local mul = math.Clamp((dist-self.FalloffBegin)/(self.FalloffEnd-self.FalloffBegin), 0, 1)
		dmg:SetDamage(math.Round(dmg:GetDamage() - (dmg:GetDamage() - self:GetDamageMin()) * mul))
	end

	--[[
	if CLIENT and tr.Entity:IsValid() and (tr.Entity:IsPlayer() or tr.Entity:IsNPC()) then
		if tr.Entity:Health() - dmg:GetDamage() <= 0 then
			surface.PlaySound("hitmarker_heavy.wav")
		else
			surface.PlaySound("hitmarker.wav")
		end
	end
	]]
end

function SWEP:GetBulletDirection()
	return self:GetOwner():GetAimVector()
end

function SWEP:ShootBullet( damage, num_bullets, aimcone )
	local bullet = {}

	--local punch = self:GetOwner():GetViewPunchAngles():U()

	bullet.Num 	= num_bullets
	bullet.Src 	= self:GetOwner():GetShootPos()
	bullet.Dir 	= self:GetBulletDirection()
	bullet.Spread 	= Vector( aimcone, aimcone, 0 )
	bullet.Tracer	= 1
	--bullet.TracerName = "AirboatGunTracer"
	bullet.Force	= damage * 0.5
	bullet.Damage	= damage
	bullet.AmmoType = "Pistol"
	bullet.Distance = self.TerminationDistance

	bullet.Callback = function(attacker, tr, dmg)
		if SERVER and DarkRP.handleCarWindowPellet and DarkRP.handleCarWindowPellet(self, attacker, tr, dmg) then
			return {damage = false, effects = false}
		end

		-- Predicted bullets hit the original physics hull even after the glass is gone.
		-- The server already sends the glass break and the actual terminal impact.
		if CLIENT and tr.Hit and not tr.StartSolid and IsValid(tr.Entity) and tr.Entity:IsVehicle() and DarkRP.traceCarWindow then
			local car = tr.Entity
			if car:IsTransportSeat() then car = car:GetParent() end
			if IsValid(car) and DarkRP.traceCarWindow(car, tr.StartPos, tr.Normal, self.TerminationDistance) then
				return {effects = false}
			end
		end

		self:ApplyDamageFalloff(attacker, tr, dmg)
	end

	self:GetOwner():FireBullets( bullet )

	self:ShootEffects()
end

if CLIENT then

	hook.Add("Think", "nxw_punchang", function()
		if not LocalPlayer().AccumulatedPunchAng then return end

		--[[
		if not LocalPlayer().OldHumanAngle then LocalPlayer().OldHumanAngle = LocalPlayer():EyeAngles() end
		if not LocalPlayer().AutoReturn then LocalPlayer().AutoReturn = Angle() end

		local dtHuman = LocalPlayer().OldHumanAngle - LocalPlayer():EyeAngles()
		print(dtHuman)
		]]

		local oldValue = LocalPlayer().AccumulatedPunchAng
		LocalPlayer().AccumulatedPunchAng = LerpAngle(math.min(1, FrameTime() * 15), LocalPlayer().AccumulatedPunchAng, Angle())
		local dtPunch = oldValue - LocalPlayer().AccumulatedPunchAng

		--[[
		local dtReturn = Angle()
		local firedSomething = (CurTime() - LocalPlayer():GetActiveWeapon():LastShootTime()) <= (LocalPlayer():GetActiveWeapon().Primary.Automatic and LocalPlayer():GetActiveWeapon().Primary.Delay or 0.1) --and math.max(math.abs(dtPunch.p), math.abs(dtPunch.y), math.abs(dtPunch.r)) > 0.01

		LocalPlayer().AutoReturn = LocalPlayer().AutoReturn + dtPunch

		--print(dtPunch:Forward():Dot(dtHuman:Forward()))

		if not firedSomething then
			local old = LocalPlayer().AutoReturn
			LocalPlayer().AutoReturn = LerpAngle(math.min(1, FrameTime() * 5), LocalPlayer().AutoReturn, Angle())
			dtReturn = old - LocalPlayer().AutoReturn
		end

		if math.max(math.abs(dtHuman.p), math.abs(dtHuman.y), math.abs(dtHuman.r)) > 1 then
			LocalPlayer().AutoReturn:Zero()
		end
		]]

		LocalPlayer():SetEyeAngles((LocalPlayer().LocalEyeAngles and LocalPlayer():LocalEyeAngles() or LocalPlayer():EyeAngles()) + dtPunch --[[- dtReturn]])

		--[[
		LocalPlayer().OldHumanAngle = LocalPlayer():EyeAngles()
		]]
	end)
end

