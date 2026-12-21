-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_flareround.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = CLIENT and DarkRP.getPhrase("nx_flareround") or "Flare Round"
ENT.Category = "Blue (Weapons)"
ENT.Spawnable = true
ENT.GravGunPunt = false
ENT.GravGunPickup = false
ENT.PhysgunDisabled = true
ENT.PhysgunPickup = false
ENT.FuseTime = 60
ENT.FlareScale = 5

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "BurnEndTime")
end

if CLIENT then
	local function createSkyFlareMaterial(name, source)
		return CreateMaterial(name, "UnlitGeneric", {
			["$basetexture"] = Material(source):GetString("$basetexture"),
			["$additive"] = "1",
			["$vertexcolor"] = "1",
			["$vertexalpha"] = "1",
			["$ignorez"] = "1"
		})
	end

	local glowMaterial = createSkyFlareMaterial("nx_flare_sky_glow_ignorez", "effects/redflare")
	local coreMaterial = createSkyFlareMaterial("nx_flare_sky_core_ignorez", "effects/yellowflare")
	local trailMaterial = Material("trails/smoke")
	local glowColor = Color(114, 114, 114, 114)
	local coreColor = Color(255, 255, 255)
	local trailColor = Color(155, 0, 0)
	local flares = {}

	local function createSmokeEmitter(pos)
		local emitter = ParticleEmitter(pos)
		if emitter then emitter:SetNoDraw(true) end
		return emitter
	end

	local function emitSmoke(emitter, pos, scale)
		if not emitter then return end

		local particle = emitter:Add("particle/particle_noisesphere", pos)
		if not particle then return end

		local size = math.random(2, 4) / scale
		particle:SetLifeTime(0)
		particle:SetDieTime(1)
		particle:SetVelocity(Vector(math.Rand(-16, 16), math.Rand(-16, 16), math.Rand(40, 48)) / scale)
		particle:SetColor(255, 48, 48)
		particle:SetStartAlpha(math.random(64, 90))
		particle:SetEndAlpha(0)
		particle:SetStartSize(size)
		particle:SetEndSize(size * 8)
		particle:SetRoll(math.Rand(-math.pi, math.pi))
		particle:SetRollDelta(math.Rand(-math.pi / 6, math.pi / 6))
	end

	function ENT:Initialize()
		self.skyTrail = {}
		self.smokeEmitter = createSmokeEmitter(self:GetPos())
		self.glowSize = self.FlareScale * 80
		self.coreSize = self.FlareScale * 6
		self.glowIntensity = 114
		self.glowOffset = vector_origin
		self.coreOffset = vector_origin
		table.insert(flares, self)
	end

	hook.Add("PostDrawTranslucentRenderables", "nx_flare_sky_trails", function(drawingDepth, drawingSkybox, drawing3DSkybox)
		if drawingDepth or (drawingSkybox and not drawing3DSkybox) or #flares == 0 then return end

		local skybox = drawing3DSkybox and game.Get3DSkyboxInfo()
		if drawing3DSkybox and (not skybox or skybox.scale <= 0) then return end

		local scale = skybox and skybox.scale or 1
		local previousClipping

		if skybox then
			local view = render.GetViewSetup()
			local clipNormal = view.angles:Forward()
			-- The world's far plane becomes the skybox copy's near plane.
			local clipPos = skybox.origin + (view.origin + clipNormal * view.zfar) / scale
			previousClipping = render.EnableClipping(true)
			render.PushCustomClipPlane(clipNormal, clipNormal:Dot(clipPos))
		end

		local now = CurTime()

		for flareId, ent in backipairs(flares) do
			if IsValid(ent) then
				local pos = ent:GetPos()

				if skybox then
					pos = skybox.origin + pos / scale
					local previousPos = pos
					render.SetMaterial(trailMaterial)

					for _, sample in backipairs(ent.skyTrail) do
						local age = now - sample.time

						if age < 5 then
							local samplePos = skybox.origin + sample.pos / scale
							trailColor.a = 150 * (1 - age / 5)
							render.DrawBeam(previousPos, samplePos, (1 + 99 * age / 5) / scale, 0, 1, trailColor)
							previousPos = samplePos
						end
					end

					if ent.skySmokeEmitter then ent.skySmokeEmitter:Draw() end
				elseif ent.smokeEmitter then
					ent.smokeEmitter:Draw()
				end

				if not ent.glowVisibility then
					ent.glowVisibility = util.GetPixelVisibleHandle()
					ent.skyGlowVisibility = util.GetPixelVisibleHandle()
				end

				local handle = skybox and ent.skyGlowVisibility or ent.glowVisibility
				local visibility = util.PixelVisible(pos, 8 / scale, handle)

				if visibility > 0 then
					local glowIntensity = ent.glowIntensity * (visibility ^ (1/2))
					glowColor.r = glowIntensity
					glowColor.g = glowIntensity
					glowColor.b = glowIntensity
					glowColor.a = glowIntensity
					render.SetMaterial(glowMaterial)
					local glowSize = ent.glowSize / scale
					render.DrawSprite(pos + ent.glowOffset / scale, glowSize, glowSize, glowColor)
					local coreIntensity = 255 * (visibility ^ (1/2))
					coreColor.r = coreIntensity
					coreColor.g = coreIntensity
					coreColor.b = coreIntensity
					coreColor.a = coreIntensity
					render.SetMaterial(coreMaterial)
					local coreSize = ent.coreSize / scale
					render.DrawSprite(pos + ent.coreOffset / scale, coreSize, coreSize, coreColor)
				end
			else
				table.remove(flares, flareId)
			end
		end

		if skybox then
			render.PopCustomClipPlane()
			render.EnableClipping(previousClipping)
		end
	end)

	function ENT:Think()
		local now = CurTime()
		local burnEndTime = self:GetBurnEndTime()
		local fade = burnEndTime > 0 and math.Clamp((burnEndTime - now) / 10, 0, 1) or 1
		local scale = self.FlareScale * fade
		local pos = self:GetPos()
		-- Source particle sizes are half-extents; DrawSprite takes the full width.
		self.glowSize = scale * math.random(32, 48) * 2
		self.coreSize = scale * math.Rand(1, 2) * 2
		self.glowIntensity = math.random(100, 128)
		self.glowOffset = VectorRand() * (scale * 0.5)
		self.coreOffset = VectorRand() * scale * 0.2

		local light = DynamicLight(self:EntIndex())

		if light then
			local warmth = math.random(32, 64)
			light.pos = pos
			light.r = 255
			light.g = warmth
			light.b = warmth
			light.brightness = 4
			light.size = scale * math.Rand(220, 256)
			light.decay = 0
			light.dietime = now + 0.1
		end

		if not self.nextTrailTime or now >= self.nextTrailTime then
			self.nextTrailTime = now + 0.05
			local trail = self.skyTrail

			while trail[1] and now - trail[1].time >= 5 do
				table.remove(trail, 1)
			end

			table.insert(trail, {pos = pos, time = now})
		end

		if scale <= 0 then return end
		if self.nextSmokeTime and now < self.nextSmokeTime then return end

		self.nextSmokeTime = now + 0.125

		local smokePos = pos + (pos - EyePos()):GetNormalized() * 2 + Vector(0, 0, scale * 1)

		if self.smokeEmitter then
			self.smokeEmitter:SetPos(pos)
			emitSmoke(self.smokeEmitter, smokePos, 1)
		end

		local skybox = game.Get3DSkyboxInfo()
		if not skybox or skybox.scale <= 0 then return end

		local skyPos = skybox.origin + pos / skybox.scale
		if not self.skySmokeEmitter then self.skySmokeEmitter = createSmokeEmitter(skyPos) end

		if self.skySmokeEmitter then
			self.skySmokeEmitter:SetPos(skyPos)
			emitSmoke(self.skySmokeEmitter, skybox.origin + smokePos / skybox.scale, skybox.scale)
		end
	end

	function ENT:Draw()
	end

	function ENT:OnRemove()
		table.iRemoveByValue(flares, self)

		if self.smokeEmitter then
			self.smokeEmitter:Finish()
			self.smokeEmitter = nil
		end

		if self.skySmokeEmitter then
			self.skySmokeEmitter:Finish()
			self.skySmokeEmitter = nil
		end

		local light = DynamicLight(self:EntIndex())

		if light then
			light.size = 0
			light.dietime = 0
		end
	end

	return
end

local flareColor = Color(255, 0, 0)
local trailColor = Color(155, 0, 0, 150)

function ENT:UpdateTransmitState()
	return TRANSMIT_ALWAYS
end

function ENT:Initialize()
	self:SetModel("models/items/ar2_grenade.mdl")
	self:SetModelScale(0.5)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetColor(flareColor)
	self:SetUseType(SIMPLE_USE)

	local phys = self:GetPhysicsObject()

	if IsValid(phys) then
		phys:Wake()
		phys:EnableGravity(true)
		phys:SetBuoyancyRatio(0)
	end

	local trail = util.SpriteTrail(self, 0, trailColor, false, 1, 100, 5, 5 / 6, "trails/smoke.vmt")
	if IsValid(trail) then self:DeleteOnRemove(trail) end

	self.burnSound = CreateSound(self, "weapons/flaregun/burn.wav")

	if self.burnSound then
		self.burnSound:SetSoundLevel(60)
		self.burnSound:PlayEx(1, 100)
	end

	self.dropTime = CurTime() + 2
	self.removeTime = CurTime() + self.FuseTime
	self:SetBurnEndTime(self.removeTime)
	self:NextThink(self.dropTime)
end

function ENT:Think()
	local now = CurTime()

	if now >= self.removeTime then
		self:Remove()
		return
	end

	local phys = self:GetPhysicsObject()

	if self.dropTime and now >= self.dropTime then
		self.dropTime = nil

		if IsValid(phys) and phys:GetVelocity():LengthSqr() > 500 * 500 then
			phys:SetMass(0.005)
			self.restoreMassTime = now + 10
		end
	end

	if self.restoreMassTime and now >= self.restoreMassTime then
		self.restoreMassTime = nil
		if IsValid(phys) then phys:SetMass(5) end
	end

	self:NextThink(self.restoreMassTime or self.removeTime)
	return true
end

function ENT:Use(pl)
	-- if IsValid(pl) and pl:IsPlayer() then pl:PickupObject(self) end
end

--[[
function ENT:PhysicsCollide(data)
	local ent = data.HitEntity
	if not IsValid(ent) or not (ent:IsNPC() or ent:IsPlayer()) then return end

	local damage = DamageInfo()
	local attacker = self:GetOwner()
	damage:SetDamage(math.random(4, 8))
	damage:SetDamageType(DMG_BURN)
	damage:SetAttacker(IsValid(attacker) and attacker or self)
	damage:SetInflictor(self)
	damage:SetDamagePosition(data.HitPos)
	ent:TakeDamageInfo(damage)
end
]]

function ENT:OnTakeDamage(damage)
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then phys:AddVelocity(damage:GetDamageForce() * 0.1) end
end

function ENT:OnRemove()
	if self.burnSound then self.burnSound:Stop() end
end

