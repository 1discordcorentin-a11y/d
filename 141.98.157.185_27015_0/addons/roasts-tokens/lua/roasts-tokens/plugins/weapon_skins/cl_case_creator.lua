-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/cl_case_creator.lua
local rarity_to_color = {
	['blue'] = Color(0, 0, 200, 20),
	['purple'] = Color(167, 0, 200, 20),
	['pink'] = Color(231, 2, 109, 20),
	['red'] = Color(200, 0, 0, 20),
	['yellow'] = Color(248, 223, 0, 20),
}

local default_case = {}
for k, v in pairs(Tokens.Skins.Rarities) do
	default_case[v] = {}
end

local current_case, rows
local save
local open_menus = {}

local function GetSkinsForClass(class)
	local items = {}
	for k, v in pairs(Tokens.Skins.All[class]) do
		if v.only_rp_cash && Tokens.Skins.IDToRarity[v.id] then
			local item = Tokens.GetItem(v.id)
			if item then
				table.insert(items, Tokens.GetItem(v.id))
			end
		end
	end
	return items
end

local function GetSkinsForRarity(rarity_chosen)
	local items = {}
	for id, rarity in pairs(Tokens.Skins.IDToRarity) do
		if rarity == rarity_chosen then
			local item = Tokens.GetItem(id)
			if item && item.IsOnlyRPCash then
				table.insert(items, item)
			end
		end
	end
	return items
end

local rarity = {
	["yellow"] = Color(255, 223, 0, 255),
	["red"] = Color(255, 0, 0, 200),
	["pink"] = Color(255, 20, 147, 200),
	["purple"] = Color(139, 0, 139, 200),
	["blue"] = Color(0, 100, 255, 200)
}

local function SkinMenu(itemz)
	local w, h = 0.8 * ScrW(), 0.8 * ScrH()
	if ScrW() < 1280 then
		w = ScrW()
		h = ScrH()
	end
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSkin("material_dark")
	fr:SetSize(w / 2, h)
	fr:Center()
	fr:SetTitle('Choose Item')
	open_menus[#open_menus + 1] = fr

	local offering = vgui.Create('tokens_items_panel', fr)
	offering:SetSize(fr:GetWide() - 20, fr:GetTall() - 30)
	offering:SetPos(10, 30)
	offering:SetDrawPrice(false)
	offering:SetColorBasedOnPrice(true)
	offering.GetColorFunc = function(item_id) return rarity[Tokens.Skins.IDToRarity[item_id]] end
	offering:AddItems(itemz)
	offering:SetTitle('Pick Skin')

	offering.OnItemPressed = function(self, itemID)
		local rarity = Tokens.Skins.IDToRarity[itemID]
		if rarity && IsValid(rows[rarity]) then
			rows[rarity]:AddItem(Tokens.GetItem(itemID), rarity)
		end
		fr:Close()
	end
end

local function Wepz(scroll)
	for k, v in pairs(Tokens.Skins.All) do
		local wep = weapons.Get(k)

		local btn = vgui.Create('DButton', scroll)
		btn:SetHeight(50)
		btn:SetText(wep.PrintName)
		btn.DoClick = function()
			SkinMenu(GetSkinsForClass(k))
		end

		local tbl = string.Explode(" ", wep.PrintName)
		table.insert(tbl, wep.PrintName)
		table.insert(tbl, k)

		btn.IDs = tbl
		btn.ID = k

		scroll:AddItem(btn)
	end
end

local function Raritiez(scroll)
	for k, v in ipairs(Tokens.Skins.Rarities) do
		local btn = vgui.Create('DButton', scroll)
		btn:SetHeight(50)
		btn:SetText(v)
		btn.DoClick = function()
			SkinMenu(GetSkinsForRarity(v))
		end		
		scroll:AddItem(btn)
	end
end

local function AddSkinMenu()
	local fr = vgui.Create('dank_ui.frame')
	fr:SetSize(600, 800)
	fr:SetTitle('Select Weapon')
	fr:Center()
	open_menus[#open_menus + 1] = fr

	local scroll = vgui.Create("dank_ui.searchable_list", fr)

	local btn = vgui.Create("DButton", fr)
	btn:SetSize(fr:GetWide() * 0.35, 30)
	btn:SetPos(fr.btnClose.x - btn:GetWide(), 0)
	btn:SetText('Search By Rarity')
	btn.DoClick = function()
		scroll.scroll:Reset()
		if btn:GetText() == 'Search By Rarity' then
			Raritiez(scroll)
			btn:SetText('Search By Weapon')
		else
			Wepz(scroll)
			btn:SetText('Search By Rarity')
		end
	end

	Wepz(scroll)

	scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)
	scroll:SetPos(0, 30)
end

local function UpdateFile(cases, value)
	if !file.IsDir("cloud_gaming", "DATA") then
		file.CreateDir("cloud_gaming")
	end
	if !file.IsDir("cloud_gaming/cases", "DATA") then
		file.CreateDir("cloud_gaming/cases")
	end
	file.Write("cloud_gaming/cases/" .. value .. '.dat', util.TableToJSON(cases))
end

local function CreatorMenu()
	current_case = table.Copy(default_case)
	rows = table.Copy(default_case)

	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.6, ScrH() * 0.9)
	fr:SetTitle('Case Creator')
	fr:Center()

	open_menus = {}
	fr.OnRemove = function()
		for _, m in ipairs(open_menus) do
			if IsValid(m) then m:Remove() end
		end
		open_menus = {}
	end

	local bg = vgui.Create("dank_ui.scroll", fr)
	bg:SetSize(fr:GetWide(), fr:GetTall() - 100)
	bg:SetPos(0, 30)

	local w, h = fr:GetWide(), bg:GetTall() / #Tokens.Skins.Rarities

	for k, v in pairs(Tokens.Skins.Rarities) do
		local row = vgui.Create("DPanel", bg)
		row:SetSize(w, h)
		row.Items = {}
		row.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, rarity_to_color[v])
		end
		row.AddItem = function(s, item, rarity)
			if row.Items[item:GetID()] then 
				Tokens.Notify('Item already added.')
				return 
			end

			if #current_case[rarity] >= 3 then 
				Tokens.Notify('3 items per row is the limit.')
				return 
			end

			local x = vgui.Create('tokens_itempanel', row)
			x:SetItem(item)
			x:SetSize(w / 3, h)
			x:SetPos(table.Count(row.Items) * w/3)
			row.Items[item:GetID()] = true
			table.insert(current_case[rarity], item:GetID())

			for rarityy, v in pairs(current_case) do
				if #v <= 0 then
					return
				end
			end

			save:SetEnabled(true)
		end

		rows[v] = row

		bg:AddItem(row)
	end

	local add = vgui.Create('DButton', fr)
	add:SetSize(fr:GetWide() / 2 - 15, 55)
	add:SetPos(10, fr:GetTall() - add:GetTall() - 10)
	add:SetText("Add Skin")
	add.DoClick = AddSkinMenu

	save = vgui.Create('DButton', fr)
	save:SetSize(add:GetSize())
	save:SetPos(add.x + add:GetWide() + 10, add.y)
	save:SetText("Save Case")
	save:SetEnabled(false)
	save.DoClick = function()
		local entry = vgui.Create('dank_ui.entry')
		entry:SetQuestion("Name Of Case")
		entry.OnYes = function(s, value)
			if value && value != "" then
				UpdateFile(current_case, value)
			end
			fr:Close()
		end
	end
end

local function MainMenu(fr)
	local lbl = DankUI.CreateLabel(fr, 'Custom Skin Cases', 'dank_ui.20')
	lbl:SetPos(fr:GetWide() / 2 - lbl:GetWide() / 2, 2.5)

	local bg = vgui.Create('DPanel', fr)
	bg:SetSize(fr:GetWide() - 20, fr:GetTall() - (lbl:GetTall() + 12.5))
	bg:SetPos(10, lbl:GetTall() + 5)

	local scroll = vgui.Create('dank_ui.searchable_list', bg)
	scroll:SetSize(bg:GetWide() - 20, bg:GetTall() - 80)
	scroll:SetPos(10, 10)

	local files, folders = file.Find('cloud_gaming/cases/*.dat', 'DATA')
	if #files <= 0 then
		local lbl = DankUI.CreateLabel(scroll, 'You have no custom cases', 'dank_ui.small')
		lbl:SetPos(scroll:GetWide() / 2 - lbl:GetWide() / 2, 40)
	else
		for k, v in pairs(files) do
			local btn = vgui.Create('DButton', scroll)
			btn:SetText(string.Explode('.', v)[1])
			btn:SetHeight(50)
			btn.ID = v
			btn.IDs = {v}
			btn.DoClick = function()
				local data = file.Read('cloud_gaming/cases/'..v, 'DATA')
				local case_data = util.JSONToTable(data)
				if Tokens.Skins.VerifyCase(case_data) then
					Tokens.DrawCaseUI(case_data)
				end
			end
			scroll:AddItem(btn)
		end
	end

	local create = vgui.Create('DButton', bg)
	create:SetSize(bg:GetWide() - 20, 50)
	create:SetPos(10, bg:GetTall() - create:GetTall() - 10)
	create:SetText('Create New Case')
	create.DoClick = function()
		CreatorMenu()
	end
end

hook.Add("Tokens.Menu.LoadOptions", "Tokens.Skins.DrawCreatorPanel", function()
	local panel = vgui.Create("DPanel", Tokens.Menu)
	Tokens.AddMenuOption("Creator", panel)
	MainMenu(panel)
end)

concommand.Add('case_creator', function()
	local fr = vgui.Create('dank_ui.frame')
	fr:SetTitle('Created Cases')
	fr:SetSize(ScrW() * 0.3, ScrH() * 0.5)
	fr:Center()

	MainMenu(fr)
end)
