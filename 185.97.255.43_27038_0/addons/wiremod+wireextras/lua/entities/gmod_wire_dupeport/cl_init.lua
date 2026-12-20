-- oink.industries
-- lua source: addons/wiremod+wireextras/lua/entities/gmod_wire_dupeport/cl_init.lua
include("shared.lua")
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:Draw()
	self.BaseClass.Draw(self)
	Wire_DrawTracerBeam( self, 1 )
end

