-- oink.industries
-- lua source: lua/entities/helicopter/cl_init.lua
include("shared.lua")

ENT.RenderGroup = RENDERGROUP_BOTH

local beaconMaterial = Material("sprites/light_glow02_add")
local beaconColor = Color(255, 0, 0)
local beacons = {
	{pos = Vector(76.3374, 38.7168, -50.1096), size = 11.275, steady = true},
	{pos = Vector(76.3374, -38.717, -50.1096), size = 11.275, steady = true, green = true},
	{pos = Vector(-29.8228, 15.166, 18.72), size = 6},
	{pos = Vector(-29.823, -15.166, 18.72), size = 6},
	{pos = Vector(-20.9331, 22.7656, -14.7585), size = 6},
	{pos = Vector(-20.9331, -22.766, -14.7585), size = 6},
	{pos = Vector(-28.1753, .1172, 44.8333), size = 6},
	{pos = Vector(-211.8838, -3.8203, 67.1165), size = 9.475},
}

-- Occlusion writes neither color nor depth and does not inherit the body's paint tint.
local hiddenGlass = Material("engine/occlusionproxy")

local policeMaterial = "models/military2/air/air_h500ext7_police"
local skipMarkings = bit.bor(STUDIO_SHADOWDEPTHTEXTURE, STUDIO_SSAODEPTHTEXTURE, STUDIO_SKIP_DECALS)

function ENT:Think()
	if not DarkRP or not DarkRP.CustomMesh or self:GetSubMaterial(2) ~= policeMaterial then
		if self.policeMesh then self.policeMesh:Destroy() self.policeMesh = nil end
		return
	end

	if not self.policeMesh or self.policeMesh.destroyed then
		self.policeMesh = DarkRP.CustomMesh.Load("helicopter_police")
	end
end

function ENT:OnRemove()
	if self.policeMesh then self.policeMesh:Destroy() self.policeMesh = nil end
	self.beaconVisibility = nil
end

function ENT:DrawTranslucent(flags)
	if bit.band(flags or 0, skipMarkings) ~= 0 then return end
	if not self:GetNWBool("IsOn") or self:GetColor().a == 0 then return end

	self.beaconVisibility = self.beaconVisibility or {}
	local frame = FrameNumber()
	local pulse = math.max(0, 1 - (CurTime() % 1) / .25)
	render.SetMaterial(beaconMaterial)

	for beaconId, beacon in ipairs(beacons) do
		local state = self.beaconVisibility[beaconId]

		if not state then
			state = {handle = util.GetPixelVisibleHandle()}
			self.beaconVisibility[beaconId] = state
		end

		local pos = self:LocalToWorld(beacon.pos)

		-- Extra render passes must not submit the same pixel query twice per frame.
		if state.frame ~= frame then
			state.visible = util.PixelVisible(pos, 1, state.handle) or 0
			state.frame = frame
		end

		local alpha = state.visible * (beacon.steady and 1 or pulse) * self:GetColor().a

		if alpha > 0 then
			beaconColor.r = beacon.green and 0 or 255
			beaconColor.g = beacon.green and 255 or 0
			beaconColor.a = alpha
			cam.IgnoreZ(true)
			render.DrawSprite(pos, beacon.size, beacon.size, beaconColor)
			cam.IgnoreZ(false)
		end
	end
end

function ENT:DrawPoliceMarkings(flags)
	if not self.policeMesh or self.policeMesh.destroyed then return end
	if bit.band(flags or 0, skipMarkings) ~= 0 then return end
	if self:GetSubMaterial(2) ~= policeMaterial or self:GetMaterial() ~= "" then return end
	if self:GetColor().a == 0 then return end

	local bone = self:LookupBone("Object03")
	if not bone then return end

	-- The body bone already includes the model rotation and world transform.
	local matrix = self:GetBoneMatrix(bone)
	if not matrix then return end

	render.SetBlend(self:GetColor().a / 255)
	self.policeMesh:Draw(matrix)
	render.RenderFlashlights(function()
		self.policeMesh:Draw(matrix)
	end)
	render.SetBlend(1)
end

function ENT:Draw(flags)
	local pl = LocalPlayer()
	local seat = pl:GetVehicle()
	local hideGlass = IsValid(seat) and seat:GetParent() == self
		and pl:GetViewEntity() == pl and not seat:GetThirdPersonMode()

	if hideGlass then
		render.MaterialOverrideByIndex(3, hiddenGlass)
		render.MaterialOverrideByIndex(4, hiddenGlass)
	end

	self:DrawModel(flags)

	if hideGlass then
		render.MaterialOverrideByIndex(3)
		render.MaterialOverrideByIndex(4)
	end

	self:DrawPoliceMarkings(flags)

	local doDraw = self:GetNWBool("IsOn")

	if doDraw then
		local emitter = ParticleEmitter(self:GetPos())
		local particle = emitter:Add("sprites/heatwave", self:LocalToWorld(Vector(-80, 0, -10)))
		particle:SetVelocity(self:GetVelocity() + self:GetForward() * math.Rand(0, -150))
		particle:SetDieTime(0.2)
		particle:SetStartSize(20)
		particle:SetEndSize(0)
		emitter:Finish()
	end
end

