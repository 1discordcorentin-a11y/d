-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_candy/cl_init.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

function ENT:Initialize()
	zclib.EntityTracker.Add(self)

	if zclib.util.RandomChance(50) then
		zclib.Effect.ParticleEffectAttach("zpn_candy01_fx", PATTACH_POINT_FOLLOW, self, 0)
	elseif zclib.util.RandomChance(50) then
		zclib.Effect.ParticleEffectAttach("zpn_candy02_fx", PATTACH_POINT_FOLLOW, self, 0)
	else
		zclib.Effect.ParticleEffectAttach("zpn_candy03_fx", PATTACH_POINT_FOLLOW, self, 0)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
	if zclib.util.InDistance(LocalPlayer():GetPos(), self:GetPos(), 500) then
		self:SetRenderAngles(Angle(0,  15 * math.abs(CurTime() * 5), 0))
		if self:GetDisplayCandy() then
			cam.Start3D2D(self:LocalToWorld(Vector(0,0,35 + (1 * math.abs(math.sin(CurTime()) * 5)))), zclib.HUD.GetLookAngles(), 0.1)
				local candy = self:GetCandy()
				surface.SetDrawColor(color_white)
				surface.SetMaterial(zpn.default_materials[zpn.CandyIcon(candy,50)])
				surface.DrawTexturedRect(-100,-100,200,200)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

				draw.SimpleText("+" .. candy, zpn.Fonts.zpn_candy_shadow, 0, 110, zpn.default_colors["green01"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText("+" .. candy, zpn.Fonts.zpn_candy, 0, 110, zpn.default_colors["green01"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end

function ENT:OnRemove()

end

