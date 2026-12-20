-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gun_shelf/cl_init.lua
include("shared.lua")

local orange = Color(255,140,0, 255)
local dark_bg = Color(60,60,70,200)

local math_sin = math.sin
local CurTime = CurTime
local Lerp = Lerp
local math_Round = math.Round
local color_white = color_white
local color_black = color_black
local draw_SimpleTextOutlined = draw.SimpleTextOutlined
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawOutlinedRect = surface.DrawOutlinedRect
local surface_DrawRect = surface.DrawRect
local black = Color(30, 30, 30, 220)
local draw_RoundedBox = draw.RoundedBox
local next_use = 0

function ENT:Draw()
    self:DrawModel()

    local Pos = self:GetPos()
    local Ang = self:GetAngles()
	
	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	if (dist > 40000) then return end
    Ang:RotateAroundAxis(Ang:Up(), 90)
    Ang:RotateAroundAxis(Ang:Forward(), 90)
    local owner = self:Getowning_ent() || self:CPPIGetOwner()
    owner = (IsValid(owner) and owner:Nick()) or DarkRP.getPhrase("unknown")
	local TraceLine = util.TraceLine({start = LocalPlayer():GetShootPos(), endpos = LocalPlayer():GetAimVector() * 128 + LocalPlayer():GetShootPos(), filter = LocalPlayer()})	
	local HitPosition = self:WorldToLocal(TraceLine.HitPos)
	local current_slot = nil
    cam.Start3D2D((Pos + Ang:Up() * 7) + Ang:Right() * 1, Ang, 0.11)
		local next_x, next_y = -200, -270
		local w, h = 400, 150
		local z = 10
		draw_RoundedBox(0, next_x, next_y - h + 18, w, h - 18, orange)
		draw_SimpleTextOutlined(owner, "dank_ui.large", next_x + w/2, (next_y - h + 15) + h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
		for i=1, 4 do
			if IsValid(self.dt["Slot"..i]) && TraceLine.Entity == self and HitPosition.x < 9 and HitPosition.x >= -9 and HitPosition.z < z + 20 and HitPosition.z >= z then
				draw_RoundedBox(0, next_x, next_y, w, h, dark_bg)
				draw_SimpleTextOutlined("Press E To Buy " .. DarkRP.formatMoney(self.dt["Price"..i]), "dank_ui.medium", next_x + w/2, next_y + 15, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
				current_slot = i
			else
				draw_RoundedBox(0, next_x, next_y, w, h, black)
			end
			next_y = next_y + h + 1
			z = z - 20
		end
    cam.End3D2D()

	if LocalPlayer():KeyDown(IN_USE) && next_use < CurTime() && LocalPlayer():Alive() && TraceLine.Entity == self && current_slot then
		next_use = CurTime() + 0.5
		net.Start("GunShelf.Buy")
			net.WriteEntity(self)
			net.WriteUInt(current_slot, 3)
		net.SendToServer()
	end
end

net.Receive("GunShelf.Menu", function()
	local ent = net.ReadEntity()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, 430)
	fr:Center()
	fr:SetTitle("Edit Shelf")

	local next_x, next_y = 0, 30
	for i=1, 4 do 
		local pnl = vgui.Create("DPanel", fr)
		pnl:SetSize(fr:GetWide(), 100)
		pnl:SetPos(next_x, next_y)
		next_y = next_y + pnl:GetTall()
		local last_btn
		if IsValid(ent.dt["Slot" .. i]) then
			local mdl = vgui.Create("DModelPanel", pnl)
			mdl:SetSize(pnl:GetSize())
			mdl:SetModel(ent.dt["Slot"..i]:GetModel())
			mdl:SetLookAt(Vector(0,0,0))
			local btn = vgui.Create("DButton", pnl)
			btn:SetText("Edit")
			btn.DoClick = function()
				local menu = DermaMenu()
				for k, v in pairs(LocalPlayer():GetWeapons()) do
					if !v.PrintName then continue end
					menu:AddOption(v.PrintName, function() 
						local entry = vgui.Create("dank_ui.entry")
						entry:SetNumeric(true)
						entry:SetQuestion("How much do you want to sell this for?")
						entry.OnYes = function(s, val)
							local num = tonumber(val)
							net.Start("GunShelf.Menu")
								net.WriteEntity(ent)
								net.WriteUInt(2, 2)
								net.WriteUInt(i, 3)
								net.WriteEntity(v)
								net.WriteUInt(num, 32)
							net.SendToServer()
							fr:Close()
						end
					end)
				end
				menu:Open()
			end
			local remove = vgui.Create("DButton", pnl)
			remove:SetPos(btn.x + btn:GetWide(), btn.y)
			remove:SetText("Return")
			remove.DoClick = function()
				net.Start("GunShelf.Menu")
					net.WriteEntity(ent)
					net.WriteUInt(0, 2)
					net.WriteUInt(i, 3)
				net.SendToServer()
				fr:Close()
			end
			last_btn = remove 
		else
			local btn = vgui.Create("DButton", pnl)
			btn:SetText("Add")
			btn.DoClick = function()
				local menu = DermaMenu()
				for k, v in pairs(LocalPlayer():GetWeapons()) do
					if !v.PrintName then continue end
					menu:AddOption(v.PrintName, function() 
						local entry = vgui.Create("dank_ui.entry")
						entry:SetNumeric(true)
						entry:SetQuestion("How much do you want to sell this for?")
						entry.OnYes = function(s, val)
							local num = tonumber(val)
							net.Start("GunShelf.Menu")
								net.WriteEntity(ent)
								net.WriteUInt(1, 2)
								net.WriteEntity(v)
								net.WriteUInt(num, 32)
							net.SendToServer()
							fr:Close()
						end
					end)
				end
				menu:Open()
			end
			last_btn = btn
		end
		local auto = vgui.Create("DButton", pnl)
		auto:SetPos(last_btn.x + last_btn:GetWide(), 0)
		auto:SetText("Auto")
		auto.DoClick = function()
			local menu = DermaMenu()
			for k, v in pairs(CustomShipments) do
				if v.seperate && v.allowed && (table.HasValue(v.allowed, TEAM_GUN) || table.HasValue(v.allowed, TEAM_SARMS)) then
					menu:AddOption(v.name .. " | " .. DarkRP.formatMoney(v.pricesep), function()
						local entry = vgui.Create("dank_ui.entry")
						entry:SetNumeric(true)
						entry:SetQuestion("How much do you want to sell this for?")
						entry.OnYes = function(s, val)
							local num = tonumber(val)
							net.Start("GunShelf.Menu")
								net.WriteEntity(ent)
								net.WriteUInt(3, 2)
								net.WriteString(v.entity)
								net.WriteUInt(num, 32)
							net.SendToServer()
							fr:Close()
						end				
					end)
				end
			end
			menu:Open()
		end
	end
end)
