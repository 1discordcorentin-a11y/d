-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/base_item/sh_item.lua
local BASE_ITEM = {}

BASE_ITEM.__index = BASE_ITEM

if SERVER then
	function BASE_ITEM:Activate(ply, rp_cash)
		self.ActivateFunction(ply, rp_cash)
	end

	function BASE_ITEM:Buy(ply, rp_cash)
		local cost = (rp_cash and DarkRP.formatMoney(self:GetRPCashPrice())) or (self:GetPrice() .. " " .. Tokens.CFG.Symbol)
		Tokens.Notify(ply, "Purchased " .. self:GetName() .. " for " .. cost .. ".")
		self:Activate(ply, rp_cash)
	end

	function BASE_ITEM:OnSell(ply, rp_cash, supress)
		if !supress then
			local amount = ((rp_cash and self:GetRPCashPrice()) or self:GetPrice()) * (rp_cash and Tokens.CFG.RPCashSellPercent or Tokens.CFG.SellPercent)
			local amountFormat = (rp_cash and DarkRP.formatMoney(amount)) or (amount .. " " .. Tokens.CFG.Symbol)
			Tokens.Notify(ply, "Sold " .. self:GetName() .. " for " .. amountFormat .. ".")
		end
		self.OnSellFunction(ply)
	end
end

function BASE_ITEM:IsTimeLimited()
	return self.TimeActive != 0
end

function BASE_ITEM:GetSkin()
	return self.Skin
end

function BASE_ITEM:OnlyTokens()
	return self.IsOnlyTokens
end

function BASE_ITEM:OnlyRPCash()
	return self.IsOnlyRPCash
end

function BASE_ITEM:GetRPCashPrice()
	return self.RPCashPrice
end

function BASE_ITEM:IsCase()
	return self.Case
end

function BASE_ITEM:CanBuy(ply, rp_cash)
	if rp_cash and self:OnlyTokens() then
		return false
	end
	if !rp_cash and self:OnlyRPCash() then 
		return false
	end
	local can_afford = false
	if (rp_cash) then
		can_afford = ply:canAfford(self:GetRPCashPrice())
	else
		can_afford = ply:HasEnough(self:GetPrice())
	end
	if can_afford and (self.ID == Tokens.Featured.LimitedItem or !self:ShouldHide()) then
		return self.CanBuyFunc(ply)
	else
		Tokens.Notify(ply, "You cannot afford this!")
	end
	return false
end

function BASE_ITEM:IsStackable()
	return self.Stackable
end

function BASE_ITEM:Use(ply)
	self.UseFunction(self, ply)
end

function BASE_ITEM:CanUse(ply)
	if SERVER and !ply:HasItem(self:GetID()) then return false end
	return self.Useable
end

function BASE_ITEM:GetTimeActive()
	return self.TimeActive
end

function BASE_ITEM:GetHook()
	return self.Hook	
end

function BASE_ITEM:CanSell(rp_cash)
	if rp_cash and self:OnlyTokens() then
		return false
	end
	return self.Sellable
end

function BASE_ITEM:GetDescription(width, font)
	if !self.Description then return false end
	width = width or 300
	font = font or "cg.font.20"

	local wrap = DankUI.WordWrap(font, self.Description, width)
	return table.concat(wrap, "\n")
end

function BASE_ITEM:GetBoneNumber()
	return self.BoneNumber
end

function BASE_ITEM:GetPrice()
	return (self.OnSale and self.SalePrice) or self.Price
end

function BASE_ITEM:GetCategory() 
	return self.Category
end

function BASE_ITEM:GetName() 
	return self.Name
end

function BASE_ITEM:GetID() 
	return self.ID
end

function BASE_ITEM:GetCategory() 
	return self.Category
end

function BASE_ITEM:GetModel() 
	return self.Model
end

function BASE_ITEM:ShouldHide()
	return self.Hidden
end

function BASE_ITEM:ShouldSave()
	return self.Save
end

function Tokens.Wrap(tbl)
	return setmetatable(tbl, BASE_ITEM)
end

