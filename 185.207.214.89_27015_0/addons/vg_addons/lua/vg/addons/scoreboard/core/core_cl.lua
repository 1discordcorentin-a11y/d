-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/scoreboard/core/core_cl.lua
local scoreboard = vg.addons.scoreboard

local sh = vg.screenScale

function scoreboard.open()
    local frame = vgui.Create('vg.scoreboard.frame')
    frame:SetSize(sh(1106), sh(710))
    frame:MakePopup()
    frame:RunAnimation()
    frame:SetKeyboardInputEnabled( false )

    return frame
end

scoreboard:Hook('ScoreboardShow', function()
    if not IsValid(scoreboard.frame) then
        scoreboard.frame = scoreboard.open()
    end

    return true
end)

scoreboard:Hook('ScoreboardHide', function()
    if IsValid(scoreboard.frame) then
        scoreboard.frame:Close()
        scoreboard.frame = nil
    end

    return true
end)

