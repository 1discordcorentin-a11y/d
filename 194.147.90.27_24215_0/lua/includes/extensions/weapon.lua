-- oink.industries
-- lua source: lua/includes/extensions/weapon.lua

AddCSLuaFile()

local meta=FindMetaTable("Weapon")
local entity=FindMetaTable("Entity")


if!meta then return end




function meta:__index(key)




local val=meta[key]
if val!=nil then return val end




 local val=entity[key]
if val!=nil then return val end




 local tab=entity.GetTable(self)
if tab!=nil then
 local val=tab[ key]
if val!=nil then return val end
 end





 if key=="Owner"then return entity.GetOwner(self)end

 return nil

end
