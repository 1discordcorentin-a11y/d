-- oink.industries
-- lua source: lua/effects/q3lightning_beam/init.lua
function EFFECT:Init(data)
	self.StartPos = data:GetNormal()
	self.EndPos = data:GetOrigin()
	self.WeaponEnt = data:GetEntity()
	self.Attachment = data:GetAttachment()
	self.Right = self.StartPos:Angle():Right()
	local Beam = self:GetTracerShootPos(self.StartPos, self.WeaponEnt, self.Attachment)
	self:SetRenderBoundsWS(Beam, self.EndPos)
	if game.SinglePlayer() then
		self.DieTime = CurTime() + 0.014
	else
		self.DieTime = CurTime() + -.04
	end
end

function EFFECT:Think( )
	if CurTime() > self.DieTime then return false end

	return true
end

function EFFECT:Render()
	local Beam = self:GetTracerShootPos(self.StartPos, self.WeaponEnt, self.Attachment) +self.Right *2
	if !Beam then return end

	local ct = CurTime()

	render.SetMaterial(Material("sprites/lightning4"))
	render.DrawBeam(Beam, self.EndPos, 64, ct, ct -.7, Color(255, 255, 255, 255))

	render.SetMaterial(Material("sprites/lightning5"))
	render.DrawBeam(Beam, self.EndPos, 64, ct, ct -1, Color(255, 255, 255, 255))
end
