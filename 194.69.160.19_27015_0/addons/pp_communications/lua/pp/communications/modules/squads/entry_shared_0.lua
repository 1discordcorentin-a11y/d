-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/entry_shared.lua
local project = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project) end
project.RequirePhase("library")
project.RequirePhase("permissions")
project.RequirePhase("radio_policy")
SquadSystem = SquadSystem or {}

local function loadSquads()
	local root = "pp/communications/modules/squads/"
	local function AddFile(name)
		project.Library.Load(root, name)
	end

	AddFile("sh_config.lua")
	AddFile("sh_language.lua")

	AddFile("sh_pp_integration.lua")
	AddFile("sh_catalog_codec.lua")
	AddFile("sv_assignment_cache.lua")

	AddFile("cl_main.lua")
	AddFile("cl_menu.lua")
	AddFile("cl_net.lua")
	AddFile("cl_pp_menu.lua")
	AddFile("sh_main.lua")
	AddFile("sh_member_positions.lua")
	AddFile("sv_main.lua")
	AddFile("sv_net.lua")
	AddFile("sv_pp_integration.lua")
	AddFile("sv_sync.lua")
	AddFile("cl_sync.lua")
	if SERVER and not isfunction(SquadSystem.PublishCatalog) or CLIENT and not isfunction(SquadSystem.RequestCatalog) then
		error("SquadSystem sync_incomplete", 0)
	end
	SquadSystem.PPReady = true
	hook.Run("SquadSystem.Loaded")
	hook.Run("SquadSystem.PPReady", SquadSystem)
end

timer.Simple(0, loadSquads)

return true

