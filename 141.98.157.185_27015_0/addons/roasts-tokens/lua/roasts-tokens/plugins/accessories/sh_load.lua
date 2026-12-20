-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/sh_load.lua
Tokens.Accessories = Tokens.Accessories or {}

nw.Register "hat"
	:Write(net.WriteUInt, 8)
	:Read(net.ReadUInt, 8)
	:SetPlayer()

nw.Register "mask"
	:Write(net.WriteUInt, 7)
	:Read(net.ReadUInt, 7)
	:SetPlayer()

function Tokens.Accessories.IncludeItemFiles(directory)
	local files, folders = file.Find("roasts-tokens/plugins/accessories/items/"..directory.."/*", "LUA")
	for k, v in ipairs(files) do
		if v == "init.lua" then continue end
		Tokens.IncludeSH(v)
	end
end

Tokens.IncludeSV("player/sv_player.lua")
Tokens.IncludeSV("sv_model_preview.lua")
Tokens.IncludeCL("player/cl_player.lua")
Tokens.IncludeSH("sh_cfg.lua")

local function ParseItem(tbl)
	tbl.onSell = function(ply) ply:UnequipAccessory(tbl.slot) end
	if tbl.caseItem then
		tbl.hidden = true
		tbl.canSell = false
		tbl.noSale = true
	end
	if tbl.limited then
		tbl.hidden = true
		tbl.noSale = true
	end
	return Tokens.CFG.CreateItem(tbl)
end

local function CreateAccessory(id, tbl)
	tbl.id = id
	local ITEM = ParseItem(tbl)
	ITEM.IsAccessory = true
	function ITEM:GetSlot()
		return tbl.slot
	end
	return ITEM
end
Tokens.Accessories.Create = CreateAccessory

Tokens.Accessories.Items = {}

local function GetAllAccessories()
	local allAccessories = {}
	table.Merge(allAccessories, Tokens.Accessories.Hats)
	table.Merge(allAccessories, Tokens.Accessories.Masks)
	return allAccessories
end

Tokens.Accessories.Invalid = {}

local function AddAllItems()
	for id, accessory in pairs(GetAllAccessories()) do
		local item = CreateAccessory(id, accessory)
		util.PrecacheModel(item.Model) 
		if CLIENT && !util.IsValidModel(item.Model) then
			Tokens.Accessories.Invalid[item.Model] = true
		end
		table.insert(Tokens.Accessories.Items, item)
		Tokens.CFG.AddItem(item)
	end
end

local function Load()
	Tokens.Accessories.Load()
	AddAllItems()
end
Load()

Tokens.IncludeSH("sh_mappings.lua")
Tokens.IncludeSV("sv_data.lua")
Tokens.IncludeSV("sv_accessories.lua")
Tokens.IncludeCL("cl_accessories.lua")
Tokens.IncludeCL("cl_helpers.lua")
Tokens.IncludeCL("cl_loadout.lua")
Tokens.IncludeCL("cl_adjustments.lua")

Tokens.IncludeCL("sh_adjustments.lua")
