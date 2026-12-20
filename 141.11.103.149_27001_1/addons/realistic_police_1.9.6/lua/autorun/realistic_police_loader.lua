-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/autorun/realistic_police_loader.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/

Realistic_Police = Realistic_Police or {}

if SERVER then 
    include("realistic_police/server/sv_rpt_function.lua")
    include("realistic_police/server/sv_rpt_hook.lua")
    include("realistic_police/server/sv_rpt_net.lua")
    include("realistic_police/server/sv_rpt_tool.lua")

    AddCSLuaFile("realistic_police/client/cl_rpt_main.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_fonts.lua")

    AddCSLuaFile("realistic_police/client/cl_rpt_criminal.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_listreport.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_report.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_firefox.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_camera.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_license.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_cmd.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_fining.lua")
    AddCSLuaFile("realistic_police/client/cl_rpt_handcuff.lua")

    AddCSLuaFile("realistic_police/client/cl_rpt_notify.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
    
    AddCSLuaFile("realistic_police/languages/sh_language_en.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_tr.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_cn.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_fr.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_ptbr.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_ru.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_es.lua")
    AddCSLuaFile("realistic_police/languages/sh_language_de.lua")
    AddCSLuaFile("realistic_police/sh_rpt_materials.lua")
    AddCSLuaFile("realistic_police/sh_rpt_advanced.lua")
    AddCSLuaFile("realistic_police/shared/sh_functions.lua")
    AddCSLuaFile("realistic_police/sh_rpt_config.lua")
else 
    include("realistic_police/client/cl_rpt_criminal.lua")
    include("realistic_police/client/cl_rpt_listreport.lua")
    include("realistic_police/client/cl_rpt_report.lua")
    include("realistic_police/client/cl_rpt_firefox.lua")
    include("realistic_police/client/cl_rpt_camera.lua")
    include("realistic_police/client/cl_rpt_license.lua")
    include("realistic_police/client/cl_rpt_cmd.lua")
    include("realistic_police/client/cl_rpt_fining.lua")
    include("realistic_police/client/cl_rpt_handcuff.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- b3d4dfc5dda1a7be6386a1784a569443ebda3730acf3be1b1261c15969ffa28b
    
    include("realistic_police/client/cl_rpt_notify.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5157d923f067c31c8a8bade97c4eb89b2a760d4d68dd053ca862a8a92a1e5e38
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a0c4b63763c6e2371636b05178eeeea74bd9af5300d20527dfb3b5fb1057670
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- b3d4dfc5dda1a7be6386a1784a569443ebda3730acf3be1b1261c15969ffa28b

    include("realistic_police/client/cl_rpt_main.lua")
    include("realistic_police/client/cl_rpt_fonts.lua")
end

include("realistic_police/languages/sh_language_en.lua")
include("realistic_police/languages/sh_language_tr.lua")
include("realistic_police/languages/sh_language_cn.lua")
include("realistic_police/languages/sh_language_fr.lua")
include("realistic_police/languages/sh_language_ru.lua")
include("realistic_police/languages/sh_language_es.lua")
include("realistic_police/languages/sh_language_ptbr.lua")
include("realistic_police/languages/sh_language_de.lua")
include("realistic_police/sh_rpt_materials.lua")
include("realistic_police/sh_rpt_advanced.lua")
include("realistic_police/shared/sh_functions.lua")
include("realistic_police/sh_rpt_config.lua")

