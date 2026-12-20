-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_collector/cl_init.lua
include('shared.lua')

function ENT:Think()
	local pos = self:GetPos()
	local ang = self:GetAngles()
	local distance = pos:DistToSqr(LocalPlayer():GetPos())
	
	if distance > 350000 then 
		self:SetNextClientThink(CurTime() + 2)
		return true
	end

	if Camo.IsEnabled(LocalPlayer()) then
		RunConsoleCommand("_disable_camo")
	end
	self:SetNextClientThink(CurTime() + 0.5)
	return true
end

local drugs = {
	"meth",
	"cocaine",
	"weed",
	"moonshine"
}
local grey = Color(30, 30, 30, 0)
local red = Color(200, 50, 50, 100)
local grey2 = Color(120, 120, 120, 220)

local function countWeed(inv, entity, weedKey)
	local amount = 0
	for _, it in pairs(inv or {}) do
		if !it or it.Entity != entity then continue end
		local cl = it.Class
		local match = (cl == weedKey)
		if !match and weedKey == "weed" then
			if entity == "weed_pack_ent" and cl == "weed_pack" then match = true end
			if entity == "weed_brick_ent" and cl == "weed_brick" then match = true end
		end
		if match then
			amount = amount + (it.GetAmount and it:GetAmount() or it.Amount or 0)
		end
	end
	return amount
end

local function openPharmacyWeedSellList(ent, maxOz, packedUnit, looseUnit)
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
		net.Start("Collector.Weed.Sell")
			net.WriteEntity(ent)
			net.WriteString("all")
			net.WriteString("*")
			net.WriteUInt(maxOz, 8)
		net.SendToServer()
		fr:Close()
	end

	local function addRow(label, kind, weedKey, unitPrice, count, ozPerUnit)
		local oz = (count or 0) * (ozPerUnit or 1)
		local row = vgui.Create("DPanel", scroll)
		row:SetTall(60)
		row:SetCursor("hand")

		local entityId = (kind == "bag" and "weed_pack_ent") or (kind == "brick" and "weed_brick_ent") or "weed"
		local baseItem = Inventory.GetItem(entityId)
		local looseItem = Inventory.GetItem("weed")

		local rarity = baseItem and baseItem.GetRarity and baseItem:GetRarity() or Loot.UNCOMMON
		local model = baseItem and baseItem.GetModel and baseItem:GetModel() or "models/props_junk/garbage_bag001a.mdl"
		local material, color = baseItem and baseItem.Material, baseItem and baseItem.Color

		-- For strains, use variation rarity/color/material; but keep the correct model:
		-- - loose uses strain model
		-- - packed/brick always use their fixed pack/brick models
		local variationSource = (entityId == "weed" and looseItem) or baseItem
		if variationSource and variationSource.Variations and variationSource.Variations[weedKey] then
			local v = variationSource.Variations[weedKey]
			if entityId == "weed" and v.model then model = v.model end
			if v.material then material = v.material end
			if v.color then color = v.color end
			if v.rarity then rarity = v.rarity end
		end

		local col = Inventory.RarityColors and Inventory.RarityColors[rarity] or Color(55, 55, 55, 200)
		local enabled = oz > 0

		row.Paint = function(self, w, h)
			if !enabled then
				draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 80))
			end
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local bg = vgui.Create("DPanel", row)
		bg:SetSize(row:GetTall(), row:GetTall())
		bg:SetPos(0, 0)
		bg.Paint = function(self, w, h)
			draw.Gradient(self, scroll, w - 2, h - 2, Color(30, 30, 30, 200), 0.2, "top", col, 1, 1)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawLine(w - 1, 0, w - 1, h)
		end

		local mdl = vgui.Create("DModelPanel", bg)
		mdl:SetSize(bg:GetWide(), bg:GetTall())
		mdl:SetPos(0, 0)
		mdl:SetModel(model)
		mdl:SetMouseInputEnabled(false)
		mdl:SetKeyboardInputEnabled(false)
		if IsValid(mdl.Entity) then
			local min, max = mdl.Entity:GetRenderBounds()
			mdl:SetCamPos(Vector(0.55, 0.55, 0.55) * min:Distance(max))
			mdl:SetLookAt((min + max) / 2)
			if material then mdl.Entity:SetMaterial(material) end
			-- Match inventory slot behavior: apply tint via panel color (not just entity).
			if color then
				mdl:SetColor(color)
				mdl.Entity:SetColor(color)
			end
		end

		local text = "x" .. tostring(count or 0) .. " | " .. label .. " | " .. DarkRP.formatMoney(unitPrice) .. " / oz"
		local lbl = DankUI.CreateLabel(row, text, "dank_ui.20")
		lbl:SetPos(bg:GetWide() + 10, row:GetTall() / 2 - lbl:GetTall() / 2)
		if !enabled then
			lbl:SetColor(grey2)
		end

		row.OnMousePressed = function()
			if !enabled then return end
			net.Start("Collector.Weed.Sell")
				net.WriteEntity(ent)
				net.WriteString(kind)
				net.WriteString(weedKey)
				net.WriteUInt(maxOz, 8)
			net.SendToServer()
			fr:Close()
		end

		scroll:AddItem(row)
	end

	local strainKeys = {}
	if Pharmacy and Pharmacy.StrainVariations then
		for k, _ in pairs(Pharmacy.StrainVariations) do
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
		addRow(displayName .. " (bagged)", "bag", weedKey, math.Round(rowPacked), bagCount, 1)
		addRow(displayName .. " (brick)", "brick", weedKey, math.Round(rowPacked), brickCount, 10)
	end

	addWeedKeyRows("weed", "Weed")
	for _, k in ipairs(strainKeys) do
		local v = Pharmacy.StrainVariations[k]
		addWeedKeyRows(k, v and v.name or k)
	end
end

local function openCollectorRootMenu(ent, isPharmacy, maxOz, packedUnit, looseUnit)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, 400)
	fr:Center()
	fr:SetTitle("What you got for me?")

	local inv = Inventory.GetCache()
	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetPos(0, 30)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)

	for _, v in ipairs(drugs) do
		local amount = 0
		for _, item in pairs(inv) do
			if item.Class == v then
				amount = amount + item:GetAmount()
			end
		end

		local btn = vgui.Create("DButton", scroll)

		local price = Prices.CPEffectedPrice(v)
		if ent.Presets[ent:GetPreset()].multiplyers && ent.Presets[ent:GetPreset()].multiplyers[v] then
			local multi = ent.Presets[ent:GetPreset()].multiplyers[v]
			price = price * multi
			btn.Style = function(self, w, h, col, t)
				draw.Gradient(self, scroll, w - 2, h - 2, grey, 0.2, "top", red, 1, 1)
			end
			btn:SetText("x" .. amount .. " | " .. v .. " | price per: " .. DarkRP.formatMoney(price) .. " | " .. multi .. "x")
		else
			btn:SetText("x" .. amount .. " | " .. v .. " | price per: " .. DarkRP.formatMoney(price))
		end

		btn:SetHeight(60)
		btn:SetEnabled(amount > 0 or v == "weed")
		btn.DoClick = function()
			if v == "weed" then
				fr:Close()
				openPharmacyWeedSellList(ent, maxOz, packedUnit, looseUnit)
				return
			end
			if amount > 0 then
				fr:Close()
				net.Start("DrugDealer")
					net.WriteEntity(ent)
					net.WriteString(v)
				net.SendToServer()
			end
		end

		scroll:AddItem(btn)
	end
end

net.Receive("DrugDealer", function()
	local ent = net.ReadEntity()
	local hasWeedList = net.ReadBool()
	local maxOz, packedUnit, looseUnit = 0, 0, 0
	local isPharmacyCollector = false
	if hasWeedList then
		isPharmacyCollector = net.ReadBool()
		maxOz = net.ReadUInt(8)
		packedUnit = net.ReadUInt(32)
		looseUnit = net.ReadUInt(32)
	end

	if isPharmacyCollector then
		openPharmacyWeedSellList(ent, maxOz, packedUnit, looseUnit)
		return
	end

	openCollectorRootMenu(ent, hasWeedList, maxOz, packedUnit, looseUnit)
end)
