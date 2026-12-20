-- oink.industries
-- lua source: addons/wiremod+wireextras/lua/entities/gmod_wire_microphone/cl_init.lua
include('shared.lua')

function ENT:Draw()
	self.BaseClass.Draw(self)
	Wire_DrawTracerBeam( self, 1 )
end

