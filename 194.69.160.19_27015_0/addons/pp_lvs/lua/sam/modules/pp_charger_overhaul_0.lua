-- oink.industries
-- lua source: addons/pp_lvs/lua/sam/modules/pp_charger_overhaul.lua
local function domainCommandAllowed(actor,permission,commandName)
    local P=PPGM and PPGM.Permissions
    local allowed=false
    if P and (P.Provider=="native" or P.Provider=="sam") then
        if actor~=nil and sam and actor==sam.console and isfunction(sam.isconsole) and sam.isconsole(actor) then
            allowed=true
        elseif IsValid(actor) and isfunction(actor.IsPlayer) and actor:IsPlayer() then
            if P.Provider=="sam" then
                allowed=isfunction(P.IsReady) and P.IsReady(actor)==true
            else
                allowed=SPECTRE_CHARGERS and isfunction(SPECTRE_CHARGERS.HasDomainPermission)
                    and SPECTRE_CHARGERS.HasDomainPermission(actor,permission)==true
            end
        end
    end
    if not allowed and IsValid(actor) and isfunction(actor.sam_send_message) then
        actor:sam_send_message("no_permission",{S=commandName})
    end
    return allowed
end

if SAM_LOADED then return end

local sam, command = sam, sam and sam.command
if not sam or not command or not command.new then return end

local CATEGORY = "Projet Patate"
local PERMISSION = "pp_charger_persist"

if command.set_category then command.set_category(CATEGORY) end

if sam.permissions and sam.permissions.add then
    pcall(sam.permissions.add, PERMISSION, CATEGORY, "superadmin")
    if sam.permissions.set_name then
        pcall(sam.permissions.set_name, PERMISSION, "Stations - Sauvegarder la station visée")
    end
end

local function sendMessage(target, message)
    if sam.player and sam.player.send_message then
        sam.player.send_message(target, tostring(message or ""), {})
    elseif IsValid(target) then
        target:ChatPrint(tostring(message or ""))
    end
end

command.new("ppcharger_save")
    :SetPermission(PERMISSION, "superadmin")
    :Help("Sauvegarde durablement la station de soins ou de kevlar actuellement visée.")
    :OnExecute(function(callingPly)
        if not domainCommandAllowed(callingPly,PERMISSION,"ppcharger_save") then return false end
        local ok, message = false, "Module des stations indisponible."
        if SPECTRE_CHARGERS and isfunction(SPECTRE_CHARGERS.SaveLookedStation) then
            ok, message = SPECTRE_CHARGERS.SaveLookedStation(callingPly)
        end

        sendMessage(callingPly, ok and (message or "Station sauvegardée.") or (message or "Échec de la sauvegarde."))
    end)
:End()

