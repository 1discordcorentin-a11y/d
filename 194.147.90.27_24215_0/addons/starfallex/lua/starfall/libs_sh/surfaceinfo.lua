-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/surfaceinfo.lua








SF.RegisterType("SurfaceInfo",true,false,FindMetaTable("SurfaceInfo"))

return function(instance)

local surfaceinfo_methods,surfaceinfo_meta,swrap,sunwrap=instance.Types.SurfaceInfo.Methods,instance.Types.SurfaceInfo,instance.Types.SurfaceInfo.Wrap,instance.Types.SurfaceInfo.Unwrap



function surfaceinfo_meta:__tostring()
return "SurfaceInfo"
end




local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap








do
 local lwrap,lunwrap=instance.Types.LockedMaterial.Wrap,instance.Types.LockedMaterial.Unwrap

 function surfaceinfo_methods:getMaterial()
return lwrap(sunwrap(self):GetMaterial())
end
end




function surfaceinfo_methods:getVertices()
local t=sunwrap(self):GetVertices()
local out={}
if!t then return out end
 for k,vec in ipairs(t)do
 out[k]=vwrap(vec)
end
 return out
end





function surfaceinfo_methods:isNoDraw()
return sunwrap(self):IsNoDraw()
end





function surfaceinfo_methods:isSky()
return sunwrap(self):IsSky()
end





function surfaceinfo_methods:isWater()
return sunwrap(self):IsWater()
end

end
