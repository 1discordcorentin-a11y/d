-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_trader/shared.lua
AddCSLuaFile()

ENT.Base = "nx_npc"
ENT.Type = "ai"
ENT.AutomaticFrameAdvance = true

ENT.PrintName = "Shopkeeper"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.Editable = false

ENT.Catalog = {
	{class = "food", key = "burger", quota = "food"},
	{class = "food", key = "watermelon", quota = "food"},
	{class = "food", key = "water_bottle", quota = "food"},
	{class = "shipment", key = "lockpick", quota = "lockpick"},
	{class = "shipment", key = "nx_radio", quota = "radio"},
	{class = "shipment", key = "weapon_extinguisher", quota = "extinguisher"},
	{class = "shipment", key = "nx_fuel", quota = "fuel"},
	{class = "shipment", key = "nxw_p226", quota = "pistol"},
	{class = "ammo", key = "pistolammo", quota = "ammo"},
	{class = "ammo", key = "rifleammo", quota = "ammo"},
	{class = "ammo", key = "gaugebuckshot", quota = "ammo"},
	{class = "entity", key = "mediaplayer_crt", quota = "crt"},
	{class = "entity", key = "rp_power_strip", quota = "powerStrip"},
	{class = "entity", key = "rp_generator", quota = "generator"},
}

ENT.Quotas = {
	food = "npc_trader_food",
	lockpick = "npc_trader_lockpick",
	radio = "npc_trader_radio",
	extinguisher = "npc_trader_extinguisher",
	fuel = "npc_trader_fuel",
	pistol = "npc_trader_pistol",
	ammo = "npc_trader_ammo",
	crt = "npc_trader_crt",
	powerStrip = "npc_trader_power_strip",
	generator = "npc_trader_generator",
}

function ENT:GetCatalogItem(index)
	local entry = self.Catalog[index]
	if not entry then return end

	local item, id, price = DarkRP.Shops.ResolveItem(entry.class, entry.key)
	if not item or (entry.class == "entity" and item.noSell) then return end
	if not isnumber(price) or price <= 0 then return end
	return item, id, math.Round(price * 2.2)
end

