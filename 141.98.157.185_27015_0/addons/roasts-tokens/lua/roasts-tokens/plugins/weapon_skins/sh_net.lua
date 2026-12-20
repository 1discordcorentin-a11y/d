-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/sh_net.lua
function net.WriteSkin(class_id, id)
	net.WriteUInt(class_id, 8)
	net.WriteUInt(id, 8)
end

function net.ReadSkin()
	local class = Tokens.Skins.GetClass(net.ReadUInt(8))
	local id = net.ReadUInt(8)
	return class, Tokens.Skins.GetSkin(class, id)
end

function net.WriteSkins(skins)
	local count = table.Count(skins)
	net.WriteUInt(count, 4)

	for class_id, id in pairs(skins) do
		net.WriteSkin(class_id, id)
	end
end

function net.ReadSkins()
	local skins = {}

	local count = net.ReadUInt(4)
	for i=1, count do
		local class, skin_data = net.ReadSkin()
		if !skin_data then continue end
		skins[class] = skin_data
	end
	
	return skins 
end
