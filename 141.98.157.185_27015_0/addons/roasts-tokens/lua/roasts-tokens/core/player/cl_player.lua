-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/player/cl_player.lua
local ownedItems = {}
local tokens = 0
local PLAYER = FindMetaTable("Player")
Tokens.LastReward = CurTime()

local cache_history = {}

local function UpdateHistory()
	table.insert(cache_history, table.Copy(ownedItems))
	if #cache_history >= 10 then
		table.remove(cache_history, 1)
	end
end

local function RewindHistory()
	ownedItems = cache_history[#cache_history]
	table.remove(cache_history, #cache_history)
	hook.Call("Tokens.ItemsChanged", GAMEMODE)
end
net.Receive("Tokens.RewindHistory", RewindHistory)

function PLAYER:OwnsItem(itemid)
	return ownedItems[itemid]
end

function PLAYER:GetTokens()
	return tokens
end

function PLAYER:RemoveItem(itemid)
	UpdateHistory()

	if ownedItems[itemid] <= 1 then
		ownedItems[itemid] = nil
	else
		ownedItems[itemid] = ownedItems[itemid] - 1
	end
end

function PLAYER:AddItem(itemid)
	UpdateHistory()

	if ownedItems[itemid] then
		ownedItems[itemid] = ownedItems[itemid] + 1
	else
		ownedItems[itemid] = 1
	end

	if IsValid(Tokens.Menu.Inventory) then
		Tokens.Menu.Inventory:ResetItems(LocalPlayer():GetOwnedItems())
		Tokens.Menu.Inventory:SetPos(0, 0)
	end
end

function PLAYER:GetItemAmount(item_id)
	return ownedItems[item_id] or 0
end

function PLAYER:GetOwnedItems()
	local items = {}
	for _, item in pairs(Tokens.CFG.AllItems) do
		if LocalPlayer():OwnsItem(item:GetID()) then
			table.insert(items, item)
		end
	end
	return items
end

net.Receive("Tokens.TimeReward", function()
	Tokens.LastReward = CurTime()
	if Tokens and IsValid(Tokens.Frame) then
		Tokens.Frame.UpdateTitle()
	end
end)

net.Receive("TokenAmount", function()
	local newAmount = net.ReadUInt(Tokens.CFG.BitCount)
	local difference = newAmount - tokens
	tokens = newAmount
	if Tokens and IsValid(Tokens.Frame) then
		Tokens.Frame.UpdateTitle()
	end
	Tokens.Notify(difference .. " tokens")
end)

net.Receive("Tokens.RemoveItem", function()
	local itemid = net.ReadString()
	if ownedItems[itemid] <= 1 then
		ownedItems[itemid] = nil
	else
		ownedItems[itemid] = ownedItems[itemid] - 1
	end

	hook.Call("Tokens.ItemsChanged", GAMEMODE, item)
end)

net.Receive("Tokens.AddItem", function()
	local itemid = net.ReadString()
	if ownedItems[itemid] then
		ownedItems[itemid] = ownedItems[itemid] + 1
	else
		ownedItems[itemid] = 1
	end

	hook.Call("Tokens.ItemsChanged", GAMEMODE, item)
end)

net.Receive("TokenItems", function()
	local total = net.ReadUInt(8)
	for i = 1, total do
		local item_id, amount = Tokens.ReadItem()
		ownedItems[item_id] = amount
	end
end)

