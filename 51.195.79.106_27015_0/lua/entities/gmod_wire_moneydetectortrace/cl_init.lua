-- oink.industries
-- lua source: lua/entities/gmod_wire_moneydetectortrace/cl_init.lua
ENT.Spawnable			= false
ENT.AdminSpawnable		= false

include('shared.lua')

function ENT:Draw()
	self.BaseClass.Draw(self)
	Wire_DrawTracerBeam( self, 1 )
end

