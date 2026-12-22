-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_core.lua
local FALLBACK_PERMISSIONS = {
    VIP = "ppcore_status_vip",
    Staff = "ppcore_status_staff",
    EconomyView = "ppcore_economy_view",
    EconomyAdd = "ppcore_economy_add",
    EconomyTake = "ppcore_economy_take",
    EconomySet = "ppcore_economy_set",
    EconomySalary = "ppcore_economy_salary"
}

local CLIENT_COMMANDS = {
    {name = "ppaddpr", permission = "EconomyAdd", help = "Ajoute des Points de Réquisitions à un joueur.", args = {
        {"player"}, {"number", {hint = "montant", min = 1}}
    }},
    {name = "pptakepr", permission = "EconomyTake", help = "Retire des Points de Réquisitions à un joueur.", args = {
        {"player"}, {"number", {hint = "montant", min = 1}}
    }},
    {name = "ppsetpr", permission = "EconomySet", help = "Définit le solde de Points de Réquisitions d'un joueur.", args = {
        {"player"}, {"number", {hint = "montant", min = 0}}
    }},
    {name = "addbonuspr", permission = "EconomyAdd", help = "Ajoute des PR bonus à un compte.", args = {
        {"player"}, {"number", {hint = "montant", min = 1}}
    }},
    {name = "setbonuspr", permission = "EconomySet", help = "Définit la réserve de PR bonus d’un compte.", args = {
        {"player"}, {"number", {hint = "montant", min = 0}}
    }},
    {name = "takebonuspr", permission = "EconomyTake", help = "Retire des PR bonus à un compte.", args = {
        {"player"}, {"number", {hint = "montant", min = 1}}
    }},
    {name = "ppmoney", permission = "EconomyView", help = "Affiche les informations économiques d'un joueur.", args = {
        {"player"}
    }},
    {name = "ppsalary", permission = "EconomySalary", help = "Affiche le salaire PP Core d'un joueur.", args = {
        {"player"}
    }},
    {name = "ppsetsalary", permission = "EconomySalary", help = "Définit le salaire de base PP Core d'un joueur.", args = {
        {"player"}, {"number", {hint = "montant", min = 0}}
    }}
}

local function permissionName(key)
    if PP_Core and isfunction(PP_Core.GetSAMPermission) then
        local permission = tostring(PP_Core.GetSAMPermission(key) or "")
        if permission ~= "" then return permission end
    end
    return FALLBACK_PERMISSIONS[key]
end

local function registerClientDefinitions()
    if not CLIENT or not sam or not sam.command then return false end

    local command = sam.command
    if command.set_category then command.set_category("Projet Patate") end

    for _, definition in ipairs(CLIENT_COMMANDS) do
        local builder = command.new(definition.name)
        if not builder then return false end
        builder:SetPermission(permissionName(definition.permission), "superadmin")
        for _, argument in ipairs(definition.args) do
            builder:AddArg(argument[1], argument[2])
        end
        builder:Help(definition.help)
        builder:End()
    end

    if sam.permissions and sam.permissions.add then
        for key in pairs(FALLBACK_PERMISSIONS) do
            sam.permissions.add(permissionName(key), "Projet Patate")
        end
    end

    return true
end

local function registerPPCoreSAM()
    if CLIENT then return registerClientDefinitions() end
    if not PP_Core then return false end

    local permissionsReady = true
    if isfunction(PP_Core.RegisterSAMPermissionDefinitions) then
        permissionsReady = PP_Core.RegisterSAMPermissionDefinitions() ~= false
    end

    if not isfunction(PP_Core.RegisterSAMCommands) then return false end
    return permissionsReady and PP_Core.RegisterSAMCommands() == true
end

local function tryRegister()
    if registerPPCoreSAM() then
        timer.Remove("PP_Core.SAMModuleRetry")
        return true
    end
    return false
end

hook.Add("SAM.Loaded", "PP_Core.SAMModuleLoaded", tryRegister)
hook.Add("SAM.LoadedConfig", "PP_Core.SAMModuleConfigLoaded", tryRegister)
timer.Create("PP_Core.SAMModuleRetry", 1, 0, tryRegister)
timer.Simple(0, tryRegister)

