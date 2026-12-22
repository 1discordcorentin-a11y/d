-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/bombs/entries/pp_tactical_bombs.lua
return function(...)
PPTacticalBombs=PPTacticalBombs or {}
local B=PPTacticalBombs
if SERVER then
    AddCSLuaFile("pp/arsenal/modules/bombs/sh_bombs.lua")
    AddCSLuaFile("pp/arsenal/modules/bombs/cl_bombs.lua")
end
include("pp/arsenal/modules/bombs/sh_bombs.lua")
if SERVER then include("pp/arsenal/modules/bombs/sv_bombs.lua") else include("pp/arsenal/modules/bombs/cl_bombs.lua") end

end

