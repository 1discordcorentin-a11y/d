-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/sh_cfg.lua
Inventory = Inventory or {}
Loot = Loot || {COMMON=1, UNCOMMON=2, RARE=3, EPIC=4, LEGENDARY=5}

local string_to_id = {
	["error"] = 0,
	["common"] = 1,
	["uncommon"] = 2,
	["rare"] = 3,
	["epic"] = 4,
	["legendary"] = 5,
}
Loot.StringToID = string_to_id

Loot.IDToString = {
	[0] = "Error",
	[1] = "Common",
	[2] = "Uncommon",
	[3] = "Rare",
	[4] = "Epic",
	[5] = "Legendary",
}

Loot.Table = {
	[Loot.COMMON] = {
		{entity="junk"}
	},
	[Loot.UNCOMMON] = {
		{entity="spawned_weapon", class="m9k_m92beretta"}
	},
	[Loot.RARE] = {
		{entity="eml_meth"}
	},
	[Loot.EPIC] = {
		{entity="weed"},
		{entity="spawned_weapon", class="m9k_nitro"},
		{entity="cocaine_pack"}
	},
}

Loot.EmptyTable = {
	[Loot.COMMON] = {},
	[Loot.UNCOMMON] = {},
	[Loot.RARE] = {},
	[Loot.EPIC] = {},
	[Loot.LEGENDARY] = {},
}

local groupInvSize = {
    ["user"] = 10,
    ["vip"] = 15,
    ["mod"] = 20,
    ["admin"] = 20,
    ["admin+"] = 20,
    ["headadmin"] = 20,
    ["manager"] = 20,
    ["nino"] = 20,
    ["owner"] = 20,
    ["superadmin"] = 20,
    ["ultimatevip"] = 20
}

-- Extra slots are granted in row-sized chunks so the 5-column grid in cl_inventory.lua
-- stays aligned (limit must remain a multiple of perRow=5).
Inventory.ExtraSlotsPerRow = 5

local function playerHasToken(ply, id)
    if not IsValid(ply) then return false end
    if SERVER then
        return ply.HasItem and ply:HasItem(id) or false
    end
    return (ply.OwnsItem and ply:OwnsItem(id)) and true or false
end

local function baseLimit(ply)
    return groupInvSize[ply:GetUserGroup()] or 10
end

function Inventory.GetLimit(ply)
    local limit = baseLimit(ply)
    if playerHasToken(ply, "extra_inv_slots") then
        limit = limit + Inventory.ExtraSlotsPerRow
    end
    return limit
end

function Inventory.GetBankLimit(ply)
    local limit = baseLimit(ply)
    if playerHasToken(ply, "extra_bank_slots") then
        limit = limit + Inventory.ExtraSlotsPerRow
    end
    return limit
end

Inventory.TokenRarityToID = {
	["blue"] = Loot.COMMON,
	["purple"] = Loot.UNCOMMON,
	["pink"] = Loot.RARE,
	["red"] = Loot.EPIC,
	["yellow"] = Loot.LEGENDARY
}

Inventory.RarityColors = {
	[Loot.LEGENDARY] = Color(255, 223, 0, 100),
    [Loot.EPIC] = Color(255, 0, 0, 100),
    [Loot.RARE] = Color(255, 20,147, 100),
    [Loot.UNCOMMON] = Color(139, 0, 139, 100),
    [0] = Color(50, 255, 50, 100),
    [Loot.COMMON] = Color(0, 100, 255, 100)
}

local ITEM = {}

ITEM.__index = ITEM

ITEM.Name = "Inventory Item Base"
ITEM.Model = "models/error.mdl"
ITEM.Stackable = false
ITEM.Amount = 1 
ITEM.MaxStack = 10 
ITEM.DropStack = false
ITEM.ShouldSave = true

function ITEM:GetClass()
	return self.Class 
end

function ITEM:GetEntity()
	return self.Entity
end

function ITEM:GetModel()
	return self.Model
end

function ITEM:GetName()
	if self.Variations && self.Variations[self.Class] then
		return self.Variations[self.Class].name
	end
	return self.Name
end

function ITEM:IsValid()
	return true
end

function ITEM:GetMaxStack(ply)
	return self.MaxStack
end

function ITEM:GetAmount()
	return self.Amount
end

function ITEM:ParseEntAmount()
	return 1
end

function ITEM:DecreaseAmount()
	self.Amount = self.Amount - 1
end 

function ITEM:Spawn()
	print("SPAWN: NOT IMPLEMENTED")
end

function ITEM:Use()
	print("Use: NOT IMPLEMENTED")
end

function ITEM:Save()
	print("SAVE DATA: NOT IMPLEMENTED")
end

function ITEM:SaveEnt()
	print("SAVE ENT: NOT IMPLEMENTED")
end 

function ITEM:GetRarity()
	if self.Variations && self.Variations[self.Class] then
		return self.Variations[self.Class].rarity
	end
	return self.Rarity or Loot.COMMON
end

function ITEM:ParseData(data) 
    self.Data = data
    if data.amount then
        self.Amount = data.amount
    end
	if data.entity and data.entity != "" then
		self.Entity = data.entity
	end
	if data.class then
		self.Class = data.class 
	end
	if self.Variations && self.Variations[data.class] then
		self.Model = self.Variations[data.class].model
		self.Name = self.Variations[data.class].name
		self.Rarity = self.Variations[data.class].rarity
	elseif data.model then
		self.Model = data.model
	end
	if Inventory.Rarities[data.class] then
		self.Rarity = string_to_id[Inventory.Rarities[data.class]]
	end
end 
function ITEM:LoadData()
	print("LOAD DATA: NOT IMPLEMENTED") 
end

function Inventory.Wrap(tbl)
	return setmetatable(tbl, ITEM)
end 
