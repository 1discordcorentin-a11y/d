-- oink.industries
-- lua source: addons/e2power-rewrite/lua/autorun/client/cl_e2power.lua
local PLAYER=FindMetaTable("Player")

function PLAYER:HasE2Power()
return self:GetCBBool("E2PStatus")
end
