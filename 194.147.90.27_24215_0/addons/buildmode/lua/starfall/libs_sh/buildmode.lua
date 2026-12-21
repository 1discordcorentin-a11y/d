-- oink.industries
-- lua source: addons/buildmode/lua/starfall/libs_sh/buildmode.lua
return function(instance)
local player_methods,player_meta=instance.Types.Player.Methods,instance.Types.Player

local getply
instance:AddHook("initialize",function()
getply=player_meta.GetPlayer
end)




function player_methods:isBUILD()
return getply(self):HasBuildMode()
end




function player_methods:isPVP()
return!getply(self):HasBuildMode()
end

end
