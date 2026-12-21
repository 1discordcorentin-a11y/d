-- oink.industries
-- lua source: addons/pac3/lua/autorun/pac_extra_init.lua

if CLIENT&&pac&&pace&&pacx&&!VLL_CURR_FILE&&!VLL2_FILEDEF then return end

if!pace then
 include("autorun/pac_editor_init.lua")
end

if!pace then
 error("pac extra requires the pac editor")
end




















 do
 include("pac3/extra/client/init.lua")
end
