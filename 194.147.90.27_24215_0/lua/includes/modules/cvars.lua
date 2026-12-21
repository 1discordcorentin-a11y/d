-- oink.industries
-- lua source: lua/includes/modules/cvars.lua

local table=table
local type=type
local istable=istable
local isstring=isstring
local assert=assert
local format=string.format
local GetConVar=GetConVar





module("cvars")

local ConVars={}





function GetConVarCallbacks(name,createIfNotFound)

local tab=ConVars[ name]
if createIfNotFound&&!tab then
 tab={}
ConVars[ name]=tab
 end

 return tab

end





function OnConVarChanged(name,old,new)

local tab=GetConVarCallbacks(name)
if!tab then return end

 for i=1,#tab do
 local callback=tab[ i]
if istable(callback)then
 callback[ 1](name,old,new)
else
 callback(name,old,new)
end
 end

end





function AddChangeCallback(name,func,identifier)

if identifier then
 assert(isstring(identifier),format("bad argument #%i (string expected, got %s)",3,type(identifier)))
end

 local tab=GetConVarCallbacks(name,true)

if!identifier then
 table.insert(tab,func)
return
 end

 for i=1,#tab do
 local callback=tab[ i]
if istable(callback)&&callback[ 2]==identifier then
 callback[ 1]=func
 return
 end
 end

 table.insert(tab,{func,identifier})

end





function RemoveChangeCallback(name,identifier)

if identifier then
 assert(isstring(identifier),format("bad argument #%i (string expected, got %s)",2,type(identifier)))
end

 local tab=GetConVarCallbacks(name,true)
for i=1,#tab do
 local callback=tab[ i]
if istable(callback)&&callback[ 2]==identifier then
 table.remove(tab,i)
break
 end
 end

end





function String(name,default)

local convar=GetConVar(name)
if convar~=nil then
 return convar:GetString()
end

 return default

end





function Number(name,default)

local convar=GetConVar(name)
if convar~=nil then
 return convar:GetFloat()
end

 return default

end





function Bool(name,default)

local convar=GetConVar(name)
if convar~=nil then
 return convar:GetBool()
end

 return default

end
