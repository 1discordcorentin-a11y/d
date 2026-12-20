-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ztm_trashbag/cl_init.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	ztm.Trashbag.Initialize(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 371555c605680fcdec023a8b416c9f85d091e03e36598cae7da24ffa4f511f0f

function ENT:Draw()
	self:DrawModel()
	ztm.Trashbag.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 6ee24d9f89202d6c9f38908ca57f18fd4ab8bab43cdac519ca13422ce9acd112

function ENT:OnRemove()
	ztm.Trashbag.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1e8fa7f3e26d39acce50cebc3315e1384e6657f4579f29db5a2c05ee91e42c90
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1e8fa7f3e26d39acce50cebc3315e1384e6657f4579f29db5a2c05ee91e42c90

