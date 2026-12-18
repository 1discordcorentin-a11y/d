-- oink.industries
-- lua source: addons/hct_christmas_tree/lua/entities/hct_christmas_tree/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self.UpdateTime = CurTime()
	self.LightsPositions = {}
	self.LightsColors = {}

	local disk = HXmasconfig.LightsDistance / HXmasconfig.LightsCount
	local act = 360 / (HXmasconfig.LightsCount / HXmasconfig.LightsTurns)
	local upk = HXmasconfig.LightsApex * HXmasconfig.TreeScale / HXmasconfig.LightsCount
	
	local ang = 0.0
	local up = 0.0
	local dis = HXmasconfig.LightsDistance
	
	self.mat = Material( 'sprites/glow1' )
	self.mat:SetInt( "$spriterendermode", 7 )			
	
			
	
	for i=1, HXmasconfig.LightsCount do
		local a = ang / 180 * math.pi
		local pos = self:GetPos() + (self:GetUp() * up) + (self:GetRight() * math.cos(a) * dis * HXmasconfig.TreeScale) + (self:GetForward() * math.sin(a) * dis * HXmasconfig.TreeScale)
		self.LightsPositions[i] = pos
		ang = ang + act
		up = up + upk
		dis = dis - disk
	end
end


function ENT:Draw()
	self:DrawModel()
	
	if not HXmasconfig.Lights then return end
	if LocalPlayer():GetPos():Distance(self:GetPos()) > 1000 then return end
	
	
	for i=1, HXmasconfig.LightsCount do
		
		if self.UpdateTime + HXmasconfig.LightsChangeTime < CurTime() then
			if HXmasconfig.LightsRandomColor then
				self.LightsColors[i] = Color(math.random(0, 255), math.random(0, 255), math.random(0, 255))
			else
				self.LightsColors[i] = table.Random( HXmasconfig.LightsColor )
			end
			
			if i == HXmasconfig.LightsCount then
				self.UpdateTime = CurTime()
			end
		end
		render.SetMaterial( self.mat )
		render.DrawSprite(self.LightsPositions[i], HXmasconfig.LightsSize, HXmasconfig.LightsSize, self.LightsColors[i])

	end
end
