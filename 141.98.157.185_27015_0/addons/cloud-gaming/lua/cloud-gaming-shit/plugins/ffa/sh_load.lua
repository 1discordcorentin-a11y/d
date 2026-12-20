-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/sh_load.lua
FFA = FFA or {}

if SERVER then
    function FFA.Notify(ply, msg)
        if not IsValid(ply) then return end
        net.Start("FFA.Notify")
            net.WriteString(msg)
        net.Send(ply)
    end

    function FFA.NotifyAll(msg)
        for _, ply in ipairs(FFA.GetPlayers()) do
            FFA.Notify(ply, msg)
        end
    end
else
    local PREFIX_COLOR = DankUI.CloudBlue
    local TEXT_COLOR = Color(255, 255, 255)

    function FFA.Notify(msg)
        chat.AddText(PREFIX_COLOR, "FFA | ", TEXT_COLOR, msg)
    end

    net.Receive("FFA.Notify", function()
        FFA.Notify(net.ReadString())
    end)
end

Cloud.IncludeSH("sh_nets.lua")
Cloud.IncludeSH("sh_config.lua")
Cloud.IncludeSH("sh_ffa.lua")
Cloud.IncludeSH("sh_weapons.lua")
Cloud.IncludeSH("sh_camo.lua")

Cloud.IncludeSV("sv_mysql.lua")
Cloud.IncludeSV("sv_ffa.lua")
Cloud.IncludeSV("sv_player.lua")
Cloud.IncludeSV("sv_scoring.lua")
Cloud.IncludeSV("sv_spawn.lua")
Cloud.IncludeSV("sv_ffa_launchpad.lua")
Cloud.IncludeSV("sv_weapons.lua")
Cloud.IncludeSV("sv_killstreak.lua")
Cloud.IncludeSV("sv_camo.lua")
Cloud.IncludeSV("sv_duel.lua")
Cloud.IncludeSV("sv_leaderboard.lua")

Cloud.IncludeCL("cl_ffa.lua")
Cloud.IncludeCL("cl_ffa_launchpad.lua")
Cloud.IncludeCL("cl_hud.lua")
Cloud.IncludeCL("cl_weapons.lua")
Cloud.IncludeCL("cl_killstreak.lua")
Cloud.IncludeCL("cl_camo.lua")
Cloud.IncludeCL("cl_leaderboard.lua")

