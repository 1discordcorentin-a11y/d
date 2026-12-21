-- oink.industries
-- lua source: addons/m9k_monorepo/lua/autorun/m9k_eyeposfix.lua
local PLAYER=FindMetaTable("Player")
local PLAYER_GetShootPos=PLAYER.GetShootPos

function PLAYER:M9K_GetShootPos()
return self.M9K_RealShootpos||PLAYER_GetShootPos(self)
end

hook.Add("SetupMove","M9K_ShootPosPredFix",function(ply,mv,cmd)
ply.M9K_RealShootpos=PLAYER_GetShootPos(ply)
end)
