-- oink.industries
-- lua source: addons/fishingmod/lua/autorun/fishing_mod_init.lua












do

 include("fishing_mod/cl_init.lua")
concommand.Add("fishing_mod_menu",function()
if!IsValid(fishingmod.UpgradeMenu)then
 fishingmod.UpgradeMenu=vgui.Create('Fishingmod:ShopMenu')
end
 end)

end

include("fishing_mod/sh_init.lua")
