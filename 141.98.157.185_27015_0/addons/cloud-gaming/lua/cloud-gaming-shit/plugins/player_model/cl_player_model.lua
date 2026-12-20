-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/player_model/cl_player_model.lua
local function CreateBodySlider(fr, model_preview, items, current_skin, current_bodygroups, disable)
	if !current_bodygroups then
		current_bodygroups = {}
	end
	local num = model_preview.Player.Entity:SkinCount() - 1
	local body = vgui.Create("DNumSlider", fr)
	body:SetSize((fr:GetWide() - 15) * 0.5, 20)
	body:SetPos(5, items.y + items:GetTall())
	body:SetMax(num)
	body:SetValue(current_skin or 0)
	body:SetText("Skin")
	body:SetDecimals(0)
	if disable then body:SetEnabled(false) end
	body.OnValueChanged = function(s, val)
		model_preview.Player.Entity:SetSkin(math.Round(val))
		body.SelectedSkin = math.Round(val)
	end

	local num2 = model_preview.Player.Entity:GetNumBodyGroups() - 1
	local bodies = {}
	for i=0, num2 do
		local body2 = vgui.Create("DNumSlider", fr)
		body2:SetSize((fr:GetWide() - 15) * 0.5, 20)
		body2:SetPos(5, body.y + body:GetTall() + i * 20)
		body2:SetMax(model_preview.Player.Entity:GetBodygroupCount(i) - 1)
		body2:SetText(model_preview.Player.Entity:GetBodygroupName(i))
		body2:SetDecimals(0)
		if disable then body2:SetEnabled(false) end
		body2.GroupIndex = i
		if current_bodygroups[i] then
			body2:SetValue(current_bodygroups[i])
		end
		body2.OnValueChanged = function(s, val)
			model_preview.Player.Entity:SetBodygroup(i, math.Round(val))
			body2.SelectedGroup = math.Round(val)
		end
		table.insert(bodies, body2)
	end
	return body, bodies
end

function PlayerModel.Draw(pnl, models, data, cback, txt)
	local model = vgui.Create("tokens_playerpreview", pnl)
	model:SetSize(pnl:GetWide() * 0.25, pnl:GetTall() - 29)
	model:SetPos(0, 30)
	model:SetZ(34)
	model.Player:SetFOV(14)
	model.Player:SetModel("models/player/Group01/male_02.mdl")
	model:SetSkin("material_dark")
	local pnl2 = vgui.Create("DPanel", pnl)
	pnl2:SetSize(pnl:GetWide() - model:GetWide(), pnl:GetTall())
	pnl2:SetPos(model.x + model:GetWide(), 30)
	local body, bodies, items
	local model_v, model_index
	items = Jobs.CreateModelBrowser(pnl2, models, pnl2:GetTall() - 130, function(mdl, index)
		model.Player:SetModel(mdl)
		model_v = mdl
		model_index = index
		for k, v in pairs(bodies) do
			v:Remove()
		end
		body:Remove()
		body, bodies = CreateBodySlider(pnl2, model, items, data[index] && data[index].skin_id, data[index] && data[index].bodygroups or {}, txt=="Equip")
		if data[index] then
			if data[index].skin_id then 
				model.Player.Entity:SetSkin(data[index].skin_id)
			end
			if data[index].bodygroups then
				for k, v in pairs(data[index].bodygroups) do
					model.Player.Entity:SetBodygroup(k, v)
				end
			end
		end
	end, 0)
	body, bodies = CreateBodySlider(pnl2, model, items, nil, {}, txt=="Equip")
	local btn = vgui.Create("DButton", pnl2)
	local w = (pnl2:GetWide() - 15) * 0.5
	btn:SetSize(pnl2:GetWide() - w - 10, pnl:GetTall() - (items.y + items:GetTall() + 50))
	btn:SetPos(w, items.y + items:GetTall() + 10)
	btn:SetText(txt || "Buy")
	btn.DoClick = function()
		local body_groups = {}
		for k, v in pairs(bodies) do
			if v.SelectedGroup then
				body_groups[v.GroupIndex] = v.SelectedGroup
			end
		end
		cback(model_v, body.SelectedSkin, #body_groups > 0 && body_groups, model_index)
	end
end
