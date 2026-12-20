-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gold_bars/cl_init.lua
include( 'shared.lua' )

local stages = {
	[0] = "Break the steel casing to start the robbery.",
	[1] = "Robbery in progress...",
	[2] = "5 minute cooldown.",
	[3] = "30 minute cooldown."
}

local stagesCP = {
	[0] = "Defend these gold bars.",
	[1] = "Robbery in progress... (press E to stop it)",
	[2] = "5 minute cooldown.",
	[3] = "30 minute cooldown."
}

local done = false 
local timeLeft = 0
function ENT:Draw()
	local pos = self:GetPos()
	local ang = self:GetAngles()
	local dist = pos:DistToSqr(LocalPlayer():GetPos())

	if (dist > 1000000) then return end
	self.Entity:DrawModel()
	if (dist > 300000) then return end

	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), -90)

	local stage = LocalPlayer():isCP() and stagesCP[self:GetStage()] or stages[self:GetStage()]
	cam.Start3D2D(pos + Vector(0,0,80) + ang:Right() * 1.2, ang, 0.065)
		draw.SimpleTextOutlined(stage, "token_store", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
	cam.End3D2D()
end
