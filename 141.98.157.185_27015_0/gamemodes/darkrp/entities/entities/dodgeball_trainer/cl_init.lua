-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/dodgeball_trainer/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()

	if self:GetTargeted() then
		local pos = self:WorldSpaceCenter() + Vector(0, 0, 24)
		cam.Start3D2D(pos, Angle(0, LocalPlayer():EyeAngles().y - 90, 90), 0.08)
			draw.SimpleText("TARGET", "DermaDefault", 0, 0, Color(255, 120, 50), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end

function ENT:Think()
	local sequence = self:LookupSequence("idle_all_01") or self:LookupSequence("idle")
	if sequence and sequence > 0 then
		self:SetSequence(sequence)
	end
	self:SetNextClientThink(CurTime() + 1)
	return true
end

