-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/entry_shared.lua
echat = echat or {}
echat.EmojiMaterials = echat.EmojiMaterials or {}
echat.Materials = echat.Materials or {}

local errorMat = CLIENT and Material("error") or nil
function echat:GetMaterial(filename)
	return echat.Materials[filename] or errorMat
end

if ( SERVER ) then

	resource.AddWorkshop( "3152189815" )
end

local project = include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("presentation")
local root = "pp/communications/modules/chat/"
local load = project.Library.Load

local function initialize()
	if echat.addon then return end
	if CLIENT then
		local graphics = project.Library.Presentation
		graphics:MaterialsIn("echat", echat.Materials)
		graphics:MaterialsIn("echat/emoji", echat.EmojiMaterials, true)
	end
	project.Library.Resource("resource/fonts/inter_regular.ttf")
	project.Library.Resource("resource/fonts/robotomono_regular.ttf")
	load(root, "config/meta.lua", "sh_")
	load(root, "config/config.lua", "sh_")
	load(root, "config/ingame_config.lua", "sh_")
	load(root, "config/themes.lua", "cl_")
	load(root, "config/languages.lua", "cl_")
	load(root, "vgui/echat_choicelist.lua", "cl_")
	load(root, "vgui/echat_dmenu.lua", "cl_")
	load(root, "vgui/echat_dmenu_option.lua", "cl_")
	load(root, "vgui/echat_richtext.lua", "cl_")
	load(root, "vgui/echat_text_entry.lua", "cl_")
	load(root, "core/tools/fonts.lua", "sh_")
	load(root, "core/tools/module_loader.lua", "cl_")
	load(root, "core/tools/parsers_core.lua", "sh_")
	load(root, "core/tools/auto_complete.lua", "cl_")
	load(root, "core/tools/server_funcs.lua", "sv_")
	load(root, "core/parsers.lua", "sh_")
	load(root, "core/complete_helpers.lua", "cl_")
	load(root, "core/modules/chatlisteners.lua", "sh_")
	load(root, "core/modules/darkrp_overrides.lua", "sh_")
	load(root, "core/modules/game_events.lua", "sh_")
	load(root, "core/modules/livechat.lua", "sh_")
	load(root, "core/modules/parser_examples.lua", "sh_")
	load(root, "client/cl_window.lua", "cl_")
	load(root, "client/cl_api.lua", "cl_")
end

if SERVER or GAMEMODE then
	initialize()
else
	hook.Add("Initialize", "pp/presentation/echat", initialize)
end

return true

