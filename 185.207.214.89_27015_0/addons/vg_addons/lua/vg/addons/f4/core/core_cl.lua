-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/f4/core/core_cl.lua
local f4 = vg.addons.f4

local files = {
    'core/skin_cl.lua',
    'vgui/modelbutton_cl.lua',
    'legacy_cl.lua',
    'vgui/wardrobepreview_cl.lua',
    'commandslist_cl.lua',
    'settings_cl.lua',
    'employment_cl.lua',
    'accessories_cl.lua',
    'init_cl.lua',
    'shoplist_cl.lua',
    'jobs/jobinfo_cl.lua',
    'jobs/jobslist_cl.lua',
}

f4:Hook('Initialize', function()
    for _, v in ipairs(files) do
        include('vg/addons/f4/' .. v)
    end

    function GAMEMODE:ShowSpare2()
        if LocalPlayer():IsBanned() or LocalPlayer():IsJailed() then return end

        rp.ToggleF4Menu()
    end
end)

