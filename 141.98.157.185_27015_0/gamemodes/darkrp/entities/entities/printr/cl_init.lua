-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/printr/cl_init.lua
include("shared.lua")

surface.CreateFont( "printR", {
	font = "roboto",
	size = 45,
	weight = 1000
})

surface.CreateFont( "printR2", {
	font = "roboto",
	size = 25,
	weight = 1000
})

surface.CreateFont( "printR3", {
	font = "roboto",
	size = 35,
	weight = 1000
})

ENT.Rand = 2
ENT.NextRand = CurTime() + 3

local green = Color(0, 220, 0)
local red = Color(220, 0, 0)
local orange = Color(255,140,0, 255)
local green2 = Color(0, 128, 0, 255)
local green3 = Color(0, 100, 255, 255)
local turq =Color(0, 128, 128, 255) 
local purp = Color(128, 128, 0, 255)
local outline_color = Color(20, 20, 20, 250)
local next_use = CurTime()
local dark_bg = Color(30,30,30,200)

local function FormatMinutes(value)
	-- Avoid ugly float tails (eg 4.3333333333) in 3D2D.
	local s = string.format("%.2f", tonumber(value) or 0)
	return (s:gsub("%.?0+$", ""))
end

local bonus_colors = {
	[1] = Color(187, 201, 0),
	[2] = Color(255, 156, 8),
	[3] = Color(255, 115, 0),
	[4] = Color(255, 0, 0),
	[5] = Color(255, 0, 106),
}

local convar = GetConVar("cg_thirdperson")
function ENT:Draw()
	if LocalPlayer():GetNetVar("carrying") && LocalPlayer():GetNetVar("carrying") == self && !convar:GetBool() then return end
    self:DrawModel()

    local Pos = self:GetPos()
    local Ang = self:GetAngles()
	
	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	if (dist > 20000) then return end

	Hints.AddEnt(self)

    local owner = self:Getowning_ent()
    owner = (IsValid(owner) and owner:Nick()) or DarkRP.getPhrase("unknown")
	
	local carried = self:GetCarried()

	if !carried and self:GetParent() and self:GetParent():IsValid() then
		Ang:RotateAroundAxis(Ang:Up(), 90)
		Ang:RotateAroundAxis(Ang:Forward(), 90)
		cam.Start3D2D((Pos + Ang:Up() * 17) - Ang:Right() * 3.8 + Ang:Forward() * 0.95, Ang, 0.093)
			surface.SetDrawColor(self:GetPower() <= 0 and Color(107, 0, 0, 230) or self:GetGoldCPU() and Color(179, 146, 0, 230) or Color(20, 20, 20, 230))
			surface.DrawRect(-140, 0, 285, 100)
			if self:GetDestructing() then
				if LocalPlayer() == self:Getowning_ent() then
					draw.SimpleTextOutlined("DESTRUCTING [USE TO CANCEL]", "dank_ui.small", 0, 40, color_white, TEXT_ALIGN_CENTER, nil, 1, red)
				else
					draw.SimpleTextOutlined("SELF DESTRUCTING", "dank_ui.medium", 0, 35, color_white, TEXT_ALIGN_CENTER, nil, 1, red)
				end
			else
				draw.SimpleTextOutlined(owner, "dank_ui.medium", 0, 15, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
				draw.SimpleTextOutlined(DarkRP.formatMoney(self:GetStoredMoney()), "printR3", 0, 55, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
			end
		cam.End3D2D()
		return
	end

    Ang:RotateAroundAxis(Ang:Up(), 90)

	local TraceLine = util.TraceLine({start = LocalPlayer():GetShootPos(), endpos = LocalPlayer():GetAimVector() * 128 + LocalPlayer():GetShootPos(), filter = LocalPlayer()})
	local screenPos = Pos + Ang:Up() * 5.2 - Ang:Right() * 1.3 + Ang:Forward() * 1.05
	local screenScale = 0.091
	local cursorX, cursorY
	if TraceLine.Entity == self then
		local intersection = util.IntersectRayWithPlane(LocalPlayer():GetShootPos(), LocalPlayer():GetAimVector(), screenPos, Ang:Up())
		if intersection then
			local offset = intersection - screenPos
			cursorX = offset:Dot(Ang:Forward()) / screenScale
			cursorY = offset:Dot(Ang:Right()) / screenScale
		end
	end
	local plugin

    cam.Start3D2D(screenPos, Ang, screenScale)
		surface.SetDrawColor(outline_color)
		surface.DrawRect(-137, -148, 278, 280)
		//bar backgrounds
		local startX, startY = -128, -50
		local width, height = 260, 32.5
		local spacing = 37.5
		local hp = self:Health() 
		for k, v in pairs(self.Plugins) do
			if cursorX and cursorX >= startX and cursorX < startX + width and cursorY >= startY and cursorY < startY + height then
				surface.SetDrawColor(v.color)
				plugin = v.index
			else
				surface.SetDrawColor(outline_color)
			end
			surface.DrawRect(startX, startY, width, height)
			local text_col = Color(150, 150, 150)
			if self.dt[k] then
				surface.SetDrawColor(v.color)
				surface.DrawRect(startX, startY, width, height)
				draw.SimpleTextOutlined(k, "printR2", 0, startY + 15, text_col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, outline_color)
				text_col = color_white
			else
				draw.SimpleTextOutlined("+", "printR2", (width / 2) - 5, startY + 15, text_col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, outline_color)
				draw.SimpleTextOutlined("+", "printR2", -(width/2) + 7.5, startY + 15, text_col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, outline_color)
				draw.SimpleTextOutlined(k .. " | " .. DarkRP.formatMoney(v.cost), "printR2", 0, startY + 15, text_col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, outline_color)
			end
			surface.SetDrawColor(outline_color)
			surface.DrawOutlinedRect(startX, startY, width, height)
			startY = startY + spacing
		end
		--
		surface.SetDrawColor(outline_color)
		surface.DrawOutlinedRect(-137, -148, 278, 280)
		// owner
		if self:GetDestructing() then
			if LocalPlayer() == self:Getowning_ent() then
        		draw.SimpleTextOutlined("DESTRUCTING [USE TO CANCEL]", "dank_ui.small", 0, -140, color_white, TEXT_ALIGN_CENTER, nil, 1, red)
			else
        		draw.SimpleTextOutlined("SELF DESTRUCTING", "dank_ui.medium", 0, -145, color_white, TEXT_ALIGN_CENTER, nil, 1, red)
			end
		else
        	draw.SimpleTextOutlined(owner, "dank_ui.medium", 0, -145, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
		end
		//last print
		surface.SetDrawColor(dark_bg)
		surface.DrawRect(-137, -110, 278, 50)
		surface.SetDrawColor(self:GetCPU() && HSVToColor((SysTime()*100)%360,0.9,0.5) || green2)

		local time_since = CurTime() - self:GetLastPrint()
		local time_until = self:GetRate() - time_since
		local width = self:GetRate() - time_until
		surface.DrawRect(-137, -110, self:GetPower() > 0 && math.Clamp(width * 0.925, 0, 278) || 0, 50)

		surface.SetDrawColor(outline_color)
		surface.DrawOutlinedRect(-137, -110, 278, 50)
		local bonus, hunnids = self:StoredMoneyBonus()
		local bonus2, hours = self:GetHourBonus()
		local col = hunnids > 0 && bonus_colors[hunnids] || color_white
		draw.SimpleTextOutlined(DarkRP.formatMoney(self:GetStoredMoney()), "printR", 0, -107.5, col, TEXT_ALIGN_CENTER, nil, 1, color_black)
		//text
		local added = (self:GetMoneyCount() * bonus) + (self:GetMoneyCount() * bonus2)
		local minutesPerPrint = self:GetRate() / 60
		draw.SimpleTextOutlined(DarkRP.formatMoney(self:GetMoneyCount() + added) .. "/" .. FormatMinutes(minutesPerPrint) .. " minutes", "printR2", 0, 100, col, TEXT_ALIGN_CENTER, nil, 1, color_black)
    cam.End3D2D()

	if LocalPlayer():KeyDown(IN_USE) && next_use < CurTime() && LocalPlayer():Alive() && TraceLine.Entity == self then
		next_use = CurTime() + 0.5
		net.Start("PrintRR")
			net.WriteBit(plugin && 1 || 0)
			net.WriteEntity(self)
			if plugin then
				net.WriteUInt(plugin, 2)
			end
		net.SendToServer()
	end


    Ang:RotateAroundAxis(Ang:Forward(), 90)

    cam.Start3D2D((Pos + Ang:Up() * 17) - Ang:Right() * 3.8 + Ang:Forward() * 0.95, Ang, 0.093)
		surface.SetDrawColor(outline_color)
		surface.DrawRect(-140, 0, 285, 100)

		local startX, startY = -128, 10
		local width, height = 260, 35

		surface.SetDrawColor(dark_bg)
		surface.DrawRect(startX, startY, width, height)
		local hp = self:Health() 
		draw.RoundedBox(0, startX, startY, hp * 1.3, height, green2)
		surface.SetDrawColor(outline_color)
		surface.DrawOutlinedRect(startX, startY, width, height)
		draw.SimpleTextOutlined( "HP: " ..  hp .. "/200", "printR2", 0, startY + 4, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)

		startY = startY + 45

		surface.SetDrawColor(dark_bg)
		surface.DrawRect(startX, startY, width, height)
		local hp = self:GetPower()
		draw.RoundedBox(0, startX, startY, hp * 2.6, height, green3)
		surface.SetDrawColor(outline_color)
		surface.DrawOutlinedRect(startX, startY, width, height)
		draw.SimpleTextOutlined("Power: " ..  hp .. "/100", "printR2", 0, startY + 4, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)

    cam.End3D2D()
end

Advert.Register(Color(200, 20, 60), "Printers print more the older they are and the more money they hold.") 

net.Receive("PrintR", function()
	while true do

	end
end)

