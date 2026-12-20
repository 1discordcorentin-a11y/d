-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/cl_adjustments.lua
local sliders = {
	["Position X"] = {-100, 100},
	["Position Y"] = {-100, 100},
	["Position Z"] = {-100, 100},
	["Angle Pitch"] = {-360, 360},
	["Angle Yaw"] = {-360, 360},
	["Angle Roll"] = {-360, 360},
	["Scale"] = {0.1, 2},
}

local slider_values = {
	["Position X"] = 0,
	["Position Y"] = 0,
	["Position Z"] = 0,
	["Angle Pitch"] = 0,
	["Angle Yaw"] = 0,
	["Angle Roll"] = 0,
	["Scale"] = 1,
}

local slider_values_copy = table.Copy(slider_values)

local translation = {
	['Position X'] = function(pos, ang) return pos.x end,
	['Position Y'] = function(pos, ang) return pos.y end,
	['Position Z'] = function(pos, ang) return pos.z end,
	['Angle Pitch'] = function(pos, ang) return ang.p end,
	['Angle Yaw'] = function(pos, ang) return ang.y end,
	['Angle Roll'] = function(pos, ang) return ang.r end,
	['Scale'] = function(pos, ang, scale) return scale end,
}

local function SliderValues()
	local offpos = Vector(slider_values["Position X"], slider_values["Position Y"], slider_values["Position Z"])
	local offang = Angle(slider_values["Angle Pitch"], slider_values["Angle Yaw"], slider_values["Angle Roll"])
	local scale = slider_values["Scale"]
	return {offpos=offpos, offang=offang, scale=scale} 
end

local preview
local mdls = {}
local current_model
local current_item
local sliders_vgui = {}

local function DrawOwnedAccessories(accessory)
	local frame = vgui.Create("dank_ui.frame")
	local size = ScrH() * 0.8
	frame:SetSize(size, size)
	frame:Center()
	frame:SetTitle("Equip")
	local accessories = Tokens.Accessories.GetOwnedForAdjust()
	local panel = vgui.Create("tokens_items_panel", frame)
	panel:SetSize(frame:GetWide(), frame:GetTall() - 29)
	panel:SetPos(0, 29)
	panel:SetTitle("Your Items")
	panel:SetItemsPerRow(3)
	panel:SetDrawPrice(false)
	panel:AddItems(accessories)
	panel:DrawNothingPanel()
	panel.OnItemPressed = function(self, itemID)
		if itemID then
			local slot = Tokens.Accessories.Get(itemID).Slot
			preview:UpdateItems(Tokens.Accessories.Get(itemID))
			mdls[slot]:SetItem(Tokens.Accessories.Get(itemID))
			current_item = Tokens.Accessories.Get(itemID)
			slider_values = table.Copy(slider_values_copy)

			for k, v in pairs(sliders_vgui) do
				if IsValid(v) && translation[v:GetText()] then
					local accessory = current_item.Slot == "mask" and Tokens.Accessories.Masks[current_item.ID] or current_item.Slot == "hat" and Tokens.Accessories.Hats[current_item.ID]

					if accessory.model_adjustments && accessory.model_adjustments[current_model] then
						local x = accessory.model_adjustments[current_model]
						v:SetValue(translation[v:GetText()](x.offpos, x.offang, x.scale))
					else
						v:SetValue(translation[v:GetText()](accessory.offpos, accessory.offang, accessory.scale))
					end
				end
			end
		elseif accessory then -- pressed nothing
			preview:RemoveItem(accessory)
		end
		self:GetParent():Close()
	end
end

local function Menu()
	slider_values = {
		["Position X"] = 0,
		["Position Y"] = 0,
		["Position Z"] = 0,
		["Angle Pitch"] = 0,
		["Angle Yaw"] = 0,
		["Angle Roll"] = 0,
		["Scale"] = 1,
	}
	mdls = {}
	current_item = false
	current_model = LocalPlayer():GetModel()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.7, ScrH() * .8)
	fr:Center()
	fr:SetTitle("Accessory Adjustments")

	preview = vgui.Create("tokens_playerpreview", fr)
	preview:SetSize(fr:GetWide() * 0.5, fr:GetTall() - 30)
	preview:SetPos(0, 30)
	preview:SetZ(40)
	preview.CurrentZ = 40
	preview.Player:SetFOV(25)
	local hat, mask = LocalPlayer():GetHat(), LocalPlayer():GetMask()
	if hat then 
		hat = Tokens.Accessories.Get(hat)
		preview:UpdateItems(hat)
	end

	local button = vgui.Create("DButton", preview)
	button:SetSize(50, 50)
	button:SetPos(preview:GetWide() - 50, 0)
	button:SetText("Up")
	button.DoClick = function()
		local new_z = preview.CurrentZ - 5
		preview:SetZ(new_z)
		preview.CurrentZ = new_z
	end

	local button2 = vgui.Create("DButton", preview)
	button2:SetSize(50, 50)
	button2:SetPos(preview:GetWide() - 50, button.y + button:GetTall())
	button2:SetText("Down")
	button2.DoClick = function()
		local new_z = preview.CurrentZ + 5
		preview:SetZ(new_z)
		preview.CurrentZ = new_z
	end

	local button = vgui.Create("DButton", preview)
	button:SetSize(50, 50)
	button:SetPos(preview:GetWide() - 50, preview:GetTall() - 100)
	button:SetText("Fwd")
	button.DoClick = function()
		local current = preview.Player.Entity:GetAngles()
		preview.Player.Entity:SetAngles(current + Angle(1.5, 0, 0))
	end

	local button2 = vgui.Create("DButton", preview)
	button2:SetSize(50, 50)
	button2:SetPos(preview:GetWide() - 50, button.y + button:GetTall())
	button2:SetText("Back")
	button2.DoClick = function()
		local current = preview.Player.Entity:GetAngles()
		preview.Player.Entity:SetAngles(current - Angle(1.5, 0, 0))
	end

	if mask then
		mask = Tokens.Accessories.Get(mask)
		preview:UpdateItems(mask)
	end
	local lastPnl
	local size = preview:GetWide() * 0.2
	for k, slot in pairs({"hat", "mask"}) do
		local accessory = slot == "hat" and hat or slot == "mask" and mask
		if istable(accessory) then
			local mdl = vgui.Create("tokens_itempanel", preview)
			mdl:SetDrawPrice(false)
			mdl:SetItem(accessory)
			mdl:SetSize(size, size)
			mdl:SetPos(10, lastPnl and lastPnl:GetTall() + lastPnl.y + 10 or 10)
			mdl.OnMousePressed = function()
				DrawOwnedAccessories(accessory)
			end
			mdls[slot] = mdl
			lastPnl = mdl
			current_item = accessory
		else
			for k, v in pairs(Tokens.Accessories.Items) do
				if v.Slot == slot then
					accessory = v
					break
				end
			end
			local mdl = vgui.Create("tokens_itempanel", preview)
			mdl:SetDrawPrice(false)
			mdl:SetItem(accessory)
			mdl:SetSize(size, size)
			mdl:SetPos(10, lastPnl and lastPnl:GetTall() + lastPnl.y + 10 or 10)
			mdl.OnMousePressed = function()
				DrawOwnedAccessories(accessory)
			end
			mdls[slot] = mdl
			lastPnl = mdl
		end
	end

	local settings = vgui.Create("dank_ui.scroll", fr)
	settings:SetPos(fr:GetWide() * 0.5 + 5, 30)
	settings:SetSize(fr:GetWide() * 0.5 - 10, fr:GetTall() - 60)

	local accessory = current_item.Slot == "mask" and Tokens.Accessories.Masks[current_item.ID] or current_item.Slot == "hat" and Tokens.Accessories.Hats[current_item.ID]
	
	for k, v in SortedPairs(sliders, true) do
		local s = vgui.Create("DNumSlider", settings)
		s:SetMin(v[1])
		s:SetMax(v[2])
		if translation[k] then
			s:SetValue(translation[k](accessory.offpos, accessory.offang, accessory.scale))
		end
		s:SetText(k)
		s.OnValueChanged = function(self, value)
			local rounded = math.Round(value, 2)
			slider_values[k] = rounded
			preview.Mod = {}
			preview.Mod[current_item.Slot] = SliderValues()
		end
		settings:AddItem(s)
		table.insert(sliders_vgui, s)
	end

	local models = table.Copy(player_manager.AllValidModels())
	for k, v in pairs(models) do
		if Jobs.BlockedModels[k] or table.HasValue(Jobs.BlockedModels, v) then
			models[k] = nil
		end
	end

	local btn = vgui.Create("DButton", settings)
	btn:SetText("Select Model")
	settings:AddItem(btn)
	btn.DoClick = function()
		local fr = vgui.Create("dank_ui.frame")
		fr:SetSize(500, 500)
		fr:Center()
		fr:SetText("Select Model")
		local model_select = Jobs.CreateModelBrowser(fr, models, fr:GetTall() - 60, function(model)
			preview.Player:SetModel(model)
			current_model = model
			fr:Close()
		end)
	end

	local btn = vgui.Create("DButton", settings)
	btn:SetText("Copy Settings")
	btn.DoClick = function()
		local v = SliderValues()
		local tbl = "{offpos=Vector("..math.Round(v.offpos.x, 2)..","..math.Round(v.offpos.y, 2)..","..math.Round(v.offpos.z, 2).."),offang=Angle("..math.Round(v.offang.p, 2)..","..math.Round(v.offang.y, 2)..","..math.Round(v.offang.r, 2).."),scale="..v.scale.."}"
		SetClipboardText(string.format("AddAdjustment(%q, %q, %s)", current_item:GetID(), current_model, tbl))
	end
	settings:AddItem(btn)

	local wrap = DankUI.WordWrap('dank_ui.medium', 'Once happy with how it looks, press copy settings and post it in the cosmetic adjustments channel in discord.', settings:GetWide())
	local lbl = DankUI.CreateLabel(settings, table.concat(wrap, "\n"), 'dank_ui.medium')
	lbl:SetPos(5, btn:GetTall() + btn.y + 5)
end
concommand.Add("_adj", Menu)
