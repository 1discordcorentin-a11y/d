-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/cl_admin.lua
local itemW, itemH = 60, 60
local perRow = 5

net.Receive("Inventory.Admin", function()
	Inventory.BankMenu(LocalPlayer(), net.ReadInventory(), net.ReadInventory(), true)
end)
