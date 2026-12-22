-- oink.industries
-- lua source: addons/pp_air_support/lua/sam/modules/pp_air_support.lua
PPAirSupport = PPAirSupport or {}
if PPAirSupport._SAMCommandsRegistered then return end

local samRef = sam
local command = samRef and samRef.command
if not samRef or not command then return end

local access = (AAS_CONFIG and AAS_CONFIG.Access) or {}
local CATEGORY = tostring(access.PermissionCategory or "Projet Patate")
local PERM_RESTRICT = tostring(access.SAMRestrictPermission or "pp_air_support_restrict")
local PERM_ALLOW = tostring(access.SAMAllowPermission or "pp_air_support_unrestrict")
local PERM_GLOBAL_RESTRICT = tostring(access.SAMGlobalRestrictPermission or "pp_air_support_global_restrict")
local PERM_GLOBAL_ALLOW = tostring(access.SAMGlobalAllowPermission or "pp_air_support_global_unrestrict")
local PERM_STOCK = tostring(access.SAMStockPermission or "pp_air_support_stock")

PPAirSupport._SAMCommandsRegistered = true

for _, fn in ipairs({ "set_category", "SetCategory", "setCategory", "SetPermissionCategory" }) do
    if isfunction(command[fn]) then pcall(command[fn], CATEGORY) end
end

local function force_permission_category(permission, label)
    if not samRef or not samRef.permissions then return end
    permission = tostring(permission or "")
    label = tostring(label or permission)

    if isfunction(samRef.permissions.add) then
        pcall(samRef.permissions.add, permission, CATEGORY, "superadmin")
    end
    if isfunction(samRef.permissions.set_name) then
        pcall(samRef.permissions.set_name, permission, label)
    end

    local function patch(entry)
        if not istable(entry) then return end
        entry.category = CATEGORY
        entry.Category = CATEGORY
        entry.cat = CATEGORY
        entry.group = CATEGORY
        entry.name = entry.name or label
        entry.Name = entry.Name or label
        entry.label = entry.label or label
        entry.title = entry.title or label
        for i = 1, 4 do
            if tostring(entry[i] or "") == "superadmin" then entry[i] = CATEGORY end
        end
    end

    for _, fn in ipairs({ "set_category", "SetCategory", "setCategory", "SetPermissionCategory" }) do
        if isfunction(samRef.permissions[fn]) then pcall(samRef.permissions[fn], permission, CATEGORY) end
    end

    for _, field in ipairs({ "permissions", "stored", "list", "data" }) do
        local t = samRef.permissions[field]
        if istable(t) then
            patch(t[permission])
            for _, entry in pairs(t) do
                if istable(entry) then
                    local entryPerm = tostring(entry.permission or entry.perm or entry.id or entry[1] or "")
                    if entryPerm == permission then patch(entry) end
                end
            end
        end
    end
end

local function register_permission(permission, label)
    if samRef.permissions and samRef.permissions.add then
        pcall(samRef.permissions.add, permission, CATEGORY, "superadmin")
        if samRef.permissions.set_name then pcall(samRef.permissions.set_name, permission, label or permission) end
    end
    if samRef.permission and samRef.permission.add then
        pcall(samRef.permission.add, permission, CATEGORY, "superadmin")
    end
    if samRef.ranks and samRef.ranks.add_permission then
        pcall(samRef.ranks.add_permission, "superadmin", permission)
    end
    force_permission_category(permission, label or permission)
end

local function native_feedback(target, text, kind)
    if IsValid(target) and PPAirSupport and PPAirSupport.SafeNotify then
        PPAirSupport.SafeNotify(target, tostring(text or ""), kind or "info")
    end
end

local function target_names(targets)
    local list = istable(targets) and targets or { targets }
    local names = {}
    for _, ply in ipairs(list) do
        if IsValid(ply) then names[#names + 1] = ply:Nick() end
    end
    return #names > 0 and table.concat(names, ", ") or "cible inconnue"
end

local function is_silent(calling_ply)
    if not samRef.is_command_silent then return false end
    if isfunction and isfunction(samRef.is_command_silent) then
        local ok, silent = pcall(samRef.is_command_silent, calling_ply)
        return ok and silent == true
    end
    return samRef.is_command_silent == true
end

register_permission(PERM_RESTRICT, "Tablette - Interdire utilisation joueur")
register_permission(PERM_ALLOW, "Tablette - Réautoriser utilisation joueur")
register_permission(PERM_GLOBAL_RESTRICT, "Tablette - Interdire utilisation globale")
register_permission(PERM_GLOBAL_ALLOW, "Tablette - Réautoriser utilisation globale")
register_permission(PERM_STOCK, "Tablette - Réapprovisionner les réserves")

command.new("ppairstop")
    :SetPermission(PERM_RESTRICT, "superadmin")
    :Help("Interdit l'utilisation de la Tablette Projet Patate à un joueur. Durée en secondes ; 0 ou vide = jusqu'au redémarrage/changement de map.")
    :AddArg("player")
    :AddArg("number", { optional = true, default = 0, min = 0 })
    :OnExecute(function(calling_ply, targets, seconds)
        seconds = tonumber(seconds or 0) or 0
        local affected = {}
        for _, target in ipairs(istable(targets) and targets or { targets }) do
            if IsValid(target) and PPAirSupport.SetPlayerRestricted then
                PPAirSupport.SetPlayerRestricted(target, seconds, calling_ply)
                affected[#affected + 1] = target
            end
        end

        if is_silent(calling_ply) then return end
        native_feedback(calling_ply, "Tablette désactivée pour " .. target_names(#affected > 0 and affected or targets) .. " (" .. (seconds > 0 and (seconds .. "s") or "session") .. ").", "warning")
    end)
:End()

command.new("ppairallow")
    :SetPermission(PERM_ALLOW, "superadmin")
    :Help("Rend l'utilisation de la Tablette Projet Patate à un joueur.")
    :AddArg("player")
    :OnExecute(function(calling_ply, targets)
        local affected = {}
        for _, target in ipairs(istable(targets) and targets or { targets }) do
            if IsValid(target) and PPAirSupport.ClearPlayerRestricted then
                PPAirSupport.ClearPlayerRestricted(target)
                affected[#affected + 1] = target
            end
        end

        if is_silent(calling_ply) then return end
        native_feedback(calling_ply, "Tablette réactivée pour " .. target_names(#affected > 0 and affected or targets) .. ".", "success")
    end)
:End()

command.new("ppairglobalstop")
    :SetPermission(PERM_GLOBAL_RESTRICT, "superadmin")
    :Help("Désactive globalement l'utilisation de la Tablette Projet Patate. Durée en secondes ; 0 ou vide = jusqu'au redémarrage/changement de map.")
    :AddArg("number", { optional = true, default = 0, min = 0 })
    :OnExecute(function(calling_ply, seconds)
        seconds = tonumber(seconds or 0) or 0
        if PPAirSupport.SetGlobalRestricted then PPAirSupport.SetGlobalRestricted(seconds, calling_ply) end
        if is_silent(calling_ply) then return end
        native_feedback(calling_ply, "Tablette désactivée globalement (" .. (seconds > 0 and (seconds .. "s") or "session") .. ").", "warning")
    end)
:End()

command.new("ppairglobalallow")
    :SetPermission(PERM_GLOBAL_ALLOW, "superadmin")
    :Help("Réactive globalement l'utilisation de la Tablette Projet Patate.")
    :OnExecute(function(calling_ply)
        if PPAirSupport.ClearGlobalRestricted then PPAirSupport.ClearGlobalRestricted() end
        if is_silent(calling_ply) then return end
        native_feedback(calling_ply, "Tablette réactivée globalement.", "success")
    end)
:End()

command.new("ppairstock")
    :SetPermission(PERM_STOCK, "superadmin")
    :Help("Réapprovisionne les réserves des quatre camps. 0 ou vide les remplit, une valeur positive s’ajoute à chaque réserve.")
    :AddArg("number", { optional = true, default = 0, min = 0 })
    :OnExecute(function(calling_ply, amount)
        amount = math.max(0, math.floor(tonumber(amount or 0) or 0))
        if PPAirSupport.RefillAllStocks then PPAirSupport.RefillAllStocks(amount) end
        if is_silent(calling_ply) then return end
        local message = amount > 0 and ("Réserves des quatre camps augmentées de +" .. amount .. ".")
            or "Réserves des quatre camps remplies au maximum."
        native_feedback(calling_ply, message, "success")
    end)
:End()

for permission, label in pairs({
    [PERM_RESTRICT] = "Tablette - Interdire utilisation joueur",
    [PERM_ALLOW] = "Tablette - Réautoriser utilisation joueur",
    [PERM_GLOBAL_RESTRICT] = "Tablette - Interdire utilisation globale",
    [PERM_GLOBAL_ALLOW] = "Tablette - Réautoriser utilisation globale",
    [PERM_STOCK] = "Tablette - Réapprovisionner les réserves"
}) do
    force_permission_category(permission, label)
end

