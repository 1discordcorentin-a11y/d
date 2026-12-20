-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/crypto_miner/cl_init.lua
include("shared.lua")

local orange = Color(255,140,0, 255)
local dark_bg = Color(30,30,30,200)

local math_sin = math.sin
local CurTime = CurTime
local Lerp = Lerp
local math_Round = math.Round
local color_white = table.Copy(color_white)
local color_black = table.Copy(color_black)
local draw_SimpleTextOutlined = draw.SimpleTextOutlined
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawOutlinedRect = surface.DrawOutlinedRect
local surface_DrawRect = surface.DrawRect
local black = Color(30, 30, 30, 220)

local x, y, w, h = -90, -135, 175, 145

local blue = Color(0, 162, 237)

function ENT:Draw()
    self:DrawModel()
    if not Crypto or not Crypto.Purple then return end

    local Pos = self:GetPos()
    local Ang = self:GetAngles()
	
	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	if (dist > 40000) then return end
	color_white.a = (40000 - dist) / 100
	color_black.a = (40000 - dist) / 100
    Ang:RotateAroundAxis(Ang:Up(), 90)
    Ang:RotateAroundAxis(Ang:Forward(), 85)
    local owner = self:Getowning_ent()
    owner = (IsValid(owner) and owner:Nick()) or DarkRP.getPhrase("unknown")
    cam.Start3D2D((Pos + Ang:Up() * 12.62) + Ang:Right() * 4, Ang, 0.11)
		draw_SimpleTextOutlined("Miner", "npc_overhead", 0, math_sin(CurTime() * 2) * 20 - 225, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)			
		if self:GetCrashed() then
			surface_SetDrawColor(blue)
			surface_DrawRect(x, y, w, h)
			draw_SimpleTextOutlined(":(", "dank_ui.medium", 0, -75, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
			draw_SimpleTextOutlined("Restart required.", "dank_ui.small", 0, -45, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
		else
			surface_SetDrawColor(DankUI.Panel)
			surface_DrawRect(x, y, w, h)
			if self:GetSymbol() == "" then
				draw_SimpleTextOutlined("Select a crypto.", "dank_ui.20", 0, -60, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
			else
				surface_SetDrawColor(dark_bg)
				surface_DrawRect(x + 10, y + 10, w - 20, h - 20)
				surface_SetDrawColor(orange)
				orange.a = 127.5 + math_sin(CurTime() * 3) * 64
				surface_DrawRect(x + 20, y + 20, w - 40, h - 40)
				surface_SetDrawColor(DankUI.Panel)
				surface_DrawRect(x + 30, y + 30, w - 60, h - 60)
				surface_SetDrawColor(black)
				surface_DrawRect(x, -97.5, w, 25)
				surface_SetDrawColor(dark_bg)
				surface_DrawOutlinedRect(x, -97.5, w, 25)
				draw_SimpleTextOutlined(owner, "dank_ui.20", 0, -85, Crypto.Purple, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
				draw_SimpleTextOutlined(self:GetSymbol(), "dank_ui.medium", 0, -55, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
				local amount = math_Round(self:GetAmount(), 4)
				local new_amount = math_Round(self:GetAmount() + self:GetRate(), 4)
				local frac = (CurTime() - self:GetLastMine()) / 10
				local crypto_amount = math_Round(Lerp(frac, amount, new_amount), 4)
				draw_SimpleTextOutlined(crypto_amount, "dank_ui.small", 0, -35, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
			end
		end
    cam.End3D2D()
end
