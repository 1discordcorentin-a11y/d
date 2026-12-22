-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/invite_cl.lua
local gangs = vg.addons.gangs

function gangs.openInviteList()
    local me = LocalPlayer()
    local players = {}

    for _, ply in ipairs(player.GetAll()) do
        if ply == me or ply:InGang() then continue end

        players[#players + 1] = ply
    end

    ui.PlayerRequest(players, function(ply)
        gangs.invitePlayer(ply)
    end)
end

