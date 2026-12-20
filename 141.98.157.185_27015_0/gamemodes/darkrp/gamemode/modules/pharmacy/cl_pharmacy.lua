-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/pharmacy/cl_pharmacy.lua
local function countWeed(inv, entity, class)
	local amount = 0
	for _, it in pairs(inv or {}) do
		if !it or it.Entity != entity then continue end
		local c = it.Class
		local ok = (c == class)

		-- Plain packed stacks are stored as weed_pack / weed_brick; treat those as the "weed" key in the UI.
		if !ok and class == "weed" then
			if entity == "weed_pack_ent" and c == "weed_pack" then ok = true end
			if entity == "weed_brick_ent" and c == "weed_brick" then ok = true end
			if entity == "weed" and c == "weed" then ok = true end
		end

		if ok then
			amount = amount + (it.GetAmount and it:GetAmount() or it.Amount or 0)
		end
	end
	return amount
end

local function openWeedSellList(ent, maxOz, packedUnit, looseUnit)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(math.Clamp(ScrW() * 0.45, 650, 99999), math.Clamp(ScrH() * 0.6, 520, 99999))
	fr:Center()
	fr:SetTitle("Dispensary | Weed prices")

	local inv = Inventory.GetCache()

	local refLoose, refPacked = looseUnit, packedUnit
	if Pharmacy and Pharmacy.GetStrainUnitPrices then
		refLoose, refPacked = Pharmacy.GetStrainUnitPrices("weed")
	end
	local header = vgui.Create("DPanel", fr)
	header:SetPos(0, 30)
	header:SetSize(fr:GetWide(), 40)
	header.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
		draw.SimpleText("Plain packed (ref): " .. DarkRP.formatMoney(refPacked) .. " / oz", "dank_ui.small", 10, 10, DankUI.TextColor)
		draw.SimpleText("Plain loose (ref): " .. DarkRP.formatMoney(refLoose) .. " / oz", "dank_ui.small", w - 10, 10, DankUI.TextColor, TEXT_ALIGN_RIGHT)
	end

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetPos(0, header.y + header:GetTall())
	scroll:SetSize(fr:GetWide(), fr:GetTall() - (header.y + header:GetTall()) - 50)

	local sellAll = vgui.Create("DButton", fr)
	sellAll:SetSize(fr:GetWide(), 50)
	sellAll:SetPos(0, fr:GetTall() - 50)
	sellAll:SetText("Sell all (up to " .. tostring(maxOz) .. " oz)")
	sellAll.DoClick = function()
		net.Start("Pharmacy.Collector.Sell")
			net.WriteEntity(ent)
			net.WriteString("all")
			net.WriteString("weed")
			net.WriteUInt(maxOz, 8)
		net.SendToServer()
		fr:Close()
	end

	local function addRow(label, kind, weedKey, unitPrice, count, ozPerUnit)
		local oz = (count or 0) * (ozPerUnit or 1)
		local btn = vgui.Create("DButton", scroll)
		btn:SetTall(42)
		btn:SetEnabled(oz > 0)
		btn:SetText("")
		btn.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			if !self:IsEnabled() then
				draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 80))
			end
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
			draw.SimpleText(label, "dank_ui.small", 10, 12, DankUI.TextColor)
			draw.SimpleText("x" .. tostring(count or 0), "dank_ui.small", w * 0.55, 12, DankUI.TextColor, TEXT_ALIGN_RIGHT)
			draw.SimpleText(DarkRP.formatMoney(unitPrice) .. " / oz", "dank_ui.small", w - 10, 12, DankUI.TextColor, TEXT_ALIGN_RIGHT)
		end
		btn.DoClick = function()
			net.Start("Pharmacy.Collector.Sell")
				net.WriteEntity(ent)
				net.WriteString(kind)
				net.WriteString(weedKey)
				net.WriteUInt(maxOz, 8)
			net.SendToServer()
			fr:Close()
		end
		scroll:AddItem(btn)
	end

	-- Plain first, then strains sorted by tier/rarity if present.
	local strainKeys = {}
	if Pharmacy and Pharmacy.StrainVariations then
		for k, v in pairs(Pharmacy.StrainVariations) do
			table.insert(strainKeys, k)
		end
		table.sort(strainKeys, function(a, b)
			local va, vb = Pharmacy.StrainVariations[a], Pharmacy.StrainVariations[b]
			local ta, tb = (va and va.tier) or 99, (vb and vb.tier) or 99
			if ta != tb then return ta < tb end
			return tostring(a) < tostring(b)
		end)
	end

	local function addWeedKeyRows(weedKey, displayName)
		local rowLoose, rowPacked = looseUnit, packedUnit
		if Pharmacy and Pharmacy.GetStrainUnitPrices then
			rowLoose, rowPacked = Pharmacy.GetStrainUnitPrices(weedKey)
		end
		local looseCount = countWeed(inv, "weed", weedKey)
		local bagCount = countWeed(inv, "weed_pack_ent", weedKey)
		local brickCount = countWeed(inv, "weed_brick_ent", weedKey)

		addRow(displayName .. " (loose)", "loose", weedKey, math.Round(rowLoose), looseCount, 1)
		addRow(displayName .. " (packed bag)", "bag", weedKey, math.Round(rowPacked), bagCount, 1)
		addRow(displayName .. " (brick)", "brick", weedKey, math.Round(rowPacked), brickCount, 10)
	end

	addWeedKeyRows("weed", "Weed")
	for _, k in ipairs(strainKeys) do
		local v = Pharmacy.StrainVariations[k]
		addWeedKeyRows(k, v and v.name or k)
	end
end

net.Receive("Pharmacy.Collector.Menu", function()
	local ent = net.ReadEntity()
	local maxOz = net.ReadUInt(8)
	local packedUnit = net.ReadUInt(32)
	local looseUnit = net.ReadUInt(32)

	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, 220)
	fr:Center()
	fr:SetTitle("Dispensary")

	local btn = vgui.Create("DButton", fr)
	btn:SetSize(fr:GetWide(), 60)
	btn:SetPos(0, 30)
	btn:SetText("Weed")
	btn.DoClick = function()
		fr:Close()
		openWeedSellList(ent, maxOz, packedUnit, looseUnit)
	end

	local hint = vgui.Create("DLabel", fr)
	hint:SetFont("dank_ui.small")
	hint:SetTextColor(DankUI.TextColor)
	hint:SetText("Click Weed to view current prices and sell what you have.")
	hint:SizeToContents()
	hint:SetPos(10, 110)
end)

