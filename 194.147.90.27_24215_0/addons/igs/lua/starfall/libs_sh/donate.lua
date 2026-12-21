-- oink.industries
-- lua source: addons/igs/lua/starfall/libs_sh/donate.lua
return function(instance)
local player_methods,player_meta=instance.Types.Player.Methods,instance.Types.Player

local getply
instance:AddHook("initialize",function()
getply=player_meta.GetPlayer
end)




function player_methods:hasVIP()
return getply(self):GetCBBool("CB_VIP")
end

end
