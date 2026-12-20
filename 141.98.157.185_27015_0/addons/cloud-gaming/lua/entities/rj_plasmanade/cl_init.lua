-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/rj_plasmanade/cl_init.lua
include( 'shared.lua' )

ENT.Mat = Material("sprites/light_glow02_add")
ENT.Scaled = false

function ENT:Draw()
	self:DrawModel()
	render.SetMaterial(self.Mat)
	render.DrawSprite(self:GetPos(), 72+(16*math.sin(CurTime()*5)), 72+(16*math.sin(CurTime()*5)), Color(50,150,255,255))
	render.DrawSprite(self:GetPos(), 64+(16*math.sin(CurTime()*5)), 64+(16*math.sin(CurTime()*5)), Color(50,255,255,255))
end
