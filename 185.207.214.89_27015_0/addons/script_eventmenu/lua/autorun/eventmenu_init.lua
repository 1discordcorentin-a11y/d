-- oink.industries
-- lua source: addons/script_eventmenu/lua/autorun/eventmenu_init.lua
if SERVER then
	AddCSLuaFile 'eventmenu/sh_eventmenu.lua'
	AddCSLuaFile 'eventmenu/cl_eventmenu.lua'
	AddCSLuaFile 'eventmenu/cl_live.lua'
end

include 'eventmenu/sh_eventmenu.lua'

if CLIENT then
	include 'eventmenu/cl_eventmenu.lua'
	include 'eventmenu/cl_live.lua'
else
	hook.Add('OnGamemodeLoaded', 'eventmenu.Load', function()
		include 'eventmenu/sv_eventmenu.lua'
		include 'eventmenu/sv_live.lua'
	end)
end

