-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/escape/core/override_cl.lua
local escape = vg.addons.escape

oldHideGameUI = oldHideGameUI or gui.HideGameUI

function gui.HideGameUI()
    oldHideGameUI()

    if IsValid(escape.frame) then
        escape.frame:Remove()
    end
end

