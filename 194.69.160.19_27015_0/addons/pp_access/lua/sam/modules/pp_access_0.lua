-- oink.industries
-- lua source: addons/pp_access/lua/sam/modules/pp_access.lua
local function domainCommandAllowed(actor,permission,commandName)
    local P=PPGM and PPGM.Permissions
    local allowed=false
    if P and (P.Provider=="native" or P.Provider=="sam") then
        if actor~=nil and sam and actor==sam.console and isfunction(sam.isconsole) and sam.isconsole(actor) then
            allowed=false
        elseif IsValid(actor) and isfunction(actor.IsPlayer) and actor:IsPlayer() then
            if P.Provider=="sam" then
                allowed=isfunction(P.IsReady) and P.IsReady(actor)==true
            else
                allowed=PPAccess and isfunction(PPAccess.HasDomainPermission)
                    and PPAccess.HasDomainPermission(actor,permission)==true
            end
        end
    end
    if not allowed and IsValid(actor) and isfunction(actor.sam_send_message) then
        actor:sam_send_message("no_permission",{S=commandName})
    end
    return allowed
end

local COMMAND = "ppaccess"
local PERMISSION = "ppaccess_config"

local function registerPermission()
    if not sam or not sam.permissions or not isfunction(sam.permissions.add) then return false end
    sam.permissions.add(PERMISSION, "Projet Patate", SERVER and "superadmin" or nil)
    return true
end

local function registerCommand()
    if not sam or not sam.command or not isfunction(sam.command.new) then return false end

    registerPermission()
    if isfunction(sam.command.get_command) and sam.command.get_command(COMMAND) then return true end
    if isfunction(sam.command.set_category) then sam.command.set_category("Projet Patate") end

    local builder = sam.command.new(COMMAND)
        :SetPermission(PERMISSION, "superadmin")
        :DisallowConsole()
        :Help("Configure l'accès PPChar de la porte, du bouton ou du contrôleur visé.")

    if SERVER then
        builder:OnExecute(function(callingPly)
            if not domainCommandAllowed(callingPly,PERMISSION,COMMAND) then return false end
            if PPAccess and isfunction(PPAccess.OpenAdmin) then
                PPAccess.OpenAdmin(callingPly)
                return
            end
            if IsValid(callingPly) then
                callingPly:ChatPrint("[FIMNet Access] Le gestionnaire d'accès n'est pas encore prêt.")
            end
        end)
    end

    builder:End()
    return true
end

local function tryRegister()
    if registerCommand() then
        timer.Remove("PPAccess.SAMModuleRetry")
        return true
    end
    return false
end

hook.Add("SAM.Loaded", "PPAccess.SAMModuleLoaded", tryRegister)
hook.Add("SAM.LoadedConfig", "PPAccess.SAMModuleConfigLoaded", tryRegister)
timer.Create("PPAccess.SAMModuleRetry", 1, 0, tryRegister)
timer.Simple(0, tryRegister)

