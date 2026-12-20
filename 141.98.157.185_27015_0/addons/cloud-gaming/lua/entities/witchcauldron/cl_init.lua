-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/witchcauldron/cl_init.lua
include('shared.lua')

local color_orange = Color(206, 88, 1)
local color_black = Color(0, 0, 0)
local color_white = Color(255, 255, 255)

surface.CreateFont("halloween", {
	size = 100,
	weight = 100,
	font = "Coolvetica"
})

function ENT:Initialize()
	self.Entity.pos = self.Entity:GetPos()
	ParticleEffectAttach(self.Effect,PATTACH_POINT_FOLLOW,self,1)
	self.Sound = CreateSound(self, "cauldron_bubbling_loop.wav")
	self.Sound:PlayEx( 0.8, 100 )
end

function ENT:Draw()
	self:DrawModel()
	self.Entity:DrawModel()
	
	local pos = self:GetPos()
	local ang = self:GetAngles()
	local distance = pos:Distance(LocalPlayer():GetPos())
	
	if distance > 400 then return end
	color_white.a = 400 - distance
	color_black.a = 400 - distance

	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)	
	cam.Start3D2D(pos + ang:Up() + ang:Right() * -70, Angle(0, LocalPlayer():EyeAngles().y-90, 90), 0.1)
			draw.SimpleTextOutlined((self:GetNextUse() - CurTime()) <= 1 and "Press 'E' to take a brewed pumpkin!" or -math.Round((CurTime() - self:GetNextUse())) .. " seconds until brewed...", "halloween", 0, -400, color_orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_LEFT, 1, color_black)			
	cam.End3D2D() 
end
