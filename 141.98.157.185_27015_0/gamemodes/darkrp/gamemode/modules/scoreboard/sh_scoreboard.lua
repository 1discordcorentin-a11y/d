-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/scoreboard/sh_scoreboard.lua
if SERVER then
    resource.AddSingleFile("materials/4821.png")
end

CreateScoreboard = function()
    CGRPScoreboard = vgui.Create("cgrp.scoreboard");
    return true
end

concommand.Add("scoreboard_reset", function()
    CGRPScoreboard:Remove()
    CGRPScoreboard = nil
    CreateScoreboard()
end)

function GM:ScoreboardShow()
    if (!IsValid(CGRPScoreboard)) then
        CreateScoreboard()
    end
    
    gui.EnableScreenClicker(true)
    
    CGRPScoreboard:SetVisible(true)
    CGRPScoreboard:SetAlpha(0)
    CGRPScoreboard:AlphaTo(255, 0.15, 0, function()
        CGRPScoreboard:UpdateScoreboard(true)
        CGRPScoreboard:MoveToFront()
    end)
end

function GM:ScoreboardHide()
    gui.EnableScreenClicker(false)
    
    if IsValid(CGRPScoreboard) then
            CGRPScoreboard:SetVisible(false)
    end
end
