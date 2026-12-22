-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/f4/shoplist_cl.lua
if vg and vg.addons.f4 then return end

local PANEL = {}

function PANEL:Init()
	self:SetText('')

	self.Model = ui.Create('rp_modelicon', self)
end

function PANEL:PerformLayout()
	self.Model:SetPos(0,0)
	self.Model:SetSize(50,50)
end

function PANEL:PaintOver(w, h)
	draw.SimpleTextOutlined(self.Title, 'ui.22', 60, h * .5, rp.col.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, rp.col.Black)
	draw.SimpleTextOutlined(self.Price, 'ui.22', w - 10, h * .5, rp.col.White, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, rp.col.Black)
end

function PANEL:SetInfo(model, title, price, doclick)
	self.Model:SetModel(model)

	self.Title = title
	self.Price = rp.FormatMoney(price)
	self.DoClick = doclick
	self.Model.DoClick = doclick
end

vgui.Register('rp_shopbutton', PANEL, 'ui_button')


PANEL = {}

function PANEL:PerformLayout(w, h)
	local w, h = w/6 - 1, 100
	local x, y = 0, 0

	local c = 1
	for k, v in ipairs(self:GetChildren()) do
		if (c > 6) then
			x = 0
			y = y + h + 1
			c = 1
		end

		v:SetPos(x, y)
		v:SetSize(w, h)

		x = x + w + 1
		c = c + 1
	end

	self:SetTall(y + h)
end

function PANEL:AddItem(model, title, price, doClick)
	local btn = ui.Create('rp_modelbutton', self)
	btn:SetModel(model)
	btn:SetTopText(title)
	btn:SetBottomText(rp.FormatMoney(price))
	btn:SetHoverText('Купить')
	--[[ if (not LocalPlayer():CanAfford(price)) then
		btn:SetColor(ui.col.DarkRed)
		btn.PaintOver = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, ui.col.Red)
			draw.SimpleText('Cannot Afford!', 'ui.18', w * 0.5, h * 0.5, ui.col.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
]]
		-- end
--	end
	btn.DoClick = function(self)
		if ((price < rp.cfg.StartMoney) and (price/LocalPlayer():GetMoney()) < 0.05) or (btn.Confirm and (btn.Confirm > CurTime())) then
			btn:SetHoverText('Купить')
			doClick(self)
			return
		end

		btn:SetHoverText('Потвердить')
		btn.Confirm = CurTime() + 0.9

		timer.Simple(1, function()
			if IsValid(btn) and (btn.Confirm < CurTime()) then
				btn:SetHoverText('Купить')
			end
		end)
	end

	return btn
end

vgui.Register('rp_shopcatagory', PANEL, 'Panel')


PANEL = {}

function PANEL:Init()
	local cat

	self.Cats = {}

	self.List = ui.Create('ui_listview', self)
	self.List:SetSpacing(1)
	self.List.Paint = function() end

	self.List:AddSpacer('Боеприпасы'):SetTall(ui.SpacerHeight)
	cat = ui.Create('rp_shopcatagory')
	local ammos = table.Copy(rp.ammoTypes)
	table.SortByMember(ammos, 'price', true)
	for k, v in ipairs(ammos) do
		if v.customCheck and not v.customCheck(LocalPlayer()) then continue end

		cat:AddItem(v.model, v.amountGiven .. 'x ' .. v.name, v.price, function()
			cmd.Run('buyammo', v.ammoType)
		end)
	end
	self.List:AddItem(cat)

	local shipments = table.Copy(rp.shipments)
	table.SortByMember(shipments, 'price', true)
	for k, v in ipairs(shipments) do
		if (v.allowed[LocalPlayer():Team()] == true) then
			if (not self.Cats['Shipments']) then
				self.List:AddSpacer('Коробки по 10шт'):SetTall(30)
				self.Cats['Shipments'] = true
				cat = ui.Create('rp_shopcatagory')
			end
			cat:AddItem(v.model, v.name, v.price, function()
				cmd.Run('buyshipment', v.name)
			end)
		end
	end
	self.List:AddItem(cat)


	local enities = {}
	local entsSorted = table.Copy(rp.entities)
	table.SortByMember(entsSorted, 'price', true)
	for k, v in ipairs(entsSorted) do
		if (v.allowed[LocalPlayer():Team()] == true) and ((not v.customCheck) or v.customCheck(LocalPlayer())) then
			enities[v.catagory] = enities[v.catagory] or {}
			table.insert(enities[v.catagory], v)
		end
	end

	for name, items in pairs(enities) do
		if (not self.Cats[name]) then
			self.List:AddSpacer(name):SetTall(ui.SpacerHeight)
			self.Cats[name] = true
			cat = ui.Create('rp_shopcatagory')
		end

		for k, v in ipairs(items) do
			cat:AddItem(v.model, v.name, v.pricesep or v.price, function()
				cmd.Run(v.cmd:sub(2))
			end)
		end

		self.List:AddItem(cat)
	end

	self.List:AddItem(cat)
end

function PANEL:PerformLayout()
	self.List:SetPos(5,5)
	self.List:SetSize(self:GetWide() - 10, self:GetTall() - 10)
end

vgui.Register('rp_shoplist', PANEL, 'Panel')


