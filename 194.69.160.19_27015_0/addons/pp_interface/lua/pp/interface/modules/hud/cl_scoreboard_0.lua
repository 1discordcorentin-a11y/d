-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_scoreboard.lua
PP = PP or {}
PP.HUD = PP.HUD or {}
PP.HUD.ScoreboardPanel = PP.HUD.ScoreboardPanel or nil

local UI = PP.UI

local function CleanPlayerName(value)
    return string.sub(string.Trim(string.gsub(tostring(value or ""), "%c", " ")), 1, 192)
end

local function PlayerDisplayName(ply)
    if not IsValid(ply) then return "Opérateur inconnu" end

    if PPChar and isfunction(PPChar.GetPlayerCharacterInfo) then
        local ok, info = pcall(PPChar.GetPlayerCharacterInfo, ply)
        if ok and istable(info) then
            local displayName = CleanPlayerName(info.display_name)
            if displayName ~= "" then return displayName end
        end
    end

    local name = ply:GetNWString("PPChar_DisplayName", "")
    if name == "" then name = ply:GetNWString("PP_RPName", "") end
    if name == "" then name = ply:Nick() end
    name = CleanPlayerName(name)
    return name ~= "" and name or "Opérateur"
end

local function TeamName(ply)
    if not IsValid(ply) then return "N/A" end
    local id = ply:Team()
    if team and team.GetName then
        local name = team.GetName(id)
        if name and name ~= "" then return name end
    end
    return tostring(id)
end

local function CreateRow(parent, ply)
    local row = UI.ArchivedScoreRow(parent,function()
        if not IsValid(ply) then return end
        return {name=PlayerDisplayName(ply),team=TeamName(ply),steamid=ply:SteamID(),
            ping=ply:Ping(),deaths=ply:Deaths(),frags=ply:Frags()}
    end,PP.HUD.Config.Scoreboard)
    row.Player=ply
    return row
end

local function BuildScoreboard()
    local cfg = PP.HUD.Config.Scoreboard
    local frame,scroll = UI.ArchivedScoreboard(cfg,function()
        return PP.HUD.Config.ServerName .. " / " .. #player.GetAll() .. " opérateurs connectés"
    end)
    PP.HUD.ScoreboardPanel = frame

    local players = player.GetAll()
    table.sort(players, function(a, b)
        if a:Team() == b:Team() then return string.lower(PlayerDisplayName(a)) < string.lower(PlayerDisplayName(b)) end
        return a:Team() < b:Team()
    end)
    for _, ply in ipairs(players) do CreateRow(scroll, ply) end
    return frame
end

hook.Add("ScoreboardShow", "PP.HUD.ScoreboardShow", function()
    if PP.HUD.IsCustomEnabled("Scoreboard") then
        if IsValid(PP.HUD.ScoreboardPanel) then PP.HUD.ScoreboardPanel:Remove() end
        local frame = BuildScoreboard()
        frame.PP_PreviousCursorVisible = vgui.CursorVisible()
        gui.EnableScreenClicker(true)
        UI.Sound("open")
        return false
    end
    if not PP.HUD.IsSandboxLuaEnabled("Scoreboard") then return false end
end)

hook.Add("ScoreboardHide", "PP.HUD.ScoreboardHide", function()
    if IsValid(PP.HUD.ScoreboardPanel) then
        local pnl = PP.HUD.ScoreboardPanel
        local restoreCursor = pnl.PP_PreviousCursorVisible == true
        pnl:AlphaTo(0, 0.1, 0, function()
            if IsValid(pnl) then pnl:Remove() end
        end)
        PP.HUD.ScoreboardPanel = nil
        gui.EnableScreenClicker(restoreCursor)
        UI.Sound("close")
        return false
    end
    if PP.HUD.IsCustomEnabled("Scoreboard") or not PP.HUD.IsSandboxLuaEnabled("Scoreboard") then return false end
end)

return true

