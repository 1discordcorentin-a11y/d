-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_staff_teams.lua
if SAM_LOADED then return end
if not sam or not sam.command or not sam.command.new then return end

sam.command.set_category("Projet Patate - Équipes staff")

local permissions = {
    ppstaffteams_manage_all = "Gérer toutes les équipes staff",
    ppstaffteams_manage_animation = "Gérer l'équipe Animation",
    ppstaffteams_member_animation = "Rang membre de l'équipe Animation",
    ppstaffteams_manage_moderation = "Gérer l'équipe Modération",
    ppstaffteams_member_moderation = "Rang membre de l'équipe Modération",
    ppstaffteams_manage_quality = "Gérer l'équipe Qualité",
    ppstaffteams_member_quality = "Rang membre de l'équipe Qualité"
}
for permission, label in pairs(permissions) do
    local defaultRank = string.find(permission, "_member_", 1, true) and nil or "superadmin"
    if sam.permissions and sam.permissions.add then pcall(sam.permissions.add, permission, "Projet Patate - Équipes staff", defaultRank) end
    if sam.permissions and sam.permissions.set_name then pcall(sam.permissions.set_name, permission, label) end
end

local commands = {
    {name = "ppstaffteams", permission = "ppstaffteams_manage_all", team = "", help = "Ouvre la gestion globale des équipes staff."},
    {name = "ppstaffanimation", permission = "ppstaffteams_manage_animation", team = "animation", help = "Ouvre la gestion de l'équipe Animation."},
    {name = "ppstaffmoderation", permission = "ppstaffteams_manage_moderation", team = "moderation", help = "Ouvre la gestion de l'équipe Modération."},
    {name = "ppstaffqualite", permission = "ppstaffteams_manage_quality", team = "quality", help = "Ouvre la gestion de l'équipe Qualité."}
}
for _, data in ipairs(commands) do
    local commandData = data
    sam.command.new(commandData.name)
        :SetPermission(commandData.permission, "superadmin")
        :Help(commandData.help)
        :OnExecute(function(callingPly)
            if SERVER and IsValid(callingPly) and PPStaffTeams and PPStaffTeams.OpenFor then PPStaffTeams.OpenFor(callingPly, commandData.team) end
        end)
        :End()
end

