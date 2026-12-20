-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/cl_net.lua
function net.ReadInventoryItem()
	return {amount=net.ReadUInt(16), entity=net.ReadString(), class=net.ReadString(), model=net.ReadString()}
end

function net.ReadInventory()
	local count = net.ReadUInt(5)
	local items = {}
	for i=1, count do
		local slot = net.ReadUInt(6)
		local item_data = net.ReadInventoryItem()
		local base_item = Inventory.GetItem(item_data.entity)
		if !base_item then
			base_item = Inventory.GetItemByClass(item_data.class)
		end
		if !base_item then continue end
		local item = table.Copy(base_item)
		item:ParseData(item_data)
		items[slot] = item 
	end
	return items
end
