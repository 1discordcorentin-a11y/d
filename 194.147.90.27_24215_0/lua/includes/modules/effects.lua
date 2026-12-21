-- oink.industries
-- lua source: lua/includes/modules/effects.lua
local ents=ents
local pairs=pairs
local ipairs=ipairs
local string=string
local table=table





module("effects")

local EffectList={}

function Register(t,name)

name=string.lower(name)

local old=EffectList[ name]

EffectList[ name]=t





 if old!=nil then




 for _,entity in ipairs(ents.FindByClass(name))do




 table.Merge(entity,t)

end

 end

end

function Create(name,retval)

name=string.lower(name)



if EffectList[ name]==nil then return nil end

 local NewEffect=retval||{}

for k,v in pairs(EffectList[ name])do

 NewEffect[ k]=v

 end

 table.Merge(NewEffect,EffectList[ "base"])

return NewEffect

end

function GetList()

local result={}

for k,v in pairs(EffectList)do
 table.insert(result,v)
end

 return result

end
