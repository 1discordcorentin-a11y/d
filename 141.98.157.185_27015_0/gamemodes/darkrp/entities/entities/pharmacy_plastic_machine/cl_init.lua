-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/pharmacy_plastic_machine/cl_init.lua
include("shared.lua")

surface.CreateFont("pharmPlastic", {
	font = "Arial",
	size = 28,
	weight = 800,
	antialias = true,
})

local green = Color(120, 220, 140, 255)
local dark = Color(25, 25, 25, 140)
local panelBg = Color(20, 20, 20, 180)
local barBg = Color(10, 10, 10, 180)
local barFill = Color(120, 220, 140, 220)
local barPaused = Color(200, 100, 100, 220)

function ENT:Draw()
	self:DrawModel()

	local pos = self:GetPos()
	if LocalPlayer():GetPos():DistToSqr(pos) > 300000 then return end

	local stored = self:GetStoredPlastic()
	local maxStored = self:GetMaxStoredPlastic()
	local charges = self:GetCharges()
	local nextAt = self.GetNextProduceAt and self:GetNextProduceAt() or 0

	local ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
	cam.Start3D2D(pos + self:GetUp() * 26, ang, 0.09)
		surface.SetDrawColor(panelBg)
		surface.DrawRect(-140, -60, 280, 120)
		surface.SetDrawColor(DankUI and DankUI.Outline or Color(0, 0, 0, 180))
		surface.DrawOutlinedRect(-140, -60, 280, 120)

		draw.SimpleTextOutlined("Plastic producer", "pharmPlastic", 0, -36, green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, dark)
		draw.SimpleTextOutlined("Stored: " .. tostring(stored) .. "/" .. tostring(maxStored), "pharmPlastic", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, dark)
		draw.SimpleTextOutlined("Charges: " .. tostring(charges), "pharmPlastic", 0, 32, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, dark)

		-- Progress bar: fills toward next production tick (5 minutes).
		local w, h = 240, 16
		local x, y = -w / 2, 48
		surface.SetDrawColor(barBg)
		surface.DrawRect(x, y, w, h)

		local paused = (charges <= 0) or (stored >= maxStored)
		local interval = 300
		local timeLeft = math.max(0, nextAt - CurTime())
		local frac = paused and 0 or (1 - math.Clamp(timeLeft / interval, 0, 1))
		surface.SetDrawColor(paused and barPaused or barFill)
		surface.DrawRect(x, y, math.floor(w * frac), h)
		surface.SetDrawColor(DankUI and DankUI.Outline or Color(0, 0, 0, 180))
		surface.DrawOutlinedRect(x, y, w, h)

		if paused then
			local reason = (stored >= maxStored) and "FULL" or "NO CHARGE"
			draw.SimpleTextOutlined(reason, "dank_ui.small", 0, y + h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, dark)
		else
			draw.SimpleTextOutlined(string.format("%ds", math.ceil(timeLeft)), "dank_ui.small", 0, y + h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, dark)
		end
	cam.End3D2D()
end


