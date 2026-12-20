-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_loot_spawner/cl_init.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	zclib.EntityTracker.Add(self)
end

function ENT:DrawTranslucent()
	self:Draw()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88

function ENT:Draw()
	self:DrawModel()

	self.LastDraw = CurTime()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

function ENT:Think()

	if not self.LastDraw or CurTime() > (self.LastDraw + 1) and LocalPlayer():GetPos():Distance(self:GetPos()) > 200 then
		local lookDir = (self:GetPos() - LocalPlayer():GetPos()):Angle()
		lookDir:RotateAroundAxis(lookDir:Up(),90)

		self.LookAngle = Angle(0,lookDir.y,0)
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

	if self.LookAngle then self:SetRenderAngles(self.LookAngle) end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

