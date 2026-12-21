-- oink.industries
-- lua source: gamemodes/darkrp/entities/effects/entity_fadeout/init.lua
function EFFECT:Init(data)
	local ent = data:GetEntity()
	if not IsValid(ent) then return end

	self.ent = ent
	self.color = ent:GetColor()
	self.startTime = CurTime()
	self.duration = math.max(data:GetScale(), 0.01)
	ent.FadeOutEffect = self
	ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
end

function EFFECT:Think()
	local ent = self.ent
	if not IsValid(ent) or ent.FadeOutEffect ~= self then return false end

	local fraction = math.Clamp((CurTime() - self.startTime) / self.duration, 0, 1)
	local color = self.color
	ent:SetColor(Color(color.r, color.g, color.b, color.a * (1 - fraction)))
	if fraction < 1 then return true end

	ent.FadeOutEffect = nil
	return false
end

function EFFECT:Render()
end

