-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/crafting/cl_crafting.lua
local function MeetsRequirement(item, amount)
	local count = 0
	for k, v in pairs(Inventory.Cache) do
		if v:GetClass() == item then
			count = count + v:GetAmount()
		end
	end
	return count >= amount
end

local shouldRoate
local fr

local function Info(class)
	if IsValid(fr) then fr:Remove() end
	fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, 500)
	fr:SetTitle("Item Info")
	fr:Center()
	local item = Inventory.GetItemByClass(class)
	if !item then return end
	local info = item.Variations && item.Variations[class] || weapons.GetStored(class) || item
	local title = DankUI.CreateLabel(fr, Inventory.ClassToName(class), "dank_ui.large")
	title:SetPos(fr:GetWide() / 2 - title:GetWide() / 2, 35)
	local desc = DankUI.CreateLabel(fr, item.Description, "dank_ui.20")
	desc:SetPos(10, title.y + title:GetTall() + 5)
	local rarity = info.rarity || item.Rarity || Inventory.Rarities[class]
	local next_y = desc.y + desc:GetTall()
	if rarity then
		local lbl = DankUI.CreateLabel(fr, "Rarity: " .. Loot.IDToString[rarity], "dank_ui.20")
		lbl:SetPos(10, desc.y + desc:GetTall())
		local col = table.Copy(Inventory.RarityColors[rarity])
		col.a = 255
		lbl:SetColor(col)
		next_y = next_y + lbl:GetTall()
	end
	local mdl = vgui.Create("DModelPanel", fr)
	mdl:SetSize(fr:GetWide() - 20, fr:GetTall() - next_y - 10)
	mdl:SetPos(10, next_y)
	mdl:SetModel(info.model || info.WorldModel || item.Model)
	if info.Material || info.material then
		mdl:SetMaterial(info.material || info.Material)
	end
	if info.Color || info.color then
		mdl:SetColor(info.color || info.Color)
	end
	local min, max = mdl.Entity:GetRenderBounds()

	mdl:SetCamPos( Vector( 0.55, 0.55, 0.55 ) * min:Distance( max ) )
	mdl:SetLookAt( ( min + max ) / 2 )
	mdl.OnCursorEntered = function()
		shouldRoate = true
	end
	mdl.OnCursorExited = function()
		shouldRoate = false
	end
	local function newLayoutFunc(s, ent)
		if shouldRoate then
			local y = ent:GetAngles().y + 0.35
			ent:SetAngles(Angle( 0, y, 0 ))
		end
	end
	mdl.LayoutEntity = newLayoutFunc
end

local LAST_QUANTITY = 1

local function UnitCost(recipe)
	local cost = 0
	for class, amount in pairs(recipe.recipe) do
		local item = Inventory.GetItem(class) || Inventory.GetItemByClass(class)
		local rarity = item:GetRarity()
		if item.Variations && item.Variations[class] then
			rarity = item.Variations[class].rarity
		end
		cost = cost + Crafting.PricePerRarity[rarity] * amount
	end
	local skill = Cloud.Skills.All.crafting_discount
	local tier = Cloud.Skills.HasSkill("crafting_discount")
	local discount = skill and skill.tiers[tier]
	if discount then
		cost = cost - (cost * discount)
	end
	return cost
end

local function CraftLimit(recipe, cost)
	for quantity = Crafting.MaxBulk, 2, -1 do
		if Crafting.CanFit(LocalPlayer(), Inventory.Cache, recipe, quantity) && LocalPlayer():canAfford(cost * quantity) then
			return quantity
		end
	end
	return 1
end

local grey = Color(30, 30, 30, 200)
local function UpdatePreview(self, recipe, id)
	for k, v in pairs(self:GetChildren()) do
		if IsValid(v) then v:Remove() end
	end
	local title = DankUI.CreateLabel(self, recipe.name, "dank_ui.large")
	title:SetPos(self:GetWide() / 2 - title:GetWide() / 2, 5)
	local desc = DankUI.CreateLabel(self, recipe.description, "dank_ui.20")
	desc:SetPos(10, title.y + title:GetTall() + 10)
	local requirement
	if recipe.requirement and recipe.requirement.Text then
		requirement = DankUI.CreateLabel(self, recipe.requirement.Text, "dank_ui.20")
		requirement:SetColor(DankUI.Orange)
		requirement:SetPos(10, desc.y + desc:GetTall() + 5)
	end
	local divider = vgui.Create("dank_ui.divider", self)
	divider:SetPos(5, (requirement and requirement.y + requirement:GetTall() or desc.y + desc:GetTall()) + 10)
	local resource = DankUI.CreateLabel(self, "Resources Needed", "dank_ui.20")
	resource:SetPos(10, divider.y + divider:GetTall() + 10)
	local amount = DankUI.CreateLabel(self, "﹟", "dank_ui.20")
	amount:SetPos((self:GetWide() - 10) - (25 + amount:GetWide() / 2), resource.y)

	local craftH = 50
	local craftPad = 10
	local amountH = 36
	local amountY = self:GetTall() - craftH - craftPad * 2 - amountH
	local listTop = resource.y + resource:GetTall() + 5
	local listBottom = amountY - craftPad
	local cost = UnitCost(recipe)
	local limit = CraftLimit(recipe, cost)
	local quantity = math.Clamp(LAST_QUANTITY, 1, limit)

	local needed = vgui.Create("DPanel", self)
	needed:SetPos(10, listTop)
	needed:SetSize(self:GetWide() - 20, math.max(80, listBottom - listTop))
	local scroll = vgui.Create("dank_ui.scroll", needed)
	scroll:SetSize(needed:GetSize())
	local met_count = 0
	for class, amount in pairs(recipe.recipe) do
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetSize(scroll:GetWide(), 50)
		local btn = vgui.Create("DButton", pnl)
		btn:SetSize(scroll:GetWide() - 50, 50)
		btn:SetText(Inventory.ClassToName(class))
		btn.DoClick = function()
			Info(class)
		end
		local btn2 = vgui.Create("DButton", pnl)
		btn2:SetSize(50, 50)
		btn2:SetPos(btn.x + btn:GetWide(), 0)
		btn2:SetText("x"..amount * quantity)
		if MeetsRequirement(class, amount * quantity) then
			met_count = met_count + 1
		else
			btn2:SetEnabled(false)
		end
		scroll:AddItem(pnl)
	end

	local function AmountButton(text, wide, target)
		local button = vgui.Create("DButton", self)
		button:SetSkin("material_dark")
		button:SetSize(wide, amountH)
		button:SetText(text)
		button:SetEnabled(target != quantity)
		button.DoClick = function()
			LAST_QUANTITY = target
			self:Update(recipe, id)
		end
		return button
	end
	local amountLabel = DankUI.CreateLabel(self, "Amount", "dank_ui.20")
	amountLabel:SetPos(10, amountY + amountH / 2 - amountLabel:GetTall() / 2)
	local maxButton = AmountButton("Max", 70, limit)
	maxButton:SetPos(self:GetWide() - 10 - maxButton:GetWide(), amountY)
	local plus = AmountButton("+", 40, math.min(quantity + 1, limit))
	plus:SetPos(maxButton.x - 5 - plus:GetWide(), amountY)
	local quantityLabel = DankUI.CreateLabel(self, tostring(quantity), "dank_ui.20")
	quantityLabel:SetPos(plus.x - 35 - quantityLabel:GetWide() / 2, amountY + amountH / 2 - quantityLabel:GetTall() / 2)
	local minus = AmountButton("-", 40, math.max(quantity - 1, 1))
	minus:SetPos(plus.x - 110, amountY)

	local craft = vgui.Create("DButton", self)
	craft:SetSkin("material_dark")
	craft:SetSize(self:GetWide() - 20, craftH)
	craft:SetPos(10, self:GetTall() - craftH - craftPad)
	local price = DarkRP.formatMoney(cost * quantity)
	craft:SetText(quantity > 1 && "Craft " .. quantity .. "x (" .. price .. ")" || "Craft (" .. price .. ")")
	craft:SetEnabled(met_count >= table.Count(recipe.recipe))
	craft.DoClick = function()
		RunConsoleCommand("craft", id, quantity)
		self:GetParent():Close()
	end
	self.Think = function(s)
		if s.NextCheck and s.NextCheck > CurTime() then return end
		s.NextCheck = CurTime() + 0.25
		local met = 0
		for class, amount in pairs(recipe.recipe) do
			if MeetsRequirement(class, amount * quantity) then
				met = met + 1
			end
		end
		if met == met_count && CraftLimit(recipe, cost) == limit then return end
		s:Update(recipe, id)
	end
end

local LAST_PAGE
local LAST_RECIPE
net.Receive("Crafting.Menu", function()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * .8, ScrH() * .8)
	fr:Center()
	fr:SetTitle("Crafting")
	local menu = vgui.Create("token.menu", fr)
	menu:SetSize(fr:GetWide() * 0.6, fr:GetTall() - 30)
	menu:SetPos(0, 30)
	menu:AddDivider("- Player -")
	menu:SetLastPage(LAST_PAGE)
	menu.OnNewPage = function(s, page)
		LAST_PAGE = page
	end
	local preview = vgui.Create("DPanel", fr)
	preview:SetSize(fr:GetWide() - menu:GetWide(), menu:GetTall())
	preview:SetPos(menu.x + menu:GetWide(), 30)
	preview.Update = UpdatePreview
	local categories = {}
	for k, v in pairs(Crafting.Recipes) do
		if !categories[v.category] then
			categories[v.category] = {}
		end
		categories[v.category][k] = v
	end
	for cat, recipes in pairs(categories) do
		if !LAST_PAGE then 
			LAST_PAGE = cat 
			menu:SetLastPage(LAST_PAGE)
		end
		local panel = vgui.Create("DPanel", menu)
		menu:AddPage(cat, panel, function(panel)
			local tbl = vgui.Create("dank_ui.model_table", panel)
			tbl:SetSize(panel:GetSize())
			local w = (fr:GetTall() - 30) / 4
			tbl:SetRowHeight(w)
			tbl:SetItemsPerRow(math.floor(fr:GetTall() / w))
			for id, v in pairs(recipes) do
				local mdl, bg = tbl:AddModel(v.model, function()
					LAST_RECIPE = id
					LAST_QUANTITY = 1
					preview:Update(v, id)
				end, v.name)
				local item = Inventory.GetItemByClass(v.class)
				if !item then return end
				local info = item.Variations && item.Variations[v.class] || weapons.GetStored(v.class) || item
				if info.Material || info.material then
					mdl.Entity:SetMaterial(info.material || info.Material)
				end
				if info.Color || info.color then
					mdl:SetColor(info.color || info.Color)
				end
				local rarity = info.rarity || info.Rarity || (Inventory.Rarities[v.class] && Loot.StringToID[Inventory.Rarities[v.class]]) || 1
				local col = Inventory.RarityColors[rarity]
				bg.Paint = function(self, w, h)
					draw.Gradient(self, fr, w - 2, h - 2, grey, 0.2, "top", col, 1, 1)
					surface.SetDrawColor(DankUI.Outline)
					surface.DrawLine(w - 1, 0, w - 1, h)
				end
			end
			tbl:Finish()
		end)
	end
	if LAST_RECIPE && Crafting.Recipes[LAST_RECIPE] then
		preview:Update(Crafting.Recipes[LAST_RECIPE], LAST_RECIPE)
	end
end)
