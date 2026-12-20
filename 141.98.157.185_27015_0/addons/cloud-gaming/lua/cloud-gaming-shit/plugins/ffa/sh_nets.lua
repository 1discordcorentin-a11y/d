-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/sh_nets.lua
FFA = FFA or {}

if SERVER then
    local nets = {
        "FFA.JoinZone", "FFA.LeaveZone",
        "FFA.LevelUp", "FFA.SelectWeapon", "FFA.MatchEnd", "FFA.MatchStart", "FFA.RoundUpdate",
        "FFA.SelectKillstreak", "FFA.SyncSelectedKillstreaks",
        "FFA.SyncKillstreakProgress", "FFA.RequestSelectedKillstreaks",
        "FFA.RequestKillstreakProgress", "FFA.ActivateKillstreak", "FFA.AirstrikeShoot",
        "FFA.CamoUnlocked", "FFA.SyncCamoData", "FFA.EquipCamo",
        "FFA.SyncEquippedCamos", "FFA.RequestCamoData", "FFA.CamoKillUpdate",
        "FFA.OpenCamoMenu", "FFA.CloseMenus",
        "FFA.DuelRequest", "FFA.DuelEnd",
        "FFA.RequestLeaderboard", "FFA.SendLeaderboard",
        "FFA.HitmarkerHit",
        "FFA.LaunchPadUse", "FFA.Notify",
    }
    for _, s in ipairs(nets) do
        util.AddNetworkString(s)
    end
end

