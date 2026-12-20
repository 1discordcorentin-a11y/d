-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_buyer_base/cl_init.lua
include('shared.lua')
local red = Color(200, 50, 50, 220)
local grey2 = Color(120, 120, 120, 220)
local grey = Color(30, 30, 30, 200)
local tip
net.Receive("Buyer.Menu", function()
	local ent = net.ReadEntity()
	if IsValid(ent) && ent:GetClass() == "npc_fishing" && Fishing && Fishing.OpenFishingMenuFromBuyer then
		Fishing.OpenFishingMenuFromBuyer(ent)
		return
	end

	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(math.Clamp(ScrW() * 0.4, 650, 99999), math.Clamp(ScrH() * 0.6, 500, 99999))
	fr:Center()
	fr:SetTitle("What you got for me?")
	if !IsValid(tip) then
		tip = vgui.Create("DPanel")
		tip:SetSize(150, 120)
		tip:SetSkin("material_dark")
		tip:SetVisible(false)
		tip:SetDrawOnTop(true)
	end
	fr.OnClose = function()
		tip:Remove()
	end
	if ent.SWEP then
		local btn = vgui.Create("DButton", fr)
		btn:SetSize(200, 30)
		btn:SetPos(fr.btnClose.x - btn:GetWide(), 0)
		btn:SetText("Buy " .. ent.SWEP.name .. " ("..DarkRP.formatMoney(ent.SWEP.price)..")")
		btn.DoClick = function()
			net.Start("Buyer.BuySWEP")
				net.WriteEntity(ent)
			net.SendToServer()
			fr:Close()
		end
	end
	if ent.Button then
		local name, func = unpack(ent.Button)
		local btn = vgui.Create("DButton", fr)
		btn:SetSize(170, 30)
		btn:SetPos(ent.SWEP && fr.btnClose.x - btn:GetWide() - 170 || fr.btnClose.x - btn:GetWide(), 0)
		btn:SetText(name)
		btn.DoClick = function()
			func()
			fr:Close()
		end
	end
	local topOffset = hook.Run("Buyer.Menu.TopOffset", ent, fr) or 0
	local inv = Inventory.GetCache()
	local scroll = vgui.Create("dank_ui.searchable_list", fr)
	scroll:SetPos(0, 30 + topOffset)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 25 - 70 - topOffset)
	scroll.sort = SortedPairsByMemberValue
	scroll.key = "price"
	local total_amount = 0
	for class, v in SortedPairsByMemberValue(ent:GetSellItems(), "price") do
		local amount = 0
		for slot, item in pairs(inv) do
			if item.Class == class then
				amount = amount + item:GetAmount()
			end
		end
		total_amount = total_amount + amount
		local btn = vgui.Create("DPanel", scroll)
		btn:SetHeight(60)
		btn.price = v.price
		if v.bait then
			local bait_needed = {}
			for k, v in pairs(v.bait) do
				local item = Inventory.GetItemByClass(v)
				table.insert(bait_needed, item.Variations[v].name)
			end
			btn.OnCursorEntered = function()
				tip:SetVisible(true)
				if IsValid(tip.title) then tip.title:Remove() end
				tip.title = DankUI.CreateLabel(tip, "Usable Bait", "dank_ui.medium")
				tip.title:SetPos(tip:GetWide() / 2 - tip.title:GetWide() / 2, 5)
				if IsValid(tip.bait) then tip.bait:Remove() end
				tip.bait = DankUI.CreateLabel(tip, table.concat(bait_needed, "\n"), "dank_ui.20")
				tip.bait:SetPos(5, tip.title.y + tip.title:GetTall())
				local x, y = gui.MousePos()
				tip:SetPos(x, y - tip:GetTall())
			end
			btn.OnCursorMoved = function()
				local x, y = gui.MousePos()
				tip:SetPos( x, y - tip:GetTall() )
			end
			btn.OnCursorExited = function()
				tip:SetVisible(false)
			end
		end
		local bg = vgui.Create("DPanel", btn)
		bg:SetSize(btn:GetTall(), btn:GetTall())
		local mdl = vgui.Create("DModelPanel", bg)
		local item = Inventory.GetItem(class) || Inventory.GetItemByClass(class)
		local rarity = item:GetRarity()
		local model = item:GetModel()
		local material, color = item.Material, item.Color
		if item.Variations && item.Variations[class] then
			if item.Variations[class].model then
				model = item.Variations[class].model
			end
			if item.Variations[class].material then
				material = item.Variations[class].material
			end
			if item.Variations[class].color then
				color = item.Variations[class].color
			end
			rarity = item.Variations[class].rarity
		end
		local col = Inventory.RarityColors[rarity]
		bg.Paint = function(self, w, h)
			draw.Gradient(self, scroll, w - 2, h - 2, grey, 0.2, "top", col, 1, 1)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawLine(w - 1, 0, w - 1, h)
		end
		mdl:SetSize(btn:GetTall(), btn:GetTall())
		mdl:SetModel(model)
		local min, max = mdl.Entity:GetRenderBounds()
		mdl:SetCamPos( Vector( 0.55, 0.55, 0.55 ) * min:Distance( max ) )
		mdl:SetLookAt( ( min + max ) / 2 )
		if material then mdl.Entity:SetMaterial(material) end
		if color then mdl:SetColor(color) end
		local str = "x" .. amount .. " | " .. v.name .. " | price per: " .. DarkRP.formatMoney(v.price)
		if v.bait then 
			str = str .. " | requires bait"
		end
		local lbl = DankUI.CreateLabel(btn, str, "dank_ui.20")
		lbl:SetPos(mdl.x + mdl:GetWide() + 10, btn:GetTall() / 2 - lbl:GetTall() / 2)
		if amount <= 0 then
			lbl:SetColor(grey2)
		end
		local tbl = string.Explode(" ", v.name)
		table.Add(tbl, {v.name})
		btn.IDs = tbl
		btn:SetCursor("hand")
		btn.OnMousePressed = function()
			if amount <= 0 then return end
			fr:Close()
			local fra = vgui.Create("dank_ui.frame")
			fra:SetSize(500, 150)
			fra:SetTitle("Sell " .. v.name .. " (" .. amount .. ")")
			fra:Center()
			local btn = vgui.Create("DButton", fra)
			btn:SetSize(fra:GetWide() / 2 - 15, 50)
			btn:SetPos(10, fra:GetTall() - btn:GetTall() - 10)
			btn:SetText("Sell 1")
			local btn2 = vgui.Create("DButton", fra)
			btn2:SetSize(fra:GetWide() / 2 - 15, 50)
			btn2:SetPos(btn.x + btn:GetWide() + 10, fra:GetTall() - btn2:GetTall() - 10)
			btn2:SetText("Sell All")
			local entry = vgui.Create("DTextEntry", fra)
			entry:SetSize(fra:GetWide() - 20, 40)
			entry:SetNumeric(true)
			entry:SetValue(1)
			entry:SetPos(10, btn2.y - entry:GetTall() - 10)
			entry:SetUpdateOnType(true)
			local num = 1
			entry.OnValueChange = function(s, val)
				num = tonumber(val)
				if num then
					btn:SetText("Sell " .. num)
				end
			end
			btn.DoClick = function()
				if num && num > 0 && amount >= num then
					fra:Close()
					net.Start("Buyer.Buy")
						net.WriteEntity(ent)
						net.WriteString(class)
						net.WriteBit(0)
						net.WriteUInt(num, 6)
					net.SendToServer()
				end
			end
			btn2.DoClick = function()
				if amount > 0 then
					fra:Close()
					net.Start("Buyer.Buy")
						net.WriteEntity(ent)
						net.WriteString(class)
						net.WriteBit(1)
					net.SendToServer()
				end
			end
		end
		scroll:AddItem(btn)
		local btn = vgui.Create("DButton", fr)
		btn:SetSize(fr:GetWide() - 20, 50)
		btn:SetPos(10, fr:GetTall() - btn:GetTall() - 10)
		btn:SetText("Sell All")
		btn:SetEnabled(total_amount > 0)
		btn.DoClick = function()
			fr:Close()
			net.Start("Buyer.BuyAll")
				net.WriteEntity(ent)
			net.SendToServer()
		end
	end
end)
