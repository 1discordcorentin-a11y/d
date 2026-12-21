-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/black_destroyer/shared.lua
ENT.Type = "anim"

ENT.Spawnable = true
ENT.AdminOnly = true

ENT.ScreenPosition = Vector(26.902734, 13.133301, 35.28405)
ENT.ScreenAngles = Angle(0, 90, 90)
ENT.ScreenScale = .05
ENT.ScreenWidth = 460
ENT.ScreenHeight = 340
ENT.ScreenButton = {x = 48, y = 228, width = 364, height = 72}

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "RewardTotal")
end

function ENT:IsScreenButtonHovered(pl, trace)
	if not IsValid(pl) or not pl:Alive() or pl:InVehicle() then return end

	local x, y = DarkRP.Touchscreen.GetCursor(
		self, pl, self:LocalToWorld(self.ScreenPosition), self:LocalToWorldAngles(self.ScreenAngles),
		self.ScreenScale, 100, trace
	)
	local button = self.ScreenButton
	return DarkRP.Touchscreen.IsInRect(
		x, y, button.x - self.ScreenWidth * .5, button.y - self.ScreenHeight * .5,
		button.width, button.height
	)
end

