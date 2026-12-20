-- oink.industries
-- lua source: addons/wiremod+wireextras/lua/entities/gmod_wire_rfid_reader_beam/cl_init.lua

include('shared.lua')

ENT.RenderGroup 		= RENDERGROUP_BOTH

function ENT:Draw()
	self.BaseClass.Draw(self)
	Wire_DrawTracerBeam( self, 1 )
end

