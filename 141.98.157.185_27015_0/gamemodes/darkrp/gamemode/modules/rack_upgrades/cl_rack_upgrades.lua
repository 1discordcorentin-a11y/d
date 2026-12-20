-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/rack_upgrades/cl_rack_upgrades.lua
local disabledText = Color(120, 120, 120, 180)
local menu

local function paintRow(_, w, h)
	draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
end

local function setEnabled(button, enabled)
	button:SetEnabled(enabled)
	if not enabled then
		button:SetTextColor(disabledText)
	end
end

local function sendBuy(ent, index)
	net.Start("RackUpgrades.Buy")
		net.WriteEntity(ent)
		net.WriteUInt(index, 4)
	net.SendToServer()
end

local function shownCost(upgrade, level)
	return RackUpgrades.Cost(upgrade, level >= upgrade.levels and level - 1 or level)
end

local function addRow(list, ent, index, upgrade)
	local row = vgui.Create("DPanel", list)
	row:SetSize(list:GetWide(), 70)
	row.Paint = paintRow
	local title = DankUI.CreateLabel(row, upgrade.name, "dank_ui.20")
	title:SetPos(10, 5)
	local level = DankUI.CreateLabel(row, "", "dank_ui.small")
	level:SetTextColor(DankUI.CloudBlue)
	local cost = DankUI.CreateLabel(row, "", "dank_ui.small")
	cost:SetTextColor(DankUI.CloudBlue)
	local desc = DankUI.CreateLabel(row, upgrade.desc, "dank_ui.small")
	desc:SetPos(10, 40)
	local buy = vgui.Create("DButton", row)
	buy:SetSize(100, 30)
	buy:SetPos(row:GetWide() - 110, 20)
	buy.DoClick = function()
		sendBuy(ent, index)
	end
	row.Think = function()
		if not IsValid(ent) then return end
		local current = RackUpgrades.Level(ent, upgrade.key)
		local maxed = current >= upgrade.levels
		level:SetText("Current Level: " .. current .. "/" .. upgrade.levels)
		level:SizeToContents()
		level:SetPos(20 + title:GetWide(), 11)
		cost:SetText("Cost: " .. DarkRP.formatMoney(shownCost(upgrade, current)))
		cost:SizeToContents()
		cost:SetPos(30 + title:GetWide() + level:GetWide(), 11)
		buy:SetText(maxed and "Maxed" or "Upgrade")
		setEnabled(buy, not maxed and LocalPlayer():canAfford(RackUpgrades.Cost(upgrade, current)))
	end
	list:AddItem(row)
end

function RackUpgrades.OpenMenu(ent)
	local rack = RackUpgrades.Racks[ent:GetClass()]
	if not rack then return end
	if IsValid(menu) then
		menu:Remove()
	end
	local frame = vgui.Create("dank_ui.frame")
	menu = frame
	frame:SetSize(640, 50 + #rack.upgrades * 76)
	frame:Center()
	frame:SetTitle("Upgrades")
	local frameThink = frame.Think
	frame.Think = function(self)
		if frameThink then
			frameThink(self)
		end
		if not IsValid(ent) or LocalPlayer():GetPos():DistToSqr(ent:GetPos()) > RackUpgrades.UseRange ^ 2 then
			self:Close()
		end
	end
	local list = vgui.Create("dank_ui.scroll", frame)
	list:SetPos(10, 37)
	list:SetSize(frame:GetWide() - 20, frame:GetTall() - 47)
	list:SetSpacing(3)
	for index, upgrade in ipairs(rack.upgrades) do
		addRow(list, ent, index, upgrade)
	end
end

