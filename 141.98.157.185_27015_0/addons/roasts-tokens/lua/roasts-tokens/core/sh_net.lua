-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/sh_net.lua
function Tokens.WriteItem(item, amount)
	net.WriteString(item)
	net.WriteUInt(amount, 4)
end

function Tokens.ReadItem()
	return net.ReadString(), net.ReadUInt(4)
end
