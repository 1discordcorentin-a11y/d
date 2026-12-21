-- oink.industries
-- lua source: lua/autorun/nxesc.lua
if SERVER then
	include("nxesc/sv_init.lua")
	AddCSLuaFile("nxesc/cl_init.lua")
else
	hook.AddRun("Initialize", "nxesc", function()
		include("nxesc/cl_init.lua")
	end)
end
