-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weed_rack/shared.lua
ENT.Type = "anim"

ENT.PrintName = "Weed Rack"
ENT.Author = ""
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = "models/cg/weed_rack/weed_rack.mdl"
ENT.LongRemove = true

WeedRack = WeedRack or {}
WeedRack.Slots = 6
WeedRack.MaxSize = 3
WeedRack.UseRange = 150
WeedRack.Health = 600
WeedRack.BasketLimit = 100
WeedRack.StartSlots = 2
WeedRack.BasketStep = 50

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Bool", 0, "Locked")
	self:NetworkVar("Int", WeedRack.Slots * 2, "Basket")
	for slot = 1, WeedRack.Slots do
		self:NetworkVar("Int", slot - 1, "Size" .. slot)
		self:NetworkVar("Entity", slot, "SlotOwner" .. slot)
		self:NetworkVar("Int", WeedRack.Slots + slot - 1, "Seeds" .. slot)
		self:NetworkVar("Float", slot - 1, "GrowStart" .. slot)
		self:NetworkVar("Float", WeedRack.Slots + slot - 1, "GrowEnd" .. slot)
	end
	RackUpgrades.SetupDataTables(self, "weed_rack", WeedRack.Slots * 2 + 1)
end

function ENT:UnlockedSlots()
	return WeedRack.StartSlots + RackUpgrades.Level(self, "Slots")
end

function ENT:BasketLimit()
	return WeedRack.BasketLimit + WeedRack.BasketStep * RackUpgrades.Level(self, "Basket")
end

function ENT:SlotValue(name, slot)
	return self["Get" .. name .. slot](self)
end

function ENT:SlotState(slot, now)
	if self:SlotValue("Size", slot) <= 0 then return "empty" end
	local finish = self:SlotValue("GrowEnd", slot)
	if finish <= 0 then return "pot" end
	return (now or CurTime()) >= finish and "ready" or "growing"
end

function ENT:SlotStage(slot, now)
	local state = self:SlotState(slot, now)
	if state == "ready" then return 8 end
	if state ~= "growing" then return 0 end
	local start, finish = self:SlotValue("GrowStart", slot), self:SlotValue("GrowEnd", slot)
	return 1 + math.min(6, math.floor(7 * ((now or CurTime()) - start) / math.max(finish - start, 1)))
end

function ENT:IsOwner(ply)
	return IsValid(ply) and self:Getowning_ent() == ply
end

function ENT:CanAccess(ply)
	return self:IsOwner(ply) or (IsValid(ply) and (not self:GetLocked() or RackAccess.Allowed(self, ply)))
end

function WeedRack.CanBuySupplies(ply)
	local index = Jobs.FindEntityIndex("weed_plant")
	local row = index and DarkRPEntities[index]
	return row and row.allowed and table.HasValue(row.allowed, ply:Team()) or false
end

function ENT:FormulaProblem(ply, slot)
	local size = self:SlotValue("Size", slot)
	if size >= WeedRack.MaxSize then return "That pot is already max size." end
	if not WeedRack.CanBuySupplies(ply) then return "Your job cannot buy weed supplies." end
	if size > 1 then
		local owner = self:SlotValue("SlotOwner", slot)
		local gang = IsValid(owner) and owner:GetGang()
		if not gang or gang == "" or not Gangs.Cache.HasItem(gang, "extra_pots") then
			return "Your gang needs Extra Weed Grow for a bigger pot."
		end
	end
	local _, growPrice = WeedRack.Prices(self, ply)
	if not ply:canAfford(growPrice) then return "You cannot afford that." end
end

function WeedRack.Prices(rack, ply)
	local pot = scripted_ents.Get("weed_plant")
	local seed, grow = pot.SeedPrice, pot.GrowPrice
	local discount = hook.Run("DarkRP.PriceDiscount", ply, rack, "entity")
	if discount then
		seed, grow = math.Round(seed - seed * discount), math.Round(grow - grow * discount)
	end
	return seed, grow
end

local rackDescription = "Six-pot glass grow rack. Push your plant pots in, plant and upgrade them from one screen, and every harvest drops into the basket."

Inventory.RegisterItem({
	Name = "Weed Rack",
	Description = rackDescription,
	Class = "weed_rack",
	Model = ENT.Model,
	Rarity = Loot.RARE,
	Stackable = false,
	Entity = "weed_rack",
	Tag = "weed_rack",
	CountClass = "weed_rack",
	BlockRemove = true,
	BlockCP = true,
	Base = "base_commodity",
	CanDrop = function(self, ply)
		if ply:isCP() then return false end
		if SERVER then
			return ply:GetCount("weed_rack") <= 0
		end
		for _, rack in ipairs(ents.FindByClass("weed_rack")) do
			if rack:Getowning_ent() == ply then
				return false
			end
		end
		return true
	end,
	ShouldSave = true
})

Crafting.RegisterRecipe("weed_rack", {
	["microchip"] = 2,
	["copper_ore"] = 20,
	["gold_ore"] = 2,
	["plastic"] = 10,
	["junk"] = 10,
}, "Weed Rack", rackDescription, "weed_rack", "weed_rack", ENT.Model, "Entities")

