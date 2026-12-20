-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/autorun/pointshop.lua
if SERVER then AddCSLuaFile() include "pointshop/sv_init.lua" end
if CLIENT then include "pointshop/cl_init.lua" end

PS:Initialize()
