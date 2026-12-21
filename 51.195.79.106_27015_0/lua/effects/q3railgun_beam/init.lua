-- oink.industries
-- lua source: lua/effects/q3railgun_beam/init.lua
function EFFECT:Init(data)
	self.WeaponEnt = data:GetEntity()
	self.Time = 0
	self.r = data:GetColor()
	self.g = data:GetFlags()
	self.b = data:GetHitBox()
	self.Attachment = data:GetAttachment()	
	self.Position = self:GetTracerShootPos(data:GetOrigin(), self.WeaponEnt, self.Attachment)
	self.EndPos = data:GetOrigin()
	//self.Normal = self.Position - self.EndPos
	//self.Normal:Normalize()
	self.Alpha = 255
	self:SetRenderBoundsWS(self.Position, self.EndPos)
	
	//self.Len = self.Position:Distance(self.EndPos) / 40
end

EFFECT.mat = Material("sprites/railcorethin_mono")
EFFECT.disc = Material("sprites/raildisc_mono2")

function EFFECT:Think()
	self.Time = self.Time + FrameTime()
	return self.Alpha > 0
end

function EFFECT:Render()
	local ctime = CurTime()
	self.Alpha = math.Clamp(-self.Time * cvars.Number("q3_cl_railDieTime", 800) + 400, 0, 255)
	render.SetMaterial(self.mat)
	render.DrawBeam(self.Position, self.EndPos, 12, ctime, ctime + 6, Color(self.r, self.g, self.b, self.Alpha))
	/*render.SetMaterial(self.disc)
	for i = 1, self.Len do
		render.DrawQuadEasy(self.Position - self.Normal * i * 40, self.Normal, 8, 8, Color(255, 255,255, self.Alpha/3), (ctime*(80+i))%360)
	end*/
end
