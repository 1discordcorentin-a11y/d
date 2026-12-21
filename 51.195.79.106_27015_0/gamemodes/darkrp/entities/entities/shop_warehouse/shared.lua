-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/shop_warehouse/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = DarkRP.getPhrase("shop_warehouse")
ENT.Category = "DarkRP"
ENT.Spawnable = false
ENT.IsDestructible = true
ENT.maxhp = 200
ENT.RemoveInsteadOfPack = true
ENT.PhysgunPickup = false
ENT.GravGunPickup = false
ENT.GravGunPunt = false
ENT.CanTool = false
function ENT:CanUse(pl)
	return self:GetWarehouseOwner() == pl
end

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "WarehouseOwner")
	self:NetworkVar("Bool", 0, "InTradingArea")
end

function ENT:CantPack()
	return DarkRP.getPhrase("shop_warehouse_remove_hint")
end

if not CLIENT then return end

function ENT:UseClientside(pl)
	if self:CanUse(pl) and DarkRP.Shops.GetWarehouse(pl) == self and not pl:IsDisabled(2) and not pl:InVehicle() and pl:canTouch(self) then
		DarkRP.Shops.OpenStockShop(pl)
	end
end

function ENT:UseTooltip(pl)
	if self:CanUse(pl) then return DarkRP.getPhrase("stock_my_shop"), color_white end
end

local resourceBoxes = {
	{
		model = "models/props_junk/cardboard_box003a.mdl",
		pos = Vector(-.232, -25.843, 14.888),
		ang = Angle(.995, 87.014, 0),
	},
	{
		model = "models/props_junk/cardboard_box001a.mdl",
		pos = Vector(-.925, 9.898, 16.787),
		ang = Angle(0, 177.096, 0),
	},
	{
		model = "models/props_junk/cardboard_box003b.mdl",
		pos = Vector(1.882, 20.398, 38.487),
		ang = Angle(-.004, 86.355, 0),
	},
	{
		model = "models/props_junk/cardboard_box001a.mdl",
		pos = Vector(.597, -10.488, 42.350),
		ang = Angle(1.437, -2.307, 0),
	},
	{
		model = "models/props/cs_office/cardboard_box01.mdl",
		pos = Vector(-2.119, 18.465, 56.842),
		ang = Angle(-.046, 178.546, 0),
	},
	{
		model = "models/props/cs_office/cardboard_box03.mdl",
		pos = Vector(-2.794, -1.110, 57.007),
		ang = Angle(-.271, -91.537, 0),
	},
	{
		model = "models/props_junk/cardboard_box003b.mdl",
		pos = Vector(1.991, -20.028, 63.967),
		ang = Angle(0, 89.170, 0),
	},
}

local function clearBoxes(ent)
	if ent.resourceBoxes then ent.resourceBoxes:die() end
	ent.resourceBoxes = nil
	ent.resourceBoxCount = nil
end

hook.Add("NotifyShouldTransmit", "ShopWarehouse.ResourceBoxes", function(ent, transmitting)
	if not transmitting and ent:GetClass() == "shop_warehouse" then clearBoxes(ent) end
end)

function ENT:Think()
	if self:IsDormant() or self:GetNoDraw() then
		clearBoxes(self)
		return
	end

	local weight = self:GetNWFloat("shop_stock_weight", 0)
	local boxCount = math.ceil(math.Clamp(weight / DarkRP.Config.shopWarehouseWeight, 0, 1) * #resourceBoxes)
	if self.resourceBoxCount == boxCount then return end

	self.resourceBoxCount = boxCount
	if not self.resourceBoxes then self.resourceBoxes = CsManager(self) end

	local state = {}
	for boxId = 1, boxCount do state[boxId] = resourceBoxes[boxId] end
	self.resourceBoxes:setState(state)
end

ENT.OnRemove = clearBoxes
ENT.OnReloaded = clearBoxes

hook.Add("DrawEntityOwner", "ShopWarehouse", function(ent)
	if ent:GetClass() ~= "shop_warehouse" then return end

	local pl = ent:GetWarehouseOwner()
	local name = IsValid(pl) and pl:Name() or DarkRP.getPhrase("disconnected_player")
	local lines = {
		DarkRP.getPhrase("shop_warehouse"),
		DarkRP.getPhrase("turret_owner", name),
		DarkRP.getPhrase("cargo_stock_weight", math.Round(ent:GetNWFloat("shop_stock_weight", 0), 2), DarkRP.Config.shopWarehouseWeight),
	}

	for _, text in ipairs(lines) do
		local _, height = draw.BeautyText(text, "nx_hud_compat", "nx_hud_compat_shadow",
			ScrW() * .5, DarkRP.EntityDisplayOY, color_white, .5, 0)
		DarkRP.EntityDisplayOY = DarkRP.EntityDisplayOY + height
	end

	DarkRP.EntityDisplayOY = DarkRP.EntityDisplayOY + DarkRP.EntityDisplaySpacing
end)

function ENT:Draw()
	self:DrawModel()
end

