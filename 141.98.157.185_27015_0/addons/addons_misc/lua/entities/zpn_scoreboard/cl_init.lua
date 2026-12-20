-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_scoreboard/cl_init.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

function ENT:Initialize()
	if zpn and zpn.Scoreboard then
		zpn.Scoreboard.Initialize(self)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
	if zpn and zpn.Scoreboard then
		zpn.Scoreboard.OnDraw(self)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

function ENT:Think()
	if zpn and zpn.Theme and zpn.Theme.Scoreboard then
		zpn.Theme.Scoreboard.onthink(self)
	end
end

function ENT:OnRemove()
	self:StopParticles()
end

