-- oink.industries
-- lua source: addons/advanced_weapon_license_v1.1.6/lua/autorun/awl_loader.lua
/*
    Addon id: 298e22d1-de1d-4fc5-8779-0cba05488946
    Version: v1.1.6 (stable)
*/

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d432b1b59ec095486fc9652104f727d9eaf6412226d18f96dc4abe2260c4844

include("advanced_weapon_license/sh_config_awl.lua")
include("advanced_weapon_license/sh_advanced_config.lua")
include("advanced_weapon_license/sh_material_awl.lua")
include("advanced_weapon_license/languages/sh_language_en.lua")
include("advanced_weapon_license/languages/sh_language_fr.lua")
include("advanced_weapon_license/languages/sh_language_ru.lua")
include("advanced_weapon_license/languages/sh_language_tr.lua")
include("advanced_weapon_license/shared/sh_function.lua")

if SERVER then 
    include("advanced_weapon_license/server/sv_sql.lua")
    include("advanced_weapon_license/server/sv_function.lua")
    include("advanced_weapon_license/server/sv_hook.lua")
    include("advanced_weapon_license/server/sv_net.lua")

    AddCSLuaFile("advanced_weapon_license/client/cl_main.lua") 
    AddCSLuaFile("advanced_weapon_license/client/cl_font.lua")
    AddCSLuaFile("advanced_weapon_license/client/cl_admin.lua")
    AddCSLuaFile("advanced_weapon_license/client/cl_notify.lua")
    AddCSLuaFile("advanced_weapon_license/languages/sh_language_en.lua")
    AddCSLuaFile("advanced_weapon_license/languages/sh_language_fr.lua")
    AddCSLuaFile("advanced_weapon_license/languages/sh_language_ru.lua")
    AddCSLuaFile("advanced_weapon_license/languages/sh_language_tr.lua")
    AddCSLuaFile("advanced_weapon_license/shared/sh_function.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

    AddCSLuaFile("advanced_weapon_license/sh_config_awl.lua")
    AddCSLuaFile("advanced_weapon_license/sh_material_awl.lua")
    AddCSLuaFile("advanced_weapon_license/sh_advanced_config.lua")
else 
    include("advanced_weapon_license/client/cl_main.lua")
    include("advanced_weapon_license/client/cl_font.lua")
    include("advanced_weapon_license/client/cl_admin.lua")
    include("advanced_weapon_license/client/cl_notify.lua")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cdd0b1d1a6df05999ab1623abdbc4afa3f55feb2df2cf31561d3f4e3d025443

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6392f6dcb0886a10e8e5ecf8d8bbe8ad1e584d8514a38c8b72837a6359aa9c9

