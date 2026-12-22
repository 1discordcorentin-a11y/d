-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_salary_bonus.lua
if not sam or not sam.command or not sam.command.new then return end

local registeredOwner
local function register()
    if not sam or not sam.command or not isfunction(sam.command.new) then return end
    if not PP_Core or not PP_Core.Config then return end
    if SERVER and (not isfunction(PP_Core.GetSAMPermission) or not isfunction(PP_Core.ExecuteSalaryBonusCommand)) then return end
    if registeredOwner == sam then return end
    if isfunction(sam.command.get_command) and sam.command.get_command("ppsalarybonus") and sam.command.get_command("ppsalaryreset") then
        registeredOwner = sam
        return
    end
    local config = PP_Core.Config.SAM or {}
    local permission = SERVER and PP_Core.GetSAMPermission("EconomySalary")
        or tostring((config.Permissions or {}).EconomySalary or "ppcore_economy_salary")
    sam.command.set_category(tostring(config.PermissionCategory or "Projet Patate"))

    sam.command.new("ppsalarybonus")
        :SetPermission(permission, tostring(config.DefaultRank or "superadmin"))
        :AddArg("number", {hint = "pourcentage", min = 1, max = 1000, round = true})
        :AddArg("number", {hint = "durée (minutes)", min = 1, max = 1440, round = true})
        :Help("Augmente tous les prochains salaires pendant la durée choisie. Remplace le bonus en cours.")
        :OnExecute(function(actor, percent, minutes)
            if SERVER and PP_Core and isfunction(PP_Core.ExecuteSalaryBonusCommand) then
                PP_Core.ExecuteSalaryBonusCommand(actor, "ppsalarybonus", percent, minutes)
            end
        end)
        :End()

    sam.command.new("ppsalaryreset")
        :SetPermission(permission, tostring(config.DefaultRank or "superadmin"))
        :Help("Annule le bonus global pour rétablir les salaires habituels.")
        :OnExecute(function(actor)
            if SERVER and PP_Core and isfunction(PP_Core.ExecuteSalaryBonusCommand) then
                PP_Core.ExecuteSalaryBonusCommand(actor, "ppsalaryreset")
            end
        end)
        :End()
    registeredOwner = sam
end

hook.Add("Initialize", "PP_Core.SalaryBonusSAM.Initialize", function() register() end)
hook.Add("SAM.Loaded", "PP_Core.SalaryBonusSAM.Loaded", function() register() end)
hook.Add("SAM.LoadedConfig", "PP_Core.SalaryBonusSAM.Config", function() register() end)
register()

