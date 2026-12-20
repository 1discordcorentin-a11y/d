-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/cl_loadout.lua
net.Receive("Tokens.Accessories.RedrawLoadout", function()
	hook.Call("Tokens.ItemsChanged", GAMEMODE)
end)

local function DrawPreview(parent, pos, size, z, hat, mask)
	local player = vgui.Create("tokens_playerpreview", parent)
	player:SetSize(size.w, size.h)
	player:SetPos(pos.x, pos.y)
	player:SetZ(z)
	if hat then
		player:SetHat(hat)
	end
	if mask then
		player:SetMask(mask)
	end
end

function Tokens.Accessories.Preview(item)
	if Tokens.Frame then Tokens.Frame:SetVisible(false) end
	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(ScrW() * 0.6, ScrH() * 0.75)
	frame:Center()
	frame:SetTitle("Preview")
	frame.OnClose = function()
		if Tokens.Frame then Tokens.Frame:SetVisible(true) end
	end
	local isHat = item.Slot == "hat"
	DrawPreview(frame, {x = 0, y = 30}, {w = frame:GetWide(), h = frame:GetTall() - 30}, 55, isHat and item:GetID(), !isHat and item:GetID())
end
