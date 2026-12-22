-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/bootstrap.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("pp/integrations/integrations/sam/sh_categories.lua")
    AddCSLuaFile("pp/integrations/integrations/sam/sh_ranks.lua")
    AddCSLuaFile("pp/integrations/modules/character_models/bootstrap.lua")
    AddCSLuaFile("pp/integrations/modules/character_models/cl_k9_legs.lua")
    AddCSLuaFile("pp/integrations/modules/character_models/client/cl_controls.lua")
    AddCSLuaFile("pp/integrations/modules/character_models/client/cl_oled.lua")
    AddCSLuaFile("pp/integrations/modules/character_models/client/cl_uniform_lenses.lua")
    AddCSLuaFile("pp/integrations/modules/character_models/client/cl_uniform_surfaces.lua")
    AddCSLuaFile("pp/integrations/modules/character_models/shared/sh_animation_safety.lua")
    AddCSLuaFile("pp/integrations/modules/character_models/shared/sh_k9_prone.lua")
    AddCSLuaFile("pp/integrations/modules/character_models/shared/sh_model_compat.lua")
    AddCSLuaFile("pp/integrations/modules/discord/client/cl_link.lua")
    AddCSLuaFile("pp/integrations/modules/discord/client/cl_vip_announcements.lua")
end
local M = {}
function M.Early()
    local project = include("darkrp/gamemode/core/bootstrap.lua")
    for _, phase in ipairs({"demand", "utf8", "critical"}) do
        project.RequirePhase(phase)
    end
    return true
end
function M.Ranks()
    return include("pp/integrations/integrations/sam/sh_ranks.lua")
end
function M.DatabaseEnvironment()
    if not SERVER then return end
    return include("pp/integrations/modules/database/sv_environment.lua")
end
function M.OLED()
    if not CLIENT then return end
    return include("pp/integrations/modules/character_models/client/cl_oled.lua")
end
function M.Controls()
    if not CLIENT then return end
    return include("pp/integrations/modules/character_models/client/cl_controls.lua")
end
function M.CharacterContent()
    if not SERVER then return end
    return include("pp/integrations/modules/content/server/sv_character_content.lua")
end
function M.RankPatches()
    if not SERVER then return end
    return include("pp/integrations/modules/character_models/server/sv_rank_patches.lua")
end
function M.SpawnHands()
    if not SERVER then return end
    return include("pp/integrations/modules/character_models/server/sv_spawn_hands.lua")
end
function M.AnimationSafety()
    return include("pp/integrations/modules/character_models/shared/sh_animation_safety.lua")
end
function M.K9Prone()
    return include("pp/integrations/modules/character_models/shared/sh_k9_prone.lua")
end
function M.ModelCompatibility()
    return include("pp/integrations/modules/character_models/shared/sh_model_compat.lua")
end
function M.CharacterModels()
    return include("pp/integrations/modules/character_models/bootstrap.lua")
end
function M.SAMCategories()
    return include("pp/integrations/integrations/sam/sh_categories.lua")
end
function M.DiscordClient()
    if not CLIENT then return end
    return include("pp/integrations/modules/discord/client/cl_link.lua")
end
function M.VIPClient()
    if not CLIENT then return end
    return include("pp/integrations/modules/discord/client/cl_vip_announcements.lua")
end
function M.DiscordServer()
    if not SERVER then return end
    return include("pp/integrations/modules/discord/server/sv_link.lua")
end
function M.ContentPackages()
    if not SERVER then return end
    return include("pp/integrations/modules/content/server/sv_packages.lua")
end
function M.ContentResources()
    if not SERVER then return end
    return include("pp/integrations/modules/content/server/sv_resources.lua")
end
return M

