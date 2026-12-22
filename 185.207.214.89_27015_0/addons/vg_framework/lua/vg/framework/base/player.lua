-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/player.lua
if SERVER then
    util.AddNetworkString('vg.player:PlayerSync')

    net.Receive('vg.player:PlayerSync', function(_, ply)
        if ply.vg_PlayerInit then return end
        ply.vg_PlayerInit = true

        hook.Run('vg.PlayerInitialized', ply)
    end)

    return
end

hook.Add('InitPostEntity', 'vg.player.sync', function(ply)
    net.Start('vg.player:PlayerSync')
    net.SendToServer()
end)
