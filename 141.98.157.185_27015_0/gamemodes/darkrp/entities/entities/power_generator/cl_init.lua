-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/power_generator/cl_init.lua
include("shared.lua")

local textColor = Color(230, 230, 230, 245)
local onColor = Color(120, 220, 120, 245)
local offColor = Color(200, 120, 120, 245)

function ENT:Draw()
	self:DrawModel()

	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 40000 then return end

	local ang = LocalPlayer():EyeAngles()
	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), 90)

	local owner = Fishing.Power and Fishing.Power.GetOwner(self)
	local ownerName = IsValid(owner) and owner:Nick() or "Unowned"

	cam.Start3D2D(self:GetPos() + Vector(0, 0, 42), ang, 0.1)
		draw.SimpleText("Owner: " .. ownerName, "dank_ui.small", 0, -18, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Fuel " .. self:GetFuel() .. "/" .. PowerGenerator.MaxFuel, "dank_ui.small", 0, 0, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local statusText = self:GetPowered() and "ON" or "OFF"
		local statusColor = self:GetPowered() and onColor or offColor
		draw.SimpleText(statusText, "dank_ui.small", 0, 18, statusColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

