-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_sign/cl_init.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

include("shared.lua")

function ENT:DrawTranslucent()
	self:Draw()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

function ENT:Draw()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

	self:DrawModel()

	if zclib.Convar.Get("zpn_cl_draw_antighost") == 1 and zclib.util.InDistance(LocalPlayer():GetPos(), self:GetPos(), 3000) then
		render.SetColorMaterial()
		render.DrawSphere( self:GetPos(), zpn.config.AntiGhostSign.Distance, 30, 30, zpn.default_colors["violett01"] )
		render.DrawWireframeSphere( self:GetPos(), zpn.config.AntiGhostSign.Distance, 30, 30, zpn.default_colors["violett03"],true)
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

end

