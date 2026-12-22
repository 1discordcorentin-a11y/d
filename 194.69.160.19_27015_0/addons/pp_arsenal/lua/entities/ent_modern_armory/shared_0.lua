-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/ent_modern_armory/shared.lua
local ppProject = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(ppProject) end
ppProject.RequirePhase("permissions")
ppProject.RequirePhase("runtime")
ppProject.RequirePhase("characters_catalogue")
ppProject.RequirePhase("vitals")
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("pp/arsenal/modules/armory/sh_catalog.lua")
    AddCSLuaFile("pp/arsenal/modules/armory/sh_support_flight.lua")
    AddCSLuaFile("pp/arsenal/modules/armory/sh_access.lua")
    AddCSLuaFile("pp/arsenal/modules/armory/sh_armory_config.lua")
    AddCSLuaFile("pp/arsenal/modules/armory/sh_armory_edit.lua")
    AddCSLuaFile("pp/arsenal/modules/armory/cl_armory_forms.lua")
    AddCSLuaFile("pp/arsenal/modules/armory/cl_armory_config.lua")
    AddCSLuaFile("pp/arsenal/modules/armory/cl_armory.lua")
end

local context = include("pp/arsenal/modules/armory/sh_catalog.lua")(ENT)
include("pp/arsenal/modules/armory/sh_support_flight.lua")(context.CONFIG.Items.support)
local permission = context.Catalogue
assert(ppProject.Permissions.Register(permission.Permission, permission.Definition))
if SERVER then include("pp/arsenal/modules/armory/sv_armory.lua")(ENT, context) end
if CLIENT then include("pp/arsenal/modules/armory/cl_armory.lua")(ENT, context) end

