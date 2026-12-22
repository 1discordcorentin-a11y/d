-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/integrations/sam/sh_ranks.lua
if not PPGM or not PPGM.BootstrapLoaded then include("darkrp/gamemode/core/bootstrap.lua") end
do
local project = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project) end
project.RequirePhase("permissions")
end
PPGM.RequirePhase("ranks")
return true

