-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/physenv.lua






SF.RegisterLibrary("physenv")


return function(instance)

local physenv_lib=instance.Libraries.physenv
local vwrap=instance.Types.Vector.Wrap



function physenv_lib.getAirDensity()
return physenv.GetAirDensity()
end



function physenv_lib.getGravity()
return vwrap(physenv.GetGravity())
end




function physenv_lib.getPerformanceSettings()
return instance.Sanitize(physenv.GetPerformanceSettings())
end

end
