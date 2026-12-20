-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_signal_jammer/shared.lua
SWEP.PrintName = "Signal Jammer"
SWEP.Author = "CG"
SWEP.Category = "Terrorist"
SWEP.Slot = 4
SWEP.SlotPos = 15
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true
SWEP.Weight = 1
SWEP.HoldType = "slam"
SWEP.ViewModelFOV = 70
SWEP.ViewModel = "models/anthon/drone_jammer_viewmodel.mdl"
SWEP.WorldModel = "models/anthon/drone_jammer.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "slam"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType("slam")
end

local function GetPlacementTrace(owner)
	local tr = util.TraceLine({
		start = owner:EyePos(),
		endpos = owner:EyePos() + owner:GetAimVector() * 150,
		filter = owner,
	})

	if not tr.Hit or tr.HitSky then return end
	return tr
end

function SWEP:PlaceJammer(owner, tr)
	local jammer = ents.Create("ent_signal_jammer")
	if not IsValid(jammer) then return end

	local normal = tr.HitNormal

	-- Derive angle from wall normal so the screen faces outward on any wall
	local ang = normal:Angle()
	ang:RotateAroundAxis(Vector(0, 0, 1), -90)
	ang.p = 0
	ang.r = 0

	jammer:SetPos(tr.HitPos + normal * 3)
	jammer:SetAngles(ang)
	jammer:Spawn()

	local phys = jammer:GetPhysicsObject()
	if IsValid(phys) then
		phys:EnableMotion(false)
	end

	jammer:CPPISetOwner(owner)

	self:TakePrimaryAmmo(1)
	owner:EmitSound("buttons/button14.wav")

	DarkRP.NotifyWithID(owner, "Signal Jammer deployed! Active for 30 seconds.", "Terrorist")

	timer.Simple(0.5, function()
		if not IsValid(self) or not IsValid(owner) then return end
		if self:Clip1() <= 0 and owner:GetAmmoCount(self:GetPrimaryAmmoType()) <= 0 then
			owner:StripWeapon("weapon_signal_jammer")
		end
	end)
end

function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end
	self:SetNextPrimaryFire(CurTime() + 1)

	if CLIENT then return end
	if self.Deploying then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if not GetPlacementTrace(owner) then
		DarkRP.NotifyWithID(owner, "Aim at a wall or surface to place the jammer.", "Terrorist")
		return
	end

	for _, ent in ipairs(ents.FindByClass("ent_signal_jammer")) do
		if IsValid(ent) and ent:CPPIGetOwner() == owner then
			DarkRP.NotifyWithID(owner, "You already have an active jammer. Wait for it to expire.", "Terrorist")
			return
		end
	end

	local duration = 1
	local vm = owner:GetViewModel()
	if IsValid(vm) then
		local seq = vm:LookupSequence("deploy")
		if seq >= 0 then
			vm:SendViewModelMatchingSequence(seq)
			duration = vm:SequenceDuration(seq)
		end
	end

	self.Deploying = true
	self:SetNextPrimaryFire(CurTime() + duration + 0.25)

	timer.Simple(duration, function()
		if not IsValid(self) then return end
		self.Deploying = nil

		if not IsValid(owner) or not owner:Alive() then return end
		if owner:GetActiveWeapon() ~= self then return end

		local tr = GetPlacementTrace(owner)
		if not tr then
			DarkRP.NotifyWithID(owner, "Deployment cancelled, no valid surface.", "Terrorist")
			return
		end

		self:PlaceJammer(owner, tr)

		local vm = owner:GetViewModel()
		if IsValid(vm) then
			local ready = vm:LookupSequence("Ready")
			if ready >= 0 then
				vm:SendViewModelMatchingSequence(ready)
			end
		end
	end)
end

function SWEP:Holster()
	self.Deploying = nil
	return true
end

function SWEP:SecondaryAttack() end

