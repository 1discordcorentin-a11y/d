-- oink.industries
-- lua source: gamemodes/darkrp/entities/effects/door_ram_shake/init.lua
function EFFECT:Init(data)
	local ent = data:GetEntity()
	if not IsValid(ent) or ent:GetClass() ~= "prop_door_rotating" then return end
	if ent:GetNoDraw() then return end

	self.door = ent
	self.startTime = CurTime()
	self.matrix = Matrix()
	ent.RamShakeEffect = self
end

function EFFECT:Think()
	local ent = self.door
	if not IsValid(ent) or ent.RamShakeEffect ~= self then return false end

	local elapsed = CurTime() - self.startTime
	if elapsed >= 0.45 or ent:GetNoDraw() then
		ent:DisableMatrix("RenderMultiply")
		ent.RamShakeEffect = nil
		return false
	end

	local strength = 1 - elapsed / 0.45
	self.matrix:SetAngles(Angle(
		math.sin(elapsed * 95) * 0.8 * strength,
		math.sin(elapsed * 110) * 2 * strength,
		math.sin(elapsed * 85) * 1.2 * strength
	))
	self.matrix:SetTranslation(Vector(
		math.sin(elapsed * 120) * 1.6 * strength,
		math.sin(elapsed * 90) * 1.8 * strength,
		math.sin(elapsed * 105) * 0.8 * strength
	))
	ent:EnableMatrix("RenderMultiply", self.matrix)
	return true
end

function EFFECT:Render()
end

