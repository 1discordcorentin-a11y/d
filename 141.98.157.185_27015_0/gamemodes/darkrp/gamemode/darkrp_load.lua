-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/darkrp_load.lua
DarkRP.include_sv = (SERVER) and include or function() end
DarkRP.include_cl = (SERVER) and AddCSLuaFile or include
DarkRP.include_sh = function(f) DarkRP.include_sv(f) DarkRP.include_cl(f) end
DarkRP.include = function(f)
	if Cloud and Cloud.DevMode then print("DarkRP | " .. f) end
	if string.find(f, 'sv_') then
		DarkRP.include_sv(f)
	elseif string.find(f, 'cl_') then
		DarkRP.include_cl(f)
	else
		DarkRP.include_sh(f)
	end
end

local dont_load = {}
function DarkRP.DontLoadDirectory(dir)
	dont_load[dir] = true
end

DarkRP.include_dir = function(dir, recursive, cfg_needed)
	if dont_load[dir] then return end
	local fol = GM.FolderName .. '/gamemode/' .. dir .. '/'
	local files, folders = file.Find(fol .. '*', 'LUA')
	if cfg_needed && file.Exists(fol .. "sh_cfg.lua", "LUA") then
		DarkRP.include_sh(fol .. "sh_cfg.lua")
	end
	for _, f in ipairs(files) do
		if f == "sh_cfg.lua" then continue end
		if !string.EndsWith(f, ".lua") then continue end
		if string.StartWith(f, "_") then continue end
		DarkRP.include(fol .. f)
	end
	if (recursive ~= false) then
		for _, f in ipairs(folders) do
			if f == "tests" && !Cloud.DevMode then continue end
			local new = dir .. '/' .. f
			if dont_load[new] then continue end
			DarkRP.include_dir(new, true, cfg_needed)
		end
	end
end

-- Folders here load only when Cloud.TestMode (Dev or QA hostname). See cloud-gaming Cloud.TestMode.
local dev = {
	economy_balance = true,
}

function DarkRP.LoadModules()
	local fol = GM.FolderName .."/gamemode/modules/"
	local _, folders = file.Find(fol .. '*', 'LUA')
	for _, folder in ipairs(folders) do
		if dev[folder] && !(Cloud and Cloud.TestMode) then continue end
		local modPath = "modules/" .. folder
		if dont_load[modPath] then continue end
		if file.Exists(fol .. folder .. "/sh_cfg.lua", "LUA") then
			DarkRP.include_sh(fol .. folder .. '/' .. "sh_cfg.lua")
		end
		DarkRP.include_dir(modPath, true, true)
	end
end

DarkRP.include_dir("util")
DarkRP.include_dir("base", true, true)
DarkRP.include_sh("config/sh_settings_old.lua")
DarkRP.include_sh("config/sh_settings.lua")

DarkRP.DARKRP_LOADING = true
DarkRP.include_sh("config/sh_jobs.lua")
DarkRP.include_sh("config/sh_ztm_darkrp.lua")
if DarkRP.EnableBitminers ~= false then
	DarkRP.include_sh("config/sh_ch_bitminers_2_entities.lua")
end
DarkRP.include_sh("config/sh_cigarette_factory_entities.lua")
DarkRP.include_sh("config/sh_entities.lua")
DarkRP.include_sh("config/sh_licenseweapons.lua")
DarkRP.include_sh("config/sh_ammo.lua")
DarkRP.include_sh("config/sh_door_groups.lua")
DarkRP.include_sh("config/sh_shipments.lua")
DarkRP.include_sh("config/sh_english.lua")
DarkRP.DARKRP_LOADING = nil

DarkRP.DontLoadDirectory("modules/crypto")
if not DarkRP.EnableCocaine then
	DarkRP.DontLoadDirectory("modules/cocaine")
end
DarkRP.LoadModules()
DarkRP.include_cl("modules/cl_afk.lua")

hook.Call("DarkRPFinishedLoading", GM)
hook.Run("loadCustomDarkRPItems")
