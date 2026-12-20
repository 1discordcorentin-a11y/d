-- oink.industries
-- lua source: addons/m9k/lua/weapons/rust_torch_perma/shared.lua
-- Rust torch (perma variant).
-- Magic sword base (power bar, reload heal). Glow only, no melee.

SWEP.Base = "weapon_lightsaber"
DEFINE_BASECLASS(SWEP.Base)

SWEP.Gun = "rust_torch_perma"

SWEP.PrintName = "Rust Torch"
SWEP.Category = "Rust"

SWEP.HoldType = "slam"
SWEP.UseHands = true 
SWEP.ViewModelFOV = 60
SWEP.DrawAmmo = false
SWEP.ShowWorldModel = true
SWEP.SprintFire = true

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.ViewModel = "models/weapons/yurie_rustalpha/c-vm-torch.mdl"
SWEP.WorldModel = "models/weapons/yurie_rustalpha/wm-torch-irp.mdl"

SWEP.Offset = {
	Pos = {
		Up = 0,
		Right = 2.5,
		Forward = 3.25,
	},
	Ang = {
		Up = 180,
		Right = 0,
		Forward = 180,
	},
	Scale = 1,
}

function SWEP:SetHasTorchGlowEffect(on)
	if SERVER then
		self:SetNW2Bool("HasTorchGlowEffect", on)
	end
end

function SWEP:GetHasTorchGlowEffect()
	return self:GetNW2Bool("HasTorchGlowEffect", false)
end

function SWEP:GetTorchFlamePos()
	if self._torchFlamePosTarget then
		return self._torchFlamePosTarget
	end

	local owner = self:GetOwner()
	if not IsValid(owner) then return self:GetPos() end

	local handBone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	if not handBone then return owner:EyePos() end

	local boneMat = owner:GetBoneMatrix(handBone)
	local pos, ang
	if boneMat then
		pos, ang = boneMat:GetTranslation(), boneMat:GetAngles()
	else
		pos, ang = owner:GetBonePosition(handBone)
	end

	if self.Offset then
		local opos, oang = self.Offset.Pos, self.Offset.Ang
		pos = pos + ang:Forward() * opos.Forward + ang:Right() * opos.Right + ang:Up() * opos.Up
		ang:RotateAroundAxis(ang:Up(), oang.Up)
		ang:RotateAroundAxis(ang:Right(), oang.Right)
		ang:RotateAroundAxis(ang:Forward(), oang.Forward)
	end

	return pos + ang:Forward() * 14 + ang:Up() * 2
end

function SWEP:OnTorchDraw()
	if CLIENT then
		self:EmitSound("YURIE_RUSTALPHA.Draw")
		self._torchGlowClient = true
		self._torchLightPos = nil
		self._torchParticleNext = 0
		self._torchMatIndex = 1
	end

	if SERVER then
		self:SetHasTorchGlowEffect(true)
	end
end

function SWEP:StopSounds()
	if SERVER then
		self:SetHasTorchGlowEffect(false)
	end

	self._torchGlowClient = false
	self._torchLightPos = nil
	self._torchParticleNext = nil
	self._torchFlamePosTarget = nil

	if CLIENT then
		self:ClearTorchDynamicLight()
	end
end

function SWEP:Deploy()
	self.FinishDeploy = CurTime() + 0.25

	local owner = self:GetOwner()
	if IsValid(owner) then
		self.Owner = owner
	end

	self:SendWeaponAnim(ACT_VM_DRAW)
	self:OnTorchDraw()

	return true
end

function SWEP:OnRemove()
	self:StopSounds()

	if CLIENT and self._torchEmitter then
		self._torchEmitter:Finish()
		self._torchEmitter = nil
	end

	if BaseClass.OnRemove then
		BaseClass.OnRemove(self)
	end
end

function SWEP:Holster()
	local retval = BaseClass.Holster(self)

	if retval then
		self:StopSounds()
	end

	return retval
end

function SWEP:PrimaryAttack()
	return false
end

if CLIENT then
	function SWEP:IsLocalFirstPerson()
		local owner = self:GetOwner()
		return IsValid(owner) and owner == LocalPlayer() and not owner:ShouldDrawLocalPlayer()
	end

	function SWEP:CacheTorchFlamePosFromAttachment(ent)
		if not IsValid(ent) then return end

		local att = ent:GetAttachment(1)
		if att and att.Pos then
			self._torchFlamePosTarget = att.Pos
		end
	end

	function SWEP:ViewModelDrawn()
		if not (self:GetHasTorchGlowEffect() or self._torchGlowClient) then return end
		if not self:IsLocalFirstPerson() then return end

		local owner = self:GetOwner()
		if not IsValid(owner) then return end

		self:CacheTorchFlamePosFromAttachment(owner:GetViewModel())
		self:UpdateTorchEffects()
	end

	function SWEP:DrawWorldModel()
		if self.ShowWorldModel == nil or self.ShowWorldModel then
			if self.Offset then
				self:ApplyWorldModelOffset()
			end

			self:DrawModel()

			if not self:IsLocalFirstPerson() then
				self:CacheTorchFlamePosFromAttachment(self)
			end
		end

		-- DrawWorldModel runs on every client that sees the torch; Think only runs for the holder,
		-- so third-person fire has to be driven from here for other players to see it.
		if (self:GetHasTorchGlowEffect() or self._torchGlowClient) and not self:IsLocalFirstPerson() then
			self:UpdateTorchEffects()
		end
	end

	function SWEP:UpdateTorchEffects()
		-- Draw hooks can fire more than once per frame (reflections, shadows); only update once
		local frame = FrameNumber()
		if self._torchFxFrame == frame then return end
		self._torchFxFrame = frame

		self:UpdateTorchDynamicLight()
		self:UpdateTorchParticles()
	end

	local torchFlameMaterialPaths = {
		"effects/yurie_rustalpha/flame1",
		"effects/yurie_rustalpha/flame2",
		"effects/yurie_rustalpha/flame3",
	}

	local function getTorchFlameMaterials()
		if RustTorchFlameMaterials then
			return RustTorchFlameMaterials
		end

		RustTorchFlameMaterials = {}

		for _, materialPath in ipairs(torchFlameMaterialPaths) do
			local mat = Material(materialPath)
			if mat and not mat:IsError() then
				RustTorchFlameMaterials[#RustTorchFlameMaterials + 1] = mat
			end
		end

		if #RustTorchFlameMaterials == 0 then
			for i = 1, 5 do
				RustTorchFlameMaterials[i] = Material("particles/flamelet" .. i)
			end
		end

		return RustTorchFlameMaterials
	end

	function SWEP:ClearTorchDynamicLight()
		if self.DLight then
			self.DLight.dietime = -1
		end
	end

	function SWEP:UpdateTorchDynamicLight()
		if not DynamicLight then return end

		local targetPos = self:GetTorchFlamePos()
		local lerpSpeed = math.min(1, FrameTime() * 14)
		self._torchLightPos = self._torchLightPos and LerpVector(lerpSpeed, self._torchLightPos, targetPos) or targetPos

		self.DLight = self.DLight or DynamicLight(self:EntIndex())
		self.DLight.pos = self._torchLightPos
		self.DLight.r = 63
		self.DLight.g = 31
		self.DLight.b = 0
		self.DLight.decay = 1000
		self.DLight.brightness = 1
		self.DLight.size = 768
		self.DLight.dietime = CurTime() + 0.2
	end

	function SWEP:UpdateTorchParticles()
		if CurTime() < (self._torchParticleNext or 0) then return end

		self._torchParticleNext = CurTime() + 0.03
		self._torchMatIndex = (self._torchMatIndex or 1)

		local flamePos = self:GetTorchFlamePos()
		local emitter = self._torchEmitter
		if emitter and emitter:IsValid() then
			emitter:SetPos(flamePos)
		else
			emitter = ParticleEmitter(flamePos)
			if not emitter then return end
			self._torchEmitter = emitter
		end

		local flameMaterials = getTorchFlameMaterials()
		local mat = flameMaterials[self._torchMatIndex]
		local particle = emitter:Add(mat, flamePos)

		if particle then
			particle:SetVelocity(VectorRand() * 6 + Vector(0, 0, 16))
			particle:SetLifeTime(0)
			particle:SetDieTime(math.Rand(0.15, 0.35))
			particle:SetStartAlpha(255)
			particle:SetEndAlpha(0)
			particle:SetStartSize(math.Rand(5, 10))
			particle:SetEndSize(0)
			particle:SetRoll(math.Rand(0, 360))
			particle:SetColor(255, 170, 70)
		end

		self._torchMatIndex = self._torchMatIndex % #flameMaterials + 1
	end
end

