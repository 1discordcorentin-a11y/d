-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/item_bank/cl_item_bank.lua
local gangFrame = nil
local invFrame = nil
local requestedOpen = false

function Gangs.OpenItemBank()
	requestedOpen = true
	net.Start("Gangs.ItemBank.Open")
	net.SendToServer()
end

net.Receive("Gangs.ItemBank.Sync", function()
	local items = net.ReadInventory()
	if not requestedOpen and not IsValid(gangFrame) then return end
	requestedOpen = false
	if IsValid(gangFrame) then gangFrame:Remove() end
	if IsValid(invFrame) then invFrame:Remove() end
	if IsValid(fr) then fr:Remove() end
	gangFrame, invFrame = Inventory.DuelMenu(LocalPlayer(), Inventory.Cache, items, nil, "Gang Inventory", nil, nil, nil, Gangs.Config.ItemBankSlots, Gangs.Config.ItemBankPerRow)
end)

