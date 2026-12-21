-- oink.industries
-- lua source: addons/e2power-rewrite/lua/starfall/libs_sh/e2power.lua
hook.Add("StarfallCanSuperUser","E2Power_Starfall",function(ply)
if ply:HasE2Power()then
 return true
 end
end)

return function(instance)
local player_methods,player_meta=instance.Types.Player.Methods,instance.Types.Player

local getply
instance:AddHook("initialize",function()
getply=player_meta.GetPlayer
end)




function player_methods:hasE2Power()
return getply(self):HasE2Power()
end

end
