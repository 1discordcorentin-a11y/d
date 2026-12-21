-- oink.industries
-- lua source: addons/wire/lua/wire/timedpairs.lua
















if!WireLib then return end

local next=next
local pairs=pairs
local unpack=unpack
local pcall=pcall

local functions={}
function WireLib.TimedpairsGetTable()
return functions
end

function WireLib.TimedpairsStop(name)
functions[name]=nil
end

local function copy(t)
local ret={}
for k,v in pairs(t)do
 ret[#ret+1]={key=k,value=v}
end
 return ret
end

local function Timedpairs()
if!next(functions)then return end

 local toremove={}

for name,data in pairs(functions)do
 for i=1,data.step do
 data.currentindex=data.currentindex+1
 local lookup=data.lookup||{}
if data.currentindex<=#lookup then
 local kv=lookup[data.currentindex]||{}
local ok,err=xpcall(data.callback,debug.traceback,kv.key,kv.value,unpack(data.args))

if!ok then
 ErrorNoHalt("Error in Timedpairs '".. name .. "': ".. err)
toremove[#toremove+1]=name
 break
 elseif err==false then
 toremove[#toremove+1]=name
 break
 end
 else
 if data.endcallback then
 local kv=lookup[data.currentindex-1]||{}
local ok,err=xpcall(data.endcallback,debug.traceback,kv.key,kv.value,unpack(data.args))

if!ok then
 ErrorNoHalt("Error in Timedpairs '".. name .. "' (in end function): ".. err)
end
 end
 toremove[#toremove+1]=name
 break
 end
 end
 end

 for i=1,#toremove do
 functions[toremove[i]]=nil
 end
end
 do
 hook.Add("PostRenderVGUI","WireLib_Timedpairs",Timedpairs)


end

function WireLib.Timedpairs(name,tab,step,callback,endcallback,...)
functions[name]={lookup=copy(tab),step=step,currentindex=0,callback=callback,endcallback=endcallback,args={...}}
end

function WireLib.Timedcall(callback,...)
local dummytab={true}
WireLib.Timedpairs("Timedcall_"..tostring(dummytab),dummytab,1,function(k,v,...)callback(...)end,nil,...)
end
