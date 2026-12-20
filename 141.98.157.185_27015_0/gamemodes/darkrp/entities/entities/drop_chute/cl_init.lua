-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/drop_chute/cl_init.lua
include("shared.lua")

local OPEN_ANGLE = 100
local OPEN_END, PARCEL_IN, DROP_THUD = 0.6, 0.35, 0.75
local RIDE_START, RIDE_END = 0.9, 5.9
local CLOSE_START, CLOSE_END = 6.2, 6.8
local MOUTH_X, CURTAIN_X, END_X, BELT_Z = -3.5, -108.6, -116, 38.2
local MASK_POS, MASK_WIDTH, MASK_HEIGHT = Vector(0.25, 0, 47.06), 24, 18.12
local BULBS = {-14, -42, -70, -98}
local BULB_Z = 49.2
local LIGHT_COLOR = Vector(1.6, 1.15, 0.67)
local MAX_DRAW_DISTANCE_SQR = 1440000
local STRIPS = {
	[2] = {swing = 4, fold = 0},
	[3] = {swing = 1, fold = 86},
	[4] = {swing = 1, fold = 86},
	[5] = {swing = 4, fold = 0},
}
local MOTOR = "plats/elevator_move_loop1.wav"
local CUES = {
	{at = 0, sound = "doors/heavy_metal_move1.wav", pitch = 110},
	{at = DROP_THUD, sound = "physics/cardboard/cardboard_box_impact_soft1.wav", pitch = 100},
	{at = CLOSE_START, sound = "doors/heavy_metal_move1.wav", pitch = 120},
	{at = CLOSE_END, sound = "doors/heavy_metal_stop1.wav", pitch = 100},
}

local openChutes = {}

local function Ease(fraction)
	fraction = math.Clamp(fraction, 0, 1)
	return fraction * fraction * (3 - 2 * fraction)
end

function ENT:Initialize()
	self:SetRenderBounds(Vector(-4, -32, 0), Vector(18, 32, 64))
end

function ENT:Phase()
	return CurTime() - self:GetDropTime()
end

function ENT:DoorAngle(elapsed)
	if elapsed < 0 or elapsed >= CLOSE_END then return 0 end
	if elapsed < OPEN_END then return OPEN_ANGLE * Ease(elapsed / OPEN_END) end
	if elapsed < CLOSE_START then return OPEN_ANGLE end
	return OPEN_ANGLE * (1 - Ease((elapsed - CLOSE_START) / (CLOSE_END - CLOSE_START)))
end

function ENT:ParcelX(elapsed)
	if elapsed < PARCEL_IN or elapsed >= RIDE_END then return end
	if elapsed < RIDE_START then return MOUTH_X end
	return Lerp((elapsed - RIDE_START) / (RIDE_END - RIDE_START), MOUTH_X, END_X)
end

function ENT:StripPush(elapsed)
	local parcelX = self:ParcelX(elapsed)
	if !parcelX then return 0 end
	return math.Clamp((6.5 - math.abs(parcelX - CURTAIN_X)) / 3.5, 0, 1)
end

function ENT:RollersRunning(elapsed)
	return elapsed >= RIDE_START and elapsed < RIDE_END
end

function ENT:GetTunnel()
	if !IsValid(self.Tunnel) then
		self.Tunnel = ClientsideModel(self.TunnelModel)
		self.Tunnel:SetNoDraw(true)
		self.StripBones = {}
		self.StripPose = nil
		for index in pairs(STRIPS) do
			self.StripBones[index] = {top = self.Tunnel:LookupBone("strip_" .. index), bend = self.Tunnel:LookupBone("strip_" .. index .. "_bend")}
		end
	end
	return self.Tunnel
end

function ENT:GetParcel()
	if !IsValid(self.Parcel) then
		self.Parcel = ClientsideModel(self.ParcelModel)
		self.Parcel:SetNoDraw(true)
	end
	return self.Parcel
end

function ENT:PoseDoors(angle)
	if angle == self.DoorPose then return end
	self.DoorPose = angle
	self.DoorLeft = self.DoorLeft or self:LookupBone("door_l")
	self.DoorRight = self.DoorRight or self:LookupBone("door_r")
	if self.DoorLeft then
		self:ManipulateBoneAngles(self.DoorLeft, Angle(0, -angle, 0))
	end
	if self.DoorRight then
		self:ManipulateBoneAngles(self.DoorRight, Angle(0, angle, 0))
	end
end

function ENT:PoseStrips(tunnel, elapsed)
	local push = self:StripPush(elapsed)
	if push == self.StripPose then return end
	self.StripPose = push
	for index, pose in pairs(STRIPS) do
		local bones = self.StripBones[index]
		if bones.top then
			tunnel:ManipulateBoneAngles(bones.top, Angle(pose.swing * push, 0, 0))
		end
		if bones.bend then
			tunnel:ManipulateBoneAngles(bones.bend, Angle(pose.fold * push, 0, 0))
		end
	end
end

function ENT:BulbLights()
	local lights = {}
	for index, x in ipairs(BULBS) do
		lights[index] = {
			type = MATERIAL_LIGHT_POINT,
			color = LIGHT_COLOR,
			pos = self:LocalToWorld(Vector(x, 0, BULB_Z)),
			fiftyPercentDistance = 40,
			zeroPercentDistance = 110,
		}
	end
	return lights
end

function ENT:Draw(flags)
	local angle = self:DoorAngle(self:Phase())
	self:PoseDoors(angle)
	if angle > 0 then
		openChutes[self] = true
	end
	self:DrawModel(flags)
end

function ENT:DrawTranslucent(flags)
	self:DrawModel(flags)
end

function ENT:MaskOpening()
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
	render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
	render.SetStencilFailOperation(STENCILOPERATION_KEEP)
	render.SetStencilZFailOperation(STENCILOPERATION_KEEP)

	render.OverrideColorWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)
	render.SetColorMaterial()
	render.DrawQuadEasy(self:LocalToWorld(MASK_POS), self:GetForward(), MASK_WIDTH, MASK_HEIGHT, color_white, 0)
	render.OverrideDepthEnable(false)
	render.OverrideColorWriteEnable(false)

	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
	render.SetStencilPassOperation(STENCILOPERATION_KEEP)
end

function ENT:DrawTunnelModel(elapsed)
	local tunnel = self:GetTunnel()
	tunnel:SetPos(self:GetPos())
	tunnel:SetAngles(self:GetAngles())
	tunnel:SetSkin(self:RollersRunning(elapsed) and 1 or 0)
	self:PoseStrips(tunnel, elapsed)
	tunnel:DrawModel()
end

function ENT:DrawParcel(elapsed)
	local parcelX = self:ParcelX(elapsed)
	if !parcelX then return end
	local parcel = self:GetParcel()
	parcel:SetPos(self:LocalToWorld(Vector(parcelX, 0, BELT_Z)))
	parcel:SetAngles(self:GetAngles())
	parcel:DrawModel()
end

function ENT:DrawInside(elapsed)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(0.06, 0.05, 0.045)
	render.SetLocalModelLights(self:BulbLights())
	self:DrawTunnelModel(elapsed)
	self:DrawParcel(elapsed)
	render.SetLocalModelLights()
	render.SuppressEngineLighting(false)
end

function ENT:DrawTunnel()
	self:MaskOpening()
	render.DepthRange(0, 0.8)
	self:DrawInside(self:Phase())
	self:DrawModel()
	render.DepthRange(0, 1)
	render.SetStencilEnable(false)
end

function ENT:PlayCues(elapsed)
	local cue = CUES[self.CueNext]
	while cue and elapsed >= cue.at do
		if elapsed < cue.at + 0.5 then
			self:EmitSound(cue.sound, 65, cue.pitch)
		end
		self.CueNext = self.CueNext + 1
		cue = CUES[self.CueNext]
	end
end

function ENT:UpdateMotor(running)
	if running and !self.Motor then
		self.Motor = CreateSound(self, MOTOR)
		self.Motor:PlayEx(0.35, 110)
	elseif !running and self.Motor then
		self.Motor:FadeOut(0.3)
		self.Motor = nil
	end
end

function ENT:RewindCues(dropTime)
	if dropTime == self.CueDrop then return end
	self.CueDrop = dropTime
	self.CueNext = 1
end

function ENT:Think()
	local dropTime = self:GetDropTime()
	self:RewindCues(dropTime)
	local elapsed = CurTime() - dropTime
	self:PlayCues(elapsed)
	self:UpdateMotor(self:RollersRunning(elapsed))
	self:SetNextClientThink(CurTime() + 0.1)
	return true
end

function ENT:OnRemove()
	openChutes[self] = nil
	if self.Motor then
		self.Motor:Stop()
		self.Motor = nil
	end
	if IsValid(self.Tunnel) then
		self.Tunnel:Remove()
	end
	if IsValid(self.Parcel) then
		self.Parcel:Remove()
	end
end

hook.Add("PreDrawTranslucentRenderables", "DropChute.Tunnel", function(depth, skybox)
	if depth or skybox then return end
	local eye = EyePos()
	for chute in pairs(openChutes) do
		if !IsValid(chute) or chute:DoorAngle(chute:Phase()) <= 0 then
			openChutes[chute] = nil
		elseif eye:DistToSqr(chute:GetPos()) < MAX_DRAW_DISTANCE_SQR and chute:WorldToLocal(eye).x > 0.5 then
			chute:DrawTunnel()
		end
	end
end)
