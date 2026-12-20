-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/bank_vault_door/cl_init.lua
include("shared.lua")

local open_col = Color(140, 200, 120)
local locked_col = Color(220, 80, 80)

function ENT:DrawTranslucent()
	self:DrawModel()

	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if ply:GetPos():DistToSqr(self:GetPos()) >= 400 * 400 then return end

	local pos = self:GetPos() + self:GetUp() * 58 + self:GetForward() * 16
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)

	local status, status_col
	if self:GetVaultOpen() then
		local left = math.max(0, math.ceil(self:GetOpenUntil() - CurTime()))
		status = "OPEN - E to take a printer (" .. left .. "s)"
		status_col = open_col
	elseif self:GetNextDrillTime() > CurTime() then
		local left = math.max(0, math.ceil(self:GetNextDrillTime() - CurTime()))
		status = "SECURED - " .. string.ToMinutesSeconds(left)
		status_col = locked_col
	else
		status = "SECURED - Requires Drill"
		status_col = locked_col
	end

	cam.Start3D2D(pos, ang, 0.11)
		draw.SimpleTextOutlined("Bank Vault", "dank_ui.large", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
		draw.SimpleTextOutlined(status, "dank_ui.medium", 0, 42, status_col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
		draw.SimpleTextOutlined("Stored: " .. DarkRP.formatMoney(self:GetStoredTotal()), "dank_ui.medium", 0, 70, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
	cam.End3D2D()
end

