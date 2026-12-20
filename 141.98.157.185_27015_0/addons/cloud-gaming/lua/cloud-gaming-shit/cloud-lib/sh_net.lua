-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/sh_net.lua
function net.WriteRGB(r, g, b)
	net.WriteUInt(r, 8)
	net.WriteUInt(g, 8)
	net.WriteUInt(b, 8)
end

function net.ReadRGB()
	return net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)
end

function net.WritePlayer(pl)
	if IsValid(pl) then
		net.WriteUInt(pl:EntIndex(), 8)
	else
		net.WriteUInt(0, 8)
	end
end

function net.ReadPlayer()
	local i = net.ReadUInt(8)
	if (not i) then return end
	return Entity(i)
end

function net.WritePlayerTable(players)
	net.WriteUInt(#players, 7)
	for k, v in pairs(players) do
		net.WritePlayer(v)
	end
end

function net.ReadPlayerTable(players)
	local players = {}
	for i=1, net.ReadUInt(7) do
		table.insert(players, net.ReadPlayer())
	end
	return players
end
