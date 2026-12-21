-- oink.industries
-- lua source: lua/includes/modules/cleanup.lua

module("cleanup",package.seeall)

local cleanup_types={}

local function IsType(type)

for key,val in ipairs(cleanup_types)do

 if val==type then return true end

 end

 return false

end

function Register(type)

if type=="all"then return end

 for key,val in ipairs(cleanup_types)do

 if val==type then return end

 end

 table.insert(cleanup_types,type)

end

function GetTable()
return cleanup_types
end















































































































































































































do

 local function BuildPanel(pnl,command)
if!IsValid(pnl)then return end

 local cleanup_types_s={}
for _,val in ipairs(cleanup_types)do
 cleanup_types_s[ language.GetPhrase("Cleanup_".. val)]=val
 end

 pnl:Clear()
pnl:Help("#spawnmenu.utilities.cleanup.help")
pnl:Button("#spawnmenu.utilities.cleanup.all",command)

for key,val in SortedPairs(cleanup_types_s)do
 pnl:Button(key,command,val)
end
 end

 function UpdateUI()
local Panel=controlpanel.Get("User_Cleanup")
if IsValid(Panel)then BuildPanel(Panel,"gmod_cleanup")end

 local Panel=controlpanel.Get("Admin_Cleanup")
if IsValid(Panel)then BuildPanel(Panel,"gmod_admin_cleanup")end
 end

 hook.Add("PopulateToolMenu","Cleanup_RegisterToolMenu",function()

spawnmenu.AddToolMenuOption("Utilities","User","User_Cleanup","#spawnmenu.utilities.cleanup","","",function(pnl)
BuildPanel(pnl,"gmod_cleanup")
end)

spawnmenu.AddToolMenuOption("Utilities","Admin","Admin_Cleanup","#spawnmenu.utilities.cleanup","","",function(pnl)
BuildPanel(pnl,"gmod_admin_cleanup")
end)

end)

end
