-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/prop_protection/sh_vars.lua
nw.Register "ShareProps"
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetLocalPlayer()

nw.Register "propCount"
	:Write(net.WriteUInt, 12)
	:Read(net.ReadUInt, 12)
	:SetLocalPlayer()

nw.Register "propLimit"
	:Write(net.WriteUInt, 12)
	:Read(net.ReadUInt, 12)
	:SetLocalPlayer()

function ENTITY:IsProp()
	return self:GetClass() == "prop_physics"
end

function DarkRP.IsCocaineOrBitminerClass(cls)
	if not isstring(cls) or cls == "" then return false end
	if cls == "cocaine_drugs_buyer" then return false end
	if string.StartWith(cls, "cocaine_") then return true end
	if string.StartWith(cls, "ch_bitminer_") then return true end
	return false
end

-- Rope-linked power plugs may be constrained but should still be manipulable.
function DarkRP.IsChBitminerPowerCableClass(cls)
	if not isstring(cls) or cls == "" then return false end
	return string.StartWith(cls, "ch_bitminer_power_cable")
		or string.StartWith(cls, "ch_bitminer_power_wireless_cable")
		or string.StartWith(cls, "power_cable")
end
