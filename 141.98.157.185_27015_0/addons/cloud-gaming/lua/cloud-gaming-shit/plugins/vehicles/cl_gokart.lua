-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/vehicles/cl_gokart.lua
local ENGINE_SOUND = "vehicles/airboat/fan_motor_idle_loop1.wav"
local SOUND_RANGE_SQR = 4000000
local SMOKE_RANGE_SQR = 2250000
local SMOKE_MAX_SPEED = 583
local UPDATE_DELAY = 0.06
local KMH_PER_UNIT = 0.06858
local CAMERAS = {[KEY_PAD_1] = "c3", [KEY_PAD_2] = "c4", [KEY_PAD_3] = "c1", [KEY_PAD_4] = "c2"}
local MPH_PER_UNIT = 0.0568181818
local SCREEN_BONE = "steer_wheel"
local SCREEN_POS = Vector(0, 0.079, 1.128)
local SCREEN_ANG = Angle(0, 0, 62)
local SCREEN_WIDTH = 1.195
local SCREEN_COLOR = Color(140, 147, 157)
local SCREEN_RANGE_SQR = 160000
local THIRD_PERSON_BACK, THIRD_PERSON_UP = 85, 7.5

local karts = {}
local emitter
local camera
local nextUpdate = 0

local function stopEngine(data)
	if data.sound then
		data.sound:Stop()
		data.sound = nil
	end
end

local function runEngine(veh, data, speed)
	if not data.sound then
		data.sound = CreateSound(veh, ENGINE_SOUND)
		data.sound:SetSoundLevel(80)
		data.sound:PlayEx(1, 60)
	end
	data.sound:ChangePitch(60 + math.min(speed * KMH_PER_UNIT, 175) / 1.25, 0.1)
end

local function emitSmoke(veh)
	local att = veh:GetAttachment(veh:LookupAttachment("s1"))
	if not att then return end
	emitter = emitter or ParticleEmitter(att.Pos)
	local particle = emitter:Add("particle/smokesprites_0001", att.Pos)
	if not particle then return end
	particle:SetVelocity(att.Ang:Forward() * 20 + VectorRand() * 4 + Vector(0, 0, 10))
	particle:SetDieTime(1.4)
	particle:SetStartAlpha(60)
	particle:SetEndAlpha(0)
	particle:SetStartSize(2)
	particle:SetEndSize(10)
	particle:SetRoll(math.Rand(0, 360))
	particle:SetRollDelta(math.Rand(-1, 1))
	particle:SetColor(140, 140, 140)
	particle:SetAirResistance(60)
end

hook.Add("OnEntityCreated", "Cloud.Vehicles.Kart", function(ent)
	if ent:GetClass() == "prop_vehicle_jeep" then
		karts[ent] = {}
	end
end)

hook.Add("EntityRemoved", "Cloud.Vehicles.Kart", function(ent)
	local data = karts[ent]
	if data then
		stopEngine(data)
		karts[ent] = nil
	end
end)

hook.Add("Think", "Cloud.Vehicles.Kart", function()
	local now = CurTime()
	if now < nextUpdate then return end
	nextUpdate = now + UPDATE_DELAY
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if camera and ply:GetVehicle() ~= camera.vehicle then
		camera = nil
	end
	local eyePos = ply:EyePos()
	for veh, data in pairs(karts) do
		local dist = veh:GetPos():DistToSqr(eyePos)
		if veh:IsDormant() or not veh:GetNWBool("CloudKartDriven") or dist > SOUND_RANGE_SQR then
			stopEngine(data)
		else
			local speed = veh:GetVelocity():Length()
			runEngine(veh, data, speed)
			if dist < SMOKE_RANGE_SQR and speed < SMOKE_MAX_SPEED then
				emitSmoke(veh)
			end
		end
	end
end)

hook.Add("PlayerButtonDown", "Cloud.Vehicles.KartCamera", function(ply, button)
	local attachment = CAMERAS[button]
	if not attachment or not IsFirstTimePredicted() then return end
	local veh = ply:GetVehicle()
	if not IsValid(veh) or not veh:GetNWBool("CloudKart") then return end
	if camera and camera.attachment == attachment then
		camera = nil
	else
		camera = {vehicle = veh, attachment = attachment}
	end
end)

local function drawSpeed(veh)
	local bone = veh:LookupBone(SCREEN_BONE)
	if not bone then return end
	veh:SetupBones()
	local matrix = veh:GetBoneMatrix(bone)
	if not matrix then return end
	local pos, ang = LocalToWorld(SCREEN_POS, SCREEN_ANG, matrix:GetTranslation(), matrix:GetAngles())
	local mph = math.min(math.Round(veh:GetVelocity():Length() * MPH_PER_UNIT), 99)
	surface.SetFont("dank_ui.large")
	cam.Start3D2D(pos, ang, SCREEN_WIDTH / surface.GetTextSize("00"))
	draw.SimpleText(string.format("%02d", mph), "dank_ui.large", 0, 0, SCREEN_COLOR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "Cloud.Vehicles.KartSpeed", function(depth, skybox)
	if depth or skybox then return end
	local eyePos = EyePos()
	for veh in pairs(karts) do
		if IsValid(veh) and not veh:IsDormant() and veh:GetNWBool("CloudKart") and veh:GetPos():DistToSqr(eyePos) < SCREEN_RANGE_SQR then
			drawSpeed(veh)
		end
	end
end)

local function kartOf(veh)
	if veh:GetNWBool("CloudKart") then return veh end
	local parent = veh:GetParent()
	if IsValid(parent) and parent:GetNWBool("CloudKart") then return parent end
end

local function ignoreEntities()
	return false
end

function Cloud.Vehicles.KartCameraView(veh, ply, view)
	if camera and camera.vehicle == veh then
		local att = veh:GetAttachment(veh:LookupAttachment(camera.attachment))
		if not att then return end
		view.origin = att.Pos
		view.angles = att.Ang
		view.drawviewer = true
		return view
	end
	local thirdPerson = GetConVar("cg_thirdperson")
	if not thirdPerson or not thirdPerson:GetBool() or not kartOf(veh) then return end
	view.origin = util.TraceLine({start = view.origin, endpos = view.origin - view.angles:Forward() * THIRD_PERSON_BACK, filter = ignoreEntities}).HitPos + Vector(0, 0, THIRD_PERSON_UP)
	view.drawviewer = true
	return view
end

