-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/oil_pump/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()

	local starting = self:GetStart() or 0
	local ending = self:GetEnd() or 0

	cam.Start3D2D( self:GetPos() + self:GetUp() * 62 + Vector(-5, -3, 5) + self:GetForward() * 10, self:GetAngles() + Angle(0, 90, 90), .2 )
		surface.SetDrawColor(color_white)
		if starting ~= 0 then
			if not self.Last then
				self.Last = ending - starting
			end

			local frac = math.Clamp((CurTime() - starting) / (ending - starting), 0, 1)
			surface.DrawOutlinedRect(-120, 0, 240, 25, 1)
			surface.DrawRect(-120, 0, frac * 240, 25)
		else
			self.Last = nil
		end

		surface.SetFont(GetFontBold(10))
		surface.SetTextColor(color_white)
		surface.SetTextPos(-115, -50)

		if self.Last and CurTime() > (self.Update or 0) then
			self.Last = self.Last - 1
			self.Update = CurTime() + 1
		end

		surface.DrawText(self:GetOwner() == LocalPlayer() and "Ожидайте: "..math.Truncate(self.Last) or (self:GetOwner() == self and "Занять помпу") or "Владелец:"..self:GetOwner():GetName())

		surface.SetTextPos(-115, -70)
		surface.DrawText("Количество нефти:"..self:GetOilLevel())
	cam.End3D2D()
end
