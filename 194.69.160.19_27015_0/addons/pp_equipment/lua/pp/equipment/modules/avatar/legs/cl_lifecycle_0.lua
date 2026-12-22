-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/avatar/legs/cl_lifecycle.lua
local C={}
function C.Clear(owner)
    if not owner then return end
    local entity=owner.LegEnt
    owner.LegEnt=nil
    if IsValid(entity) then entity:Remove() end
end
return C

