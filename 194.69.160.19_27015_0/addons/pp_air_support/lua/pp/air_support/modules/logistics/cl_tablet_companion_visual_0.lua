-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/logistics/cl_tablet_companion_visual.lua
local kit = include("pp/air_support/modules/logistics/cl_tablet_companion_kit.lua")
local DRONE_MODEL = "models/mw4_combat_drone/drone.mdl"
local HOVER_NEAR = "mw4_combat_drone/native/5752a219a8400687.wav"
local HOVER_WORLD = "mw4_combat_drone/native/3b85ffd2a88e6374.wav"
local BASE_ANGLE = Angle(0, 0, 0)
local HOVER_AUDIBLE_SQR = 820 * 820
local SPIN_PER_SECOND = 1800 -- Animation of Source model bones, not an engine or flight parameter.
local VIEW_SNAP_SQR = 52 * 52
local AUDIO_INTERVAL = 0.25
local ASSEMBLY_DURATION, ASSEMBLY_RISE = 1.16, Vector(0, 0, 20)
local effects = setmetatable({}, {__mode = "k"})

local function stopSound(state)
	if state.sound then state.sound:Stop() end
	state.sound, state.soundName = nil, nil
end

local function reset(ent)
	local state = effects[ent]
	if not state then return end
	stopSound(state)
	kit.release(ent, state)
	effects[ent] = nil
end

local function stateFor(ent)
	if ent:GetModel() ~= DRONE_MODEL then
		reset(ent)
		return
	end
	local state = effects[ent]
	if not state then
		state = {}
		effects[ent] = state
	end

	return state
end

local function resolveRotors(ent, state)
	if state.rotors then return state.rotors end
	-- The networked model can exist for one frame before its client bone data is available.
	if ent:GetBoneCount() <= 0 then return end
	local bladeGroup = ent:FindBodygroupByName("rotors")
	if bladeGroup >= 0 and ent:GetBodygroupCount(bladeGroup) > 1 then ent:SetBodygroup(bladeGroup, 1) end
	local rotors = {}
	for index = 1, 4 do
		local top = ent:LookupBone("tag_main_rotor" .. index .. "_top_animate")
		local bottom = ent:LookupBone("tag_main_rotor" .. index .. "_bot_animate")
		if top then rotors[#rotors + 1] = {bone = top, direction = 1} end
		if bottom then rotors[#rotors + 1] = {bone = bottom, direction = -1} end
	end
	state.rotors = rotors

	return rotors
end

local function assemblyOrigin(ent, state, now)
	local started = ent:GetCompanionAssemblyAt()
	local age = now - started
	if started <= 0 or age < 0 or age >= ASSEMBLY_DURATION then return state.pos end
	if state.assemblyAt ~= started then
		state.assemblyAt = started
		state.assemblyPoint = ent:GetCompanionAssemblyPoint() + ASSEMBLY_RISE
		local check = util.TraceLine({
			start = state.assemblyPoint, endpos = state.pos, mask = MASK_SOLID_BRUSHONLY,
		})
		state.assemblyClear = not check.Hit and not check.StartSolid
	end
	if not state.assemblyClear then return state.pos end
	local fraction = age / ASSEMBLY_DURATION
	fraction = fraction * fraction * (3 - 2 * fraction)

	return LerpVector(fraction, state.assemblyPoint, state.pos)
end

local function guardPose(ent, state, now)
	local devices = PPTabletDevices
	if not devices or not devices.GuardPose then return end
	local target = ent:GetGuardTarget()
	if not state.mount then
		state.mount, state.arm = ent:LookupBone("tag_turret"), ent:LookupBone("tag_barrel")
	end
	if not state.mount or not state.arm then return end
	local yaw, pitch = 0, 0
	if now < ent:GetGuardCoolUntil() then
		yaw, pitch = state.yaw or 0, state.pitch or 0
	elseif IsValid(target) and not target:IsDormant() then
		yaw, pitch, state.fallback = devices.GuardPose(true, target:WorldSpaceCenter(), state.origin, state.angles)
	end
	local step = math.Clamp(now - (state.aimAt or now), 0, 0.1) * 240
	local snapped = IsValid(target) and ent:GetGuardLocked()
	state.aimAt = now
	state.yaw = snapped and yaw or math.ApproachAngle(state.yaw or 0, yaw, step)
	state.pitch = snapped and pitch or math.ApproachAngle(state.pitch or 0, pitch, step)
	ent:ManipulateBoneAngles(state.mount, Angle(0, state.yaw, 0), false)
	ent:ManipulateBoneAngles(state.arm, Angle(state.pitch, 0, 0), false)
end

local function prepareFrame(ent, state)
	local frame = FrameNumber()
	if state.frame == frame then return end
	state.frame = frame
	local now = CurTime()
	local pos, ang = ent:GetPos(), ent:GetAngles()
	-- Smooth only the displayed shell; this client never moves the gameplay entity.
	if not state.at or now < state.at or now - state.at > 0.2 or pos:DistToSqr(state.pos) > VIEW_SNAP_SQR then
		state.pos, state.ang = pos, ang
	else
		local weight = 1 - math.exp(-17 * math.Clamp(now - state.at, 0, 0.1))
		state.pos = LerpVector(weight, state.pos, pos)
		state.ang = LerpAngle(weight, state.ang, ang)
	end
	state.at = now
	local phase = now * 2.85 + ent:EntIndex() * 0.13
	state.origin = assemblyOrigin(ent, state, now) + Vector(0, 0, math.sin(phase) * 2.25)
	state.angles = Angle(state.ang.p + 1.8 * math.sin(phase + 0.5), state.ang.y,
		state.ang.r + 2.4 * math.cos(phase))
	local rotors = resolveRotors(ent, state)
	if not rotors then return end
	if ent.CompanionMode == "guard" then guardPose(ent, state, now) end
	for _, row in ipairs(rotors) do
		ent:ManipulateBoneAngles(row.bone, Angle(0, (now * SPIN_PER_SECOND * row.direction) % 360, 0), false)
	end
end

local function draw(ent)
	local state = stateFor(ent)
	if not state then
		ent:DrawModel()
		return
	end
	prepareFrame(ent, state)
	kit.prepare(ent, state)
	ent:SetRenderOrigin(state.origin)
	ent:SetRenderAngles(state.angles)
	ent:DrawModel()
	-- Lire le socket avant de restaurer le repère physique du drone.
	if ent.CompanionMode == "guard" and PPTabletDevices and PPTabletDevices.SampleGuardMuzzle then
		PPTabletDevices.SampleGuardMuzzle(ent, state.fallback)
	end
	ent:SetRenderAngles(nil)
	ent:SetRenderOrigin(nil)
	kit.draw(ent, state)
end

local function presentationPoint(ent, offset)
	local state = stateFor(ent)
	if not state then return ent:LocalToWorld(offset) end
	prepareFrame(ent, state)
	local point = LocalToWorld(offset, BASE_ANGLE, state.origin, state.angles)

	return point
end

local function maintainAudio(ent)
	local now = CurTime()
	local state = stateFor(ent)
	ent:SetNextClientThink(now + (state and AUDIO_INTERVAL or 1))
	if not state then return true end
	local viewer = LocalPlayer()
	if not IsValid(viewer) or ent:IsDormant() or ent:GetNoDraw()
		or ent:GetPos():DistToSqr(viewer:EyePos()) > HOVER_AUDIBLE_SQR then
		stopSound(state)
		return true
	end
	local close = (ent.GetCompanionOperator and ent:GetCompanionOperator() or ent:GetOwner()) == viewer
	local sample = close and HOVER_NEAR or HOVER_WORLD
	if state.soundName == sample then return true end
	stopSound(state)
	state.soundName = sample
	if file.Exists("sound/" .. sample, "GAME") then
		local sound = CreateSound(ent, sample)
		if sound then
			sound:SetSoundLevel(76)
			sound:PlayEx(close and 0.26 or 0.33, 100)
			state.sound = sound
		end
	end

	return true
end

hook.Add("NotifyShouldTransmit", "projetpatate/tablet-care/stop-private-ambience", function(ent, transmitting)
	if not transmitting then reset(ent) end
end)

return function(definition, mode)
	definition.CompanionKitMode = mode
	definition.CompanionDrawCare = kit.drawCare
	definition.Draw = draw
	definition.CompanionPresentationPoint = presentationPoint
	definition.Think = maintainAudio
	definition.OnRemove = reset
end

