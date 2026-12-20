-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/pages/cl_levels.lua
local function isGangDevQA()
	return Cloud.DevMode or Cloud.QAMode
end

local function runGiveGangWep(class)
	RunConsoleCommand("qa_give_gang_wep", class)
end

local function runGiveGangLevelLoadout(levelNum)
	RunConsoleCommand("qa_give_gang_level_loadout", tostring(levelNum))
end

local prestige_info = {
	["Level Reset"] = "Your gang level will reset to prestige %s, level 0.",
	["Prestige Unlock Token"] = "Your gang will get an prestige unlock token to spend.",
	["Permanently Unlock Level"] = "Choose a level to permanently unlock.",
	["Cost"] = function()
		local cost = Gangs.GetLevelPrice(25, Gangs.Cache.GetPrestige(LocalPlayer():GetGang()))
		return "The cost is " .. DarkRP.formatMoney(cost) .. " OR " .. math.ceil(cost/Gangs.Config.CreditToCash) .. " credits."
	end
}

local green = Color(50, 150, 50)

local function PrestigeMenu(gang, frame, price, level_num)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, 700)
	fr:SetTitle("Prestige")
	local prestige_to_enter = Gangs.Cache.GetPrestige(gang) + 1
	local info = DankUI.CreateLabel(fr, "Prestige " .. prestige_to_enter, "dank_ui.medium")
	info:SetPos(fr:GetWide() / 2- info:GetWide() / 2, 35)
	local divider = vgui.Create("dank_ui.divider", fr)
	divider:SetPos(150, info.y + info:GetTall() + 2.5)
	local next_y = divider.y + divider:GetTall() + 10
	for k, v in pairs(prestige_info) do
		if isfunction(v) then
			v = v()
		end

		local btn = vgui.Create("DPanel", fr)
		btn:SetSize(fr:GetWide() - 30, 50)
		btn:SetPos(15, next_y)
		local title = DankUI.CreateLabel(btn, k, "dank_ui.20")
		title:SetPos(btn:GetWide() / 2-  title:GetWide() / 2, 2.5)
		local desc = DankUI.CreateLabel(btn, string.format(v, prestige_to_enter), "dank_ui.small")
		desc:SetPos(btn:GetWide() / 2 - desc:GetWide() / 2, title.y + title:GetTall())
		btn:SetTall(desc.y + desc:GetTall() + 5)
		next_y = next_y + btn:GetTall() + 5
	end
	local divider = vgui.Create("dank_ui.divider", fr)
	divider:SetPos(5, next_y + 5)
	local btn = vgui.Create("DButton", fr)
	btn:SetSize(fr:GetWide() / 2 - 15, 50)
	btn:SetPos(10, divider:GetTall() + divider.y + 10)
	btn:SetText("Enter Prestige (" .. DarkRP.formatMoney(price) .. ")")

	local credit_cost = math.ceil(price/Gangs.Config.CreditToCash)
	local function func(payMode)
		local entry = vgui.Create("dank_ui.entry")
		entry:SetQuestion("What level would you like to permanently unlock?")
		entry:SetNumeric(true)
		entry.OnYes = function(s, value)
			local canPay = payMode == "credits" && Gangs.Cache.GetCredits(gang) >= credit_cost
				|| payMode == "bank" && Gangs.Cache.GetBankBalance(gang) >= price
				|| payMode == "cash" && LocalPlayer():canAfford(price)
			if canPay then
				local arg2 = payMode == "credits" && "y" || payMode == "bank" && "b" || "n"
				RunConsoleCommand("gw_level_up", level_num, arg2, math.Round(tonumber(value)))
				fr:Close()
				frame:Close()
			else
				Gangs.Term("cannot_afford")
			end
			entry:Remove()
		end
	end
	btn.DoClick = function()
		func("cash")
	end
	local btn2 = vgui.Create("DButton", fr)
	btn2:SetSize(btn:GetSize())
	btn2:SetPos(btn.x + btn:GetWide() + 10, divider:GetTall() + divider.y + 10)
	btn2:SetText("Enter Prestige (" .. credit_cost.. " credits)")
	btn2.DoClick = function()
		func("credits")
	end
	local btn3 = vgui.Create("DButton", fr)
	btn3:SetSize(fr:GetWide() - 20, 50)
	btn3:SetPos(10, btn.y + btn:GetTall() + 10)
	btn3:SetText("Enter Prestige (Gang bank: " .. DarkRP.formatMoney(price) .. ")")
	btn3.DoClick = function()
		func("bank")
	end
	
	fr:SetTall(btn3.y + btn3:GetTall() + 10)
	fr:Center() 
end

local function DrawCallingCards(fr, options, do_click)
	local tbl = vgui.Create("dank_ui.item_table", fr)
	tbl:SetSize(fr:GetWide(), fr:GetTall() - 30)
	tbl:SetPos(0, 30)
	tbl:SetRowHeight(64 + 5)
	tbl:SetItemsPerRow(3)
	local items = {}
	for id, option in pairs(options) do
		local item = vgui.Create("DButton", tbl)
		item:SetSize(math.Round(tbl:GetWide() / tbl.items_per_row), tbl.height)
		item:SetText("")
		item.Paint = function(s, w, h)
			draw.WebImage(option, 2.5, 2.5, w - 5, 64, Color(255, 255, 255, s:IsHovered() && 255 || 100))
		end
		item.DoClick = function() do_click(id) end
		table.insert(items, item)
	end
	tbl:AddItems(items)
end

local function GetPrestigePermaDesc(class, option, wep)
	if istable(option) and option.desc and option.desc != "" then
		return option.desc
	end
	return ""
end

local function DrawWeapons(fr, options, do_click)
	local tbl = vgui.Create("dank_ui.model_table", fr)
	tbl:SetSize(fr:GetWide(), fr:GetTall() - 30)
	tbl:SetPos(0, 30)
	tbl:SetRowHeight((fr:GetTall() - 30) / 2)
	tbl:SetItemsPerRow(3)
	fr.OnClose = function()
		if IsValid(tbl.hoverTip) then
			tbl.hoverTip:Remove()
		end
	end
	for id, option in pairs(options) do
		local wep = weapons.GetStored(id) || weapons.Get(id)
		if !wep then continue end
		tbl:AddModel(wep.WorldModel, function()
			if isGangDevQA() then
				local menu = DermaMenu()
				menu:AddOption("Give", function()
					runGiveGangWep(id)
				end)
				if do_click then
					menu:AddOption("Unlock / Equip", function()
						do_click(id)
					end)
				end
				menu:Open()
				return
			end
			if do_click then
				do_click(id)
			end
		end, wep.PrintName, GetPrestigePermaDesc(id, option, wep))
	end
	tbl:Finish()
end

local shouldRoate = false
local function newLayoutFunc(s, ent)
	if shouldRoate then
		local z = ent:GetAngles().z + 0.35
		ent:SetAngles(Angle( 0, 0, z ))
	end
end

local function GangSignMaterial(fr, options, do_click, btn_txt)
	local sign = vgui.Create("DModelPanel", fr)
	sign:SetSize(fr:GetWide() * 0.5, fr:GetTall() - 80)
	sign:SetPos(fr:GetWide() * 0.5, 30)
	sign:SetModel("models/hunter/plates/plate1x1.mdl")
	sign:SetCamPos(Vector(0, 0, 90))
	sign:SetFOV(50)
	sign.OnMousePressed = function()
		shouldRoate = !shouldRoate
	end

	local selected_material

	local unlock = vgui.Create("DButton", fr)
	unlock:SetSize(sign:GetWide(), 50)
	unlock:SetPos(fr:GetWide() * 0.5, sign.y + sign:GetTall())
	unlock:SetText(btn_txt || "Unlock")
	unlock.DoClick = function()
		if selected_material then
			do_click(selected_material)
		end
	end
	
	sign.Entity:SetMaterial("phoenix_storms/gear")
	sign.LayoutEntity = newLayoutFunc

	local tbl = vgui.Create("dank_ui.item_table", fr)
	tbl:SetSize(fr:GetWide() * 0.5, fr:GetTall())
	tbl:SetPos(0, 30)
	tbl:SetRowHeight(70)
	tbl:SetItemsPerRow(3)
	local items = {}
	for _, option in pairs(options) do
		local item = vgui.Create("DButton", tbl)
		item:SetSize(math.Round(tbl:GetWide() / tbl.items_per_row), tbl.height)
		item:SetText("")
		item:SetMaterial(option)
		item.DoClick = function()
			sign.Entity:SetMaterial(option)
			selected_material = option
		end
		table.insert(items, item)
	end
	tbl:AddItems(items)
end

local function GetAccessories(filter_tbl)
	local accessories = {}
	for id, accessory in pairs(Gangs.Accessories) do
		if filter_tbl && !filter_tbl[id] then continue end
		table.insert(accessories, accessory)
	end
	return accessories 
end

local function canDevUnlockPrestigeCosmetic(item_id)
	return (Cloud.DevMode || Cloud.QAMode) && Gangs && Gangs.PrestigeAccessoryIds && Gangs.PrestigeAccessoryIds[item_id]
end

local function TokenItemsPanel(fr, options, do_click, actionText)
	actionText = actionText || "Unlock"

	local pnl = vgui.Create("DPanel", fr)
	pnl:SetSize(fr:GetWide(), fr:GetTall() - 30)
	pnl:SetPos(0, 30)
	pnl.Paint = function() end

	local previewW = math.floor(pnl:GetWide() * 0.42)
	local listW = pnl:GetWide() - previewW - 5

	local preview = vgui.Create("tokens_playerpreview", pnl)
	preview:SetSize(previewW, pnl:GetTall())
	preview:SetPos(0, 0)
	preview:SetFOV(28)
	preview:SetZ(38)

	local title = DankUI.CreateLabel(preview, "Select an item", "dank_ui.small")
	title:SetPos(10, 10)

	local selectedItemId
	local actionBtn = vgui.Create("DButton", preview)
	actionBtn:SetSize(preview:GetWide() - 20, 40)
	actionBtn:SetPos(10, preview:GetTall() - 50)
	actionBtn:SetText("Select an item")
	actionBtn:SetEnabled(false)
	actionBtn:SetSkin("material_dark")
	actionBtn.DoClick = function()
		if selectedItemId then
			do_click(selectedItemId)
		end
	end

	local function onPreviewItem(item, mdl, items)
		if !item then return end
		title:SetText(item:GetName())
		title:SizeToContents()
		selectedItemId = item:GetID()
		actionBtn:SetEnabled(true)
		actionBtn:SetText(actionText)
	end

	function preview:UpdateItems(item, mdl, items)
		self:SetHat(false)
		self:SetMask(false)
		if item && item.IsAccessory then
			if item:GetSlot() == "hat" then
				self:SetHat(item:GetID())
			elseif item:GetSlot() == "mask" then
				self:SetMask(item:GetID())
			end
			if self.Weapon then self:RemoveWeapon() end
			self:NewIdlePose()
		end
		onPreviewItem(item, mdl, items)
	end

	local items = vgui.Create("tokens_items_panel", pnl)
	items:SetNonManageable(true)
	items:SetSize(listW, pnl:GetTall())
	items:SetPos(previewW + 5, 0)
	items:SetDrawPrice(false)
	items:SetItemsPerRow(4)
	items:SetTitle("Exclusive Items")
	items:SetPreview(preview)
	items:AddItems(options)
	if table.Count(options) == 0 then
		items:DrawNothingPanel()
	end
end

local function GetItemsOfType(typ)
	local items = Gangs.Cache.GetItems(LocalPlayer():GetGang())
	local shopOptions = Gangs.Config.PrestigeShop[typ].options
	local found = {}
	for k, item_id in pairs(items) do
		local item = shopOptions[item_id] || (table.HasValue(shopOptions, item_id) && item_id)
		if item then
			found[item_id] = item
		elseif Gangs.Exclusives then
			if typ == "weapon" and Gangs.Exclusives.IsStaffWeapon(item_id) then
				found[item_id] = true
			elseif typ == "swep" and Gangs.Exclusives.IsStaffSwep(item_id) then
				found[item_id] = Gangs.Exclusives.StaffSweps[item_id]
			elseif typ == "weapon"
				and Gangs.Exclusives.IsAssignableWeaponClass(item_id)
				and not shopOptions[item_id]
				and not (Gangs.Exclusives.IsStaffSwep and Gangs.Exclusives.IsStaffSwep(item_id)) then
				found[item_id] = true
			elseif typ == "swep"
				and Gangs.Exclusives.IsAssignableWeaponClass(item_id)
				and not shopOptions[item_id]
				and Gangs.Exclusives.IsStaffSwep(item_id) then
				found[item_id] = Gangs.Exclusives.StaffSweps[item_id]
			end
		end
	end
	if typ == "cosmetic" && (Cloud.DevMode || Cloud.QAMode) && Gangs && Gangs.PrestigeAccessoryIds then
		for id in pairs(Gangs.PrestigeAccessoryIds) do
			if !found[id] then
				local item = Gangs.Config.PrestigeShop[typ].options[id]
				if item then
					found[id] = item
				end
			end
		end
	end
	return found
end

local function DrawPlayerModels(fr, options, do_click, txt)
	local gang = LocalPlayer():GetGang()
	local data = {}
	local models = {}
	if options[1] && istable(options[1]) then
		for k, v in pairs(options) do
			local mdl, skin_id, bodygroups = Gangs.Exclusives.ModelRowParts(v)
			if mdl then
				table.insert(models, mdl)
				data[k] = {skin_id=skin_id, bodygroups=bodygroups}
			end
		end
	else
		models = options
	end
	local remove = vgui.Create("DButton", fr)
	remove:SetSize(100, 30)
	remove:SetPos(fr.btnClose.x - remove:GetWide(), 0)
	remove:SetText("No Model")
	remove.DoClick = function()
		RunConsoleCommand("playermodel_remove")
		fr:Close()
	end
	PlayerModel.Draw(fr, models, data, function(model, skin_id, bodygroups, index)
		if txt == "Equip" then
			net.Start("Gangs.EquipPlayerModel")
				net.WriteString(model)
				net.WriteUInt(index, 3)
			net.SendToServer()
			fr:Close()
		else
			local confirm = vgui.Create("dank_ui.confirm")
			confirm:SetQuestion("Are you sure you want to unlock this player model?")
			confirm.OnYes = function()
				confirm:Remove()
				if table.HasValue(Gangs.Cache.GetItems(gang), model) then
					Gangs.Notify("Your gang already owns this item.")
					return
				end
				if Gangs.Cache.GetPrestigeTokens(gang) < 1 then
					Gangs.Notify("Your gang does not have any prestige tokens.")
					return
				end
				net.Start("Gangs.PlayerModel")
					net.WriteString(model)
					if skin_id then
						net.WriteBit(1)
						net.WriteUInt(skin_id, 8)
					else
						net.WriteBit(0)
					end
					if bodygroups then
						net.WriteBit(1)
						net.WriteTable(bodygroups)
					else
						net.WriteBit(0)
					end
				net.SendToServer()
				fr:Close()
			end
		end
	end, txt)
end

local types = {
	["calling_card"] = {func=DrawCallingCards, txt="calling card"},
	["cosmetic"] = {func=TokenItemsPanel, parse=GetAccessories, txt="cosmetic"},
	["gang_sign_material"] = {func=GangSignMaterial, txt="material"},
	["weapon"] = {func=DrawWeapons, txt="weapon"},
	["swep"] = {func=DrawWeapons, txt="swep"},
	["player_model"] = {func=DrawPlayerModels, txt="model"},
}

local auto_equip = CreateClientConVar("gang_auto_equip", 0, true)

local function InventoryMenu(fr, typ)
	local tbl = types[typ]
	if !tbl then return end
	local items = typ == "player_model" && Gangs.Cache.GetPlayerModels(LocalPlayer():GetGang()) || GetItemsOfType(typ)
	tbl.func(fr, tbl.parse && tbl.parse(items) || items, function(item_id)
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Are you sure you want to equip this " .. tbl.txt .. "?")
		confirm.OnYes = function()
			RunConsoleCommand("gw_equip_item", typ, item_id)
			if typ == "weapon" || typ == "swep" then
				auto_equip:SetBool(true)
			end
			confirm:Remove()
		end
	end, "Equip")
end

local spacing = 20
local red = table.Copy(DankUI.Red)
red.a = 100
local pnl_col = table.Copy(DankUI.Panel)
pnl_col.a = 255
local prestige_shop_row_h = 88

local function PrestigeShop(gang, pnl)
	local color = Gangs.GetUIColor(gang)
	color.a = 100

	local scroll = vgui.Create("dank_ui.scroll", pnl)
	scroll:SetPos(0, 0)
	scroll:SetSize(pnl:GetWide(), pnl:GetTall())
	scroll:SetPadding(7)

	for k, v in pairs(Gangs.Config.PrestigeShop) do
		local item = vgui.Create("DPanel", scroll:GetCanvas())
		item:SetWide(scroll:GetWide() - 12)
		item:SetTall(prestige_shop_row_h)
		scroll:AddItem(item)
		local title = DankUI.CreateLabel(item, v.name .. (v.limit && (" (Limit: " .. v.limit..")") || ""), "dank_ui.20")
		title:SetPos(item:GetWide() / 2 - title:GetWide() / 2, 2.5)
		item.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, pnl_col)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
			draw.RoundedBox(0, 0, 0, w, title.y + title:GetTall() + 2.5, color) 
		end
		if v.custom_calling_card then
			local descY = title.y + title:GetTall() + 8
			local descBlockH = 0
			if v.description then
				local desc = DankUI.CreateLabel(item, v.description, "dank_ui.small")
				desc:SizeToContents()
				desc:SetPos(item:GetWide() / 2 - desc:GetWide() / 2, descY + descBlockH)
				descBlockH = descBlockH + desc:GetTall() + 8
			end
			local btn = vgui.Create("DButton", item)
			btn:SetSize(item:GetWide() - spacing * 2, 36)
			btn:SetPos(spacing, descY + descBlockH)
			btn:SetText("Unlock")
			btn.DoClick = function()
				local confirm = vgui.Create("dank_ui.confirm")
				confirm:SetQuestion("Are you sure you want to buy this?")
				confirm.OnYes = function()
					confirm:Remove()
					if Gangs.Cache.GetPrestigeTokens(gang) < 1 then
						Gangs.Notify("Your gang does not have any prestige tokens.")
						return
					end
					RunConsoleCommand("gw_prestige_token", k)
				end
			end
			local rowH = math.max(prestige_shop_row_h, descY + descBlockH + btn:GetTall() + 10)
			item:SetTall(rowH)
		elseif v.options then
			local browseLocked = v.browse_locked == true
			local btn = vgui.Create("DButton", item)
			btn:SetSize(item:GetWide() / 2 - (spacing * 1.5), item:GetTall() - title:GetTall() - (spacing * 2))
			btn:SetPos(spacing, title.y + title:GetTall() + spacing)
			btn:SetText(browseLocked && "Coming soon" || "Browse")
			btn:SetEnabled(!browseLocked)
			if !browseLocked then
				btn.DoClick = function()
					local fr = vgui.Create("dank_ui.frame")
					fr:SetSize(k == "cosmetic" && ScrW() * 0.65 || ScrW() * 0.5, k == "cosmetic" && ScrH() * 0.65 || ScrH() * 0.6)
					fr:SetTitle("Browse")
					fr:Center()
					local tbl = types[k]
					if !tbl then return end
					tbl.func(fr, tbl.parse && tbl.parse() || v.options, function(item_id)
						local confirm = vgui.Create("dank_ui.confirm")
						confirm:SetQuestion("Are you sure you want to unlock this " .. tbl.txt .. "?")
						confirm.OnYes = function()
							confirm:Remove()
							if table.HasValue(Gangs.Cache.GetItems(gang), item_id) then
								Gangs.Notify("Your gang already owns this item.")
								return
							end
							if !canDevUnlockPrestigeCosmetic(item_id) && Gangs.Cache.GetPrestigeTokens(gang) < 1 then
								Gangs.Notify("Your gang does not have any prestige tokens.")
								return
							end
							RunConsoleCommand("gw_prestige_token", k, item_id)
							fr:Close()
						end
					end)
				end
			end
			local inv = vgui.Create("DButton", item)
			inv:SetSize(btn:GetSize())
			inv:SetPos(btn.x + btn:GetWide() + spacing, btn.y)
			inv:SetText("Inventory")
			inv.DoClick = function()
				local fr = vgui.Create("dank_ui.frame")
				fr:SetSize(k == "cosmetic" && ScrW() * 0.65 || ScrW() * 0.5, k == "cosmetic" && ScrH() * 0.65 || ScrH() * 0.6)
				fr:SetTitle("Inventory")
				fr:Center()
				InventoryMenu(fr, k)
			end
			if v.equip_only then
				btn:SetVisible(false)
				inv:SetSize(item:GetWide() - spacing * 2, btn:GetTall())
				inv:SetPos(spacing, title.y + title:GetTall() + spacing)
			end
		else
			local btn = vgui.Create("DButton", item)
			btn:SetSize(item:GetWide() - spacing, item:GetTall() - title:GetTall() - (spacing * 2))
			btn:SetPos(item:GetWide() / 2 - btn:GetWide() / 2, title.y + title:GetTall() + spacing)
			btn:SetText("Unlock")
			btn.DoClick = function()
				local confirm = vgui.Create("dank_ui.confirm")
				confirm:SetQuestion("Are you sure you want to unlock "..v.name.." for\nyour gang?")
				confirm.OnYes = function()
					confirm:Remove()
					if table.HasValue(Gangs.Cache.GetItems(gang), k) then
						Gangs.Notify("Your gang already owns this item.")
						return
					end
					if Gangs.Cache.GetPrestigeTokens(gang) < 1 then
						Gangs.Notify("Your gang does not have any prestige tokens.")
						return
					end
					RunConsoleCommand("gw_prestige_token", k)
				end
			end
		end
	end
end

local function PrestigeLevelUI(frame, pnl2, k, v)
	local gang = LocalPlayer():GetGang()
	local prestige_to_enter = Gangs.Cache.GetPrestige(gang) + 1
	local color
	local txt 
	if prestige_to_enter > 10 then
		color = Gangs.PrestigeColors[10]
		txt = "Max Prestige"
	else
		color = Gangs.PrestigeColors[prestige_to_enter]
		txt = "Ready To Prestige"
	end
	color.a = 50 
	local name = DankUI.CreateLabel(pnl2, txt, "dank_ui.20")
	name:SetPos(pnl2:GetWide() / 2 - name:GetWide() / 2, 5)
	local divider = vgui.Create("dank_ui.divider", pnl2)
	divider:SetPos(100, name.y + name:GetTall() + 5)
	local btn = vgui.Create("DButton", pnl2)
	btn:SetSize(pnl2:GetWide() - 20, 60)
	btn:SetPos(pnl2:GetWide() / 2 - btn:GetWide() / 2, divider.y + divider:GetTall() + 10)
	if prestige_to_enter > 10 then
		btn:SetText("Maxed Out")
		btn:SetEnabled(false)
	else
		btn:SetText("Prestige Info")
	end
	btn.Style = function(self, w, h, col)
		DankUI.Element.MovingGradient(self, w, h, color, 0.25, 0.75, false, false, true, true, 6)
	end
	btn.DoClick = function()
		PrestigeMenu(gang, frame, Gangs.GetLevelPrice(25, Gangs.Cache.GetPrestige(gang)), k)
	end
	btn.Font = "dank_ui.20"
	pnl2:SetTall(btn.y + btn:GetTall() + 10)
	return pnl2
end

local unlocked_col = Color(30, 30, 30, 100)

function Gangs.CreateLevelsPage(frame, panel)
	local gang = LocalPlayer():GetGang()
	local pnl = vgui.Create("DPanel", panel)
	pnl:SetSize(panel:GetWide() / 2 - 7.5, (panel:GetTall() - (50 + 15)) * 0.25)
	pnl:SetPos(5, 5)

	local current_lvl = DankUI.CreateLabel(pnl, "Prestige " .. Gangs.Cache.GetPrestige(gang) .. " | Level " .. Gangs.Cache.GetLevel(gang), "dank_ui.30")
	current_lvl:SetPos(pnl:GetWide() / 2 - current_lvl:GetWide() / 2, 5)
	pnl:SetTall(current_lvl.y + current_lvl:GetTall() + 5)

	local pnl2 = vgui.Create("DPanel", panel)
	pnl2:SetSize(pnl:GetWide(), panel:GetTall() * 0.6)
	pnl2:SetPos(pnl.x, pnl:GetTall() + pnl.y + 5)

	local pnl3 = vgui.Create("DPanel", panel)

	pnl3.Paint = function() end

	local scroll2 = vgui.Create("dank_ui.scroll", pnl3)
	local all_levels = DankUI.CreateLabel(pnl3, "All Levels", "dank_ui.medium")

	local k = Gangs.Cache.GetLevel(gang) + 1
	local v = Gangs.Config.Levels[k]
	if v.prestige then
		PrestigeLevelUI(frame, pnl2, k, v)
	else
		local title_pnl = vgui.Create("DPanel", pnl2)
		title_pnl:SetSize(pnl2:GetWide(), 50)

		local lvl = DankUI.CreateLabel(title_pnl, "Next Level: " .. k, "dank_ui.medium")
		lvl:SetPos(title_pnl:GetWide() / 2 - lvl:GetWide() / 2, title_pnl:GetTall() / 2 - lvl:GetTall() / 2)

		local name = DankUI.CreateLabel(pnl2, v.name, "dank_ui.small")
		name:SetPos(pnl2:GetWide() / 2 - name:GetWide() / 2, title_pnl.y + title_pnl:GetTall() + 10)
		
		local price = Gangs.GetLevelPrice(k, Gangs.Cache.GetPrestige(gang))

		local credit_cost = math.ceil(price/Gangs.Config.CreditToCash)

		local buy = vgui.Create("DButton", pnl2)
		buy:SetSize(pnl2:GetWide() / 2 - 15, 50)
		buy:SetPos(10, name.y + name:GetTall() + 10)
		buy:SetText("Unlock Level " .. k .. " ("..DarkRP.formatMoney(price) .. ")")
		local color = Gangs.GetUIColor(gang)
		color.a = 50
		buy.Style = function(self, w, h, col)
			DankUI.Element.MovingGradient(self, w, h, color, 0.25, 0.75, false, false, true, true, 6)
		end
		local buy2 = vgui.Create("DButton", pnl2)
		local buy3 = vgui.Create("DButton", pnl2)
		local function UpdateFunc(payMode)
			local entry = vgui.Create("dank_ui.confirm")
			entry:SetQuestion("Are you sure you want to unlock this level?")
			entry.OnYes = function()
				price = Gangs.GetLevelPrice(k, Gangs.Cache.GetPrestige(gang))
				credit_cost = math.ceil(price/Gangs.Config.CreditToCash)

				entry:Remove()
				local canPay = payMode == "credits" && Gangs.Cache.GetCredits(gang) >= credit_cost
					|| payMode == "bank" && Gangs.Cache.GetBankBalance(gang) >= price
					|| payMode == "cash" && LocalPlayer():canAfford(price)
				if canPay then
					local arg2 = payMode == "credits" && "y" || payMode == "bank" && "b" || "n"
					RunConsoleCommand("gw_level_up", k, arg2)
					k = k + 1
					v = Gangs.Config.Levels[k]
					current_lvl:SetText("Prestige " .. Gangs.Cache.GetPrestige(gang) .. " | Level " .. k - 1)
					current_lvl:SizeToContents()
					current_lvl:SetPos(pnl:GetWide() / 2 - current_lvl:GetWide() / 2, 5)
					if k == 25 then
						for k, v in pairs(pnl2:GetChildren()) do
							if IsValid(v) then
								v:Remove()
							end
						end
						local pnl69 = PrestigeLevelUI(frame, pnl2, k, Gangs.Config.Levels[k])
						pnl3:SetPos(pnl3.x, pnl69.y + pnl69:GetTall() + 5)
						pnl3:SetTall(panel:GetTall() - pnl3.y - 5)
						local space = all_levels.y + all_levels:GetTall()
						scroll2:SetSize(pnl3:GetWide(), pnl3:GetTall() - space)
						scroll2:SetPos(0, space + 5)
						return
					end
					lvl:SetText("Next Level: " .. k)
					lvl:SizeToContents()
					name:SetText(v.name)
					name:SizeToContents()
					name:SetPos(pnl2:GetWide() / 2 - name:GetWide() / 2, title_pnl.y + title_pnl:GetTall() + 10)
					buy:SetText("Unlock Level " .. k .. " ("..DarkRP.formatMoney(price) .. ")")
					credit_cost = math.ceil(price/Gangs.Config.CreditToCash)
					buy2:SetText("Unlock Level " .. k .. " ("..credit_cost.. " credits)")
					buy3:SetText("Unlock Level " .. k .. " (Gang bank: " .. DarkRP.formatMoney(price) .. ")")
					buy:SetPos(10, name.y + name:GetTall() + 10)
					buy2:SetPos(buy.x + buy:GetWide() + 10, name.y + name:GetTall() + 10)
					buy3:SetPos(10, buy.y + buy:GetTall() + 10)
					pnl2:SetTall(buy3.y + buy3:GetTall() + 15)
				else
					Gangs.Term("cannot_afford")
				end
			end
		end
		buy.DoClick = function()
			UpdateFunc("cash")
		end
		buy2:SetSize(buy:GetSize(), 50)
		buy2:SetPos(buy.x + buy:GetWide() + 10, name.y + name:GetTall() + 10)
		buy2:SetText("Unlock Level " .. k .. " ("..credit_cost.. " credits)")
		local color = Gangs.GetUIColor(gang)
		color.a = 50
		buy2.Style = function(self, w, h, col)
			DankUI.Element.MovingGradient(self, w, h, color, 0.25, 0.75, false, false, true, true, 6)
		end
		buy2.DoClick = function()
			UpdateFunc("credits")
		end
		buy3:SetSize(pnl2:GetWide() - 20, 50)
		buy3:SetPos(10, buy.y + buy:GetTall() + 10)
		buy3:SetText("Unlock Level " .. k .. " (Gang bank: " .. DarkRP.formatMoney(price) .. ")")
		buy3.Style = function(self, w, h, col)
			DankUI.Element.MovingGradient(self, w, h, color, 0.25, 0.75, false, false, true, true, 6)
		end
		buy3.DoClick = function()
			UpdateFunc("bank")
		end
		pnl2:SetTall(buy3.y + buy3:GetTall() + 15)
	end

	pnl3:SetSize(pnl:GetWide(), panel:GetTall() - (pnl:GetTall() + pnl2:GetTall() + 20))
	pnl3:SetPos(pnl.x, pnl2:GetTall() + pnl2.y + 5)

	all_levels:SetPos(pnl3:GetWide() / 2 - all_levels:GetWide() / 2, 5)
	
	local space = all_levels.y + all_levels:GetTall()
	scroll2:SetSize(pnl3:GetWide(), pnl3:GetTall() - (space + 7.5))
	scroll2:SetPos(0, space + 5)
	scroll2:SetPadding(10)

	local permanent_levels = Gangs.Cache.GetPermanentLevels(gang)
	for k, v in SortedPairs(Gangs.Config.Levels) do
		local lvl_pnl = vgui.Create("DPanel", scroll2)
		lvl_pnl:SetTall(100)
		scroll2:AddItem(lvl_pnl)
		local text ="Level " .. k

		local title_pnl = vgui.Create("DPanel", lvl_pnl)
		title_pnl:SetSize(lvl_pnl:GetWide(), 50)

		if permanent_levels[k] || Gangs.Cache.GetLevel(gang) >= k then
			title_pnl.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, unlocked_col)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			text = text.. " [Unlocked]"
		end

		if v.prestige then
			lvl_pnl.Style = function(self, w, h, col)
				draw.BottomGradient(self, scroll2, w, h, Color(255,215,0, 100), 0.5)
			end
		end

		local lvl = DankUI.CreateLabel(title_pnl, text, "dank_ui.20")
		lvl:SetPos(title_pnl:GetWide() / 2 - lvl:GetWide() / 2, title_pnl:GetTall() / 2 - lvl:GetTall() / 2)

		local name = DankUI.CreateLabel(lvl_pnl, v.name, "dank_ui.small")
		name:SetPos(lvl_pnl:GetWide() / 2 - name:GetWide() / 2, title_pnl.y + title_pnl:GetTall() + 10)
		lvl_pnl:SetTall(name.y + name:GetTall() + 15)

		if isGangDevQA() and v.loadout then
			local giveBtn = vgui.Create("DButton", title_pnl)
			giveBtn:SetSize(50, title_pnl:GetTall() - 10)
			giveBtn:SetPos(title_pnl:GetWide() - giveBtn:GetWide() - 5, 5)
			giveBtn:SetText("Give")
			giveBtn:SetSkin("material_dark")
			giveBtn.DoClick = function()
				runGiveGangLevelLoadout(k)
			end
		end
	end

	local token_panel = vgui.Create("DPanel", panel)
	token_panel:SetSize(pnl:GetWide(), 50)
	token_panel:SetPos(pnl.x + pnl:GetWide() + 5, 5)
	local tkns = DankUI.CreateLabel(token_panel, "Prestige Tokens: " .. Gangs.Cache.GetPrestigeTokens(gang), "dank_ui.30")
	tkns:SetPos(5, 5)
	local info = vgui.Create("DButton", token_panel)
	info:SetSize(token_panel:GetWide() * 0.25, token_panel:GetTall() - 15)
	info:SetPos(token_panel:GetWide() - info:GetWide() - 7.5, 7.5)
	info:SetText("Info")
	info.DoClick = function()
		local fr = vgui.Create("dank_ui.frame")
		fr:SetTitle("Info ")
		fr:SetSize(550, 300)
		fr:Center()
		local lbl = DankUI.CreateLabel(fr, "In this store you can use tokens earned from\nprestiging to unlock exclusive permanent items\nfor members apart of your gang.\n\nIf members leave/get kicked they lose their items.\n\nAfter prestiging max rank/member slots do not change.\n\nPermanently unlocking a level means you get the benefits\nbut still have to pay for it again to prestige.",
		"dank_ui.20")
		lbl:SetPos(5, 30)
	end
	token_panel:SetTall(tkns.y + tkns:GetTall() + 5)
	local prestige_token_pnl = vgui.Create("DPanel", panel)
	prestige_token_pnl.Paint = function() end
	prestige_token_pnl:SetSize(token_panel:GetWide(), panel:GetTall() - (token_panel:GetTall() + 15))
	prestige_token_pnl:SetPos(token_panel.x, token_panel.y + token_panel:GetTall() + 5)
	PrestigeShop(gang, prestige_token_pnl)
end
