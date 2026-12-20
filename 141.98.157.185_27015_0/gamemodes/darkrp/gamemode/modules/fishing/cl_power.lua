-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/fishing/cl_power.lua
local generatorFrame
local playerInvFrame

local function closeGeneratorMenus()
	if IsValid(generatorFrame) then
		generatorFrame:Remove()
		generatorFrame = nil
	end
	if IsValid(playerInvFrame) then
		playerInvFrame:Remove()
		playerInvFrame = nil
	end
end

local function buildFuelSlotReceiver(fuelSlot, ent)
	fuelSlot:Receiver("InventorySlot", function(_, panels, dropped)
		if not dropped or Inventory.next_move >= CurTime() then return end
		local from = panels[1]
		local item = IsValid(from) and from:GetItem()
		if not item or item.Class ~= PowerGenerator.FuelItemClass then
			Cloud.Notify("Only wood chips can be used as fuel.")
			return
		end

		Inventory.next_move = CurTime() + 1
		net.Start("PowerGenerator.Deposit")
			net.WriteEntity(ent)
			net.WriteUInt(from:GetSlot(), 6)
		net.SendToServer()
	end)

	fuelSlot:Droppable("InventorySlot")
	fuelSlot.OnMousePressed = function(slot, key)
		if key ~= MOUSE_RIGHT then return end
		local menu = DermaMenu()
		menu:AddOption("Withdraw all fuel", function()
			if Inventory.next_move >= CurTime() then return end
			Inventory.next_move = CurTime() + 1
			net.Start("PowerGenerator.Withdraw")
				net.WriteEntity(ent)
				net.WriteUInt(0, 8)
			net.SendToServer()
		end)
		menu:Open()
	end
end

local function openGeneratorMenu(ent, fuel, powered)
	closeGeneratorMenus()

	local fuelItems = {}
	if fuel > 0 then
		local chip = table.Copy(Inventory.GetItem(PowerGenerator.FuelItemClass))
		chip.Amount = fuel
		chip.MaxStack = PowerGenerator.MaxFuel
		fuelItems[1] = chip
	end

	local frameWide = 260
	local margin = 10
	local contentWide = frameWide - (margin * 2)
	local slotSize = 64
	local toggleTall = 40
	local sectionGap = 10

	local genFrame = Cloud.CreateFrame(frameWide, 200, "Power Generator")
	generatorFrame = genFrame
	genFrame._powerEnt = ent

	local status = DankUI.CreateLabel(genFrame, powered and "Status: ON" or "Status: OFF", "dank_ui.small")
	status:SetPos(margin, 36)
	status:SizeToContents()
	genFrame._statusLabel = status

	local fuelHint = "Wood chips only. Max " .. PowerGenerator.MaxFuel .. " per load."
	local contentY = 36 + status:GetTall() + sectionGap
	for _, line in ipairs(DankUI.WordWrap("dank_ui.small", fuelHint, contentWide)) do
		local fuelLabel = DankUI.CreateLabel(genFrame, line, "dank_ui.small")
		fuelLabel:SetPos(margin, contentY)
		fuelLabel:SetWide(contentWide)
		fuelLabel:SizeToContents()
		contentY = contentY + fuelLabel:GetTall() + 2
	end

	contentY = contentY + sectionGap

	local fuelLayout = vgui.Create("DIconLayout", genFrame)
	fuelLayout:SetPos(margin, contentY)
	fuelLayout:SetSize(slotSize, slotSize)
	fuelLayout:SetSpaceY(0)
	fuelLayout:SetSpaceX(0)

	local fuelSlot = fuelLayout:Add("InventorySlot")
	fuelSlot:SetSize(slotSize, slotSize)
	fuelSlot:SetSlot(1)
	fuelSlot.GeneratorEnt = ent
	if fuelItems[1] then
		fuelSlot:SetItem(fuelItems[1])
		fuelSlot:Refresh()
	end
	buildFuelSlotReceiver(fuelSlot, ent)
	genFrame._fuelSlot = fuelSlot

	contentY = contentY + slotSize + sectionGap

	local toggle = vgui.Create("DButton", genFrame)
	genFrame._toggleButton = toggle
	toggle:SetSkin("material_dark")
	toggle:SetSize(contentWide, toggleTall)
	toggle:SetPos(margin, contentY)
	toggle:SetText(powered and "Turn Off" or "Turn On")

	genFrame:SetTall(contentY + toggleTall + margin)
	genFrame:Center()

	toggle.DoClick = function()
		if Inventory.next_move >= CurTime() then return end
		Inventory.next_move = CurTime() + 0.5
		net.Start("PowerGenerator.Toggle")
			net.WriteEntity(ent)
		net.SendToServer()
	end

	genFrame.OnClose = closeGeneratorMenus

	local limit = Inventory.GetLimit(LocalPlayer())
	local rows = limit / 5
	local itemW, itemH = 60, 60
	local invWidth = (itemW * 5) + 8
	local invHeight = (rows * itemH) + 36

	playerInvFrame = Cloud.CreateFrame(invWidth, invHeight, "Inventory")
	playerInvFrame:SetPos(genFrame.x + genFrame:GetWide() + 8, genFrame.y)
	Inventory.AddItems(playerInvFrame, Inventory.Cache, false, limit, nil, itemW, itemH)
	playerInvFrame.OnClose = function()
		if IsValid(genFrame) then
			genFrame:Remove()
		end
	end
end

local function refreshGeneratorMenu(ent, fuel, powered)
	if not IsValid(generatorFrame) or generatorFrame._powerEnt ~= ent then
		openGeneratorMenu(ent, fuel, powered)
		return
	end

	if IsValid(generatorFrame._statusLabel) then
		generatorFrame._statusLabel:SetText(powered and "Status: ON" or "Status: OFF")
		generatorFrame._statusLabel:SizeToContents()
	end

	if IsValid(generatorFrame._toggleButton) then
		generatorFrame._toggleButton:SetText(powered and "Turn Off" or "Turn On")
	end

	if IsValid(generatorFrame._fuelSlot) then
		if fuel > 0 then
			local chip = table.Copy(Inventory.GetItem(PowerGenerator.FuelItemClass))
			chip.Amount = fuel
			chip.MaxStack = PowerGenerator.MaxFuel
			generatorFrame._fuelSlot:SetItem(chip)
		else
			generatorFrame._fuelSlot:SetItem(nil)
		end
		generatorFrame._fuelSlot:Refresh()
	end
end

net.Receive("PowerGenerator.Menu", function()
	local ent = net.ReadEntity()
	local fuel = net.ReadUInt(5)
	local powered = net.ReadBool()
	if not IsValid(ent) then
		closeGeneratorMenus()
		return
	end

	refreshGeneratorMenu(ent, fuel, powered)
end)

