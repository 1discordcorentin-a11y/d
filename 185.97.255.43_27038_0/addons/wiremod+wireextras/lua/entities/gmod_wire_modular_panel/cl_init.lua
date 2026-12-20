-- oink.industries
-- lua source: addons/wiremod+wireextras/lua/entities/gmod_wire_modular_panel/cl_init.lua
include('shared.lua')

function ENT:Initialize()
	guiP_PanelInit(self.Entity, 200, 200)
end
