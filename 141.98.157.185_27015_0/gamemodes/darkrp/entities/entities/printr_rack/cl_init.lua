-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/printr_rack/cl_init.lua
include("shared.lua")
surface.CreateFont("printR", {
	font = "roboto",
	size = 45,
	weight = 1000
})

surface.CreateFont("printR2", {
	font = "roboto",
	size = 25,
	weight = 1000
})

ENT.Rand = 2
ENT.NextRand = CurTime() + 3
-- TODO: lots of fucking shit, is this really needed for this entity? copied from printr
local green = Color(0, 220, 0)
local red = Color(220, 0, 0)
local orange = Color(255, 140, 0, 255)
local green2 = Color(0, 128, 0, 255)
local green3 = Color(0, 100, 255, 255)
local cyan = Color(57, 209, 255)
local white = Color(255, 255, 255, 255)
local turq = Color(0, 128, 128, 255)
local purp = Color(128, 128, 0, 255)
local outline_color = Color(20, 20, 20, 250)
local next_use = CurTime()
local dark_bg = Color(30, 30, 30, 200)
local bonus_colors = {
	[1] = Color(187, 201, 0),
	[2] = Color(255, 156, 8),
	[3] = Color(255, 115, 0),
	[4] = Color(255, 0, 0),
	[5] = Color(255, 0, 106),
}

local function Notify(msg)
	chat.AddText(Color(9, 246, 246, 255), "Bank | ", Color(240, 240, 240), msg)
end

local next_command = nil

function ENT:Draw()
	self:DrawModel()
	local Pos = self:GetPos()
	local Ang = self:GetAngles()
	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	if dist > 20000 then return end

	-- if IsValid(self) then Hints.AddEnt(self) end

	local isBanker = LocalPlayer():IsBanker()
	local isLegalPlayer = isBanker || LocalPlayer():isCP()
	local isHacked = self:GetHacked()
	
	Ang:RotateAroundAxis(Ang:Up(), 90)
	local TraceLine = util.TraceLine({
		start = LocalPlayer():GetShootPos(),
		endpos = LocalPlayer():GetAimVector() * 128 + LocalPlayer():GetShootPos(),
		filter = LocalPlayer()
	})

	local HitPosition = self:WorldToLocal(TraceLine.HitPos)
	Ang:RotateAroundAxis(Ang:Forward(), 90)
	Ang:RotateAroundAxis(Ang:Up(), -10)
	Ang:RotateAroundAxis(Ang:Right(), 90)
	cam.Start3D2D((Pos + Ang:Up() * 19.5) - (Ang:Right() * 58.2) - Ang:Forward() * 2.9, Ang, 0.06)
		local startX, startY = -128, 10
		local width, height = 260, 35

		draw.SimpleTextOutlined("Money Pool: " .. DarkRP.formatMoney(self:GetMoneyPool()), "printR2", 0, startY - 240, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
		draw.SimpleTextOutlined("Banker Pot: " .. DarkRP.formatMoney(self:GetBankerMoney()), "cg.font.18", 0, startY - 210, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)

		if self:GetHacked() then
			draw.SimpleTextOutlined("This rack has been hacked!", "cg.font.20", 0, startY - 125, green2, TEXT_ALIGN_CENTER, nil, 0, color_black)
		end

		if self:GetLocked() then
			local mat = Material("sprinter/lock.png")
			surface.SetMaterial(mat)
			surface.SetDrawColor(158, 0, 0)
			surface.DrawTexturedRect(-70, -60, 48, 48)
			draw.SimpleTextOutlined("Rack Locked", "cg.font.20", 30, startY - 55, Color(158, 0, 0), TEXT_ALIGN_CENTER, nil, 0, color_black)
		end

		local resuming_printing = false
		if self:GetOfflinePrinters() > 0 and ((isBanker and !isHacked) || (isHacked and self:GetHacker() == LocalPlayer())) then
			if TraceLine.Entity == self and HitPosition.x < 1 and HitPosition.x >= -7 and HitPosition.y < -8 and HitPosition.z <= 70.5 and HitPosition.z >= 69 then
				draw.RoundedBox(5, -70, -162, 140 , 25, red)
				draw.SimpleTextOutlined("Resume printing", "cg.font.20", 0, startY - 170, red, TEXT_ALIGN_CENTER, nil, 1, color_black)
				resuming_printing = true
			else
				draw.SimpleTextOutlined("! " .. self:GetOfflinePrinters() .. " Offline Printer" .. (self:GetOfflinePrinters() > 1 and "s" or "") .." ! ", "cg.font.20", 0, startY - 170, red, TEXT_ALIGN_CENTER, nil, 1, color_black)
			end

		end

		local power = self:GetPower()
		local buying_power = false
		
		if ((isBanker && !isHacked) || (isHacked and self:GetHacker() == LocalPlayer()))  and TraceLine.Entity == self and HitPosition.x < 5 and HitPosition.x >= -10.5 and HitPosition.y < -8 and HitPosition.z <= 60.5 and HitPosition.z >= 58.5 then
			draw.RoundedBox(0, startX, startY, power * 2.6 / (self:GetMaxPower() / 100), height, green3)
			surface.SetDrawColor(outline_color)
			draw.SimpleTextOutlined("Buy Power | " .. DarkRP.formatMoney(10000), "printR2", 0, startY + 4, cyan, TEXT_ALIGN_CENTER, nil, 0.5, outline_color)
			buying_power = true
		else
			draw.RoundedBox(0, startX, startY, power * 2.6 / (self:GetMaxPower() / 100), height, green3)
			surface.SetDrawColor(outline_color)
			draw.SimpleTextOutlined("Power: " .. power .. "/" .. self:GetMaxPower(), "printR2", 0, startY + 4, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
		end

	cam.End3D2D()

	Ang:RotateAroundAxis(Ang:Forward(), 10)

	cam.Start3D2D((Pos + Ang:Up() * 11.1) - (Ang:Right() * 55) - Ang:Forward() * 13, Ang, 0.08)
		local startX, startY = 0, -5
		local width, height = 260, 20
		local hp = self:Health()
		local max_hp = self.RackMaxHealth
		local segment = (width - 40) / max_hp
		draw.RoundedBox(0, startX + 20, startY , hp * segment, 40, red)
		draw.SimpleTextOutlined(hp .. '/' .. max_hp .. ' HP', "dank_ui.medium", startX + width / 2, 0, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
	cam.End3D2D()

	if LocalPlayer():KeyDown(IN_USE) and next_use < CurTime() and LocalPlayer():Alive() and TraceLine.Entity == self then
		if TraceLine.Entity == self and not (HitPosition.x < 5 and HitPosition.x >= -10.5 and HitPosition.y < -8 and HitPosition.z <= 75 and HitPosition.z >= 58) then return end
		next_use = CurTime() + 0.5
		net.Start("PrintRRack")
			net.WriteUInt((resuming_printing and 2) or (buying_power and 1) or 0, 8)
			net.WriteEntity(self)
		net.SendToServer()
	end
end

local function CreatePrintersPage(fr, pnl, rack, rack_printers, isHacked)
	local scroll = vgui.Create("dank_ui.scroll", pnl)
	scroll:SetSize(pnl:GetWide(), pnl:GetTall())
	local printers = rack_printers -- Table to hold printer instances
	local title = DankUI.CreateLabel(scroll, "Printer Management", "dank_ui.large")
	title:SetPos(scroll:GetWide() / 2 - title:GetWide() / 2, 5)

	local total_money = 0
	for i = 1, 8 do
		local printer_panel = vgui.Create("DPanel", scroll)
		printer_panel:SetSize((scroll:GetWide() / 2) * 0.8, 130)
		local margin_w = ((scroll:GetWide() / 2) - printer_panel:GetWide()) / 2
		printer_panel:SetPos(i <= 4 and margin_w or (scroll:GetWide() / 2) + margin_w, scroll:GetTall() - (i <= 4 and i * 140 or (i - 4) * 140))
		local owner = IsValid(printers[i]) and printers[i]:Getowning_ent()
		owner = (IsValid(owner) and owner:Nick()) or DarkRP.getPhrase("unknown")
		local printer_number = DankUI.CreateLabel(printer_panel, "Printer﹟" .. i .. (IsValid(printers[i]) and (" - " .. owner) or " - N/A"), "dank_ui.20")
		printer_number:SetPos(printer_panel:GetWide() / 2 - printer_number:GetWide() / 2, 0)
		if not IsValid(printers[i]) then continue end

		local printer_remove = vgui.Create("DButton", printer_panel)
		printer_remove:SetSize(120, 20)
		printer_remove:SetPos(10, 10)
		printer_remove:SetText("Remove")
		printer_remove.DoClick = function ()
			if next_command and next_command > CurTime() then return end
			next_command = CurTime() + 0.5

			net.Start("PrintRRack")
				net.WriteUInt(3, 8) -- Remove action
				net.WriteEntity(rack)
				net.WriteEntity(printers[i])
				net.SendToServer()
			fr:Close()
		end

		local printer_charge = DankUI.CreateLabel(printer_panel, "Remaining Power: " .. printers[i]:GetPower(), "dank_ui.small")
		printer_charge:SetPos(10, 50)
		if printers[i]:GetPower() == 0 then
			printer_charge:SetText(printer_charge:GetText() .. " (OFFLINE)")
			printer_charge:SetColor(red)
			printer_charge:SizeToContents()
			local resume_btn = vgui.Create("DButton", printer_panel)
			resume_btn:SetSize(80, 20)
			resume_btn:SetPos(printer_charge:GetWide() + 15, printer_charge.y)
			resume_btn:SetText("Resume")
			resume_btn.DoClick = function ()
				if next_command and next_command > CurTime() then return end
				next_command = CurTime() + 0.5

				net.Start("PrintRRack.Resume")
					net.WriteEntity(rack)
					net.WriteEntity(printers[i])
				net.SendToServer()
				timer.Simple(0.25, function()
					if printers[i]:GetPower() == 0 then return end
					printer_charge:SetText("Remaining Power: " .. printers[i]:GetPower())
					printer_charge:SetColor(white)
					printer_charge:SizeToContents()
					resume_btn:Remove()
				end)
				-- fr:Close()
			end
		end

		local moneyperhour = 0
		local amountperprint = printers[i]:GetMoneyCount()
		if printers[i]:GetHourBonus() > 0 then 
			amountperprint = amountperprint + (printers[i]:GetHourBonus() * amountperprint)
		end
		if printers[i]:StoredMoneyBonus() > 0 then
			amountperprint = amountperprint + (printers[i]:StoredMoneyBonus() * amountperprint)
		end

		moneyperhour = math.Round(amountperprint * (60 * 60 / printers[i]:GetRate()), 0)

		local printer_money = DankUI.CreateLabel(printer_panel, "Money in Printer: " .. DarkRP.formatMoney(printers[i]:GetStoredMoney()), "dank_ui.small")
		printer_money:SetPos(10, 75)
		local printer_rate = DankUI.CreateLabel(printer_panel, "Current Rate: " .. DarkRP.formatMoney(moneyperhour) .. " / hour", "dank_ui.small")
		printer_rate:SetPos(10, 100)
		local plugin_i = 1
		for k, v in pairs(printers[i].Plugins) do
			local plugin_btn = vgui.Create("DButton", printer_panel)
			plugin_btn:SetSize(60, 30)
			plugin_btn:SetPos(printer_panel:GetWide() - ((plugin_i < 3 and 2 or 1) * (plugin_btn:GetWide() + 5)), plugin_i % 2 == 0 and 58 or 93)
			plugin_btn:SetText(k)
			plugin_btn.Style = function(self, w, h, col, t) draw.Gradient(self, scroll, w - 2, h - 2, v.color, -0.5, printers[i].dt[k] and "top" or nil, v.color, 1, 1) end
			plugin_btn.DoClick = function()
				if next_command and next_command > CurTime() then return end
				next_command = CurTime() + 0.5

				net.Start("PrintRR")
					net.WriteBit(1)
					net.WriteEntity(printers[i])
					net.WriteUInt(v.index, 2)
				net.SendToServer()
			end

			plugin_i = plugin_i + 1
		end

		local withdraw_btn = vgui.Create("DButton", printer_panel)
		withdraw_btn:SetSize(125, 45)
		withdraw_btn:SetPos(printer_panel:GetWide() - withdraw_btn:GetWide() - 5, 8)
		withdraw_btn:SetText(IsValid(printers[i]:Getowning_ent()) and !isHacked and "Pay Player" or "Withdraw")
		withdraw_btn.DoClick = function()
			if next_command and next_command > CurTime() then return end
			next_command = CurTime() + 0.5

			net.Start("PrintRR")
				net.WriteBit(0)
				net.WriteEntity(printers[i])
			net.SendToServer()
			timer.Simple(0.25, function()
				if printers[i]:GetStoredMoney() > 0 then return end
				printer_money:SetText("Money in Printer: " .. DarkRP.formatMoney(printers[i]:GetStoredMoney()))
				printer_money:SizeToContents()
			end)
			-- fr:Close()
		end

		total_money = total_money + printers[i]:GetStoredMoney()
	end

	local money_pool = DankUI.CreateLabel(scroll, "Money Pool: " .. DarkRP.formatMoney(total_money), "dank_ui.medium")
	money_pool:SetPos(scroll:GetWide() / 2 - money_pool:GetWide() / 2, title:GetTall() + 10)
	local banker_pot = DankUI.CreateLabel(scroll, "Banker Pot: " .. DarkRP.formatMoney(rack:GetBankerMoney()), "dank_ui.medium")
	banker_pot:SetPos(scroll:GetWide() / 2 - banker_pot:GetWide() / 2, money_pool.y + 40)

	local banker_withdraw_btn = vgui.Create("DButton", scroll)
	banker_withdraw_btn:SetSize(100, 30)
	banker_withdraw_btn:SetPos(banker_pot.x + banker_pot:GetWide() + 10, banker_pot.y)
	banker_withdraw_btn:SetText(isHacked and "Steal Pot" or "Withdraw")

	banker_withdraw_btn.DoClick = function ()
		if next_command and next_command > CurTime() then return end
		next_command = CurTime() + 0.75

		net.Start("PrintRRack.WithdrawBankerPot")
			net.WriteEntity(rack)
		net.SendToServer()
		timer.Simple(0.25, function()
			banker_pot:SetText("Banker Pot: " .. DarkRP.formatMoney(rack:GetBankerMoney()))
			banker_pot:SizeToContents()
			banker_withdraw_btn:SetPos(banker_pot.x + banker_pot:GetWide() + 10, banker_pot.y)
		end)
	end

	local rack_health = DankUI.CreateLabel(scroll, "Rack Health: " .. rack:Health() .. "/" .. rack.RackMaxHealth, "dank_ui.medium")
	rack_health:SetPos(scroll:GetWide() / 2 - rack_health:GetWide() / 2, banker_pot.y + 40)

	if rack:Getowning_ent() ~= LocalPlayer() then return end

	local repair_button = vgui.Create("DButton", scroll)
	repair_button:SetSize(180, 30)
	repair_button:SetPos(rack_health.x + rack_health:GetWide() + 10, rack_health.y)
	repair_button:SetText("Repair (" .. DarkRP.formatMoney(rack.RepairCost) .. ")")

	repair_button.DoClick = function ()
		if next_command and next_command > CurTime() then return end
		next_command = CurTime() + 0.75

		net.Start("PrintRRack.Repair")
			net.WriteEntity(rack)
		net.SendToServer()
		timer.Simple(0.25, function()
			if !IsValid(rack) or !IsValid(rack_health) then return end
			rack_health:SetText("Rack Health: " .. rack:Health() .. "/" .. rack.RackMaxHealth)
			rack_health:SizeToContents()
			repair_button:SetPos(rack_health.x + rack_health:GetWide() + 10, rack_health.y)
		end)
	end
end

local function CreateUpgradesPage(fr, pnl, rack)
	local scroll = vgui.Create("dank_ui.scroll", pnl)
	scroll:SetSize(pnl:GetWide(), pnl:GetTall())
	local title = DankUI.CreateLabel(scroll, "Upgrades", "dank_ui.large")
	title:SetPos(scroll:GetWide() / 2 - title:GetWide() / 2, 5)

	local scroll2 = vgui.Create("dank_ui.scroll", pnl)
	scroll2:SetSize(scroll:GetWide() * 0.9, scroll:GetTall() - title:GetTall() - 10 - 30)
	scroll2:SetPos((scroll:GetWide() - scroll2:GetWide()) / 2, title.y + title:GetTall() + 10)

	for k, v in pairs(rack.Upgrades) do
		local upgrade_panel = vgui.Create("DPanel", scroll2)
		local upgrade_title = DankUI.CreateLabel(upgrade_panel, v.name .. " Upgrade", "dank_ui.20")
		upgrade_title:SetPos(10, 5)

		local current_level = rack.dt[k]
		local upgrade_level = DankUI.CreateLabel(upgrade_panel, "Current Level: " .. current_level .. "/" .. v.levels, "dank_ui.small")
		upgrade_level:SetPos(upgrade_title.x + upgrade_title:GetWide() + 10, upgrade_title.y + 6)
		upgrade_level:SetColor(Color(9, 246, 246, 70))

		local upgrade_cost = DankUI.CreateLabel(upgrade_panel, "Cost: " .. DarkRP.formatMoney(v.cost * (current_level >= v.levels and current_level or current_level + 1)), "dank_ui.small")
		upgrade_cost:SetPos(upgrade_level.x + upgrade_level:GetWide() + 10, upgrade_level.y)
		upgrade_cost:SetColor(Color(59, 255, 20, 100))

		local upgrade_desc = DankUI.CreateLabel(upgrade_panel, v.desc, "dank_ui.small")
		upgrade_desc:SetPos(10, upgrade_title.y + upgrade_title:GetTall() + 15)
		upgrade_desc:SetWidth(200)
		upgrade_desc:SetSize(upgrade_desc:GetTextSize())
		upgrade_desc:SetWrap(true)

		upgrade_panel:SetSize(scroll2:GetWide(), upgrade_desc.y + upgrade_desc:GetTall() + 20)

		local upgrade_btn = vgui.Create("DButton", upgrade_panel)
		upgrade_btn:SetSize(100, upgrade_panel:GetTall() - 20)
		upgrade_btn:SetPos(upgrade_panel:GetWide() - upgrade_btn:GetWide() - 10, upgrade_panel:GetTall() - upgrade_btn:GetTall() - 10)
		upgrade_btn:SetText("Upgrade")
		if current_level >= v.levels then
			upgrade_btn:SetText("Maxed")
			upgrade_btn:SetDisabled(true)
		end
		upgrade_btn.DoClick = function ()
			if next_command and next_command > CurTime() then return end
			next_command = CurTime() + 0.75

			net.Start("PrintRRack.Upgrade")
				net.WriteEntity(rack)
				net.WriteInt(v.index, 8)
			net.SendToServer()
			current_level = current_level + 1
			upgrade_level:SetText("Current Level: " .. (current_level) .. "/" .. v.levels)
			upgrade_cost:SetText("Cost: " .. DarkRP.formatMoney(v.cost * (current_level >= v.levels and current_level or current_level + 1)))
			upgrade_cost:SizeToContents()
			upgrade_cost:SetWide(upgrade_cost:GetWide() + 1)
			if current_level >= v.levels then
				upgrade_btn:SetText("Maxed")
				upgrade_btn:SetDisabled(true)
				upgrade_btn:SetColor(Color(73, 73, 73))
			end
			-- fr:Close()
		end
		scroll2:AddItem(upgrade_panel)
	end
end

local function CreateConfigurationPage(fr, pnl, rack)
	local scroll = vgui.Create("dank_ui.scroll", pnl)
	scroll:SetSize(pnl:GetWide(), pnl:GetTall())
	local title = DankUI.CreateLabel(scroll, "Rack Configuration", "dank_ui.large")
	title:SetPos(scroll:GetWide() / 2 - title:GetWide() / 2, 5)

	local configuration_desc = DankUI.CreateLabel(scroll, "Set the interest level that will apply to printers in this rack.\nThis will automatically transfer into the Banker Pot everytime a printer prints money.", "dank_ui.medium")
	configuration_desc:SetPos((scroll:GetWide() / 2) - configuration_desc:GetWide() / 2, 80)

	local slider = vgui.Create("DNumSlider", scroll)
	slider:SetSize(scroll:GetWide() * 0.2, 50)
	slider:SetText("Interest Rate: ")
	slider:SetMinMax(0, 25)
	slider:SetValue(rack:GetBankerRate())
	slider:SetDecimals(0)

	local update_interest_btn = vgui.Create("DButton", scroll)
	update_interest_btn:SetSize(150, 50)
	update_interest_btn:SetPos(scroll:GetWide() / 2 - update_interest_btn:GetWide() - 10, scroll:GetTall() / 2 - update_interest_btn:GetTall())
	update_interest_btn:SetText("Update Interest")
	
	slider:SetPos(scroll:GetWide() / 2 - slider:GetWide() / 2, update_interest_btn.y - 50)
	
	update_interest_btn.DoClick = function ()
		if next_command and next_command > CurTime() then return end
		next_command = CurTime() + 0.75

		local value = slider:GetValue()
		if !value then Notify("Please enter a valid number.") return end
		local money = tonumber(value)
		if !money then Notify("Please enter a valid number.") return end
		net.Start("PrintRRack.SetBankerRate")
			net.WriteEntity(rack)
			net.WriteUInt(slider:GetValue(), 5)
		net.SendToServer()
	end
	
	local toggle_lock_btn = vgui.Create("DButton", scroll)
	toggle_lock_btn:SetSize(150, 50)
	toggle_lock_btn:SetPos(scroll:GetWide() / 2 + 10 , scroll:GetTall() / 2 - toggle_lock_btn:GetTall())
	toggle_lock_btn:SetText(rack:GetLocked() and "Unlock Rack" or "Lock Rack")
	print()
	toggle_lock_btn:SetEnabled(rack:GetUpgradeSecurityLevel() >= 1 and rack:Getowning_ent() == LocalPlayer() and true or false)

	toggle_lock_btn.DoClick = function ()
		if next_command and next_command > CurTime() then return end
		next_command = CurTime() + 0.75

		net.Start("PrintRRack.Lock")
			net.WriteEntity(rack)
		net.SendToServer()
		timer.Simple(0.25, function()
			toggle_lock_btn:SetText(rack:GetLocked() and "Unlock Rack" or "Lock Rack")
		end)
	end
end

net.Receive("PrintRRack.Menu", function()
	local rack = net.ReadEntity()
	local num_printers = net.ReadUInt(8)
	rack_printers = {}
	for i = 1, num_printers do
		local printer = net.ReadEntity() -- TODO: Can I use :GetChildren() instead?
		if IsValid(printer) then table.insert(rack_printers, printer) end
	end

	local isRemotingIn = net.ReadUInt(1) == 1
	local isHacked = net.ReadUInt(1) == 1

	if not IsValid(rack) or rack:GetClass() ~= "printr_rack" then return end
	if rack:GetPos():DistToSqr(LocalPlayer():GetPos()) > 2500 and !isRemotingIn then return end
	if LocalPlayer():GetEyeTrace().Entity ~= rack and !isRemotingIn then return end
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.8, ScrH() * 0.8)
	fr:SetTitle("Printer Rack")
	fr:Center()
	local sidemenu = vgui.Create("dank_ui.menu", fr)
	sidemenu:SetSize(fr:GetWide(), fr:GetTall() - 30)
	sidemenu:SetPos(0, 30)
	sidemenu:SetLastPage("Printers")

	local printers_page = vgui.Create("DPanel", sidemenu)
	sidemenu:AddPage("Printers", printers_page)
	CreatePrintersPage(fr, printers_page, rack, rack_printers, isHacked)
	
	if !isHacked then
		local upgrades_page = vgui.Create("DPanel", sidemenu)
		sidemenu:AddPage("Upgrades", upgrades_page)
		CreateUpgradesPage(fr, upgrades_page, rack)
		
		local configuration_page = vgui.Create("DPanel", sidemenu)
		sidemenu:AddPage("Configuration", configuration_page)
		CreateConfigurationPage(fr, configuration_page, rack)
	end
end)

net.Receive("PrintRRack.MenuRemote", function()
	local num_racks = net.ReadUInt(5)
	local racks = {}
	for i = 1, num_racks do
		local rack = net.ReadEntity()
		if IsValid(rack) then table.insert(racks, rack) end
	end
	
	local main = vgui.Create("dank_ui.frame")
    main:SetSize(ScrW() * .2, ScrH() * .4)
    main:MakePopup()
    main:Center()
    main:SetTitle("Bank Remote Management")

	local racksScroll = vgui.Create("dank_ui.scroll", main)
	racksScroll:SetPos(0, 30)
	racksScroll:SetSize(main:GetWide() - 0, main:GetTall() - 30)

	for k,rack in pairs(racks) do

        local rackFrame = vgui.Create("DPanel", racksScroll)
        rackFrame:SetSize(racksScroll:GetWide() - 20, 50)
		local rack_printers = rack:GetChildren()
        function rackFrame:Paint(w,h)
            surface.SetDrawColor(Color(51,51,51))
            surface.DrawRect(0,2.5,w,h-2.5)

            draw.SimpleText("Printer Rack " .. k, "cg.font.24", 10,15, white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Printers: " .. #rack_printers, "cg.font.14", 10,38, Color(255,255,255,122), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Power: " .. rack:GetPower() .. "/" .. rack:GetMaxPower(), "cg.font.14", 70,38, cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Health: " .. rack:Health() .. "/" .. rack.RackMaxHealth, "cg.font.14", 175,38, red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local enterButton = vgui.Create("DButton", rackFrame)
        enterButton:SetText("Enter Rack")
        enterButton:SetFont("dank_ui.small")
        enterButton:SetColor(Color(255,255,255))
        enterButton:SetSize(90, 30)
        enterButton:SetPos(rackFrame:GetWide() - 80, 10)
        function enterButton:Paint(w,h)
            surface.SetDrawColor(Color(255,200,0,100))
            surface.DrawRect(0,0,w,h)
        end

		local enter_time = CurTime() + 0.75
        function enterButton:DoClick()
			if enter_time >= CurTime() then return end
            net.Start("PrintRRack")
				net.WriteUInt(0, 8)
				net.WriteEntity(rack)
			net.SendToServer()
			main:Close()
        end

        racksScroll:AddItem(rackFrame)
    end
end)

net.Receive("_Notify_Bank", function()
	Notify(net.ReadString())
end)
