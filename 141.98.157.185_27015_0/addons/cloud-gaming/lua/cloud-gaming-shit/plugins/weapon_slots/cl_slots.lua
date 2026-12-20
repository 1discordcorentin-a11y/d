-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/weapon_slots/cl_slots.lua
WeaponSlots = WeaponSlots || {}

local function UpdateFile()
	if !file.IsDir("cloud_gaming", "DATA") then
		file.CreateDir("cloud_gaming")
	end
	file.Write("cloud_gaming/weapon_slots.dat", util.TableToJSON(WeaponSlots))
end

local function ChangeWeaponSlot(real_wep, slot, slot_pos)
	real_wep.Slot = slot
	real_wep.SlotPos = slot_pos
	if slot_pos then
		WeaponSlots[real_wep.ClassName] = {slot, slot_pos}
	end
	UpdateFile()
	Cloud.Notify("Weapon slot updated. Respawn to apply updates.")
end

local function AllWeapons()
	GunMenu.Create("Weapon Slots", function(v)
		local fr = vgui.Create("dank_ui.frame")
		fr:SetSize(200, 300)
		fr:Center()
		fr:SetTitle(v.ClassName)

		local slot = v.Slot + 1
		local lbl = DankUI.CreateLabel(fr, "Current Slot: " .. slot, "dank_ui.small")
		lbl:SetPos(fr:GetWide() / 2 - lbl:GetWide() / 2, 35)

		local new_slot = v.Slot
		local entry = vgui.Create("DTextEntry", fr)
		entry:SetSize(fr:GetWide() * 0.8, 30)
		entry:SetPos(fr:GetWide() / 2 - entry:GetWide() / 2, lbl.y + lbl:GetTall())
		entry:SetValue(slot)
		entry:SetUpdateOnType(true)

		local lbl = DankUI.CreateLabel(fr, "Current Slot Pos: " .. v.SlotPos, "dank_ui.small")
		lbl:SetPos(fr:GetWide() / 2 - lbl:GetWide() / 2, entry.y + entry:GetTall())

		local new_slot_pos = v.SlotPos
		local entry2 = vgui.Create("DTextEntry", fr)
		entry2:SetSize(entry:GetSize())
		entry2:SetPos(fr:GetWide() / 2 - entry2:GetWide() / 2, lbl.y + lbl:GetTall())
		entry2:SetValue(v.SlotPos)
		entry2:SetUpdateOnType(true)
		entry2.OnValueChange = function(s, val)
			local num = tonumber(val)
			if num then
				new_slot_pos = num
			end
		end

		local btn = vgui.Create("DButton", fr)
		btn:SetSize(entry:GetWide(), 60)
		btn:SetPos(fr:GetWide() / 2 - btn:GetWide() / 2, entry2.y + entry2:GetTall() + 5)
		btn:SetText("Choose Number")
		btn:SetEnabled(false)
		btn.DoClick = function()
			local real_wep = weapons.GetStored(v.ClassName)
			if real_wep then
				ChangeWeaponSlot(real_wep, new_slot - 1, new_slot_pos)
			end
			fr:Close()
		end

		fr:SetHeight(btn.y + btn:GetTall() + 10)

		entry.OnValueChange = function(s, val)
			local num = tonumber(val)
			if num && num > 0 && num <= 6 then
				new_slot = num
				btn:SetEnabled(true)
				btn:SetText("Update Slot")
			else
				btn:SetEnabled(false)
				btn:SetText("Invalid Number")
			end
		end
	end)
end

concommand.Add("set_weapon_slot", function(ply, cmd, args)
	local slot = tonumber(args[1])
	local weapon_class = args[2]
	local real_wep = weapons.GetStored(weapon_class)
	if real_wep then
		ChangeWeaponSlot(real_wep, slot)
	end
end)

concommand.Add("reset_weapon_slots", function(ply, cmd, args)
	table.Empty(WeaponSlots)
	if file.Exists("cloud_gaming/weapon_slots.dat", "DATA") then
		file.Delete("cloud_gaming/weapon_slots.dat")
	end
	Cloud.Notify("Your settings have been removed, please relog so weapons can go back to their default slots.")
end)

hook.Add("InitPostEntity", "WeaponSlots.Load", function()
	if file.Exists("cloud_gaming/weapon_slots.dat", "DATA") then
		local data = file.AsyncRead("cloud_gaming/weapon_slots.dat", "DATA", function(x, y, status, data)
			if status == FSASYNC_OK then
				WeaponSlots = util.JSONToTable(data)
				for class, info in pairs(WeaponSlots) do
					local real_wep = weapons.GetStored(class)
					if real_wep then
						real_wep.Slot = info[1] 
						real_wep.SlotPos = info[2] 
					end
				end
			end
		end)
	end
end)

local function MakeChanges(tbl)
	for desired_slot, weps in pairs(tbl) do
		for k, wep in pairs(weps) do
			local real_wep = weapons.GetStored(wep.ClassName)
			if real_wep && (real_wep.Slot != desired_slot || k != real_wep.SlotPos) then
				ChangeWeaponSlot(real_wep, desired_slot, k)
				wep.Slot = desired_slot
				wep.SlotPos = k
			end
		end
	end
end

concommand.Add("weapon_slots", function(ply, cmd, args)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.6, ScrH() * 0.9)
	fr:Center()
	fr:SetTitle("Weapon Slots")
	local btn = vgui.Create("DButton", fr)
	btn:SetText("Make Changes")
	btn:SetSize(150, 30)
	btn:SetPos(fr.btnClose.x - btn:GetWide(), 0)
	local listz = {}
	btn.DoClick = function()
		local changes = {}
		for slot, icons in pairs(listz) do
			changes[slot] = {}
			for k, v in pairs(icons:GetChildren()) do
				if v.Weapon then
					table.insert(changes[slot], v.Weapon)
				end
			end
		end
		MakeChanges(changes)
		fr:Close()
	end
	local reset = vgui.Create("DButton", fr)
	reset:SetText("Reset")
	reset:SetSize(150, 30)
	reset:SetPos(btn.x - reset:GetWide(), 0)
	reset.DoClick = function()
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Are you sure you want to reset?")
		confirm.OnYes = function()
			RunConsoleCommand("reset_weapon_slots")
			confirm:Remove()
			fr:Close()
		end
	end
	local all_weapons = vgui.Create("DButton", fr)
	all_weapons:SetText("All Weapons")
	all_weapons:SetSize(150, 30)
	all_weapons:SetPos(reset.x - all_weapons:GetWide(), 0)
	all_weapons.DoClick = AllWeapons
	local width = fr:GetWide() / 6
	for i=0, 5 do
		local pnl = vgui.Create("DButton", fr)
		pnl:SetSize(width, 20)
		pnl:SetPos(i * pnl:GetWide(), 30)
		pnl:SetText(i + 1)
		local scroll = vgui.Create("dank_ui.scroll", fr)
		scroll:SetSize(pnl:GetWide(), fr:GetTall() - 50)
		scroll:SetPos(pnl.x, 50)
		local icons = vgui.Create("DListLayout", scroll)
		icons:SetSize(pnl:GetWide(), fr:GetTall() - pnl:GetTall())
		icons:SetPos(pnl.x, 50)
		icons:MakeDroppable("WeaponSlots")
		icons.Index = i
		icons.OnModified = function()
			timer.Simple(0.1, function()
				scroll:InvalidateLayout()	
				scroll:PerformLayout()
			end)
		end
		local pnl = icons:Add("DPanel")
		pnl:SetSize(width, 5)
		scroll:AddItem(icons)
		listz[i] = icons
	end

	for k, v in SortedPairsByMemberValue(LocalPlayer():GetWeapons(), "SlotPos") do
		if v.Slot && listz[v.Slot] then
			local pnl = listz[v.Slot]:Add("DPanel")
			pnl:SetSize(width, fr:GetTall() * 0.1)
			pnl:SetCursor("hand")
			pnl.Weapon = v
			if v.WorldModel && v.WorldModel != "" then
				local icon = vgui.Create("SpawnIcon", pnl)
				icon:SetModel(v.WorldModel)
				icon:SetSize(pnl:GetSize())
				icon:SetMouseInputEnabled(false)
			end
			local lbl = DankUI.CreateLabel(pnl, v.PrintName, "dank_ui.small")
			lbl:SetPos(5, pnl:GetTall() - lbl:GetTall() - 5)
		end
	end
end)
