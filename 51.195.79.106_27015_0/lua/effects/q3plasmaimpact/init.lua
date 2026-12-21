-- oink.industries
-- lua source: lua/effects/q3plasmaimpact/init.lua
function EFFECT:Init(data)
	self:SetAngles(data:GetAngles() + Angle(180,0,0))
	self:SetModel("models/weaphits/q3_plasmaboom.mdl")
	self.Refract = 1.1
	self.Size = 0
	self.Ang = self:GetAngles()
end

function EFFECT:Render()
	self:SetRenderAngles(self.Ang + Angle(0,0,self.Refract*800))
	self:SetModelScale(self.Size, 0)
	self:DrawModel()
	local col = 255 * -self.Refract +440
	self:SetColor(Color(col,col,col))
end

function EFFECT:Think()	
	self.Refract = self.Refract + FrameTime()
	self.Size = .5 * self.Refract^(1.6)
	if self.Refract >= 1.3 then
		self.Size = .7
	end
	if self.Refract >= 1.7 then return false end
	return true
end
