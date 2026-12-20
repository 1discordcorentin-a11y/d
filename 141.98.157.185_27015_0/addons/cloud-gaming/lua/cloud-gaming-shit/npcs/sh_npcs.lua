-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/npcs/sh_npcs.lua
Cloud.NPC = Cloud.NPC or {
	Registered = {},
	Locations = {},
	-- posInfo keys that must never be removed/replaced by Cloud.NPC.Alternate rotation
	NoRotate = {},
	-- Preset indices excluded from random rotation spawns (e.g. pharmacy map NPC uses npc_collector preset 6)
	ReservedPresets = {
		collector = {6},
	},
}

Cloud.NPC.NoRotate = Cloud.NPC.NoRotate or {}
Cloud.NPC.ReservedPresets = Cloud.NPC.ReservedPresets or {}
Cloud.NPC.ReservedPresets.collector = Cloud.NPC.ReservedPresets.collector or {6}

function Cloud.NPC.Register(name, pos, ang, location)
    print("DEBUG: REGISTERED NPC LOCATION")
    Cloud.NPC.Registered[{pos, ang}] = name
    if location then
        Cloud.NPC.Locations[pos] = location
    end
end

-- Same as Register but this slot is never removed/replaced by Cloud.NPC.Alternate rotation.
function Cloud.NPC.RegisterStatic(name, pos, ang, location)
	local posInfo = {pos, ang}
	Cloud.NPC.Registered[posInfo] = name
	Cloud.NPC.NoRotate[posInfo] = true
	if location then
		Cloud.NPC.Locations[pos] = location
	end
end

function Cloud.NPC.GetPos(name)
    for k, v in pairs(Cloud.NPC.Registered) do
        if v == name then return k[1] end
    end
end

function Cloud.NPC.GetPositions(name)
    local positions = {}
    for k, v in pairs(Cloud.NPC.Registered) do
        if v == name then
            table.insert(positions, k[1])
        end
    end
    return positions
end

