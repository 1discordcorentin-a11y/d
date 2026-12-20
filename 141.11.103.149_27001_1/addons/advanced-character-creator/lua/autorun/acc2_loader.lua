-- oink.industries
-- lua source: addons/advanced-character-creator/lua/autorun/acc2_loader.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

ACC2 = ACC2 or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

local filesCompatibilities, directoriesCompatibilities = file.Find("advanced_character_creator/compatibilities/*", "LUA")
local files, directories = file.Find("advanced_character_creator/languages/*", "LUA")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 538024c2ef634a9d302ee4910f02603e319a6bc3d9f45676c94c6dc26dcd75f3

for k, v in ipairs(files) do
    include("advanced_character_creator/languages/"..v)
end

include("advanced_character_creator/sh_advanced_config.lua")
include("advanced_character_creator/sh_materials.lua")
include("advanced_character_creator/shared/sh_functions.lua")
include("advanced_character_creator/sh_config.lua")

if SERVER then
    AddCSLuaFile("advanced_character_creator/sh_advanced_config.lua")
    AddCSLuaFile("advanced_character_creator/sh_materials.lua")
    AddCSLuaFile("advanced_character_creator/shared/sh_functions.lua")
    AddCSLuaFile("advanced_character_creator/sh_config.lua")

    include("advanced_character_creator/server/sv_sql.lua")
    include("advanced_character_creator/server/sv_functions.lua")
    include("advanced_character_creator/server/sv_hooks.lua")
    include("advanced_character_creator/server/sv_nets.lua")
    include("advanced_character_creator/server/sv_compatibilities.lua")
    include("advanced_character_creator/server/sv_transfert.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f33e62aab323c658dae9ac391d5e9f9c8a1cf139043da4f3fe1a7cead7b727f9

    for k, v in ipairs(files) do
        AddCSLuaFile("advanced_character_creator/languages/"..v)
    end

    for k, v in ipairs(filesCompatibilities) do
        include("advanced_character_creator/compatibilities/"..v)
    end

    AddCSLuaFile("advanced_character_creator/client/cl_fonts.lua")
    AddCSLuaFile("advanced_character_creator/client/cl_main.lua")
    AddCSLuaFile("advanced_character_creator/client/cl_notify.lua")
    AddCSLuaFile("advanced_character_creator/client/cl_functions.lua")
    AddCSLuaFile("advanced_character_creator/client/cl_admin.lua")
    
    AddCSLuaFile("advanced_character_creator/vgui/cl_button.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_toggle.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_dmodel.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_slider_button.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_colormixer.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_checkbox.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_dscroll.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_dtextentry.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_dcombobox.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_accordion.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_slider.lua")
    AddCSLuaFile("advanced_character_creator/vgui/cl_circular_avatar.lua")
else
    include("advanced_character_creator/client/cl_fonts.lua")
    include("advanced_character_creator/client/cl_notify.lua")
    include("advanced_character_creator/client/cl_main.lua")
    include("advanced_character_creator/client/cl_admin.lua")
    include("advanced_character_creator/client/cl_functions.lua")
    
    include("advanced_character_creator/vgui/cl_button.lua")
    include("advanced_character_creator/vgui/cl_toggle.lua")
    include("advanced_character_creator/vgui/cl_dmodel.lua")
    include("advanced_character_creator/vgui/cl_slider_button.lua")
    include("advanced_character_creator/vgui/cl_colormixer.lua")
    include("advanced_character_creator/vgui/cl_checkbox.lua")
    include("advanced_character_creator/vgui/cl_dscroll.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
    
    include("advanced_character_creator/vgui/cl_dtextentry.lua")
    include("advanced_character_creator/vgui/cl_dcombobox.lua")
    include("advanced_character_creator/vgui/cl_accordion.lua")
    include("advanced_character_creator/vgui/cl_slider.lua")
    include("advanced_character_creator/vgui/cl_circular_avatar.lua")
end

