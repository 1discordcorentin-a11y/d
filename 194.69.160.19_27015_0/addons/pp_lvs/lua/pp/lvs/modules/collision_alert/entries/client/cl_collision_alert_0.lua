-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/collision_alert/entries/client/cl_collision_alert.lua
local context={}
do local factory=include("pp/lvs/modules/collision_alert/client/cl_audio.lua") if not isfunction(factory) then error("incomplete factory: pp/lvs/modules/collision_alert/client/cl_audio.lua",0) end if factory(context)~=true then error("incomplete context: pp/lvs/modules/collision_alert/client/cl_audio.lua",0) end end
do local factory=include("pp/lvs/modules/collision_alert/client/cl_scan.lua") if not isfunction(factory) then error("incomplete factory: pp/lvs/modules/collision_alert/client/cl_scan.lua",0) end if factory(context)~=true then error("incomplete context: pp/lvs/modules/collision_alert/client/cl_scan.lua",0) end end
do local factory=include("pp/lvs/modules/collision_alert/client/cl_hud.lua") if not isfunction(factory) then error("incomplete factory: pp/lvs/modules/collision_alert/client/cl_hud.lua",0) end if factory(context)~=true then error("incomplete context: pp/lvs/modules/collision_alert/client/cl_hud.lua",0) end end
return true

