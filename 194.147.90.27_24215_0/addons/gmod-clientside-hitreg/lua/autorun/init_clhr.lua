-- oink.industries
-- lua source: addons/gmod-clientside-hitreg/lua/autorun/init_clhr.lua
if game.SinglePlayer()then
 return
end

CLHR=CLHR||{}
CLHR.Exceptions=CLHR.Exceptions||{}

include("clhr/sh_clhr.lua")
