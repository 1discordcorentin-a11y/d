-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/aden_project_character_commands.lua
if SAM_LOADED then return end

local sam, command = sam, sam and sam.command
if not sam or not command or not command.new then return end

local CATEGORY = "Projet Patate - Personnages"
local PERMS = Aden_DC and Aden_DC.Config and Aden_DC.Config.Project and Aden_DC.Config.Project.SAMPermissions or {
    panel = "ppchar_staff_panel",
    whitelist = "ppchar_staff_whitelist",
    skill_whitelist = "ppchar_staff_skill_whitelist",
    edit = "ppchar_staff_edit_character",
    assignment = "ppchar_staff_set_assignment",
    specialization = "ppchar_staff_set_specialization",
    grade = "ppchar_staff_set_grade",
    delete = "ppchar_staff_delete_character",
    rename = "ppchar_staff_rename_character",
    event_create = "ppchar_staff_temp_create",
    event_delete = "ppchar_staff_temp_delete",
    event_give = "ppchar_staff_event_give",
    spawn_tool = "ppchar_staff_spawn_tool"
}

local labels = {
    panel = "Ouvrir l'administration des personnages",
    whitelist = "Gérer les whitelists de personnages secondaires",
    skill_whitelist = "Gérer les whitelists des compétences passives",
    edit = "Modifier les personnages et leurs jobs",
    assignment = "Changer l'affectation du personnage actif",
    specialization = "Changer la spécialisation du personnage actif",
    grade = "Définir le grade exact d'un personnage",
    delete = "Supprimer des personnages",
    rename = "Renommer les personnages",
    event_create = "Créer des jobs temporaires d'événement",
    event_delete = "Supprimer des jobs et personnages d'événement",
    event_give = "Attribuer des personnages d'événement",
    spawn_tool = "Configurer les points d'apparition des branches"
}

local function registerPermission(id, label)
    if not sam.permissions or not sam.permissions.add then return end
    pcall(sam.permissions.add, id, CATEGORY, "superadmin")
    if sam.permissions.set_name then pcall(sam.permissions.set_name, id, label or id) end
end

for key, permission in pairs(PERMS) do registerPermission(permission, labels[key]) end
if command.set_category then command.set_category(CATEGORY) end

local function one(targets)
    if IsValid(targets) then return targets end
    return istable(targets) and targets[1] or nil
end

local function tell(ply, text)
    text = tostring(text or "")
    if IsValid(ply) then
        if sam.player and sam.player.send_message then sam.player.send_message(ply, text) else ply:ChatPrint(text) end
    else
        print("[Aden PP] " .. text)
    end
end

local function targetName(target)
    return IsValid(target) and tostring(target:Nick()) or "joueur déconnecté"
end

command.new("ppchar_menu")
    :SetPermission(PERMS.panel, "superadmin")
    :Help("Ouvre le centre d'administration Aden depuis la console SAM.")
    :OnExecute(function(callingPly)
        if not SERVER or not IsValid(callingPly) then return end
        if PPChar and PPChar.SendStaffCenter then PPChar.SendStaffCenter(callingPly) end
    end)
    :End()

command.new("ppchar_wl_add")
    :SetPermission(PERMS.whitelist, "superadmin")
    :AddArg("player", {single_target = true})
    :AddArg("text", {hint = "branche: alpha9, sigma66, etat_major..."})
    :Help("Accorde une whitelist de personnage secondaire. K9 reste exclusivement VIP.")
    :OnExecute(function(callingPly, targets, branchID)
        local target = one(targets)
        if not IsValid(target) then return end
        local name = targetName(target)
        PPChar.SetWhitelist(callingPly, target:SteamID64(), branchID, true, function(ok, err)
            tell(callingPly, ok and ("Whitelist " .. tostring(branchID) .. " accordée à " .. name .. ".") or err)
        end)
    end)
    :End()

command.new("ppchar_wl_remove")
    :SetPermission(PERMS.whitelist, "superadmin")
    :AddArg("player", {single_target = true})
    :AddArg("text", {hint = "branche"})
    :Help("Retire une whitelist de personnage secondaire.")
    :OnExecute(function(callingPly, targets, branchID)
        local target = one(targets)
        if not IsValid(target) then return end
        local name = targetName(target)
        PPChar.SetWhitelist(callingPly, target:SteamID64(), branchID, false, function(ok, err)
            tell(callingPly, ok and ("Whitelist " .. tostring(branchID) .. " retirée à " .. name .. ".") or err)
        end)
    end)
    :End()

local function setThermalWhitelist(callingPly, targets, enabled)
    local target = one(targets)
    if not IsValid(target) then return end
    local skills = PP and PP.PassiveSkills
    if not skills or not isfunction(skills.SetWhitelist) then
        tell(callingPly, "Le système de compétences passives n'est pas disponible.")
        return
    end
    local console = sam.isconsole and sam.isconsole(callingPly)
    local critical = PP_Core and PP_Core.Critical
    local captured = not console and IsValid(callingPly) and critical and critical.Actor(callingPly) or nil
    if not console and (not captured or not critical.ValidActor(captured)
        or captured.user_id ~= callingPly:UserID() or captured.steam_id ~= callingPly:SteamID64()
        or captured.character_id ~= tonumber(Aden_DC:GetCharacterUniqueID(callingPly))) then return end
    if captured then captured = table.Copy(captured) end
    local function authorized()
        if console then return true end
        return IsValid(callingPly) and callingPly:UserID() == captured.user_id and callingPly:SteamID64() == captured.steam_id
            and tonumber(Aden_DC:GetCharacterUniqueID(callingPly)) == captured.character_id
            and critical.SameActor(captured, critical.Actor(callingPly)) and Aden_DC:HasProjectPermission(callingPly, "skill_whitelist")
    end
    local name = targetName(target)
    skills.SetWhitelist(callingPly, target, "thermal_mastery", enabled == true, function(ok, err, applied)
        if not authorized() or ok and applied ~= true then return end
        tell(callingPly, ok and ((enabled and "Whitelist" or "Retrait de whitelist") .. " Maîtrise thermique pour " .. name .. ".") or err)
    end, authorized)
end

command.new("ppchar_skill_wl_add")
    :SetPermission(PERMS.skill_whitelist, "superadmin")
    :AddArg("player", {single_target = true})
    :Help("Autorise le personnage actif à débloquer la compétence Maîtrise thermique.")
    :OnExecute(function(callingPly, targets)
        setThermalWhitelist(callingPly, targets, true)
    end)
    :End()

command.new("ppchar_skill_wl_remove")
    :SetPermission(PERMS.skill_whitelist, "superadmin")
    :AddArg("player", {single_target = true})
    :Help("Retire la whitelist Maîtrise thermique du personnage actif.")
    :OnExecute(function(callingPly, targets)
        setThermalWhitelist(callingPly, targets, false)
    end)
    :End()

command.new("ppchar_set_job")
    :SetPermission(PERMS.edit, "superadmin")
    :AddArg("player", {single_target = true})
    :AddArg("text", {hint = "identifiant stable du job"})
    :Help("Affecte le personnage actif à un job permanent Aden.")
    :OnExecute(function(callingPly, targets, jobID)
        local target = one(targets)
        if not IsValid(target) then return end
        local name = targetName(target)
        PPChar.AdminSetActiveJob(callingPly, target, jobID, function(ok, err)
            tell(callingPly, ok and (name .. " a été affecté au job " .. tostring(jobID) .. ".") or err)
        end)
    end)
    :End()

command.new("ppchar_set_grade")
    :SetPermission(PERMS.grade, "superadmin")
    :AddArg("player", {single_target = true})
    :AddArg("text", {hint = "index du grade, ex. 1 à 10"})
    :Help("Définit le grade exact du personnage actif selon son groupe de grades.")
    :OnExecute(function(callingPly, targets, rankIndex)
        local target = one(targets)
        if not IsValid(target) then return end
        if not PPChar or not PPChar.AdminSetActiveRank then return end
        local name = targetName(target)
        PPChar.AdminSetActiveRank(callingPly, target, tonumber(rankIndex), function(ok, err)
            tell(callingPly, ok and ("Grade du personnage actif de " .. name .. " mis à jour.") or err)
        end)
    end)
    :End()

command.new("ppchar_set_codename")
    :SetPermission(PERMS.rename, "superadmin")
    :AddArg("player", {single_target = true})
    :GetRestArgs(true)
    :AddArg("text", {hint = "nom de code / surnom"})
    :Help("Modifie le nom de code du personnage actif.")
    :OnExecute(function(callingPly, targets, codeName)
        local target = one(targets)
        if not IsValid(target) then return end
        local name = targetName(target)
        PPChar.AdminRenameActiveCharacter(callingPly, target, codeName, function(ok, err)
            tell(callingPly, ok and ("Nom de code modifié pour " .. name .. ".") or err)
        end)
    end)
    :End()

command.new("ppsetrpname")
    :SetPermission(PERMS.rename, "superadmin")
    :AddArg("player", {single_target = true})
    :GetRestArgs(true)
    :AddArg("text", {hint = "nom de code / surnom"})
    :Help("Alias compatible avec l'ancien système : modifie le nom de code actif.")
    :OnExecute(function(callingPly, targets, codeName)
        local target = one(targets)
        if not IsValid(target) then return end
        local name = targetName(target)
        PPChar.AdminRenameActiveCharacter(callingPly, target, codeName, function(ok, err)
            tell(callingPly, ok and ("Nom de code modifié pour " .. name .. ".") or err)
        end)
    end)
    :End()

command.new("ppchar_delete_active")
    :SetPermission(PERMS.delete, "superadmin")
    :AddArg("player", {single_target = true})
    :Help("Supprime définitivement le personnage actuellement sélectionné.")
    :OnExecute(function(callingPly, targets)
        local target = one(targets)
        if not IsValid(target) then return end
        local name = targetName(target)
        PPChar.AdminDeleteActiveCharacter(callingPly, target, function(ok, err)
            tell(callingPly, ok and ("Personnage actif de " .. name .. " supprimé.") or err)
        end)
    end)
    :End()

command.new("ppeventjob_create")
    :SetPermission(PERMS.event_create, "superadmin")
    :AddArg("text", {hint = "identifiant"})
    :GetRestArgs(true)
    :AddArg("text", {hint = "Nom du job | model1.mdl,model2.mdl"})
    :Help("Crée un job temporaire supprimé au redémarrage. Format : nom | modèles séparés par des virgules.")
    :OnExecute(function(callingPly, id, definition)
        local split = string.Explode("|", tostring(definition or ""), false)
        local name = string.Trim(split[1] or "")
        table.remove(split, 1)
        local models = string.Trim(table.concat(split, "|"))
        PPChar.CreateEventJob(callingPly, id, name, models, function(ok, result)
            tell(callingPly, ok and ("Job temporaire créé : " .. tostring(result)) or result)
        end)
    end)
    :End()

command.new("ppeventjob_delete")
    :SetPermission(PERMS.event_delete, "superadmin")
    :AddArg("text", {hint = "identifiant du job"})
    :Help("Supprime un job temporaire et tous les personnages qui lui sont liés.")
    :OnExecute(function(callingPly, id)
        PPChar.RemoveEventJob(callingPly, id, function(ok, err)
            tell(callingPly, ok and ("Job temporaire supprimé : " .. tostring(id)) or err)
        end)
    end)
    :End()

command.new("ppeventchar_give")
    :SetPermission(PERMS.event_give, "superadmin")
    :AddArg("player", {single_target = true})
    :AddArg("text", {hint = "identifiant du job"})
    :GetRestArgs(true)
    :AddArg("text", {hint = "nom de code"})
    :Help("Ajoute au joueur un slot déjà assigné au job temporaire.")
    :OnExecute(function(callingPly, targets, id, codeName)
        local target = one(targets)
        if not IsValid(target) then return end
        local name = targetName(target)
        PPChar.GiveEventCharacter(callingPly, target, id, codeName, function(ok, err)
            tell(callingPly, ok and ("Personnage temporaire attribué à " .. name .. ".") or err)
        end)
    end)
    :End()

command.new("ppeventchar_delete")
    :SetPermission(PERMS.event_delete, "superadmin")
    :AddArg("player", {single_target = true})
    :Help("Supprime tous les personnages temporaires d'un joueur.")
    :OnExecute(function(callingPly, targets)
        local target = one(targets)
        if not IsValid(target) then return end
        local name = targetName(target)
        PPChar.DeleteEventCharacters(callingPly, target, nil, function(ok, err)
            tell(callingPly, ok and ("Personnages temporaires supprimés pour " .. name .. ".") or err)
        end)
    end)
    :End()

command.new("setmaxhp")
    :SetPermission("setmaxhp", "superadmin")
    :AddArg("player")
    :AddArg("number", {hint = "PV maximum", min = 1, max = 2147483647, round = true})
    :Help("Définit les PV maximum temporaires du personnage actif, jusqu'au changement de personnage ou à la déconnexion.")
    :OnExecute(function(callingPly, targets, amount)
        local changed = {}
        for _, target in ipairs(targets or {}) do
            local ok, err = PPChar.SetTemporaryMaxVital(target, "health", amount)
            if ok then changed[#changed + 1] = target elseif IsValid(callingPly) then tell(callingPly, err) end
        end
        if #changed > 0 then
            sam.player.send_message(nil, "{A} a défini les PV maximum de {T} à {V} pour leur personnage actif.", {
                A = callingPly, T = changed, V = amount
            })
        end
    end)
    :End()

command.new("setmaxarmor")
    :SetPermission("setmaxarmor", "superadmin")
    :AddArg("player")
    :AddArg("number", {hint = "armure maximale", min = 0, max = 2147483647, round = true})
    :Help("Définit l'armure maximale temporaire du personnage actif, jusqu'au changement de personnage ou à la déconnexion.")
    :OnExecute(function(callingPly, targets, amount)
        local changed = {}
        for _, target in ipairs(targets or {}) do
            local ok, err = PPChar.SetTemporaryMaxVital(target, "armor", amount)
            if ok then changed[#changed + 1] = target elseif IsValid(callingPly) then tell(callingPly, err) end
        end
        if #changed > 0 then
            sam.player.send_message(nil, "{A} a défini l'armure maximale de {T} à {V} pour leur personnage actif.", {
                A = callingPly, T = changed, V = amount
            })
        end
    end)
    :End()

