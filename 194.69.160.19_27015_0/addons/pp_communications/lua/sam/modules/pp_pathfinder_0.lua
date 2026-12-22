-- oink.industries
-- lua source: addons/pp_communications/lua/sam/modules/pp_pathfinder.lua
if SAM_LOADED then return end

local sam, command = sam, sam and sam.command
if not sam or not command or not command.new then return end

local CATEGORY = "Projet Patate"

if command.set_category then command.set_category(CATEGORY) end

local function send_message(target, text, vars)
    if sam.player and sam.player.send_message then
        sam.player.send_message(target, text, vars or {})
    elseif IsValid(target) then
        target:ChatPrint(tostring(text or ""))
    end
end

local function register_permission(permission, label)
    if sam.permissions and sam.permissions.add then
        pcall(sam.permissions.add, permission, CATEGORY, "superadmin")
        if sam.permissions.set_name then pcall(sam.permissions.set_name, permission, label or permission) end
    end
end

register_permission("pp_pathfinder_clear_all", "Pathfinder - Nettoyer toutes les balises")
register_permission("pp_pathfinder_remove_look", "Pathfinder - Supprimer la balise visée")

command.new("pppf_clearall")
    :SetPermission("pp_pathfinder_clear_all", "superadmin")
    :Help("Supprime toutes les balises Pathfinder présentes sur la carte.")
    :OnExecute(function(calling_ply)
        local count = 0
        if PPPathfinder and PPPathfinder.ClearAllMarkers then
            count = PPPathfinder.ClearAllMarkers(calling_ply) or 0
        end

        if sam.is_command_silent then return end
        send_message(nil, "{A} a nettoyé {V} balise(s) Pathfinder.", {
            A = calling_ply,
            V = count
        })
    end)
:End()

command.new("pppf_removelook")
    :SetPermission("pp_pathfinder_remove_look", "superadmin")
    :Help("Supprime uniquement la balise Pathfinder actuellement visée.")
    :OnExecute(function(calling_ply)
        local ok, msg = false, "Module Pathfinder indisponible."
        if PPPathfinder and PPPathfinder.RemoveLookedMarker then
            ok, msg = PPPathfinder.RemoveLookedMarker(calling_ply)
        end

        if sam.is_command_silent then return end
        if ok then
            send_message(nil, "{A} a supprimé une balise Pathfinder.", { A = calling_ply })
        else
            send_message(calling_ply, msg or "Aucune balise Pathfinder détectée.")
        end
    end)
:End()

