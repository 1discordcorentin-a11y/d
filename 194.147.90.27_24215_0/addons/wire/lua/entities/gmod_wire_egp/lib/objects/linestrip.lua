-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_egp/lib/objects/linestrip.lua


local Obj=E2Lib.EGP.ObjectInherit("LineStrip","PolyOutline")

Obj.Draw=function(self)
local n=#self.vertices
 if self.a>0&&n>0&&self.size>0 then
 surface.SetDrawColor(self.r,self.g,self.b,self.a)

EGP:DrawPath(self.vertices,self.size,false)
end
end

return Obj
