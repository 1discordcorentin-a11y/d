-- oink.industries
-- lua source: addons/pp_admin/lua/pp/admin/modules/teams/sh_config.lua
PPStaffTeams = PPStaffTeams or {}

PPStaffTeams.Config = {
    Category = "Projet Patate - Équipes staff",
    GlobalPermission = "ppstaffteams_manage_all",
    GlobalRank = "admin",
    Teams = {
        animation = {
            order = 1,
            name = "Animation",
            color = Color(174, 94, 255),
            manage_permission = "ppstaffteams_manage_animation",
            member_permission = "ppstaffteams_member_animation"
        },
        moderation = {
            order = 2,
            name = "Modération",
            leader = "Responsable Modérateur",
            base_rank = "Modérateur",
            color = Color(38, 220, 245),
            manage_permission = "ppstaffteams_manage_moderation",
            member_permission = "ppstaffteams_member_moderation"
        },
        quality = {
            order = 3,
            name = "Qualité",
            color = Color(255, 184, 55),
            manage_permission = "ppstaffteams_manage_quality",
            member_permission = "ppstaffteams_member_quality"
        }
    }
}

function PPStaffTeams.GetOrderedTeams()
    local result = {}
    for id, definition in pairs(PPStaffTeams.Config.Teams) do
        result[#result + 1] = {id = id, definition = definition}
    end
    table.sort(result, function(a, b)
        return (tonumber(a.definition.order) or 99) < (tonumber(b.definition.order) or 99)
    end)
    return result
end

