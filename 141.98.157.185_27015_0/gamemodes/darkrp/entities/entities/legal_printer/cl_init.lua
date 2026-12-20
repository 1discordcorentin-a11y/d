-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/legal_printer/cl_init.lua
include("shared.lua")

local PRINT_LOOP_SECONDS = 3

local outline_color = Color(20, 20, 20, 250)
local dark_bg = Color(30, 30, 30, 200)
local green2 = Color(0, 128, 0, 255)
local label_grey = Color(150, 150, 150)

local next_use = CurTime()
local convar = GetConVar("cg_thirdperson")

function ENT:Draw()
	if LocalPlayer():GetNetVar("carrying") && LocalPlayer():GetNetVar("carrying") == self && !convar:GetBool() then return end

	if self.PrintSeq == nil then
		self.PrintSeq = self:LookupSequence("printing") || -1
	end
	if self.PrintSeq >= 0 then
		if self:GetSequence() != self.PrintSeq then
			self:ResetSequence(self.PrintSeq)
		end
		self:SetCycle((CurTime() % PRINT_LOOP_SECONDS) / PRINT_LOOP_SECONDS)
	end

	self:DrawModel()

	local parent = self:GetParent()
	local inVault = IsValid(parent) && parent:GetClass() == "bank_vault_door"
	local scale = self:GetModelScale()

	local Pos = self:GetPos()
	local Ang = self:GetAngles()

	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	if (dist > 20000) then return end

	if !inVault then Hints.AddEnt(self) end

	local rate = self:GetRate()
	local remaining = math.max(0, rate - (CurTime() - self:GetLastPrint()))
	local hp = self:Health()
	local maxHp = self.PrinterMaxHealth

	local TraceLine = util.TraceLine({start = LocalPlayer():GetShootPos(), endpos = LocalPlayer():GetAimVector() * 128 + LocalPlayer():GetShootPos(), filter = LocalPlayer()})
	local aimed = TraceLine.Entity == self

	Ang:RotateAroundAxis(Ang:Up(), 90)

	cam.Start3D2D(Pos + Ang:Up() * (10.9 * scale), Ang, 0.1 * scale)
		surface.SetDrawColor(outline_color)
		surface.DrawRect(-140, -150, 280, 300)

		draw.SimpleTextOutlined("Government Printer", "dank_ui.medium", 0, -145, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
		draw.SimpleTextOutlined(DarkRP.formatMoney(self:GetStoredMoney()), "printR", 0, -105, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)

		local startX, startY = -130, -45
		local width = 260

		surface.SetDrawColor(outline_color)
		surface.DrawRect(startX, startY, width, 32.5)
		draw.SimpleTextOutlined(inVault && "50% to Mayor's vault" || "Government Property", "printR2", 0, startY + 15, label_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, outline_color)
		surface.SetDrawColor(outline_color)
		surface.DrawOutlinedRect(startX, startY, width, 32.5)

		startY = startY + 37.5
		surface.SetDrawColor(outline_color)
		surface.DrawRect(startX, startY, width, 32.5)
		draw.SimpleTextOutlined("Next Print | " .. string.ToMinutesSeconds(remaining), "printR2", 0, startY + 15, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, outline_color)
		surface.SetDrawColor(outline_color)
		surface.DrawOutlinedRect(startX, startY, width, 32.5)

		startY = startY + 37.5
		surface.SetDrawColor(dark_bg)
		surface.DrawRect(startX, startY, width, 32.5)
		surface.SetDrawColor(green2)
		surface.DrawRect(startX, startY, width * math.Clamp(hp / maxHp, 0, 1), 32.5)
		surface.SetDrawColor(outline_color)
		surface.DrawOutlinedRect(startX, startY, width, 32.5)
		draw.SimpleTextOutlined("HP: " .. hp .. "/" .. maxHp, "printR2", 0, startY + 15, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)

		draw.SimpleTextOutlined(DarkRP.formatMoney(self:GetMoneyCount()) .. "/" .. math.Round(rate / 60) .. " minutes", "printR2", 0, 72, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
	cam.End3D2D()

	if !inVault && LocalPlayer():KeyDown(IN_USE) && next_use < CurTime() && LocalPlayer():Alive() && aimed then
		next_use = CurTime() + 0.5
		net.Start("PrintRR")
			net.WriteBit(0)
			net.WriteEntity(self)
		net.SendToServer()
	end
end

