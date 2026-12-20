-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/dumpster/cl_init.lua
include("shared.lua")

function ENT:Initialize()

end

local empty = Color(0, 0, 0, 0)

function ENT:Draw()
	self:DrawModel()

	local pos = self:GetPos()
	local ang = self:GetAngles()
	local dist = pos:DistToSqr(LocalPlayer():GetPos())
	
	if (dist > 90000) then return end
	
	surface.SetFont("DermaLarge")
	local TxtWidth = surface.GetTextSize("Dumpster")
	
	cam.Start3D2D(pos + Vector(0, 0, 30), ang + Angle(0, 90, 90), .50)
		draw.WordBox(2, TxtWidth*-.50, -60, "Dumpster", "DermaLarge", empty, color_white)
	cam.End3D2D()
	
	if self:GetCtime() != 0 then
		surface.SetFont("DermaLarge")
		local TxtWidth2 = surface.GetTextSize(string.FormattedTime(self:GetCtime(), "%01i:%02i"))
	
		cam.Start3D2D(pos + Vector(0, 0, 60), ang + Angle(0, 90, 90), .5)
			draw.WordBox(2, TxtWidth2*-.50, -40, string.FormattedTime(self:GetCtime(), "%01i:%02i"), "DermaLarge", empty, color_white)
		cam.End3D2D()
	end
end

