-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/autorun/pp_lvs_vehicules.lua
local SHARED = {
	"pp_lvs_vehicules/sons.lua",
	"pp_lvs_vehicules/ah50_flares.lua",
	"pp_lvs_vehicules/cephpinger_emp.lua",
	"pp_lvs_vehicules/cephpinger_keys.lua",
	"pp_lvs_vehicules/cephpinger_settings.lua",
	"pp_lvs_vehicules/crysis_chimera_flares.lua",
	"pp_lvs_vehicules/crysis_wz19_flares.lua",
	"pp_lvs_vehicules/oblivion_drone_keys.lua",
	"pp_lvs_vehicules/oblivion_drone_remote.lua",
	"pp_lvs_vehicules/spidertank_keys.lua",
	"pp_lvs_vehicules/spidertank_settings.lua",
}

local CLIENT_FILES = {
	"pp_lvs_vehicules/client/indicateurs.lua",
	"pp_lvs_vehicules/client/livrees.lua",
	"pp_lvs_vehicules/client/cephpinger_menu.lua",
	"pp_lvs_vehicules/client/cl_oblivion_drone.lua",
	"pp_lvs_vehicules/client/spidertank_menu.lua",
}

if SERVER then
	AddCSLuaFile()

	for _, path in ipairs(SHARED) do
		AddCSLuaFile(path)
	end
	for _, path in ipairs(CLIENT_FILES) do
		AddCSLuaFile(path)
	end
end

for _, path in ipairs(SHARED) do
	include(path)
end

if CLIENT then
	for _, path in ipairs(CLIENT_FILES) do
		include(path)
	end
end

