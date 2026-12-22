-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/load.lua
PPAirSupport=PPAirSupport or {}
local A=PPAirSupport
local state=A.LoaderState
if state then
 if state.status=="loaded" then return A end
 error("PPAirSupport loader: "..tostring(state.status).." "..tostring(state.path or ""))
end
state={status="loading"}
A.LoaderState=state
local function run()
 local project=include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project) end
project.RequirePhase("permissions")
 project.RequirePhase("critical")
 project.RequirePhase("demand")
 project.RequirePhase("target_classification")
 if SERVER then project.RequirePhase("database") end
 if SERVER then project.RequirePhase("permissions") end
 if CLIENT then project.RequirePhase("ui") end
 local shared={"pp/air_support/modules/strikes/shared/sh_config.lua","pp/air_support/modules/strikes/shared/sh_kmas_core.lua","pp/air_support/modules/strikes/shared/sh_pp_air_support_core.lua","pp/air_support/modules/strikes/shared/sh_pp_air_vehicle_hp.lua","pp/air_support/modules/strikes/shared/sh_pp_bomb_fx.lua","pp/air_support/modules/strikes/shared/sh_pp_plane_flight.lua","pp/air_support/modules/strikes/shared/sh_pp_remote_view_prone.lua", "pp/air_support/modules/strikes/shared/sh_tablet_settings.lua", "pp/air_support/modules/strikes/shared/sh_tablet_catalogue.lua", "pp/air_support/modules/strikes/shared/sh_tablet_codes.lua", "pp/air_support/modules/strikes/shared/sh_tablet_rights.lua"}
 local server={"pp/air_support/modules/strikes/server/sv_general_net_register.lua","pp/air_support/modules/strikes/server/sh_a_ksus_functions.lua","pp/air_support/modules/strikes/server/sv_airdrop.lua","pp/air_support/modules/strikes/server/sv_pp_bomb_budget.lua","pp/air_support/modules/strikes/server/sv_pp_air_support_state.lua","pp/air_support/modules/strikes/server/sv_pp_air_support_stream.lua","pp/air_support/modules/strikes/server/sv_pp_tablet_access_events.lua","pp/air_support/modules/strikes/server/sv_pp_wheelchair_damage.lua","pp/air_support/modules/strikes/server/sv_pp_air_support_sam_autoload.lua", "pp/air_support/modules/strikes/server/sv_tablet_settings.lua"}
 local client={"pp/air_support/modules/strikes/client/cl_kmas_core.lua","pp/air_support/modules/strikes/client/cl_pp_air_support_state.lua","pp/air_support/modules/strikes/client/cl_tablet_screen.lua","pp/air_support/modules/strikes/client/cl_tablet_entry.lua","pp/air_support/modules/strikes/client/cl_airdrop_vfx.lua","pp/air_support/modules/strikes/client/cl_pp_airdrop_motion.lua","pp/air_support/modules/strikes/client/cl_pp_500kg.lua", "pp/air_support/modules/strikes/client/cl_tablet_settings.lua"}
 local printingItems = "pp/air_support/modules/strikes/shared/sh_tablet_manufacturing_items.lua"
 local printingShared = "pp/air_support/modules/strikes/shared/sh_tablet_print.lua"
 local aircraftShared = "pp/air_support/modules/strikes/shared/sh_tablet_mw4_aircraft.lua"
 local printingServer = "pp/air_support/modules/strikes/server/sv_tablet_print.lua"
 if SERVER then
  AddCSLuaFile(printingItems)
  AddCSLuaFile(printingShared)
  if file.Exists(aircraftShared,"LUA") then AddCSLuaFile(aircraftShared) end
  AddCSLuaFile("pp/air_support/modules/strikes/load.lua")
  AddCSLuaFile("autorun/02_pp_air_support_loader.lua")
  for _,path in ipairs(shared) do AddCSLuaFile(path) end
  for _,path in ipairs(client) do AddCSLuaFile(path) end
 end
 local function load(path)
  state.path=path
  if include(path)~=true then error("PPAirSupport incomplete include: "..path) end
 end
 load(shared[1])
 load(printingItems)
 load(shared[2])
 if SERVER then load(server[1]) load(server[2]) end
 for i=3,#shared do load(shared[i]) end
 load(printingShared)
 if file.Exists(aircraftShared,"LUA") then load(aircraftShared) end
 if SERVER then
  for i=3,#server do load(server[i]) end
  load("pp/air_support/modules/strikes/server/sv_tablet_delivery_payment.lua")
  load(printingServer)
 else for _,path in ipairs(client) do load(path) end end
 state.path=nil
 state.status="loaded"
end
local ok,err=pcall(run)
if not ok then state.status="failed" state.error=err error(err) end
return A

