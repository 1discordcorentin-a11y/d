-- oink.industries
-- lua source: addons/pac3/lua/autorun/pac_core_init.lua

if CLIENT&&pac&&!VLL_CURR_FILE&&!VLL2_FILEDEF then return end





















 do
 if pac&&pac.Panic then
 pcall(pac.Panic)
end

 include("pac3/core/client/init.lua")
end
