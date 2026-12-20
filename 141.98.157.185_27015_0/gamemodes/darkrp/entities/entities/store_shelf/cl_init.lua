-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/store_shelf/cl_init.lua
include("shared.lua")

local orange = Color(0,195,255)
local dark_bg = Color(60,60,70,200)

local math_sin = math.sin
local CurTime = CurTime
local Lerp = Lerp
local math_Round = math.Round
local color_white = color_white
local color_black = color_black
local draw_SimpleTextOutlined = draw.SimpleTextOutlined
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawOutlinedRect = surface.DrawOutlinedRect
local surface_DrawRect = surface.DrawRect
local black = Color(30, 30, 30, 220)
local draw_RoundedBox = draw.RoundedBox
local next_use = 0

function ENT:Draw()
    self:DrawModel()

    local Pos = self:GetPos()
    local Ang = self:GetAngles()
	
	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	if (dist > 40000) then return end
    Ang:RotateAroundAxis(Ang:Up(), 90)
    Ang:RotateAroundAxis(Ang:Forward(), 90)
    local owner = self:Getowning_ent() || self:CPPIGetOwner()
    owner = (IsValid(owner) and owner:Nick()) or DarkRP.getPhrase("unknown")
	local TraceLine = util.TraceLine({start = LocalPlayer():GetShootPos(), endpos = LocalPlayer():GetAimVector() * 128 + LocalPlayer():GetShootPos(), filter = LocalPlayer()})	
	local HitPosition = self:WorldToLocal(TraceLine.HitPos)
	local current_slot = nil
    cam.Start3D2D((Pos + Ang:Up() * 7) + Ang:Right() * 1, Ang, 0.11)
		local next_x, next_y = -200, -270
		local w, h = 400, 150
		local z = 10
		draw_RoundedBox(0, next_x, next_y - h + 18, w, h - 18, orange)
		draw_SimpleTextOutlined(owner, "dank_ui.large", next_x + w/2, (next_y - h + 15) + h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    cam.End3D2D()

	if LocalPlayer():KeyDown(IN_USE) && next_use < CurTime() && LocalPlayer():Alive() && TraceLine.Entity == self && current_slot then
		next_use = CurTime() + 0.5
		net.Start("Shelf.Buy")
			net.WriteEntity(self)
			net.WriteUInt(current_slot, 3)
		net.SendToServer()
	end
end

local fr_inv, fr_store, current_shelf
local pending_sold = {}

net.Receive('InventoryStore.Sold', function()
	local slot = net.ReadUInt(6)
	local from_slot = net.ReadUInt(6)
	local shelf = net.ReadEntity()
	local item = pending_sold[from_slot]
	pending_sold[from_slot] = nil
	if !item then return end
	if IsValid(fr_store) && shelf == current_shelf && IsValid(fr_store.slots[slot]) then
		fr_store.slots[slot]:SetItem(item)
		fr_store.slots[slot]:Refresh()
	end
end)

local options = {
	['Sell'] = {func = function(slot_ui) 
		local item = slot_ui:GetItem()
		local slot = slot_ui:GetSlot()

		local form = vgui.Create("dank_ui.frame")
		form:SetSize(350, 255)
		form:Center()
		form:SetTitle('Sell ' .. item:GetName())
		
		local btn = vgui.Create('DButton', form)
		
		local entry2 = vgui.Create('DTextEntry', form)
		entry2:SetSize(250, 30)
		entry2:SetPos(form:GetWide() / 2- entry2:GetWide() / 2, 80)
		entry2:SetPlaceholderText('Price')
		entry2:SetNumeric(true)
		entry2:SetUpdateOnType(true)

		btn:SetSize(entry2:GetWide(), 50)
		btn:SetPos(entry2.x, entry2.y + entry2:GetTall() + 45)
		btn:SetText('Sell '..item:GetAmount()..' For £0 Each')
		btn:SetEnabled(false)

		local lbl = DankUI.CreateLabel(form, 'You take home £0 after 5% fee.', 'dank_ui.small')
		lbl:SetPos(form:GetWide() / 2 - lbl:GetWide() / 2, btn.y - lbl:GetTall() - 5)

		btn.DoClick = function()
			local price = entry2:GetValue() && tonumber(entry2:GetValue()) || 0
			if price > 0 then
				net.Start('InventoryStore.Sell')
					net.WriteUInt(slot, 6)
					net.WriteUInt(price, 32)
				net.SendToServer()
				slot_ui:SetItem(nil)
				slot_ui:Refresh()
				pending_sold[slot] = item
				form:Close()
			end
		end
		
		local UpdateText = function()
			local price = entry2:GetValue() && tonumber(entry2:GetValue()) || 0
			btn:SetText('Sell ' .. item:GetAmount() ..' For '..DarkRP.formatMoney(price)..' Each')
			lbl:SetText('You take home ' .. DarkRP.formatMoney(price - (price * Stores.Fee)) .. ' after 5% fee.')
			lbl:SizeToContents()
			lbl:SetPos(form:GetWide() / 2 - lbl:GetWide() / 2, btn.y - lbl:GetTall() - 5)
			if price > 0 then
				btn:SetEnabled(true)
			else
				btn:SetEnabled(false)
			end
		end
		entry2.OnChange = UpdateText
	end}
}

local shop_owner, prices, ammo

local options2 = {
	['Buy'] = {func = function(slot_ui) 
		local item = slot_ui:GetItem()
		local slot = slot_ui:GetSlot()
		local price = prices && prices[slot] 
		if !price then return end

		local form = vgui.Create("dank_ui.frame")
		form:SetSize(350, 230)
		form:Center()
		form:SetTitle('Buy ' .. item:GetName())
		
		local btn = vgui.Create('DButton', form)
		
		local entry = vgui.Create('DTextEntry', form)
		entry:SetSize(250, 30)
		entry:SetPos(form:GetWide() / 2 - entry:GetWide() / 2, 80)
		entry:SetPlaceholderText('Amount')
		entry:SetNumeric(true)

		btn:SetSize(entry:GetWide(), 50)
		btn:SetPos(entry.x, entry.y + entry:GetTall() + 10)
		btn:SetText('Buy 0 For £'..price..' Each')
		btn:SetEnabled(false)

		btn.DoClick = function()
			local amount = entry:GetValue() && tonumber(entry:GetValue()) || 0
			amount = math.floor(amount)
			if amount > 0 && price > 0 && (LocalPlayer():canAfford(amount * price) || shop_owner == LocalPlayer()) then
				net.Start('InventoryStore.Buy')
					net.WriteUInt(slot, 6)
					net.WriteUInt(amount, 6)
					net.WritePlayer(shop_owner)
				net.SendToServer()
				if amount >= item:GetAmount() then
					slot_ui:SetItem(nil)
				else
					item.Amount = item.Amount - amount
				end
				slot_ui:Refresh()
				form:Close()
			end
		end
		
		local UpdateText = function()
			local amount = entry:GetValue() && tonumber(entry:GetValue()) || 0
			btn:SetText('Buy ' .. amount ..' For '..DarkRP.formatMoney(price * amount))
			if amount > 0 then
				btn:SetEnabled(true)
			else
				btn:SetEnabled(false)
			end
		end
		entry.OnChange = UpdateText
	end}
}

net.Receive("Shelf.Menu", function()
	local ent = net.ReadEntity()
	local items = net.ReadInventory()
	shop_owner, prices = ent:Getowning_ent(), net.ReadTable()
	ammo = {}
	if net.ReadBit() == 1 then
		ammo = net.ReadTable()
	end
	for slot, price in pairs(prices) do
		if !ammo[slot] then ammo[slot] = {} end
		ammo[slot]['price'] = DarkRP.formatMoney(price)
	end
	current_shelf = ent
	fr_store, fr_inv = Inventory.DuelMenu(ent, Inventory.Cache, items, false, 'Store', shop_owner == LocalPlayer() && options || {}, options2, ammo, Stores.MaxSaleSlots)
end)
