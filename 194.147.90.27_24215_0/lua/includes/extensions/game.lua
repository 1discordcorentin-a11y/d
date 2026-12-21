-- oink.industries
-- lua source: lua/includes/extensions/game.lua

local AmmoTypes={}





















function game.AddAmmoType(tbl)
if!isstring(tbl.name)then
 ErrorNoHalt("bad argument #1 to 'AddAmmoType' ('name' key expected a string, got ".. type(tbl.name).. ")\n")
return
 end

 local name=string.lower(tbl.name)

for id,ammo in ipairs(AmmoTypes)do
 if name==string.lower(ammo.name)then
 AmmoTypes[ id]=tbl
 return
 end
 end

 table.insert(AmmoTypes,tbl)
end





function game.BuildAmmoTypes()




table.SortByMember(AmmoTypes,"name",true)

return AmmoTypes
end
