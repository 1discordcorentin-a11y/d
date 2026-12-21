-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_throwable_base.lua
AddCSLuaFile()

SWEP.Base = "weapon_base"
SWEP.PrintName = "Throwable"
SWEP.Category = "Blue (Weapons)"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Stackable = true
SWEP.Slot = 4
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true
SWEP.UseHands = true
SWEP.ViewModelFOV = 54
SWEP.ViewModelFlip = false
SWEP.HoldType = "slam"
SWEP.ThrowHoldType = "grenade"
SWEP.PullActivity = ACT_VM_PULLBACK_HIGH
SWEP.ThrowDelay = 1

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Pulled")
	self:NetworkVar("Float", 1, "RedrawTime")
	self:NetworkVar("Bool", 0, "Thrown")
end

function SWEP:ResetThrow()
	if SERVER then
		self:SetPulled(-1)
		self:SetRedrawTime(-1)
		self:SetThrown(false)
	end

	self:SetHoldType(self.HoldType)
end

function SWEP:Initialize()
	self:ResetThrow()
end

function SWEP:Deploy()
	self:ResetThrow()

	if SERVER then
		self:SendWeaponAnim(ACT_VM_DRAW)
		self:SetNextPrimaryFire(CurTime() + self:SequenceDuration())
	end

	return true
end

function SWEP:Holster()
	self:ResetThrow()
	return true
end

function SWEP:OnDrop()
	self:ResetThrow()
end

function SWEP:PrimaryAttack()
	if CLIENT then return end
	if self:GetPulled() >= 0 or self:GetThrown() then return end
	if self:Ammo1() <= 0 then return end

	local pl = self:GetOwner()
	if not IsValid(pl) or not pl:Alive() then return end
	if not pl:CanPullWeapon(self) then return end

	self:SetHoldType(self.PullHoldType or self.ThrowHoldType)
	self:SendWeaponAnim(self.PullActivity)
	self:SetPulled(CurTime() + self:SequenceDuration())
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:CalcThrowPower()
	return math.Clamp((CurTime() - self:GetPulled()) * 2, 0.5, 1.5)
end

function SWEP:Throw()
	if CLIENT then return end

	local pl = self:GetOwner()
	local start = pl:GetShootPos()
	local direction = pl:GetAimVector()
	local trace = util.TraceHull({
		start = start,
		endpos = start + direction * 16,
		mins = Vector(-2, -2, -2),
		maxs = Vector(2, 2, 2),
		filter = pl
	})

	if trace.StartSolid then
		self:ResetThrow()
		return
	end

	local ent = ents.Create(self.ThrowEntity)

	if not IsValid(ent) then
		self:ResetThrow()
		return
	end

	ent:SetPos(trace.Hit and trace.HitPos - direction * 2 or trace.HitPos)
	ent:SetAngles(pl:EyeAngles())
	ent:SetOwner(pl)
	ent:Spawn()
	if not IsValid(ent) then self:ResetThrow() return end

	local phys = ent:GetPhysicsObject()

	if not IsValid(phys) then
		ent:Remove()
		self:ResetThrow()
		return
	end

	phys:SetVelocity(pl:GetVelocity() + direction * 1000 * self:CalcThrowPower())
	phys:AddAngleVelocity(VectorRand() * 1000)
	if self.ThrowFuse then ent:Fuse(self.ThrowFuse) end
	if self.OnThrow then self:OnThrow(ent, pl) end

	self:TakePrimaryAmmo(1)
	self:SendWeaponAnim(ACT_VM_THROW)
	pl:AnimRestartGestureNet(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_GRENADE, true)
	self:SetPulled(-1)
	self:SetThrown(true)
	self:SetRedrawTime(CurTime() + self.ThrowDelay)
	self:SetNextPrimaryFire(self:GetRedrawTime())
	self:SetNextSecondaryFire(self:GetRedrawTime())

	if self:Ammo1() <= 0 then
		pl.cop_rdm_watch_hadgun = CurTime()

		if self.FinishLastThrowAnim then
			timer.Simple(self:SequenceDuration(), function()
				if not IsValid(self) or self:GetOwner() ~= pl or not IsValid(pl) or self:Ammo1() > 0 then return end
				if pl:GetActiveWeapon() == self then pl:SelectWeapon("keys") end

				self:Remove()
			end)

			return
		end

		pl:SelectWeapon("keys")
		self:Remove()
	end
end

function SWEP:Think()
	if CLIENT then return end

	local pl = self:GetOwner()
	if not IsValid(pl) then return end

	if not pl:Alive() or pl:GetActiveWeapon() ~= self or not pl:CanPullWeapon(self) then
		self:ResetThrow()
		return
	end

	local now = CurTime()

	if self:GetRedrawTime() >= 0 and now >= self:GetRedrawTime() then
		self:ResetThrow()
		self:SendWeaponAnim(ACT_VM_DRAW)
		self:SetNextPrimaryFire(now + self:SequenceDuration())
	end

	local readyAt = self:GetPulled()
	if readyAt < 0 or now < readyAt then return end

	if self.PullHoldType and self:GetHoldType() ~= self.ThrowHoldType then
		self:SetHoldType(self.ThrowHoldType)
	end

	if pl:KeyDown(IN_ATTACK) then return end
	if self:Ammo1() <= 0 then self:ResetThrow() return end

	self:Throw()
end

if not CLIENT then return end

function SWEP:DrawWorldModel()
	if self.GetThrown and self:GetThrown() then return end

	self:DrawModel()
end

function SWEP:DrawHUD()
	if self:GetPulled() < 0 then return end

	local width, height = 200, 8
	local x, y = (ScrW() - width) * 0.5, ScrH() - 120
	surface.SetDrawColor(0, 0, 0, 180)
	surface.DrawRect(x, y, width, height)
	surface.SetDrawColor(255, 255, 255, 220)
	surface.DrawRect(x, y, width * (self:CalcThrowPower() - 0.5), height)
end

