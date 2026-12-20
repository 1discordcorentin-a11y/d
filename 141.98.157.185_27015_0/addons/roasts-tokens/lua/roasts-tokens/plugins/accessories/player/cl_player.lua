-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/player/cl_player.lua
local PLAYER = FindMetaTable("Player")

function PLAYER:GetHat()
	local hat = self:GetNetVar("hat")
	return hat and Tokens.Accessories.GetID(hat, "hat")
end

function PLAYER:GetMask()
	local mask = self:GetNetVar("mask")
	return mask and Tokens.Accessories.GetID(mask, "mask")
end
