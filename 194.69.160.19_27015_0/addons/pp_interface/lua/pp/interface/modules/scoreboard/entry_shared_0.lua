-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/scoreboard/entry_shared.lua
escore2 = escore2 or {}
escore2.config = escore2.config or {}
escore2.Materials = escore2.Materials or {}
escore2.download_path = "escore2"

local errorMat = CLIENT and Material("error") or nil
local iconNames={["search.png"]="search",["cog.png"]="settings",["steam.png"]="identity",["link.png"]="discord_link",["copy.png"]="duplicate",["goto.png"]="goto",["bring.png"]="bring",["return.png"]="return_player",["freeze.png"]="freeze",["unfreeze.png"]="unfreeze",["kick.png"]="dismiss",["ban.png"]="ban",["ghost.png"]="noclip",["list.png"]="roster",["user.png"]="person",["job.png"]="branch",["star.png"]="star",["wallet.png"]="cash",["kill.png"]="kill_stat",["skull.png"]="death",["time.png"]="clock",["level.png"]="level_stat"}
function escore2:GetMaterial(filename)
    local name=iconNames[filename]
    if CLIENT and name and PP and PP.UI and PP.UI.IconMaterial then
        local material=PP.UI.IconMaterial(name)
        if material then return material end
    end
	return self.Materials[filename] or errorMat
end

if ( SERVER ) then

	resource.AddWorkshop( "3319452278" )
end

local project = include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("presentation")
local root = "pp/interface/modules/scoreboard/"
local load = project.Library.Load

local function initialize()
	if escore2.addon then return end
	if CLIENT then
		local graphics = project.Library.Presentation
		graphics:MaterialsIn("escore2", escore2.Materials)
	end
	project.Library.Resource("resource/fonts/montserrat_regular.ttf")
	load(root, "config/es2_meta.lua", "sh_")
	load(root, "config/es2_config.lua", "sh_")
	load(root, "core/common/es2_column_meta.lua", "sh_")
	load(root, "core/common/es2_pp_identity.lua", "sh_")
	load(root, "core/es2_columns.lua", "sh_")
	load(root, "config/es2_ingame_cfg.lua", "sh_")
	load(root, "config/es2_themes.lua", "cl_")
	load(root, "config/es2_languages.lua", "sh_")
	load(root, "vgui/es2_category_pnl.lua", "cl_")
	load(root, "vgui/es2_particle_pnl.lua", "cl_")
	load(root, "vgui/es2_player_bar.lua", "cl_")
	load(root, "core/common/es2_sort_meta.lua", "cl_")
	load(root, "core/common/es2_button_meta.lua", "cl_")
	load(root, "core/es2_buttons.lua", "cl_")
	load(root, "core/es2_build.lua", "cl_")
end

if SERVER or GAMEMODE then
	initialize()
else
	hook.Add("Initialize", "pp/presentation/escore2", initialize)
end

return true

