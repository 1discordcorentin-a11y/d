-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/npc_base/cl_init.lua
include('shared.lua')

surface.CreateFont("npc_overhead",{
	font = "Roboto",
	weight = 500,
	size = 75
})

surface.CreateFont("token_store",{
	font = "DermaLarge",
	size = 95
})

local color_white = Color(250, 250, 250)
local color_black = Color(0, 0, 0)

function ENT:Draw()
	self.Entity:DrawModel()
	
	local pos = self:GetPos()
	local ang = self:GetAngles()
	local distance = pos:Distance(LocalPlayer():GetPos())
	
	if distance > 400 then return end
	color_white.a = 400 - distance
	color_black.a = 400 - distance

	if self.TokenStoreItem then
		Tokens.Accessories.Render(self, 'mask', self.TokenStoreItem)
	end

	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)	
	cam.Start3D2D(pos + ang:Up() + ang:Right() * -70, Angle(0, LocalPlayer():EyeAngles().y-90, 90), 0.1)
			local preset = self.Presets and self.Presets[self:GetPreset()]
			local overheadName = (preset and preset.name) or self.Name or ""
			draw.SimpleTextOutlined(overheadName, "npc_overhead", 0, math.sin(CurTime() * 2) * 20 + -130, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_LEFT, 1, color_black)			
	cam.End3D2D()	
end

function ENT:Sleep()
	self.IsAsleep = true
	self:SetNextClientThink(-1)
end

function ENT:WakeUp()
	self.IsAsleep = false
	self:SetNextClientThink(-1293)
end
