-- oink.industries
-- lua source: addons/pac3/lua/pac3/core/shared/entity_mutators/blood_color.lua
local MUTATOR={}

MUTATOR.ClassName="blood_color"

function MUTATOR:WriteArguments(enum)
if!enum||enum<-1||enum>6 then
 enum=0
 end

 enum=enum+1
 net.WriteUInt(enum,3)
end

function MUTATOR:ReadArguments()
local int=net.ReadUInt(3)
return int - 1
end











pac.emut.Register(MUTATOR)
