-- oink.industries
-- lua source: lua/entities/restvideo_tv/cl_init.lua
include("shared.lua")

local staticMaterial = Material("theater/STATIC")

function ENT:GetScreenTransform()
	local position = self:GetRenderOrigin() or self:GetPos()
	local config = self:GetScreenConfig()
	local offset = config.offset
	position = position + self:GetForward() * offset.x + self:GetRight() * offset.y + self:GetUp() * offset.z
	local angles = self:GetRenderAngles() or self:GetAngles()
	angles:RotateAroundAxis(angles:Right(), config.angle.p)
	angles:RotateAroundAxis(angles:Up(), config.angle.y)
	angles:RotateAroundAxis(angles:Forward(), config.angle.r)
	return position, angles
end

function ENT:Draw(flags)
	self:DrawModel(flags)
	if bit.band(flags or 0, bit.bor(STUDIO_SSAODEPTHTEXTURE, STUDIO_SHADOWDEPTHTEXTURE)) ~= 0 then return end
	if self:IsDormant() or EyePos():DistToSqr(self:GetPos()) > 2500 * 2500 then return end

	local position, angles = self:GetScreenTransform()
	local screen = self:GetScreen()
	local config = self:GetScreenConfig()
	local width, height = config.width * 10, config.height * 10
	cam.Start3D2D(position, angles, .1)
		surface.SetDrawColor(0, 0, 0, 255)
		surface.DrawRect(0, 0, width, height)
		if not self.restVideoDisabled and screen then
			screen:SetEntity(self)
			screen:Draw(width, height)
		else
			surface.SetDrawColor(255, 255, 255)
			surface.SetMaterial(staticMaterial)
			surface.DrawTexturedRect(0, 0, width, height)
		end
	cam.End3D2D()
end

