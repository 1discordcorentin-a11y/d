-- oink.industries
-- lua source: addons/pp_events/lua/sam/modules/pp_mini_events.lua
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
                allowed=PPMiniEvents and isfunction(PPMiniEvents.HasDomainPermission)
                    and PPMiniEvents.HasDomainPermission(actor,permission)==true
            end
        end
    end
    if not allowed and IsValid(actor) and isfunction(actor.sam_send_message) then
        actor:sam_send_message("no_permission",{S=commandName})
    end
    return allowed
end

PPMiniEvents = PPMiniEvents or {}
if PPMiniEvents._SAMRegistered then return end

local samRef = sam
local command = samRef and samRef.command
if not samRef or not command then return end

local samCfg = (PPMiniEvents.Config and PPMiniEvents.Config.SAM) or {}
local CATEGORY = tostring(samCfg.Category or "Projet Patate")
local FORCE_PERMISSION = tostring(samCfg.ForcePermission or "pp_minievent_force")
local BLOCK_PERMISSION = tostring(samCfg.BlockPermission or "pp_minievent_block")
local PATH_PERMISSION = tostring(samCfg.PathPermission or "pp_minievent_path")
local FIRE_POINT_PERMISSION = tostring(samCfg.FirePointPermission or "pp_minievent_fire_points")
PPMiniEvents._SAMRegistered = true

local function registerPermission(permission, label)
    if samRef.permissions and isfunction(samRef.permissions.add) then
        pcall(samRef.permissions.add, permission, CATEGORY, "superadmin")
        if isfunction(samRef.permissions.set_name) then pcall(samRef.permissions.set_name, permission, label) end
    end
    if samRef.permission and isfunction(samRef.permission.add) then
        pcall(samRef.permission.add, permission, CATEGORY, "superadmin")
    end
    if samRef.ranks and isfunction(samRef.ranks.add_permission) then
        pcall(samRef.ranks.add_permission, "superadmin", permission)
    end

    if samRef.permissions then
        for _, fn in ipairs({ "set_category", "SetCategory", "setCategory", "SetPermissionCategory" }) do
            if isfunction(samRef.permissions[fn]) then pcall(samRef.permissions[fn], permission, CATEGORY) end
        end
        for _, field in ipairs({ "permissions", "stored", "list", "data" }) do
            local entries = samRef.permissions[field]
            if istable(entries) then
                local entry = entries[permission]
                if istable(entry) then
                    entry.category = CATEGORY
                    entry.Category = CATEGORY
                    entry.name = entry.name or label
                    entry.Name = entry.Name or label
                end
            end
        end
    end
end

local function feedback(ply, message, kind)
    if PPMiniEvents.Notify then PPMiniEvents.Notify(ply, message, kind) end
end

registerPermission(FORCE_PERMISSION, "Mini-événements - Forcer un lancement")
registerPermission(BLOCK_PERMISSION, "Mini-événements - Bloquer/interrompre")
registerPermission(PATH_PERMISSION, "Mini-événements - Configurer la trajectoire du drone")
registerPermission(FIRE_POINT_PERMISSION, "Mini-événements - Configurer les zones d'incendie")
registerPermission(samCfg.GasPointPermission or "pp_minievent_gas_points", "Mini-événements - Configurer les fuites de gaz")

command.new("ppminievent")
    :SetPermission(FORCE_PERMISSION, "superadmin")
    :Help("Force un mini-événement : random, recon_drone, fire_outbreak, gas_leak ou power_outage.")
    :AddArg("text", { optional = true, default = "random", hint = "random, recon_drone, fire_outbreak, gas_leak, power_outage" })
    :OnExecute(function(callingPly, eventId)
        if not domainCommandAllowed(callingPly,FORCE_PERMISSION,"ppminievent") then return false end
        local ok, result = PPMiniEvents.StartEvent(eventId, callingPly, true)
        if ok then
            feedback(callingPly, "Mini-événement lancé : " .. tostring(result) .. ".", "success")
        else
            feedback(callingPly, "Lancement impossible : " .. tostring(result) .. ".", "error")
        end
    end)
:End()

command.new("ppminieventblock")
    :SetPermission(BLOCK_PERMISSION, "superadmin")
    :Help("Bloque et interrompt les mini-événements pour N minutes. Utilisez 0 pour les réactiver immédiatement.")
    :AddArg("number", { optional = true, default = 60, min = 0, max = 10080, round = true, hint = "minutes" })
    :OnExecute(function(callingPly, minutes)
        if not domainCommandAllowed(callingPly,BLOCK_PERMISSION,"ppminieventblock") then return false end
        minutes = math.max(0, math.floor(tonumber(minutes) or 60))
        PPMiniEvents.SetBlocked(minutes * 60, callingPly)
        if minutes == 0 then
            feedback(callingPly, "Les mini-événements sont de nouveau autorisés.", "success")
        else
            feedback(callingPly, "Mini-événements interrompus et bloqués pendant " .. minutes .. " minute(s).", "warning")
        end
    end)
:End()

command.new("ppminieventunblock")
    :SetPermission(BLOCK_PERMISSION, "superadmin")
    :Help("Réactive immédiatement les mini-événements après un blocage administratif.")
    :OnExecute(function(callingPly)
        if not domainCommandAllowed(callingPly,BLOCK_PERMISSION,"ppminieventunblock") then return false end
        PPMiniEvents.SetBlocked(0, callingPly)
        feedback(callingPly, "Les mini-événements sont de nouveau autorisés immédiatement.", "success")
    end)
:End()

