-- oink.industries
-- lua source: lua/includes/modules/baseclass.lua



























module("baseclass",package.seeall)

local BaseClassTable={}

function Get(name)

if ENT then ENT.Base=name end
 if SWEP then SWEP.Base=name end

 BaseClassTable[name]=BaseClassTable[name]||{}

return BaseClassTable[name]

end

function Set(name,tab)

if!BaseClassTable[name]then

 BaseClassTable[name]=tab

 else

 table.Merge(BaseClassTable[name],tab)
setmetatable(BaseClassTable[name],getmetatable(tab))

end

 BaseClassTable[name].ThisClass=name

end
