-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_m24.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "M24"
SWEP.Slot = 4

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/support/m24_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_m24.mdl")

SWEP.SupportedAttachments = {"suppressor"}
SWEP.AttachmentBGs = {["suppressor"] = {bg = 3, sbg = 1},
["harrisbipod"] = {bg = 5, sbg = 1}}

SWEP.FireSound = Sound("FAS2_M24")
SWEP.FireSound_Suppressed = Sound("FAS2_M24_S")
SWEP.EmptySound = Sound("weapons/empty_sniperrifles.wav")

SWEP.Primary.Damage = 60
SWEP.Primary.DamageMin = 40
SWEP.Primary.DamageNoCharge = 20
SWEP.Primary.DamageMinNoCharge = 10
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 1.666
SWEP.BoltStartDelay = 0.12
SWEP.BoltSettleTime = 0.04

SWEP.FalloffBegin = 1049
SWEP.FalloffEnd = 4199
SWEP.TerminationDistance = 8192

SWEP.Recoil = 10.0
SWEP.HorizRecoil = {-1.0, 1.0}
SWEP.FirstShotRecoilMul = 1

SWEP.ConeStayHip = 1
SWEP.ConeStayAim = 0.00032
SWEP.ConeMoveHip = 1.5
SWEP.ConeMoveAim = 0.03
SWEP.ConeIncrease = 0.016
SWEP.ConeRecoverySpeed = 4

--SWEP.ScopeCharging = true
--SWEP.ChargeTime = 2

SWEP.Primary.ClipSize = 5
SWEP.Primary.DefaultClip = 5
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "rifleammo"

SWEP.MuzzleFlashEffect = "muzzleflash_m14"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true
SWEP.WorldMuzzleName = "2"
SWEP.SniperScope = true
SWEP.IronFOV = 10
SWEP.AimTime = 0.45
SWEP.ScopeSwayPitch = 0.18
SWEP.ScopeSwayYaw = 0.24
SWEP.ScopeBreathDrain = 25
SWEP.ScopeBreathMinimum = 0
SWEP.ScopeBreathStart = 25
SWEP.ScopeBreathExhaustedStart = 50


SWEP.IronSightsPos = Vector(-2.759, -5.731, 1.443)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-11.869, 17.129, -16.056)

local fpos = Vector(-1, 12.5, 1.5)
local fang = Vector(0, 0, 180)
SWEP.Offset = {
	Pos = {
		Up = -3,
		Right = -fpos.x,
		Forward = fpos.y,
	},
	Ang = {
		Up = fang.y,
		Right = fang.x,
		Forward = fang.z,
	},
	Scale = 1
}

local scopeGlints = ents.FindByClass("nxw_m24")
local scopeLensPos = Vector(3.132442, 0.034650, 3.322244)

function SWEP:GetScopeGlintTransform(pl)
	local handBone = pl:LookupBone("ValveBiped.Bip01_R_Hand")
	if not handBone then return end

	local handPos, handAng
	if CLIENT then
		local boneMatrix = pl:GetBoneMatrix(handBone)
		if not boneMatrix then return end

		handPos, handAng = boneMatrix:GetTranslation(), boneMatrix:GetAngles()
	else
		handPos, handAng = pl:GetBonePosition(handBone)
		if not handPos or not handAng then return end
	end

	local offset = self.Offset
	local modelPos = handPos + handAng:Forward() * offset.Pos.Forward
		+ handAng:Right() * offset.Pos.Right + handAng:Up() * offset.Pos.Up
	handAng:RotateAroundAxis(handAng:Up(), offset.Ang.Up)
	handAng:RotateAroundAxis(handAng:Right(), offset.Ang.Right)
	handAng:RotateAroundAxis(handAng:Forward(), offset.Ang.Forward)
	-- Measured on the front w_lens_env surface after the model's idle pose.
	local pos = LocalToWorld(scopeLensPos * offset.Scale, angle_zero, modelPos, handAng)
	return pos, handAng:Forward()
end

function SWEP:SetupDataTables()
	self.BaseClass.SetupDataTables(self)
	self:NetworkVar("Bool", 5, "ScopeGlintActive")
	self:NetworkVar("Bool", 6, "HoldingBreath")
	self:NetworkVar("Float", 3, "BreathChangeTime")
	self:NetworkVar("Float", 4, "BreathSwayStart")
	self:NetworkVar("Vector", 0, "ScopeGlintPos")
	self:NetworkVar("Vector", 1, "ScopeGlintDirection")
	self:NetworkVar("Vector", 2, "ScopeGlintEyePos")
	if SERVER then self:SetBreathSwayStart(1) end
end

function SWEP:Initialize()
	self.BaseClass.Initialize(self)
	if not table.iHasValue(scopeGlints, self) then table.insert(scopeGlints, self) end
	self.scopeGlintList = scopeGlints
end

function SWEP:GetScopeSwayScale()
	local progress = math.Clamp((CurTime() - self:GetBreathChangeTime()) / 0.2, 0, 1)
	return Lerp(progress, self:GetBreathSwayStart(), self:GetHoldingBreath() and 0.08 or 1)
end

function SWEP:GetScopeBreathThreshold(breath)
	return breath and breath:IsExhausted() and self.ScopeBreathExhaustedStart or self.ScopeBreathStart
end

function SWEP:UpdateScopeBreath(forceStop)
	-- Existing weapons acquire the new data-table accessors during a live refresh.
	if not SERVER or not self.GetHoldingBreath then return end

	local delta = ThinkDelta(self)
	local pl = self:GetOwner()
	local breath = IsValid(pl) and pl:FindStat("breath")
	local holding = self:GetHoldingBreath()
	local eligible = not forceStop and IsValid(pl) and pl:Alive() and pl:GetActiveWeapon() == self
		and self:GetIronsights() and not self:GetPassive() and not self:GetIsReloading()
		and not pl:InVehicle() and pl:WaterLevel() < 3 and pl:GetVelocity():Length2D() <= 20
		and breath and not breath._isolationFrozen

	if holding and eligible then
		local amount = math.min(math.max(0, breath:Get() - self.ScopeBreathMinimum), delta * self.ScopeBreathDrain)
		if amount > 0 then breath:Add(-amount) end

		if amount > 0 and breath:Get() <= 0 then
			local drowning = pl:GetStat("drowning")
			drowning:Add(20)
			local damage = DamageInfo()
			damage:SetDamageType(DMG_DROWN)
			damage:SetDamage(5)
			pl:TakeDamageInfo(damage)
		end
	end

	local wantsHold = eligible and pl:KeyDown(IN_SPEED) and breath:Get() > self.ScopeBreathMinimum
		and (holding or breath:Get() >= self:GetScopeBreathThreshold(breath)) or false
	if holding == wantsHold then return end

	local scale = self:GetScopeSwayScale()
	self:SetBreathSwayStart(scale)
	self:SetBreathChangeTime(CurTime())
	self:SetHoldingBreath(wantsHold)
end

function SWEP:GetScopeSwayAngles()
	local pl = self:GetOwner()

	if not self.GetHoldingBreath or not IsValid(pl) or not pl:Alive() or pl:GetActiveWeapon() ~= self
		or not self:GetIronsights() or self:GetPassive() or self:GetIsReloading() or pl:InVehicle() then
		return angle_zero
	end

	local time = CurTime()
	local breath = pl:FindStat("breath")
	local recovery = breath and math.Clamp(1 - breath:Get() / self:GetScopeBreathThreshold(breath), 0, 1) or 0
	local scale = self:GetScopeSwayScale() * (1 + recovery * 1.5)
		* (1 + math.Clamp(pl:GetVelocity():Length2D() / 150, 0, 1))
	return Angle(
		(math.sin(time * 1.7) * 0.7 + math.sin(time * 3.9) * 0.3) * self.ScopeSwayPitch * scale,
		(math.sin(time * 1.3 + 1.2) * 0.7 + math.sin(time * 3.1) * 0.3) * self.ScopeSwayYaw * scale,
		0
	)
end

function SWEP:GetBulletDirection()
	if SERVER then self:UpdateScopeBreath() end
	return (self:GetOwner():GetAimVector():Angle() + self:GetScopeSwayAngles()):Forward()
end

function SWEP:ApplyDamageFalloff(ent, tr, damage)
	self.BaseClass.ApplyDamageFalloff(self, ent, tr, damage)
	if not SERVER then return end

	-- A separate message also reaches the predicting shooter, not only observers.
	net.Start("nx_m24_trail")
	net.WriteVector(tr.StartPos)
	net.WriteVector(tr.HitPos)
	net.WriteEntity(self)
	net.Broadcast()
end

function SWEP:CalcView(pl, pos, ang, fov)
	if GetViewEntity() ~= pl or pl:ShouldDrawLocalPlayer() then return pos, ang, fov end
	return pos, ang + self:GetScopeSwayAngles(), fov
end

function SWEP:StopBoltAnimation()
	local state = self.boltAnimation
	self.boltAnimation = nil
	if not state or not state.started or not IsValid(state.vm) then return end
	if state.vm.nxM24BoltAnimation ~= state then return end

	state.vm.nxM24BoltAnimation = nil
	if state.vm:GetModel() ~= state.model or state.vm:GetSequence() ~= state.sequence then return end

	state.vm:SetPlaybackRate(1)
end

function SWEP:SendAnim(name)
	if name ~= "cock01" and name ~= "cock02" and name ~= "cock03" then
		self:StopBoltAnimation()
		return self.BaseClass.SendAnim(self, name)
	end

	if not IsFirstTimePredicted() then return end

	self:StopBoltAnimation()

	local pl = self:GetOwner()
	if not IsValid(pl) then return end

	local vm = pl:GetViewModel()
	if not IsValid(vm) then return end

	-- Use the same variant in predicted client and server animation controllers.
	local variant = math.min(3, math.floor(util.SharedRandom("nxw_m24_cock", 1, 4)))
	local sequence = vm:LookupSequence("cock0" .. variant)
	if sequence < 0 then return end

	self.boltAnimation = {
		owner = pl,
		vm = vm,
		model = vm:GetModel(),
		sequence = sequence,
		previousSequence = vm:GetSequence(),
		startTime = CurTime() + self.BoltStartDelay,
		finishTime = CurTime() + self.Primary.Delay - self.BoltSettleTime,
	}

	return sequence
end

function SWEP:Think()
	self.BaseClass.Think(self)
	self:UpdateScopeBreath()

	if self.scopeGlintList ~= scopeGlints then
		if not table.iHasValue(scopeGlints, self) then table.insert(scopeGlints, self) end
		self.scopeGlintList = scopeGlints
	end

	local state = self.boltAnimation
	if not state then return end

	local pl = self:GetOwner()
	local vm = state.vm

	if not IsValid(pl) or pl ~= state.owner or not pl:Alive() or pl:GetActiveWeapon() ~= self
		or not IsValid(vm) or pl:GetViewModel() ~= vm or vm:GetModel() ~= state.model
		or self:GetIsReloading() then
		self:StopBoltAnimation()
		return
	end

	local now = CurTime()

	if now >= state.finishTime then
		self:StopBoltAnimation()
		return
	end

	if not state.started then
		if vm:GetSequence() ~= state.previousSequence then
			self:StopBoltAnimation()
			return
		end

		if now < state.startTime then return end

		local moveTime = state.finishTime - now

		if moveTime <= 0 then
			self:StopBoltAnimation()
			return
		end

		vm.nxM24BoltAnimation = state
		vm:SendViewModelMatchingSequence(state.sequence)
		vm:SetPlaybackRate(vm:SequenceDuration(state.sequence) / moveTime)
		state.started = true
		return
	end

	if vm.nxM24BoltAnimation ~= state or vm:GetSequence() ~= state.sequence or vm:GetCycle() >= 1 then
		self:StopBoltAnimation()
		return
	end
end

function SWEP:Holster()
	self:UpdateScopeBreath(true)
	self:StopBoltAnimation()
	return self.BaseClass.Holster(self)
end

function SWEP:OwnerChanged()
	self:UpdateScopeBreath(true)
	self:StopBoltAnimation()
end

function SWEP:OnRemove()
	self:UpdateScopeBreath(true)
	self:StopBoltAnimation()
	table.iRemoveByValue(scopeGlints, self)
	self.scopeGlintList = nil
end

if SERVER then
	util.AddNetworkString("nx_m24_trail")

	function SWEP:UpdateTransmitState()
		return TRANSMIT_ALWAYS
	end

	hook.Add("Think", "nx_m24_scope_glints", function()
		for weaponId, weapon in backipairs(scopeGlints) do
			if not IsValid(weapon) then
				table.remove(scopeGlints, weaponId)
			else
				local pl = weapon:GetOwner()
				local active = IsValid(pl) and pl:IsPlayer() and pl:Alive()
					and pl:GetActiveWeapon() == weapon and weapon:GetIronsights()
					and not weapon:GetPassive() and not weapon:GetIsReloading()

				if active then
					local pos = weapon:GetScopeGlintTransform(pl)
					active = pos ~= nil

					if active then
						weapon:SetScopeGlintPos(pos)
						weapon:SetScopeGlintDirection(pl:GetAimVector())
						weapon:SetScopeGlintEyePos(pl:EyePos())
					end
				end

				weapon:SetScopeGlintActive(active)
			end
		end
	end)

	return
end

net.Receive("nx_m24_trail", function()
	local data = EffectData()
	data:SetStart(net.ReadVector())
	data:SetOrigin(net.ReadVector())
	local weapon = net.ReadEntity()
	if IsValid(weapon) then data:SetStart(weapon:GetTracerOrigin()) end
	util.Effect("nx_m24_trail", data, true)
end)

function SWEP:DrawHUDBackground()
	self.BaseClass.DrawHUDBackground(self)
	if not self.GetHoldingBreath or not self:GetIronsights() or self.LerpSights < 1 then return end

	local pl = self:GetOwner()
	if not IsValid(pl) or GetViewEntity() ~= pl or pl:ShouldDrawLocalPlayer() then return end

	local breath = pl:FindStat("breath")
	local amount = breath and breath:Get() or 0
	local x, y = ScrW() / 2, ScrH() / 2 + yscale(180)
	local width, height = yscale(180), yscale(3)
	local holding = self:GetHoldingBreath()
	local recovering = not holding and amount < self:GetScopeBreathThreshold(breath)

	if not holding and not recovering then
		local caption = DarkRP.getPhrase("nxw_breath_hold", string.upper(input.LookupBinding("+speed", true) or "?"))
		draw.BeautyText(caption, "nx_hud_small", "nx_hud_small_shadow", x, y, color_white, 0.5, 0)
	end

	surface.SetDrawColor(255, 255, 255, 50)
	surface.DrawRect(x - width / 2, y + yscale(24), width, height)

	if recovering then
		surface.SetDrawColor(255, 65, 65, 100 + 155 * (0.5 + 0.5 * math.sin(CurTime() * 8)))
	else
		surface.SetDrawColor(168, 183, 203, 220)
	end

	surface.DrawRect(x - width / 2, y + yscale(24), width * math.Clamp(amount / 100, 0, 1), height)
end

local glintMaterial = CreateMaterial("nx_m24_scope_glint_ignorez", "UnlitGeneric", {
	["$basetexture"] = "sprites/light_glow02",
	["$additive"] = "1",
	["$vertexcolor"] = "1",
	["$vertexalpha"] = "1",
	["$ignorez"] = "1"
})
local glintColor = Color(255, 245, 215)
local coreColor = Color(255, 255, 255)
local coneDot = math.cos(math.rad(12))

local function drawScopeGlint(weapon, view, skybox)
	if not weapon:GetScopeGlintActive() then return end

	local pl = weapon:GetOwner()
	if pl == GetViewEntity() and not pl:ShouldDrawLocalPlayer() then return end

	local pos = weapon:GetScopeGlintPos()
	local direction = weapon:GetScopeGlintDirection()
	local eyePos = weapon:GetScopeGlintEyePos()

	if IsValid(pl) and not pl:IsDormant() then
		local modelPos = weapon:GetScopeGlintTransform(pl)
		if modelPos then pos = modelPos end

		direction = pl:GetAimVector()
		eyePos = pl:EyePos()
	end

	local toViewer = view.origin - eyePos
	local distance = toViewer:Length()
	if distance == 0 then return end

	toViewer:Normalize()
	local alignment = direction:Dot(toViewer)
	if alignment <= coneDot then return end

	local scale = skybox and skybox.scale or 1

	if not weapon.scopeGlintVisibility then
		weapon.scopeGlintVisibility = {
			world = util.GetPixelVisibleHandle(),
			sky = util.GetPixelVisibleHandle()
		}
	end

	--local checkPos = eyePos + vector_up * 8 + direction * 16
	local checkPos = eyePos
	local visiblePos = skybox and skybox.origin + checkPos / scale or checkPos
	local handle = skybox and weapon.scopeGlintVisibility.sky or weapon.scopeGlintVisibility.world
	local visibility = util.PixelVisible(visiblePos, 16 / scale, handle)
	if visibility <= 0 then return end

	local strength = math.Clamp((alignment - coneDot) / (1 - coneDot), 0, 1) ^ 2 * (visibility ^ (1/2))
	local size = math.Clamp(distance * 0.008, 48, 256) / scale
	local drawPos = skybox and skybox.origin + pos / scale or pos
	glintColor.a = 255 * strength
	coreColor.a = glintColor.a
	render.DrawSprite(drawPos, size, size, glintColor)
	render.DrawSprite(drawPos, size * 0.2, size * 0.2, coreColor)
end

hook.Add("PostDrawTranslucentRenderables", "nx_m24_scope_glints", function(drawingDepth, drawingSkybox, drawing3DSkybox)
	if drawingDepth or (drawingSkybox and not drawing3DSkybox) or #scopeGlints == 0 then return end

	local view = render.GetViewSetup(true)
	local skybox = drawing3DSkybox and game.Get3DSkyboxInfo()
	if drawing3DSkybox and (not skybox or skybox.scale <= 0) then return end

	local previousClipping

	if skybox then
		view.origin = (view.origin - skybox.origin) * skybox.scale
		view.zfar = render.GetViewSetup().zfar

		local clipNormal = view.angles:Forward()
		local clipPos = skybox.origin + (view.origin + clipNormal * view.zfar) / skybox.scale
		previousClipping = render.EnableClipping(true)
		render.PushCustomClipPlane(clipNormal, clipNormal:Dot(clipPos))
	end

	render.SetMaterial(glintMaterial)

	for weaponId, weapon in backipairs(scopeGlints) do
		if not IsValid(weapon) then
			table.remove(scopeGlints, weaponId)
		else
			drawScopeGlint(weapon, view, skybox)
		end
	end

	if skybox then
		render.PopCustomClipPlane()
		render.EnableClipping(previousClipping)
	end
end)

