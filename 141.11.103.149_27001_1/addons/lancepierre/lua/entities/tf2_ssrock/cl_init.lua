-- oink.industries
-- lua source: addons/lancepierre/lua/entities/tf2_ssrock/cl_init.lua
include('shared.lua')

language.Add("tf2_ssrock", "Slingshot Pebble")

local mat = Material("models/props_debris/composite_debris.vmt")
function ENT:Draw()
	local mx = Matrix()
		mx:SetTranslation(self:GetPos())
		mx:SetAngles(self:GetAngles())
	//	mx:SetScale(Vector(1,1,1))
	
	cam.PushModelMatrix(mx)
		render.SuppressEngineLighting(true)
		render.SetMaterial(mat)
		render.DrawSphere(Vector(0,0,0), 1.3, 8, 8, color_white)
		render.SuppressEngineLighting(false)
	cam.PopModelMatrix()
end

