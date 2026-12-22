-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_staff_warnings.lua
if SAM_LOADED then return end
if not sam or not sam.command or not sam.command.new then return end

sam.command.set_category("Projet Patate - Avertissements")

if sam.permissions and sam.permissions.add then
    pcall(sam.permissions.add, "ppwarnings_open", "Projet Patate - Avertissements", "superadmin")
    pcall(sam.permissions.add, "ppwarnings_add", "Projet Patate - Avertissements", "superadmin")
    pcall(sam.permissions.add, "ppwarnings_edit", "Projet Patate - Avertissements", "superadmin")
    pcall(sam.permissions.add, "ppwarnings_delete", "Projet Patate - Avertissements", "superadmin")
    if sam.permissions.set_name then
        pcall(sam.permissions.set_name, "ppwarnings_open", "Ouvrir la gestion des avertissements")
        pcall(sam.permissions.set_name, "ppwarnings_add", "Ajouter des avertissements")
        pcall(sam.permissions.set_name, "ppwarnings_edit", "Modifier des avertissements")
        pcall(sam.permissions.set_name, "ppwarnings_delete", "Supprimer des avertissements")
    end
end

sam.command.new("ppwarnings")
    :SetPermission("ppwarnings_open", "superadmin")
    :Help("Ouvre la gestion et l'historique des avertissements joueurs.")
    :OnExecute(function(callingPly)
        if SERVER and IsValid(callingPly) and PPWarnings and PPWarnings.OpenFor then
            PPWarnings.OpenFor(callingPly, true)
        end
    end)
    :End()

sam.command.new("ppwarningsmanage")
    :SetPermission("ppwarnings_open", "superadmin")
    :Help("Ouvre la gestion des avertissements selon les permissions d'action attribuées.")
    :OnExecute(function(callingPly)
        if SERVER and IsValid(callingPly) and PPWarnings and PPWarnings.OpenFor then
            PPWarnings.OpenFor(callingPly, true)
        end
    end)
    :End()

