-- oink.industries
-- lua source: addons/precision-alignment/lua/precision_align/toolmodes/point_coordinatecentre.lua
local MODE=PrecisionAlign.PointToolMode("Coordinate Centre",1010)

function MODE:GetClickPosition(_,_,Ent,_)
if!IsValid(Ent)then return end

 return Ent:GetPos()
end
