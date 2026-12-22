-- oink.industries
-- lua source: addons/pp_air_support/lua/sam/modules/sh_pp_tablet_configuration.lua
local PERMISSION = "pp_air_support_configure"

sam.permissions.add(PERMISSION, "Projet Patate", "superadmin")

PPAirSupport = PPAirSupport or {}
PPAirSupport.TabletSettingsPermission = PERMISSION

