-- oink.industries
-- lua source: addons/pp_arsenal/lua/autorun/arc9_mw19.lua
AddCSLuaFile()

if (math.random(1, 100) == 1) then
   list.Set( "ContentCategoryIcons", "ARC9 - MW2019", "vgui/ahmad.png" )
   else
   list.Set( "ContentCategoryIcons", "ARC9 - MW2019", "vgui/mw_icon2.png" )
end


ARC9MW19BaseInstalled = true
