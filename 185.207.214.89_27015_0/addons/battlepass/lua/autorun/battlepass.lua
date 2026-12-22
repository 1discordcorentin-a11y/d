-- oink.industries
-- lua source: addons/battlepass/lua/autorun/battlepass.lua
BATTLEPASS = BATTLEPASS or {}

if SERVER then
	BATTLEPASS.Generated = BATTLEPASS.Generated or {
		["rewards"] = {},
		["quests_daily"] = {},
		["quests_seasonal"] = {}
	}
else
	BATTLEPASS.ClientData = BATTLEPASS.ClientData or {
		["quests_progress"] = {},
		["quests_completed"] = {}
	}
end

local struct = {
	["sh"] = {
		"battlepass/core/sh_vars.lua",
		"battlepass/utilities/sh_igs.lua",
		"battlepass/utilities/sh_mcrafts.lua",
		"battlepass/utilities/sh_premium.lua",
		"battlepass/meta/rewards.lua",
		"battlepass/meta/quests.lua",
		"battlepass/meta/types.lua",
		"battlepass/config/types.lua",
		"battlepass/config/rewards.lua",
		"battlepass/config/quests_daily.lua",
		"battlepass/config/quests_seasonal.lua",
		"battlepass/core/sh_experience.lua"
	},
	["cl"] = {
		"battlepass/utilities/cl_scale.lua",
		"battlepass/utilities/cl_lerpcolor.lua",
		"battlepass/utilities/cl_textwrap.lua",
		"battlepass/utilities/cl_time.lua",
		"battlepass/utilities/cl_f7.lua",
		"battlepass/menu/cl_fonts.lua",
		"battlepass/vgui/close.lua",
		"battlepass/vgui/hscrollbar.lua",
		"battlepass/vgui/hscroll.lua",
		"battlepass/vgui/label.lua",
		"battlepass/vgui/category.lua",
		"battlepass/vgui/rcard.lua",
		"battlepass/vgui/qcard.lua",
		"battlepass/vgui/frame.lua",
		"battlepass/menu/cl_init.lua",
		"battlepass/sync/cl_network.lua",
		"battlepass/core/cl_hud.lua"
	},
	["sv"] = {
		"battlepass/generator/rewards.lua",
		"battlepass/generator/quests.lua",
		"battlepass/core/sv_init.lua",
		"battlepass/core/sv_hooks.lua",
		"battlepass/menu/sv_init.lua",
		"battlepass/data/sv_functions.lua",
		"battlepass/data/sv_hooks.lua",
		"battlepass/sync/sv_functions.lua",
		"battlepass/sync/sv_hooks.lua"
	}
}

for realm, files in pairs(struct) do
	if realm == "sh" then
		for _, path in ipairs(files) do
			AddCSLuaFile(path)
			include(path)
		end
	end

	if realm == "cl" then
		for _, path in ipairs(files) do
			AddCSLuaFile(path)
			if CLIENT then
				include(path)
			end
		end
	end

	if realm == "sv" and SERVER then
		for _, path in ipairs(files) do
			include(path)
		end
	end
end
