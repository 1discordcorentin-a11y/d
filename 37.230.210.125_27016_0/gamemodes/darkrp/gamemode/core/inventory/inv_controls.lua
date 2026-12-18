-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/inv_controls.lua
function rp.inv.Add(ID, Title, SubTitle, Model, Class, Count)

	if rp.inv.Data[ID] then 
		rp.inv.Data[ID].Count = rp.inv.Data[ID].Count + Count 
	else
		rp.inv.Data[ID] = {
			Title = Title,
			SubTitle = SubTitle,
			Model = Model,
			Class = Class,
			Count = Count,
		}
	end 
	
end

function rp.inv.Remove(ID,Count)
	if (!ID) then return; end

	if isnumber(ID) then
		if rp.inv.Data[ID] and rp.inv.Data[ID].Count and rp.inv.Data[ID].Count > Count then 
			rp.inv.Data[ID].Count = rp.inv.Data[ID].Count - Count
		else
			rp.inv.Data[ID] = nil
		end 
		--[[
		for k, v in pairs(rp.inv.Data) do
			if (v.ID == ID) then
				if v.Count and v.Count > 1 then 
					rp.inv.Data[k].Count = rp.inv.Data[k].Count - 1
				else
					table.remove(rp.inv.Data, k);
				end 
				return;
			end
		end]]
	end
end

function rp.inv.EnableMenu(pl, contents)
	if (rp.inv.UI and rp.inv.UI:IsValid()) then return; end
	
	rp.inv.UI = vgui.Create("Pocket");
	
	if (contents) then
		rp.inv.UI:InitInspect(pl, contents)
	else
		rp.inv.UI:InitLocal()
	end
end

function rp.inv.DisableMenu()
  if (!rp.inv.UI or !rp.inv.UI:IsValid()) then return; end
	rp.inv.UI:Close();
end

net.Receive("Pocket.Load", function()
	local contents = net.ReadTable();
	rp.inv.Data = {}

	for k, v in pairs(contents) do
		local v = table.Inherit(v,ITEMS[v.Class])
		local item = v
			
		rp.inv.Add(k, item:GetName(), item:GetDescription(), item:GetWorldModel( ), v.Class, v.Count)	
	end
end);

net.Receive("Pocket.AddItem", function()
	local ID = net.ReadUInt( 32 )
	local tab = net.ReadTable()
	local item = table.Inherit(tab,ITEMS[tab.Class])
	rp.inv.Add(ID, item:GetName(), item:GetDescription(), item:GetWorldModel( ), tab.Class, tab.Count)
	rp.inv.DisableMenu()
end);

net.Receive("Pocket.RemoveItem", function()
	rp.inv.Remove(net.ReadUInt(32),net.ReadUInt(32))
	rp.inv.DisableMenu()
end)

net.Receive("Pocket.Inspect", function()
	local pl = net.ReadEntity()
	local contents = net.ReadTable()
	
	for k, v in pairs(contents) do
		v.ID = k

		if (v.contents and v.contents != 0) then
			v.Title = rp.shipments[v.contents].name
			v.SubTitle = 'Кол-во: ' .. v.count
		elseif (v.contents and v.contents == 0) then
			v.Title = 'Пустая коробка'
			v.SubTitle = 'Кол-во: 0'
		else
			v.Title = rp.inv.Wl[v.Class]	
			for n, b in pairs(rp.shipments) do
				if (b.entity == v.Class) then
					v.Title = b.name
				end
			end
			v.SubTitle = ''
		end
	end
	
	rp.inv.EnableMenu(pl, contents)
end)
