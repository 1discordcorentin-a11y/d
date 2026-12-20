-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud_preload.lua
local BadModules = {
	ai_schedule = true,
	ai_task 	= true,
	widget 		= true,
	construct 	= true,
	saverestore	= true,
	halo 		= true, 
}

local function noop() end

saverestore = {
	AddSaveHook 	= noop,
	AddRestoreHook 	= noop,
}

halo = {
	Add = noop,
	RenderedEntity = function() return NULL end,
}

local _require = require
function require(name)
	if !BadModules[name] then
		return _require(name)
	end
end
