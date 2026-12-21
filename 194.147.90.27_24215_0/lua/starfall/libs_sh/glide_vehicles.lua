-- oink.industries
-- lua source: lua/starfall/libs_sh/glide_vehicles.lua
return function(instance)

local ents_methods,unwrap=instance.Types.Entity.Methods,instance.Types.Entity.Unwrap



function ents_methods:isGlideVehicle()
return unwrap(self).IsGlideVehicle&&true||false
end

end
