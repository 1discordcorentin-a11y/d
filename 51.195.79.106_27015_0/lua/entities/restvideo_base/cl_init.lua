-- oink.industries
-- lua source: lua/entities/restvideo_base/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	RestVideo.TrackEntity(self)
end

function ENT:Think()
	-- A full update can call OnRemove without another Initialize on return.
	if not self:IsDormant() then RestVideo.TrackEntity(self) end
end

function ENT:OnRemove()
	RestVideo.UntrackEntity(self)
end

