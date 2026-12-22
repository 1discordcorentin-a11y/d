-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/devices/cl_field_appearance.lua
local beamMaterial = Material("sprites/physbeam")
local glowMaterial = Material("sprites/light_glow02_add")
local defaults = {
	friendly = Color(70, 150, 255), other = Color(255, 60, 60), unknown = Color(185, 198, 208),
	acquiring = Color(255, 170, 45, 205), locked = Color(255, 42, 42, 235), flash = Color(255, 240, 178),
}
local function colors()
	return PP and PP.UI and PP.UI.Themes and PP.UI.Themes.sensors or defaults
end
local prefix = "finals_multidevice/"
local soundFiles = {}
local shells = {}
local mask = 64
local rotorTop = Vector(0, 0, 27)
local lampPivot = Vector(-0.28, 0, 34.61)
local lampOffset = Vector(1.35, -6, 9)
local muted = Color(0, 0, 0, 0)
local inf = math.huge
local flatOpen, matrixOpen = false, false
local nextRenderError = 0

local function audioPath(name)
	if not name then return end
	local value = soundFiles[name]
	if value == nil then
		value = file.Exists("sound/" .. name, "GAME")
		soundFiles[name] = value
	end
	if value then return name end
end

local function variation(stem, count)
	local first = math.random(count)
	for offset = 0, count - 1 do
		local suffix = 1 + (first - 1 + offset) % count
		local path = audioPath(prefix .. stem .. string.format("%02d.wav", suffix))
		if path then return path end
	end
end

local function oneShot(ent, path, level, volume)
	if path then sound.Play(path, ent:GetPos(), level, 100, volume or 1) end
end

local function stopLoop(ent)
	if not ent.PPStationLoop then return end
	ent.PPStationLoop:Stop()
	ent.PPStationLoop = nil
end

local function setLoop(ent, trophy)
	if ent.PPStationLoop or ent.PPStationTriedLoop then return end
	ent.PPStationTriedLoop = true
	local original = audioPath(prefix .. (trophy and "aps_turret_idle_01.wav" or "gadget_gunturret_rotate_loop_01.wav"))
	local path = original or audioPath("ambient/machines/combine_shield_loop3.wav")
	if not path then return end
	local patch = CreateSound(ent, path)
	if not patch then return end
	patch:SetSoundLevel(trophy and 59 or 68)
	patch:PlayEx(original and (trophy and 0.55 or 0.32) or 0.12, 100)
	ent.PPStationLoop = patch
end

local function palette(ent, now)
	if now < (ent.PPStationPaletteUntil or 0) then return ent.PPStationColor end
	local viewer = LocalPlayer()
	local maker = ent.GetCreator and ent:GetCreator()
	local p = colors()
	local color = p.unknown
	if IsValid(viewer) and IsValid(maker) and maker:IsPlayer() then
		if maker == viewer then
			color = p.friendly
		elseif PPAirSupport and PPAirSupport.GetSupportCamp then
			local a = PPAirSupport.GetSupportCamp(viewer)
			local b = PPAirSupport.GetSupportCamp(maker)
			if a and b then
				color = a == b and p.friendly or p.other
			end
		end
	end
	ent.PPStationColor = color
	ent.PPStationPaletteUntil = now + 0.5
	return color
end

local function cap(radius)
	if shells[radius] then return shells[radius] end
	local sides, levels = 48, 16
	local verts, rows = {}, {}
	for h = -1, levels - 1 do
		local row = {}
		local latitude = math.max(0, h) * math.pi / (2 * levels)
		local ring = radius * math.cos(latitude)
		local z = h < 0 and -6 or radius * math.sin(latitude)
		for s = 1, sides do
			local phi = (s - 1) * 2 * math.pi / sides
			row[s] = {pos = Vector(ring * math.cos(phi), ring * math.sin(phi), z)}
		end
		rows[h] = row
	end
	local function triangle(a, b, c)
		local n = #verts
		verts[n + 1], verts[n + 2], verts[n + 3] = a, b, c
	end
	local top, bottom = {pos = Vector(0, 0, radius)}, {pos = Vector(0, 0, -6)}
	for s = 1, sides do
		local k = s % sides + 1
		triangle(bottom, rows[-1][k], rows[-1][s])
		for h = -1, levels - 2 do
			local low, high = rows[h], rows[h + 1]
			triangle(low[s], low[k], high[k])
			triangle(low[s], high[k], high[s])
		end
		triangle(rows[levels - 1][s], rows[levels - 1][k], top)
	end
	local mesh = Mesh()
	mesh:BuildFromTriangles(verts)
	shells[radius] = mesh
	return mesh
end

local function paintScreen(col, alpha)
	cam.Start2D()
	flatOpen = true
	surface.SetDrawColor(col.r, col.g, col.b, alpha)
	surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()
	flatOpen = false
end

local function closeStack()
	if flatOpen then cam.End2D() flatOpen = false end
	if matrixOpen then cam.PopModelMatrix() matrixOpen = false end
end

local function clearOwnedBit()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(mask)
	render.SetStencilTestMask(mask)
	render.SetStencilReferenceValue(0)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.OverrideDepthEnable(true, false)
	render.OverrideColorWriteEnable(true, false)
	render.OverrideAlphaWriteEnable(true, false)
	paintScreen(muted, 255)
end

local function paintContour(ent, radius, col, alpha)
	local outer, inner = cap(radius), cap(radius - 2.5)
	local mat = ent.PPStationWorld
	if not mat then mat = Matrix() ent.PPStationWorld = mat end
	mat:SetTranslation(ent:GetPos())
	clearOwnedBit()
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_INVERT)
	render.SetColorMaterial()
	cam.PushModelMatrix(mat)
	matrixOpen = true
	render.CullMode(MATERIAL_CULLMODE_CW)
	outer:Draw()
	inner:Draw()
	render.CullMode(MATERIAL_CULLMODE_CCW)
	outer:Draw()
	inner:Draw()
	cam.PopModelMatrix()
	matrixOpen = false
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.SetStencilReferenceValue(mask)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_ZERO)
	render.OverrideColorWriteEnable(false)
	render.OverrideAlphaWriteEnable(false)
	paintScreen(col, alpha)
end

local function radiusContour(ent, radius, col, alpha)
	local ok, err = pcall(paintContour, ent, radius, col, alpha)
	if not ok then
		closeStack()
		pcall(clearOwnedBit)
		closeStack()
		render.CullMode(MATERIAL_CULLMODE_CCW)
		render.OverrideColorWriteEnable(false)
		render.OverrideAlphaWriteEnable(false)
		render.SetStencilZFailOperation(STENCIL_KEEP)
		if CurTime() >= nextRenderError then
			nextRenderError = CurTime() + 10
			ErrorNoHalt("[PP Tablette] Contour Trophy : " .. tostring(err) .. "\n")
		end
	end
	render.OverrideDepthEnable(false)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilReferenceValue(0)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilEnable(false)
end

local function drawFan(ent, radius, tint, localOrigin, origin, pose)
	local phase = pose.y
	for lane = -1, 1 do
		pose.y = phase + lane * 25
		local localEnd = localOrigin + pose:Forward() * radius
		render.SetMaterial(beamMaterial)
		render.DrawBeam(origin, ent:LocalToWorld(localEnd), lane == 0 and 2.2 or 1.6, 0, 1, tint)
	end
	render.SetMaterial(glowMaterial)
	render.DrawSprite(origin, 5, 5, tint)
end

local function light(ent, origin, now, trophy)
	local lampLight = DynamicLight(ent:EntIndex())
	if not lampLight then return end
	lampLight.pos = origin
	lampLight.r, lampLight.g, lampLight.b = 255, trophy and 220 or 200, trophy and 120 or 110
	lampLight.brightness = 2
	lampLight.Decay = trophy and 1000 or 1200
	lampLight.Size = trophy and 160 or 140
	lampLight.DieTime = now + 0.03
end


local muzzleMat = Material("effects/muzzleflash2")
local function sampleMuzzle(ent, fallback)
	if not ent.PPGuardSocket or ent.PPGuardSocket <= 0 then ent.PPGuardSocket = ent:LookupAttachment("muzzle") end
	local attachment = ent.PPGuardSocket and ent.PPGuardSocket > 0 and ent:GetAttachment(ent.PPGuardSocket)
	ent.PPGuardMuzzle = attachment and attachment.Pos or fallback
end
PPTabletDevices.SampleGuardMuzzle = sampleMuzzle

local ventSound = audioPath("pp_tablet/surchauffe.wav") or "ambient/gas/steam2.wav"
local function receivePulse(ent, _, previous, stamp)
	if not stamp or stamp <= 0 or stamp == ent.PPGuardSeen then return end
	ent.PPGuardSeen = stamp
	local now = CurTime()
	if now - stamp > .25 or stamp - now > .15 or now < ent:GetGuardCoolUntil() then return end
	local source = ent.PPGuardMuzzle or ent:GetPos()
	if EyePos():DistToSqr(source) > 3200 ^ 2 then return end
	ent.PPStationFlash = now
end

local function receiveCooling(ent, _, previous, untilTime)
	if not untilTime or untilTime <= 0 or ent.PPGuardHeat == untilTime then return end
	ent.PPGuardHeat = untilTime
	ent.PPStationFlash = nil
	local left = untilTime - CurTime()
	if left < 2.6 or left > 3.2 then return end
	local source = ent.PPGuardMuzzle or ent:GetPos()
	if EyePos():DistToSqr(source) <= 3200 ^ 2 then sound.Play(ventSound, source, 77, 100, .75) end
end

function PPTabletDevices.BindGuardFX(ent)
	ent:NetworkVarNotify("FieldPulseAt", receivePulse)
	ent:NetworkVarNotify("GuardCoolUntil", receiveCooling)
end

local function steam(ent, start, now, remaining)
	if now < (ent.PPNextSteam or 0) or remaining < .22 or EyePos():DistToSqr(start) > 1450 ^ 2 then return end
	local reduced = PP and PP.UI and PP.UI.ReducedMotion and PP.UI.ReducedMotion()
	ent.PPNextSteam = now + (reduced and .24 or .077)
	local emitter = ParticleEmitter(start)
	if not emitter then return end
	local steam = emitter:Add("particle/particle_smokegrenade", start)
	if steam then
		local fraction = math.Clamp(remaining / 3, 0, 1)
		steam:SetVelocity(Vector(math.Rand(-4, 4), math.Rand(-4, 4), 9 + fraction * 18))
		steam:SetGravity(Vector(0, 0, 9))
		steam:SetAirResistance(18)
		steam:SetDieTime(math.min(remaining + .15, .55 + fraction * .48))
		steam:SetStartAlpha((reduced and 47 or 105) * fraction)
		steam:SetEndAlpha(0)
		steam:SetStartSize(1.7)
		steam:SetEndSize(7 + fraction * 8)
		steam:SetRoll(math.Rand(-3, 3))
		steam:SetRollDelta(math.Rand(-1, 1))
		steam:SetColor(221, 226, 232)
	end
	emitter:Finish()
end

function PPTabletDevices.DrawGuardLink(ent, start)
	if not start or render.GetRenderTarget() ~= nil or EyePos():DistToSqr(start) > 3200 ^ 2 then return false end
	local now, p = CurTime(), colors()
	local untilTime = ent:GetGuardCoolUntil()
	if now < untilTime then
		receiveCooling(ent, nil, nil, untilTime)
		local left = untilTime - now
		steam(ent, start, now, left)
		local heat = 3 + math.Clamp(left / 3, 0, 1) * 7
		render.SetMaterial(glowMaterial)
		render.DrawSprite(start, heat, heat, p.acquiring)
		return true
	end
	local target = ent:GetGuardTarget()
	if not IsValid(target) or target:IsDormant() then return false end
	local point = target:WorldSpaceCenter()
	local pulse = ent:GetFieldPulseAt()
	-- La notification peut manquer au premier instant de transmission.
	receivePulse(ent, nil, nil, pulse)
	local age = now - (ent.PPStationFlash or -inf)
	local locked = ent:GetGuardLocked()
	local firing = pulse > 0 and age >= 0 and age < .075 and locked
	local color = locked and p.locked or p.acquiring
	render.SetMaterial(beamMaterial)
	render.DrawBeam(start, point, locked and 1.28 or 0.82, 0, 1, color)
	if firing then
		local u = math.Clamp(age / 0.064, 0, 1)
		render.DrawBeam(LerpVector(math.max(0, u - 0.3), start, point), LerpVector(math.min(1, u + 0.16), start, point),
			2.5, 0, 1, p.flash)
		local size = 17 * (1 - 0.82 * u)
		render.SetMaterial(muzzleMat:IsError() and glowMaterial or muzzleMat)
		render.DrawSprite(start, size, size, p.flash)
	end
	render.SetMaterial(glowMaterial)
	render.DrawSprite(start, firing and 10 or 5, firing and 10 or 5, firing and p.flash or color)
	return true
end


local function attach(def, trophy, radius)
	local viewDistance = (trophy and 2000 or 3200) ^ 2
	local visible = setmetatable({}, {__mode = "k"})
	local passToken = "projetpatate/tablet-stations/pass-" .. (trophy and "trophy" or "guardian")
	hook.Add("PostDrawTranslucentRenderables", passToken, function(depth, sky, sky3d)
		if depth or sky or sky3d or render.GetRenderTarget() ~= nil then return end
		local frame = FrameNumber()
		for ent, marked in pairs(visible) do
			visible[ent] = nil
			if marked == frame and IsValid(ent) then ent:PPPaintStation() end
		end
	end)

	function def:PPStationSuspend()
		stopLoop(self)
		self.PPStationTriedLoop = nil
		self.PPStationSeenPulse = nil
		self.PPStationFlash = nil
		self.PPStationLate = true
		self.PPStationLastActive = nil
		self.PPStationSweep = nil
	end

	function def:OnRemove()
		stopLoop(self)
	end

	function def:Initialize()
		local bounds = radius + 50
		self:SetRenderBounds(Vector(-bounds, -bounds, -12), Vector(bounds, bounds, bounds))
	end

	function def:Think()
		local now = CurTime()
		if self:IsDormant() or EyePos():DistToSqr(self:GetPos()) > viewDistance then
			self:PPStationSuspend()
			self:SetNextClientThink(now + 0.35)
			return true
		end
		local active, pulse = self:GetFieldActive(), self:GetFieldPulseAt()
		local old = self.PPStationLastActive
		local age = now - self:GetCreationTime()
		if old == nil and not self.PPStationLate and age >= 0 and age < 0.55 then
			local path = trophy and variation("aps_turret_engage_", 5) or (not trophy and variation("gadget_gunturret_deploy_", 3))
			oneShot(self, path, trophy and 66 or 72)
			oneShot(self, variation("ui_dissolve_item_spawn_", 5), 70)
		end
		if active then
			setLoop(self, trophy)
			if not trophy then
				if old == false then oneShot(self, audioPath(prefix .. "gadget_gunturret_ready_01.wav"), 72) end
				local sweep = math.cos(age * 0.8) >= 0
				if old and not IsValid(self:GetGuardTarget()) and self.PPStationSweep ~= nil and self.PPStationSweep ~= sweep then
					oneShot(self, audioPath(prefix .. "gadget_gunturret_turn_01.wav"), 68)
				end
				self.PPStationSweep = sweep
			end
		elseif old then
			stopLoop(self)
			self.PPStationTriedLoop = nil
		end
		local previous = self.PPStationSeenPulse
		if trophy and previous ~= nil and pulse > previous and pulse > 0 and now - pulse >= -0.1 and now - pulse <= 0.45 then
			self.PPStationFlash = now
			oneShot(self, variation("aps_explosion_close_", 6) or audioPath("ambient/energy/spark1.wav"), 76, 0.8)
		end
		self.PPStationSeenPulse, self.PPStationLastActive = pulse, active
		self:SetNextClientThink(now + 0.05)
		return true
	end

	function def:Draw()
		local now = CurTime()
		if EyePos():DistToSqr(self:GetPos()) > viewDistance then self:DrawModel() return end
		local model = self:GetModel()
		if self.PPStationBoneFor ~= model then
			self.PPStationBoneFor = model
			self.PPStationBone = self:LookupBone(trophy and "spin" or "yaw")
			self.PPStationPitch = not trophy and self:LookupBone("pitch") or nil
		end
		local phase = self.PPStationPhase or 0
		if self:GetFieldActive() then
			local dt = math.min(math.max(0, now - (self.PPStationAngleAt or now)), 0.1)
			if trophy then
				local elapsed = now - (self.PPStationFlash or -inf)
				phase = (phase + dt * 140 * math.Clamp((elapsed - 0.5) / 0.7, 0, 1)) % 360
			else
				local target = self:GetGuardTarget()
				local goal, pitch = math.sin((now - self:GetCreationTime()) * 0.8) * 60, 0
				if now < self:GetGuardCoolUntil() then
					goal, pitch = phase, self.PPPitch or 0
				elseif IsValid(target) and not target:IsDormant() then
					goal, pitch, self.PPGuardFallback = PPTabletDevices.GuardPose(false, target:WorldSpaceCenter(), self:GetPos(), self:GetAngles())
				end
				local snapped = IsValid(target) and self:GetGuardLocked()
				phase = snapped and goal or math.ApproachAngle(phase, goal, dt * 240)
				if self.PPStationPitch then
					self.PPPitch = snapped and pitch or math.ApproachAngle(self.PPPitch or 0, pitch, dt * 240)
					self:ManipulateBoneAngles(self.PPStationPitch, Angle(self.PPPitch, 0, 0), false)
				end
			end
		end
		self.PPStationPhase, self.PPStationAngleAt = phase, now
		if self.PPStationBone then
			self:ManipulateBoneAngles(self.PPStationBone, Angle(0, phase, 0), false)
		elseif not trophy then
			self:SetRenderAngles(self:LocalToWorldAngles(Angle(0, phase, 0)))
		end
		local age = now - self:GetCreationTime()
		if trophy and not self.PPStationLate and age >= 0 and age < 0.3 then
			local scale = self.PPStationScale or Matrix()
			scale:SetScale(Vector(1, 1, math.max(0.05, 1 - (1 - age / 0.3) ^ 2)))
			self.PPStationScale = scale
			self:EnableMatrix("RenderMultiply", scale)
		elseif self.PPStationScale then
			self:DisableMatrix("RenderMultiply")
			self.PPStationScale = nil
		end
		self:DrawModel()
		if not trophy then
			if IsValid(self:GetGuardTarget()) or now < self:GetGuardCoolUntil() then sampleMuzzle(self, self.PPGuardFallback) end
			if not self.PPStationBone then self:SetRenderAngles(nil) end
		end
	end

	function def:DrawTranslucent(flags)
		if render.GetRenderTarget() ~= nil then return end
		if flags and bit.band(flags, STUDIO_SHADOWDEPTHTEXTURE or 0) ~= 0 then return end
		if flags and bit.band(flags, STUDIO_SSAODEPTHTEXTURE or 0) ~= 0 then return end
		visible[self] = FrameNumber()
	end

	function def:PPPaintStation()
		if self:IsDormant() or EyePos():DistToSqr(self:GetPos()) > viewDistance then return end
		local now = CurTime()
		local elapsed = now - (self.PPStationFlash or -inf)
		local flashing = elapsed >= 0 and elapsed < (trophy and 0.09 or 0.06)
		if not self:GetFieldActive() and not flashing then return end
		local tint = palette(self, now)
		local pose, localOrigin
		if trophy then
			localOrigin = rotorTop
		else
			pose = Angle(0, self.PPStationPhase or 0, 0)
			local offset = Vector(lampOffset.x, lampOffset.y, lampOffset.z)
			offset:Rotate(pose)
			localOrigin = lampPivot + offset
		end
		local origin = self:LocalToWorld(localOrigin)
		if flashing then light(self, not trophy and self.PPGuardMuzzle or origin, now, trophy) end
		if trophy then
			local age = now - self:GetCreationTime()
			local level = (0.82 + 0.18 * math.sin(now * 2.2) + 0.7 * math.Clamp(1 - elapsed / 0.4, 0, 1))
			local alpha = math.min(255, 215 * level * math.Clamp((age - 0.3) / 0.5, 0, 1))
			if alpha > 1 then radiusContour(self, radius, tint, alpha) end
		elseif not PPTabletDevices.DrawGuardLink(self, self.PPGuardMuzzle or origin) then
			drawFan(self, radius, tint, localOrigin, origin, pose)
		end
	end
end

hook.Add("NotifyShouldTransmit", "projetpatate/tablet-stations/ambient", function(ent, visible)
	if not visible and ent.PPStationSuspend then ent:PPStationSuspend() end
end)

return attach

