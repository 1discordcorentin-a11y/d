-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/util_cl.lua
local gangs = vg.addons.gangs

function gangs.getMyGang()
    return gangs.getByMember(LocalPlayer():SteamID64())
end

