-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/escape/core/core_cl.lua
local escape = vg.addons.escape

local suppressUntil = 0
escape:Hook('Think', function()
    if IsValid(vgui.GetKeyboardFocus()) or chat.IsOpen() then
        suppressUntil = RealTime() + 0.15
    end
end)

escape:Hook('FinishChat', function()
    suppressUntil = RealTime() + 0.15
end)

escape:Hook('OnPauseMenuShow', function()
    if IsValid(escape.frame) then
        escape.frame:Close()
    elseif chat.IsOpen() then
        CHATBOX:Close()
    elseif RealTime() >= suppressUntil and not IsValid(vgui.GetKeyboardFocus()) then
        escape.frame = escape.open()
    end

    return false
end)

function escape.open()
    if IsValid(escape.frame) then
        escape.frame:Remove()
    end

    local frame = vgui.Create('vg.escape.frame')
    frame:SetSize(ScrW(), ScrH())
    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.2, 0)
    frame:MakePopup()

    function frame:Close()
        self:Remove()
    end

    return frame
end

