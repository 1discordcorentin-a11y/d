-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/ent_cctv_camera_360/cl_init.lua
include("shared.lua")

function ENT:Draw()
	-- Rotate the model to match the camera sweep (20 degrees per second, same as monitor feed)
	local sweepYaw = (CurTime() * 20) % 360
	local ang = self:GetAngles()
	self:SetRenderAngles(Angle(ang.p, sweepYaw, ang.r))
	self:DrawModel()
	self:SetRenderAngles(nil)
end

