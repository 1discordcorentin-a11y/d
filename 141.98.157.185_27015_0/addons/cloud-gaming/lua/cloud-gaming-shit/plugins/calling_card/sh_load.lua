-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/calling_card/sh_load.lua
CallingCards = CallingCards || {List={}, ByInt={}}

nw.Register "card"
	:Write(net.WriteUInt, 6)
	:Read(net.ReadUInt, 6)
	:SetPlayer()

function CallingCards.Register(id, url, has_item)
	if CallingCards.List[id] then return end
	local count = #CallingCards.ByInt + 1
	CallingCards.List[id] = {url=url, int=count, has_item=has_item}
	CallingCards.ByInt[count] = url
	return count
end

Cloud.IncludeSV("sv_card.lua")
