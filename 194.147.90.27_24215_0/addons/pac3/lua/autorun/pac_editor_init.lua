-- oink.industries
-- lua source: addons/pac3/lua/autorun/pac_editor_init.lua

if CLIENT&&pac&&pace&&!VLL_CURR_FILE&&!VLL2_FILEDEF then return end

if!pac then
 include("autorun/pac_core_init.lua")
end

if!pac then
 error("pac editor requires pac core")
end




















 do
 include("pac3/editor/client/init.lua")
end
