-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/player_model/cl_playermodel.lua
local price = 230
local cache = {}

local function FilterOutHidden()
	local tbl = {}
	for k, v in pairs(Tokens.PlayerModel.AllModels) do
		if !Tokens.PlayerModel.Hidden[v] then
			table.insert(tbl, v)
		end
	end
	return tbl
end

hook.Add("Tokens.Menu.LoadStores", "Tokens.PlayerModel.DrawPanel", function()
	local panel = vgui.Create("DPanel", Tokens.Menu)
	Tokens.AddMenuOption("Models", panel)
	local txt = "Buy (230 tokens)"
	PlayerModel.Draw(panel, FilterOutHidden(), {}, function(model, skin_id, bodygroups, index)
		if LocalPlayer():GetTokens() <= price then return end
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Are you sure you want to unlock this player model?")
		confirm.OnYes = function()
			confirm:Remove()
			net.Start("Tokens.BuyPlayerModel")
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
		end
	end, txt)
end)

function Tokens.PlayerModel.OwnedMenu()
	Tokens.Frame:Close()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.5, ScrH() * 0.6)
	fr:SetTitle("Browse")
	fr:Center()
	local remove = vgui.Create("DButton", fr)
	remove:SetSize(100, 30)
	remove:SetPos(fr.btnClose.x - remove:GetWide(), 0)
	remove:SetText("No Model")
	remove.DoClick = function()
		RunConsoleCommand("playermodel_remove")
		fr:Close()
	end
	local data = {}
	local models = {}
	for k, v in pairs(cache) do
		local mdl, skin_id, bodygroups = unpack(v)
		table.insert(models, mdl)
		data[k] = {skin_id=skin_id, bodygroups=bodygroups}
	end
	PlayerModel.Draw(fr, models, data, function(model, skin_id, bodygroups, index)
		net.Start("Tokens.EquipPlayerModel")
			net.WriteString(model)
			net.WriteUInt(index, 3)
		net.SendToServer()
	end, "Equip")
end

net.Receive("Tokens.CachePlayerModels", function()
	cache = net.ReadTable()
end)

function Tokens.PlayerModel.GetCache(model)
	local tbl = {}
	for k, v in ipairs(cache) do
		if v[1] == model then
			tbl[k] = v
		end
	end
	return tbl
end
