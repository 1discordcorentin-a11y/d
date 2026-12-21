-- oink.industries
-- lua source: addons/classicbox-scripts/lua/starfall/libs_sh/classicbox.lua
return function(instance)
local player_methods,unwrap=instance.Types.Player.Methods,instance.Types.Player.Unwrap




function player_methods:getDescription()
return unwrap(self):GetCBString("player_description","")
end




function player_methods:getTimePlayed()
return unwrap(self):GetUTimeTotalTime()
end




function player_methods:isInSafezone()
return unwrap(self):GetCBFloat("safezone_time",false)~=false
end




function player_methods:isSafezoneSafe()
return unwrap(self):GetCBFloat("safezone_time",math.huge)<=CurTime()
end




function player_methods:isGagged()
return unwrap(self):GetCBInt("ulx_gagged_time",false)~=false
end




function player_methods:isJailed()
return unwrap(self):GetCBInt("ulx_jail_time",false)~=false
end

end
