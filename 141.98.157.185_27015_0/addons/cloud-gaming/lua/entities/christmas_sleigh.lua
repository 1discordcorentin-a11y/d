-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/christmas_sleigh.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Santa's Sleigh"
ENT.Category = "Cloud"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.NoPhysgun = true
ENT.AutomaticFrameAdvance = true

hook.Add("CalcMainActivity", "Christmas.Sleigh.DriverPose", function(ply)
	local seat = ply:GetVehicle()
	local sleigh = IsValid(seat) && seat:GetParent()
	if !IsValid(sleigh) || sleigh:GetClass() != "christmas_sleigh" then return end

	return ACT_MP_STAND_IDLE, ply:SelectWeightedSequence(ACT_DRIVE_JEEP)
end)

if CLIENT then return end

ENT.Model = "models/cg/christmas_sleigh/christmas_sleigh.mdl"
ENT.SeatModel = "models/nova/airboat_seat.mdl"

local DRIVER_SEAT_POS = Vector(-13, 0, 22.4)
local DRIVER_SEAT_ANG = Angle(0, -90, 0)
local PROBE_FRONT = Vector(110, 0, 40)
local PROBE_BACK = Vector(-40, 0, 40)
local PROBE_DOWN = Vector(0, 0, -110)
local RIDE_HEIGHT = 1
local MAX_STEP = 24
local HOVER_STIFFNESS = 60
local HOVER_DAMPING = 12
local THRUST = 450
local REVERSE_THRUST = 200
local BRAKE = 900
local BRAKE_SPEED = 20
local DRIVE_DRAG = 0.7
local IDLE_DRAG = 2.5
local SIDE_GRIP = 5
local TURN_RATE = 80
local TURN_RESPONSE = 6
local FULL_TURN_SPEED = 250
local MIN_TURN_SCALE = 0.35
local UPRIGHT_STIFFNESS = 50
local UPRIGHT_DAMPING = 10
local TROT_SPEED = 85.7
local GALLOP_SPEED = 303.4
local TROT_FROM = 15
local GALLOP_FROM = 170
local MAX_PLAYBACK = 2
local BELLS_SOUND = "cg/christmas/sleigh_bells.wav"
local SOUND_LEVEL = 80
local SOUND_STEP = 20
local SOUND_FADE = 0.6
local SOUND_BLEND = 0.2
local PARK_SPEED = 5
local NOSE = Vector(213, 0, 0)

local function NoSleighZone(pos)
	return Cloud.Zone.BannedPosition(pos) || Cloud.Zone.PositionInSafeAreas(pos)
end

function ENT:CreateDriverSeat()
	local seat = ents.Create("prop_vehicle_prisoner_pod")
	seat:SetModel(self.SeatModel)
	seat:SetKeyValue("vehiclescript", "scripts/vehicles/prisoner_pod.txt")
	seat:SetKeyValue("limitview", "0")
	seat:SetPos(self:LocalToWorld(DRIVER_SEAT_POS))
	seat:SetAngles(self:LocalToWorldAngles(DRIVER_SEAT_ANG))
	seat:Spawn()
	seat:Activate()
	seat:SetParent(self)
	seat:SetMoveType(MOVETYPE_NONE)
	seat:SetNotSolid(true)
	seat:SetNoDraw(true)
	seat:DrawShadow(false)
	seat:SetVehicleClass("phx_seat2")
	seat.NoPhysgun = true
	seat.ChristmasSleighDriverSeat = true

	local phys = seat:GetPhysicsObject()
	if IsValid(phys) then
		phys:EnableMotion(false)
	end

	self:DeleteOnRemove(seat)
	return seat
end

function ENT:Initialize()
	self:SetModel(self.Model)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetUseType(SIMPLE_USE)

	self.DriverSeat = self:CreateDriverSeat()

	self:StartMotionController()
	self:WakePhysics()
end

function ENT:WakePhysics()
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:EnableMotion(true)
		phys:Wake()
	end
end

function ENT:Use(ply)
	if !IsValid(ply) || !ply:IsPlayer() || ply:InVehicle() then return end

	local seat = self.DriverSeat
	if !IsValid(seat) || IsValid(seat:GetDriver()) then return end
	if hook.Run("CanPlayerEnterVehicle", ply, seat, 0) == false then return end

	ply:EnterVehicle(seat)
	self:WakePhysics()
end

function ENT:Gait(speed)
	if speed < -TROT_FROM then return "trot", math.max(speed / TROT_SPEED, -MAX_PLAYBACK) end
	if speed > GALLOP_FROM then return "gallop", math.min(speed / GALLOP_SPEED, MAX_PLAYBACK) end
	if speed > TROT_FROM then return "trot", speed / TROT_SPEED end

	return "idle", 1
end

function ENT:LoopSound(path)
	local loop = CreateSound(self, path)
	loop:SetSoundLevel(SOUND_LEVEL)
	return loop
end

function ENT:PlayLoop(loop, volume, pitch)
	if loop:IsPlaying() then
		loop:ChangeVolume(volume, SOUND_BLEND)
		loop:ChangePitch(pitch, SOUND_BLEND)
	else
		loop:PlayEx(volume, pitch)
	end
end

function ENT:UpdateSounds(speed, sequence)
	local step = sequence == "idle" && 0 || math.Round(math.abs(speed) / SOUND_STEP)
	if step == self.SoundStep then return end
	self.SoundStep = step

	if step == 0 then
		if self.Bells then self.Bells:FadeOut(SOUND_FADE) end
		return
	end

	self.Bells = self.Bells || self:LoopSound(BELLS_SOUND)

	local fraction = math.min(math.abs(speed) / GALLOP_SPEED, 1)
	self:PlayLoop(self.Bells, 0.5 + 0.5 * fraction, 95 + 20 * fraction)
end

function ENT:InNoSleighZone()
	return NoSleighZone(self:GetPos()) || NoSleighZone(self:LocalToWorld(NOSE))
end

function ENT:LeaveNoSleighZone()
	if IsValid(self.Santa) then
		DarkRP.NotifyWithID(self.Santa, "Your sleigh can't go there. Type /sleigh to call it again.", "Christmas")
	end
	self:Remove()
end

function ENT:Park()
	if IsValid(self:Driver()) || !self.Grounded || self:GetVelocity():LengthSqr() > PARK_SPEED * PARK_SPEED then return end

	local phys = self:GetPhysicsObject()
	if IsValid(phys) && phys:IsMotionEnabled() && !Cloud.Zone.BannedPosition(self:GetPos()) then phys:EnableMotion(false) end
end

function ENT:Think()
	if self:InNoSleighZone() then
		self:LeaveNoSleighZone()
		return
	end

	local speed = self:GetVelocity():Dot(self:GetForward())
	local sequence, rate = self:Gait(speed)
	local id = self:LookupSequence(sequence)
	if self:GetSequence() != id then self:ResetSequence(id) end
	self:SetPlaybackRate(rate)
	self:UpdateSounds(speed, sequence)
	self:Park()
	self:FaceDriverForward()

	self:NextThink(CurTime())
	return true
end

function ENT:OnRemove()
	if !self.Bells then return end

	self.Bells:Stop()
end

function ENT:GravGunPickupAllowed()
	return false
end

function ENT:Driver()
	if !IsValid(self.DriverSeat) then return end

	return self.DriverSeat:GetDriver()
end

function ENT:FaceDriverForward()
	local driver = self:Driver()
	if IsValid(driver) then driver:SetRenderAngles(self:GetAngles()) end
end

function ENT:Ground(localPos, highestZ)
	local start = self:LocalToWorld(localPos)
	local tr = util.TraceLine({start = start, endpos = start + PROBE_DOWN, mask = MASK_SOLID_BRUSHONLY, filter = self})
	if tr.Hit && !tr.StartSolid && tr.HitPos.z <= highestZ then return tr.HitPos end
end

function ENT:Throttle(driver, forwardSpeed)
	if !IsValid(driver) then return 0 end
	if driver:KeyDown(IN_FORWARD) then return THRUST end
	if !driver:KeyDown(IN_BACK) then return 0 end

	return forwardSpeed > BRAKE_SPEED && -BRAKE || -REVERSE_THRUST
end

function ENT:TurnRate(driver, forwardSpeed)
	if !IsValid(driver) then return 0 end

	local steer = (driver:KeyDown(IN_MOVELEFT) && 1 || 0) - (driver:KeyDown(IN_MOVERIGHT) && 1 || 0)
	if forwardSpeed < -BRAKE_SPEED then steer = -steer end

	return steer * TURN_RATE * math.Clamp(math.abs(forwardSpeed) / FULL_TURN_SPEED, MIN_TURN_SCALE, 1)
end

function ENT:PhysicsSimulate(phys)
	local driver = self:Driver()
	if IsValid(driver) then phys:Wake() end

	local pos = self:GetPos()
	local forward = self:GetForward()
	local right = self:GetRight()
	local up = self:GetUp()
	local velocity = phys:GetVelocity()
	local angularVelocity = phys:LocalToWorldVector(phys:GetAngleVelocity())
	local forwardSpeed = velocity:Dot(forward)
	local yawRate = angularVelocity:Dot(up)

	local highestGround = pos.z - RIDE_HEIGHT + MAX_STEP
	local front = self:Ground(PROBE_FRONT, highestGround)
	local back = self:Ground(PROBE_BACK, highestGround)
	self.Grounded = front != nil && back != nil

	local linear = Vector(0, 0, 0)
	local targetUp = vector_up
	local targetYawRate = 0

	if front || back then
		local groundZ = (front && back) && (front.z + back.z) * 0.5 || (front || back).z
		local lift = -physenv.GetGravity().z + (groundZ + RIDE_HEIGHT - pos.z) * HOVER_STIFFNESS - velocity.z * HOVER_DAMPING
		local drag = IsValid(driver) && DRIVE_DRAG || IDLE_DRAG

		linear = forward * (self:Throttle(driver, forwardSpeed) - forwardSpeed * drag) - right * velocity:Dot(right) * SIDE_GRIP
		linear.z = linear.z + math.max(lift, 0)
		targetYawRate = self:TurnRate(driver, forwardSpeed)
	end

	if front && back then
		targetUp = Angle(0, self:GetAngles().y, 0):Right():Cross((front - back):GetNormalized()):GetNormalized()
	end

	local tilt = up:Cross(targetUp) * math.deg(1) * UPRIGHT_STIFFNESS - (angularVelocity - up * yawRate) * UPRIGHT_DAMPING
	local turn = up * (targetYawRate - yawRate) * TURN_RESPONSE

	return phys:WorldToLocalVector(tilt + turn), linear, SIM_GLOBAL_ACCELERATION
end

