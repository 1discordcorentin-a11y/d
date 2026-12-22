-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/invites/invites_cl.lua
local gangs = vg.addons.gangs

function gangs.invitePlayer(target)
    if not IsValid(target) then return end

    net.Start('vg.gangs.invite')
        net.WriteUInt(target:EntIndex(), 8)
    net.SendToServer()
end

