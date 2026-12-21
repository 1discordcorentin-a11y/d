-- oink.industries
-- lua source: lua/entities/restvideo_projector/cl_init.lua
include("shared.lua")
local projectionGeometry = include("restvideo/cl_projection.lua")

local lensPosition = Vector(.969, -11.274, 4.88)
local lensAngles = Angle(-5.629, -90, 0)
local textureSize = 1024
local horizontalFOV = 70
local verticalFOV = math.deg(2 * math.atan(math.tan(math.rad(horizontalFOV * .5)) * 9 / 16))

RestVideo.Projectors = RestVideo.Projectors or {}
RestVideo.ProjectorRenderTargets = RestVideo.ProjectorRenderTargets or {free = {}, count = 0}
local projectors = RestVideo.Projectors
local targets = RestVideo.ProjectorRenderTargets

function ENT:Initialize()
	self.BaseClass.Initialize(self)
	table.insert(projectors, self)
end

function ENT:GetProjectionTransform()
	return LocalToWorld(
		lensPosition, lensAngles,
		self:GetRenderOrigin() or self:GetPos(), self:GetRenderAngles() or self:GetAngles()
	)
end

function ENT:RemoveProjection()
	if IsValid(self.restVideoProjection) then self.restVideoProjection:Remove() end
	self.restVideoProjection = nil
	self.restVideoProjectionSurface = nil
	if not self.restVideoProjectionTarget then return end

	-- Engine render targets cannot be destroyed; reuse them across entity lifetimes.
	table.insert(targets.free, self.restVideoProjectionTarget)
	self.restVideoProjectionTarget = nil
	self.restVideoNextProjectionFrame = nil
end

function ENT:OnRemove()
	self:RemoveProjection()
	table.iRemoveByValue(projectors, self)
	self.BaseClass.OnRemove(self)
end

function ENT:GetProjectionSurface(position, angles)
	local traceData = {
		start = position, endpos = position + angles:Forward() * 1024,
		filter = self, mask = MASK_SOLID,
	}
	local trace = util.TraceLine(traceData)

	if not trace.Hit or trace.HitSky or trace.StartSolid then return end

	local plane = projectionGeometry.Fit(
		position, angles, trace.HitPos, trace.HitNormal, horizontalFOV, 16 / 9, 1024
	)

	if not plane then return end

	for _ = 1, 8 do
		local fits = true

		for _, corner in ipairs(plane.corners) do
			traceData.endpos = corner + (corner - position):GetNormalized() * 2
			local hit = util.TraceLine(traceData)

			if not hit.Hit or hit.HitSky or hit.StartSolid or hit.HitNormal:Dot(plane.normal) < .99
				or math.abs((hit.HitPos - plane.center):Dot(plane.normal)) > 1 then
				fits = false
				break
			end
		end

		if fits then return plane end

		plane.width, plane.height = plane.width * .8, plane.height * .8

		if plane.height < 2 then return end

		for index, corner in ipairs(plane.corners) do
			plane.corners[index] = plane.center + (corner - plane.center) * .8
		end
	end
end

function ENT:UpdateProjection()
	local screen = self:GetScreen()
	if self.restVideoDisabled or self:IsDormant() or not screen or not screen:IsValid()
		or EyePos():DistToSqr(self:GetPos()) > 2500 * 2500 then
		self:RemoveProjection()
		return
	end

	screen:SetEntity(self)
	local position, angles = self:GetProjectionTransform()
	local now = RealTime()
	local updateFrame = now >= (self.restVideoNextProjectionFrame or 0)
	local plane = self.restVideoProjectionSurface

	if updateFrame then
		plane = self:GetProjectionSurface(position, angles)

		if not plane then
			self:RemoveProjection()
			self.restVideoNextProjectionFrame = now + 1 / 30
			return
		end
	end

	if not plane then return end

	local projection = self.restVideoProjection

	if not IsValid(projection) then
		self:RemoveProjection()
		projection = ProjectedTexture()
		if not IsValid(projection) then return end

		local target = table.remove(targets.free)

		if not target then
			targets.count = targets.count + 1
			-- Texture flag enums are not exported: trilinear, clamp S/T, no mipmaps.
			target = GetRenderTargetEx(
				"restvideo_projector_frame_" .. targets.count, textureSize, textureSize,
				RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, bit.bor(2, 4, 8, 256), 0, IMAGE_FORMAT_BGRA8888
			)
		end

		self.restVideoProjection = projection
		self.restVideoProjectionTarget = target
		projection:SetTexture(target)
		projection:SetEnableShadows(true)
		projection:SetNearZ(1)
		projection:SetFarZ(1024)
		projection:SetHorizontalFOV(horizontalFOV)
		projection:SetVerticalFOV(verticalFOV)
		projection:SetBrightness(10)
		updateFrame = true
	end

	self.restVideoProjectionSurface = plane

	if updateFrame then
		self.restVideoNextProjectionFrame = now + 1 / 30
		local clipping = DisableClipping(true)
		render.PushRenderTarget(self.restVideoProjectionTarget)
		render.Clear(0, 0, 0, 255, true, true)
		cam.Start({
			type = "3D", origin = position, angles = angles, fov = horizontalFOV, aspect = 16 / 9,
			x = 0, y = 0, w = textureSize, h = textureSize, znear = 1, zfar = 1024,
		})
			-- GPU perspective prewarping cancels the physical lens's wall keystone.
			cam.Start3D2D(plane.corners[1], plane.right:AngleEx(plane.normal), plane.width / textureSize)
				screen:Draw(textureSize, textureSize * 9 / 16)
			cam.End3D2D()
		cam.End3D()
		cam.Start2D()
			-- Clamp outside the image to black instead of repeating its edge colours.
			surface.SetDrawColor(0, 0, 0, 255)
			surface.DrawRect(0, 0, textureSize, 2)
			surface.DrawRect(0, textureSize - 2, textureSize, 2)
			surface.DrawRect(0, 0, 2, textureSize)
			surface.DrawRect(textureSize - 2, 0, 2, textureSize)
		cam.End2D()
		render.PopRenderTarget()
		DisableClipping(clipping)
	end

	projection:SetPos(position)
	projection:SetAngles(angles)
	projection:Update()
end

hook.Add("PreRender", "RestVideoProjectors", function()
	for index, ent in backipairs(projectors) do
		if IsValid(ent) then
			ent:UpdateProjection()
		else
			table.remove(projectors, index)
		end
	end
end)

hook.Add("ShutDown", "RestVideoProjectors", function()
	for _, ent in ipairs(projectors) do
		if IsValid(ent) then ent:RemoveProjection() end
	end
end)

