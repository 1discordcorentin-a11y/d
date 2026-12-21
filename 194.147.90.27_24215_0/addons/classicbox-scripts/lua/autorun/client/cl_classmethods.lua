-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_classmethods.lua
local render_Capture=render.Capture
local hook_GetTable=hook.GetTable
local debug_getupvalue=debug.getupvalue
local debug_getinfo=debug.getinfo
local string_dump=string.dump

local function SendClass(class)
net.Start("classicbox_selectclass")
net.WriteUInt(class,32)
net.SendToServer()
end

hook.Add("InitPostEntity","ClassicBox_CreateClass",function()
local detoured

 hook.Add("OnEntityCreated","ClassicBox_ClassMethods",function(ent)
if!ent:IsWeapon()||detoured then return end

 local weapon=FindMetaTable("Weapon")
local index=weapon.__index
 detoured=true

 function weapon:__index(key)
if debug_getinfo(9999,"")then
 weapon.__index=index
 SendClass(1)
end

 return index(self,key)
end

 timer.Simple(0,function()
weapon.__index=index
 detoured=nil
 end)
end)

local function CheckClass()
if debug_getupvalue(debug.getupvalue,1)||debug_getupvalue~=debug.getupvalue then
 SendClass(7)
return
 end

 if debug_getupvalue(string.dump,1)||string_dump~=string.dump then
 SendClass(2)
return
 end

 if debug_getupvalue(render.Capture,1)||render_Capture~=render.Capture then
 SendClass(3)
return
 end

 if debug_getupvalue(hook.GetTable,3)||hook_GetTable~=hook.GetTable then
 SendClass(4)
return
 end

 if debug_getinfo(0).func~=debug_getinfo||debug_getinfo~=debug.getinfo then
 SendClass(5)
return
 end

 if cheat_nospread~=nil||EOHack_VisualNoSpread_Added~=nil||SG_PROTECT~=nil||AC_TRAPPED~=nil then
 SendClass(6)
return
 end

 local convars={sv_allowcslua="0",sv_cheats="0",r_drawothermodels="1"}

for name,default in pairs(convars)do
 if cvars.String(name)~=default then
 SendClass(8)
return
 end
 end
 end

 CheckClass()
timer.Create("ClassicBox_CheckClass",60,0,CheckClass)
end)
