-- oink.industries
-- lua source: addons/precision-alignment/lua/precision_align/toolmodes/point_masscentre.lua
local MODE=PrecisionAlign.PointToolMode("Mass Centre",1020)

function MODE:GetClickPosition(_,_,Ent,Phys)
if!IsValid(Ent)then return end

 return Ent:LocalToWorld(Phys:GetMassCenter())
end
