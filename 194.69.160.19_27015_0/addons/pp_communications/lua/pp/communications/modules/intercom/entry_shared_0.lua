-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/intercom/entry_shared.lua
local root = "pp/communications/modules/intercom/"
local project = include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("library")
if SERVER then AddCSLuaFile(root .. "entry_shared.lua") end
project.Library.Load(root, "sh_adapter.lua")
RDV = RDV or {}
RDV.INTERCOM = RDV.INTERCOM or {CFG = {}}
project.Library.Load(root, "config/sh_config.lua", "sh_")
project.Library.Load(root, "config/sh_aconfig.lua", "sh_")
project.Library.Load(root, "config/languages/sh_en.lua", "sh_")
PPIntercom.Ready = true
hook.Run("PP.Intercom.ProviderReady")

return true

