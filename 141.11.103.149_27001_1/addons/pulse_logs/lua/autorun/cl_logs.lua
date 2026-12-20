-- oink.industries
-- lua source: addons/pulse_logs/lua/autorun/cl_logs.lua
--[[
    ============================================================
     XLOGS v2 - Système de logs en français pour GMod
     Commande : !logs  (ou /logs, ou "xlogs" dans la console)
    ============================================================
     Installation : mets le dossier "xlogs" dans garrysmod/addons/
     Tout se règle dans la partie CONFIGURATION juste en dessous.
]]

XLogs = XLogs or {}

-- ============================================================
--  CONFIGURATION (tu peux modifier ici)
-- ============================================================

-- Les grades qui ont le droit d'ouvrir le !logs
XLogs.Grades = {
    "helper",
    "modojnr",
    "modo",
    "modosnr",
    "chefmodo",
    "admin",
    "adminsnr",
    "respstaff",
    "directeur",
    "cofonda",
    "superadmin",
}

XLogs.MaxLogs     = 5000  -- nombre de logs gardés en mémoire / sauvegardés
XLogs.MaxAffiches = 200   -- nombre de logs affichés dans le menu
XLogs.DelaiDegats = 3     -- secondes : les touches rapides d'un même joueur sont regroupées sur 1 ligne

-- Armes de base NON affichées dans l'inventaire d'un mort (classes à ignorer)
XLogs.ArmesIgnorees = {
    ["keys"]         = true,
    ["pocket"]       = true,
    ["gmod_tool"]    = true,
    ["gmod_camera"]  = true,
    ["weapon_physgun"] = true,
}

-- Les catégories du menu (id, nom affiché, couleur)
XLogs.Categories = {
    { id = "tout",         nom = "Tout",               couleur = Color(225, 228, 238) },
    { id = "connexions",   nom = "Connexions",         couleur = Color(80, 200, 120)  },
    { id = "deconnexions", nom = "Déconnexions",       couleur = Color(230, 90, 90)   },
    { id = "chat",         nom = "Chat",               couleur = Color(90, 170, 255)  },
    { id = "commandes",    nom = "Commandes",          couleur = Color(255, 190, 80)  },
    { id = "morts",        nom = "Morts / Kills",      couleur = Color(235, 60, 70)   },
    { id = "degats",       nom = "Dégâts (touches)",   couleur = Color(255, 130, 100) },
    { id = "argent",       nom = "Argent",             couleur = Color(250, 200, 60)  },
    { id = "ramassages",   nom = "Ramassages",         couleur = Color(120, 225, 235) },
    { id = "props",        nom = "Props",              couleur = Color(165, 135, 255) },
    { id = "vehicules",    nom = "Véhicules",          couleur = Color(70, 205, 190)  },
    { id = "armes",        nom = "Armes (SWEP)",       couleur = Color(255, 150, 70)  },
    { id = "entites",      nom = "Entités",            couleur = Color(205, 125, 225) },
    { id = "npc",          nom = "NPC",                couleur = Color(160, 205, 80)  },
    { id = "ragdolls",     nom = "Ragdolls & Effets",  couleur = Color(195, 165, 125) },
    { id = "outils",       nom = "Outils",             couleur = Color(100, 160, 235) },
    { id = "noclip",       nom = "Noclip",             couleur = Color(190, 200, 235) },
    { id = "admin",        nom = "Commandes Admin",    couleur = Color(255, 95, 165)  },
    { id = "metiers",      nom = "Métiers",            couleur = Color(95, 225, 175)  },
    { id = "justice",      nom = "Justice / Police",   couleur = Color(85, 125, 255)  },
    { id = "achats",       nom = "Achats",             couleur = Color(125, 225, 105) },
    { id = "noms",         nom = "Changements de nom", couleur = Color(235, 175, 205) },
}

-- ============================================================
--  PARTIE COMMUNE (ne pas toucher)
-- ============================================================

XLogs.CatInfo = {}
for _, c in ipairs(XLogs.Categories) do
    XLogs.CatInfo[c.id] = c
end

-- ============================================================
--  PARTIE SERVEUR
-- ============================================================
if SERVER then

    AddCSLuaFile()

    util.AddNetworkString("xlogs_open")
    util.AddNetworkString("xlogs_request")
    util.AddNetworkString("xlogs_data")

    -- ---------- Vérification des grades ----------
    local acces = {}
    for _, g in ipairs(XLogs.Grades) do
        acces[string.lower(g)] = true
    end

    function XLogs.APacces(ply)
        return IsValid(ply) and ply:IsPlayer() and acces[string.lower(ply:GetUserGroup())] == true
    end

    -- ---------- Stockage des logs ----------
    local logs = {}
    local modifie = false
    local FICHIER = "xlogs/logs.json"

    file.CreateDir("xlogs")

    if file.Exists(FICHIER, "DATA") then
        logs = util.JSONToTable(file.Read(FICHIER, "DATA") or "") or {}
    end

    local function Sauvegarder()
        if not modifie then return end
        modifie = false
        file.Write(FICHIER, util.TableToJSON(logs))
    end

    timer.Create("xlogs_sauvegarde", 120, 0, Sauvegarder)
    hook.Add("ShutDown", "xlogs_sauvegarde", Sauvegarder)

    -- ---------- Outils pour écrire les logs ----------
    -- Nom du joueur (nom RP si DarkRP, sinon pseudo Steam)
    local function Nom(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return "Console" end
        if ply.getDarkRPVar then
            local rp = ply:getDarkRPVar("rpname")
            if rp and rp ~= "" then return rp end
        end
        return ply:Nick()
    end

    local function SteamId(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return "-" end
        if ply:IsBot() then return "BOT" end
        return ply:SteamID()
    end

    -- "Nom (STEAM_0:1:234)" pour citer une autre personne dans un log
    local function Cible(ply)
        return Nom(ply) .. " (" .. SteamId(ply) .. ")"
    end

    -- Photo de ce que le joueur a sur lui (armes, munitions, armure, argent)
    local function Snapshot(ply)
        local m = {
            n  = Nom(ply),
            s  = SteamId(ply),
            a  = {},   -- armes / items
            mu = {},   -- munitions
            ar = ply:Armor(),
            g  = 0,    -- argent
        }

        for _, w in ipairs(ply:GetWeapons()) do
            if IsValid(w) and not XLogs.ArmesIgnorees[w:GetClass()] then
                local nomArme = w.GetPrintName and w:GetPrintName() or w:GetClass()
                if not nomArme or nomArme == "" then nomArme = w:GetClass() end
                m.a[#m.a + 1] = { c = w:GetClass(), n = nomArme }
            end
        end

        for id, qte in pairs(ply:GetAmmo()) do
            if qte > 0 then
                m.mu[#m.mu + 1] = { n = game.GetAmmoName(id) or ("ammo " .. id), q = qte }
            end
        end

        if ply.getDarkRPVar then
            m.g = tonumber(ply:getDarkRPVar("money")) or 0
        end

        return m
    end

    -- On prend la photo AVANT que le gamemode retire les armes / l'argent
    hook.Add("DoPlayerDeath", "xlogs_snapshot_mort", function(ply)
        ply.xlogs_snap = Snapshot(ply)
        ply.xlogs_snap_t = CurTime()
    end)

    -- La fonction principale : XLogs.Ajouter("categorie", joueur, "texte")
    function XLogs.Ajouter(cat, ply, texte)
        local entree = {
            t = os.time(),      -- heure
            c = cat,            -- catégorie
            n = Nom(ply),       -- nom du joueur
            s = SteamId(ply),   -- SteamID du joueur
            x = texte,          -- action
        }
        logs[#logs + 1] = entree
        modifie = true

        -- on supprime les plus vieux logs quand il y en a trop
        if #logs > XLogs.MaxLogs + 500 then
            local neuf = {}
            for i = #logs - XLogs.MaxLogs + 1, #logs do
                neuf[#neuf + 1] = logs[i]
            end
            logs = neuf
        end

        return entree
    end

    local function Ajouter(...) return XLogs.Ajouter(...) end

    -- ---------- Ouvrir le menu ----------
    local function OuvrirMenu(ply)
        if not XLogs.APacces(ply) then
            ply:ChatPrint("[Logs] Tu n'as pas accès à cette commande.")
            return
        end
        net.Start("xlogs_open")
        net.Send(ply)
    end

    concommand.Add("xlogs", function(ply)
        if IsValid(ply) then OuvrirMenu(ply) end
    end)

    -- ---------- Envoi des logs au joueur qui les demande ----------
    net.Receive("xlogs_request", function(_, ply)
        if not XLogs.APacces(ply) then return end

        -- anti-spam
        if (ply.xlogs_prochaine or 0) > CurTime() then return end
        ply.xlogs_prochaine = CurTime() + 0.3

        local cat = net.ReadString()
        local recherche = string.lower(string.sub(net.ReadString(), 1, 64))

        if not XLogs.CatInfo[cat] then cat = "tout" end

        local liste = {}
        local compteurs = { tout = 0 }

        for i = #logs, 1, -1 do -- du plus récent au plus ancien
            local l = logs[i]
            compteurs.tout = compteurs.tout + 1
            compteurs[l.c] = (compteurs[l.c] or 0) + 1

            if #liste < XLogs.MaxAffiches and (cat == "tout" or l.c == cat) then
                if recherche == ""
                    or string.find(string.lower(l.n or ""), recherche, 1, true)
                    or string.find(string.lower(l.s or ""), recherche, 1, true)
                    or string.find(string.lower(l.x or ""), recherche, 1, true)
                    or (l.m and string.find(string.lower(l.m.n or ""), recherche, 1, true))
                    or (l.m and string.find(string.lower(l.m.s or ""), recherche, 1, true)) then
                    liste[#liste + 1] = l
                end
            end
        end

        local comp = util.Compress(util.TableToJSON({ l = liste, k = compteurs }))
        while #comp > 60000 and #liste > 10 do
            for _ = 1, 20 do table.remove(liste) end
            comp = util.Compress(util.TableToJSON({ l = liste, k = compteurs }))
        end

        net.Start("xlogs_data")
        net.WriteUInt(#comp, 32)
        net.WriteData(comp, #comp)
        net.Send(ply)
    end)

    -- ============================================================
    --  LES LOGS (chaque hook = une catégorie)
    -- ============================================================

    -- Connexions / Déconnexions
    hook.Add("PlayerInitialSpawn", "xlogs_connexion", function(ply)
        Ajouter("connexions", ply, "s'est connecté au serveur")
    end)

    hook.Add("PlayerDisconnected", "xlogs_deconnexion", function(ply)
        Ajouter("deconnexions", ply, "s'est déconnecté du serveur")
    end)

    -- Chat + !logs + Commandes
    hook.Add("PlayerSay", "xlogs_chat", function(ply, txt, equipe)
        local bas = string.lower(string.Trim(txt))

        if bas == "!logs" or bas == "/logs" then
            OuvrirMenu(ply)
            return "" -- on cache la commande dans le chat
        end

        local premier = string.sub(txt, 1, 1)
        if premier == "!" or premier == "/" then
            Ajouter("commandes", ply, "a tapé la commande : " .. txt)
        else
            Ajouter("chat", ply, (equipe and "[équipe] " or "") .. "a dit : " .. txt)
        end
    end)

    -- Morts / Kills (+ inventaire et argent de la victime)
    hook.Add("PlayerDeath", "xlogs_morts", function(victime, inflicteur, attaquant)
        -- photo prise juste avant la mort (sinon on la prend maintenant)
        local snap = victime.xlogs_snap
        if not snap or CurTime() - (victime.xlogs_snap_t or 0) > 2 then
            snap = Snapshot(victime)
        end
        victime.xlogs_snap = nil

        local entree
        if IsValid(attaquant) and attaquant:IsPlayer() and attaquant ~= victime then
            local arme = "inconnue"
            if IsValid(inflicteur) then
                if inflicteur:IsPlayer() then
                    local w = inflicteur:GetActiveWeapon()
                    arme = IsValid(w) and w:GetClass() or "mains nues"
                else
                    arme = inflicteur:GetClass()
                end
            end
            entree = Ajouter("morts", attaquant, "a tué " .. Cible(victime) .. " avec : " .. arme)
        elseif attaquant == victime then
            entree = Ajouter("morts", victime, "s'est suicidé")
        else
            local cause = IsValid(attaquant) and attaquant:GetClass() or "chute / monde"
            entree = Ajouter("morts", victime, "est mort (" .. cause .. ")")
        end

        if entree then entree.m = snap end
    end)

    -- ------------------------------------------------------------
    --  Dégâts / hitmarkers (touché mais PAS tué)
    --  Les touches rapides (arme automatique) sont regroupées sur
    --  une seule ligne pour ne pas inonder les logs.
    -- ------------------------------------------------------------
    local touches = {}

    local function TexteDegats(cibleTxt, arme, total, nb)
        return "a touché " .. cibleTxt .. " avec : " .. arme
            .. " (" .. total .. " dégâts, " .. nb .. (nb > 1 and " touches)" or " touche)")
    end

    hook.Add("PostEntityTakeDamage", "xlogs_degats", function(cible, dmg, pris)
        if not pris or not IsValid(cible) or not cible:IsPlayer() then return end

        local att = dmg:GetAttacker()
        if not IsValid(att) or not att:IsPlayer() or att == cible then return end

        -- si la cible est morte, c'est la catégorie "Morts / Kills" qui s'en occupe
        if not cible:Alive() or cible:Health() <= 0 then return end

        local montant = math.Round(dmg:GetDamage())
        if montant <= 0 then return end

        local arme = "inconnue"
        local inf = dmg:GetInflictor()
        if IsValid(inf) then
            if inf:IsPlayer() then
                local w = inf:GetActiveWeapon()
                arme = IsValid(w) and w:GetClass() or "mains nues"
            else
                arme = inf:GetClass()
            end
        end

        local cle = att:EntIndex() .. "_" .. cible:EntIndex() .. "_" .. arme
        local h = touches[cle]

        if h and h.fin > CurTime() then
            -- même combat : on met à jour la ligne existante
            h.total = h.total + montant
            h.nb = h.nb + 1
            h.fin = CurTime() + XLogs.DelaiDegats
            h.log.t = os.time()
            h.log.x = TexteDegats(h.cible, arme, h.total, h.nb)
            modifie = true
        else
            local cibleTxt = Cible(cible)
            touches[cle] = {
                total = montant,
                nb = 1,
                fin = CurTime() + XLogs.DelaiDegats,
                cible = cibleTxt,
                log = Ajouter("degats", att, TexteDegats(cibleTxt, arme, montant, 1)),
            }
        end
    end)

    timer.Create("xlogs_nettoyage_touches", 60, 0, function()
        for k, h in pairs(touches) do
            if h.fin < CurTime() then touches[k] = nil end
        end
    end)

    -- ------------------------------------------------------------
    --  Ramassages (armes et items)
    -- ------------------------------------------------------------
    hook.Add("PlayerSpawn", "xlogs_marque_spawn", function(ply)
        ply.xlogs_spawn = CurTime()
    end)

    -- Armes ramassées (on ignore l'équipement de départ au respawn)
    hook.Add("WeaponEquip", "xlogs_ramassage_arme", function(arme, proprio)
        timer.Simple(0, function()
            if not IsValid(arme) then return end
            local p = IsValid(proprio) and proprio or arme:GetOwner()
            if not IsValid(p) or not p:IsPlayer() then return end
            if CurTime() - (p.xlogs_spawn or 0) < 2 then return end
            Ajouter("ramassages", p, "a ramassé l'arme : " .. arme:GetClass())
        end)
    end)

    -- Items ramassés (soin, armure, munitions...)
    hook.Add("PlayerCanPickupItem", "xlogs_ramassage_item", function(ply, item)
        if not IsValid(item) then return end
        local classe = item:GetClass()
        timer.Simple(0, function()
            -- si l'item a disparu, c'est qu'il a bien été ramassé
            if not IsValid(item) and IsValid(ply) then
                Ajouter("ramassages", ply, "a ramassé l'item : " .. classe)
            end
        end)
    end)

    -- Props
    hook.Add("PlayerSpawnedProp", "xlogs_props", function(ply, model)
        Ajouter("props", ply, "a fait apparaître le prop : " .. tostring(model))
    end)

    -- Véhicules
    hook.Add("PlayerSpawnedVehicle", "xlogs_vehicules", function(ply, ent)
        if not IsValid(ent) then return end
        Ajouter("vehicules", ply, "a fait apparaître le véhicule : " .. ent:GetClass())
    end)

    -- Armes (SWEP)
    hook.Add("PlayerSpawnedSWEP", "xlogs_armes", function(ply, ent)
        if not IsValid(ent) then return end
        Ajouter("armes", ply, "a fait apparaître l'arme : " .. ent:GetClass())
    end)

    -- Entités
    hook.Add("PlayerSpawnedSENT", "xlogs_entites", function(ply, ent)
        if not IsValid(ent) then return end
        Ajouter("entites", ply, "a fait apparaître l'entité : " .. ent:GetClass())
    end)

    -- NPC
    hook.Add("PlayerSpawnedNPC", "xlogs_npc", function(ply, ent)
        if not IsValid(ent) then return end
        Ajouter("npc", ply, "a fait apparaître le NPC : " .. ent:GetClass())
    end)

    -- Ragdolls & Effets
    hook.Add("PlayerSpawnedRagdoll", "xlogs_ragdolls", function(ply, model)
        Ajouter("ragdolls", ply, "a fait apparaître le ragdoll : " .. tostring(model))
    end)

    hook.Add("PlayerSpawnedEffect", "xlogs_effets", function(ply, model)
        Ajouter("ragdolls", ply, "a fait apparaître l'effet : " .. tostring(model))
    end)

    -- Outils (toolgun) - avec un petit anti-spam de 2 secondes
    hook.Add("CanTool", "xlogs_outils", function(ply, tr, outil)
        if ply.xlogs_outil == outil and (ply.xlogs_outil_t or 0) > CurTime() then return end
        ply.xlogs_outil = outil
        ply.xlogs_outil_t = CurTime() + 2

        local sur = (tr and IsValid(tr.Entity)) and (" sur : " .. tr.Entity:GetClass()) or ""
        Ajouter("outils", ply, "a utilisé l'outil " .. tostring(outil) .. sur)
    end)

    -- Noclip
    hook.Add("PlayerNoClip", "xlogs_noclip", function(ply, desire)
        timer.Simple(0, function()
            if IsValid(ply) and (ply:GetMoveType() == MOVETYPE_NOCLIP) == desire then
                Ajouter("noclip", ply, desire and "a activé le noclip" or "a désactivé le noclip")
            end
        end)
    end)

    -- Commandes Admin (ULX / ULib)
    hook.Add("ULibCommandCalled", "xlogs_admin", function(ply, commande, args)
        local texte = tostring(commande)
        if istable(args) and #args > 0 then
            texte = texte .. " " .. table.concat(args, " ")
        end
        Ajouter("admin", ply, "a utilisé la commande admin : " .. texte)
    end)

    -- ============================================================
    --  DarkRP (ne fait rien si tu n'es pas en DarkRP)
    -- ============================================================

    -- Argent : /dropmoney, ramassage, /give
    hook.Add("playerDroppedMoney", "xlogs_argent_jete", function(ply, montant, ent)
        Ajouter("argent", ply, "a jeté " .. tostring(montant) .. "$ par terre (/dropmoney)")
    end)

    hook.Add("playerPickedUpMoney", "xlogs_argent_ramasse", function(ply, montant, ent)
        Ajouter("argent", ply, "a ramassé " .. tostring(montant) .. "$ par terre")
    end)

    hook.Add("playerGaveMoney", "xlogs_argent_donne", function(ply, cible, montant)
        Ajouter("argent", ply, "a donné " .. tostring(montant) .. "$ à " .. Cible(cible))
    end)

    -- Métiers
    hook.Add("OnPlayerChangedTeam", "xlogs_metiers", function(ply, ancien, nouveau)
        Ajouter("metiers", ply, "est passé de « " .. team.GetName(ancien) .. " » à « " .. team.GetName(nouveau) .. " »")
    end)

    -- Justice / Police
    hook.Add("playerArrested", "xlogs_arrete", function(criminel, temps, acteur)
        if IsValid(acteur) and acteur:IsPlayer() then
            Ajouter("justice", acteur, "a arrêté " .. Cible(criminel) .. " (" .. tostring(temps) .. " s)")
        else
            Ajouter("justice", criminel, "a été arrêté")
        end
    end)

    hook.Add("playerUnArrested", "xlogs_libere", function(criminel, acteur)
        if IsValid(acteur) and acteur:IsPlayer() then
            Ajouter("justice", acteur, "a libéré " .. Cible(criminel))
        else
            Ajouter("justice", criminel, "a été libéré")
        end
    end)

    hook.Add("playerWanted", "xlogs_recherche", function(criminel, acteur, raison)
        Ajouter("justice", acteur, "a mis " .. Cible(criminel) .. " en recherche : " .. tostring(raison))
    end)

    hook.Add("playerUnWanted", "xlogs_fin_recherche", function(criminel, acteur)
        Ajouter("justice", acteur, "a retiré la recherche de " .. Cible(criminel))
    end)

    hook.Add("lockdownStarted", "xlogs_couvrefeu_debut", function(ply)
        Ajouter("justice", ply, "a lancé le couvre-feu")
    end)

    hook.Add("lockdownEnded", "xlogs_couvrefeu_fin", function(ply)
        Ajouter("justice", ply, "a arrêté le couvre-feu")
    end)

    -- Changements de nom RP
    hook.Add("onPlayerChangedName", "xlogs_noms", function(ply, ancien, nouveau)
        Ajouter("noms", ply, "a changé de nom : " .. tostring(ancien) .. " → " .. tostring(nouveau))
    end)

    -- Achats
    local function Achat(ply, tbl, prix, type)
        local nom = (istable(tbl) and (tbl.name or tbl.ent)) or "?"
        Ajouter("achats", ply, "a acheté " .. type .. " : " .. tostring(nom) .. " (" .. tostring(prix) .. "$)")
    end

    hook.Add("playerBoughtCustomEntity", "xlogs_achat_ent",    function(ply, tbl, ent, prix) Achat(ply, tbl, prix, "l'entité") end)
    hook.Add("playerBoughtShipment",     "xlogs_achat_ship",   function(ply, tbl, ent, prix) Achat(ply, tbl, prix, "le shipment") end)
    hook.Add("playerBoughtPistol",       "xlogs_achat_pistol", function(ply, tbl, ent, prix) Achat(ply, tbl, prix, "le pistolet") end)
    hook.Add("playerBoughtAmmo",         "xlogs_achat_ammo",   function(ply, tbl, ent, prix) Achat(ply, tbl, prix, "les munitions") end)
    hook.Add("playerBoughtVehicle",      "xlogs_achat_veh",    function(ply, tbl, ent, prix) Achat(ply, tbl, prix, "le véhicule") end)

end

-- ============================================================
--  PARTIE CLIENT (le menu)
-- ============================================================
if CLIENT then

    surface.CreateFont("XLogs.Titre", { font = "Roboto", size = 26, weight = 800 })
    surface.CreateFont("XLogs.Gras",  { font = "Roboto", size = 16, weight = 700 })
    surface.CreateFont("XLogs.Texte", { font = "Roboto", size = 16, weight = 500 })
    surface.CreateFont("XLogs.Petit", { font = "Roboto", size = 13, weight = 600 })
    surface.CreateFont("XLogs.PetitGras", { font = "Roboto", size = 13, weight = 800 })

    XLogs.CatActuelle = "tout"
    XLogs.Compte = 0
    XLogs.Compteurs = {}
    XLogs.Auto = false

    -- Sons
    local SND_CLIC   = "garrysmod/ui_click.wav"
    local SND_SURVOL = "garrysmod/ui_hover.wav"
    local SND_RETOUR = "garrysmod/ui_return.wav"
    local SND_OK     = "buttons/button14.wav"

    local function Son(s) surface.PlaySound(s) end

    -- Palette
    local C_FOND      = Color(17, 19, 25)
    local C_ENTETE    = Color(22, 25, 33)
    local C_PANNEAU   = Color(24, 27, 35)
    local C_CARTE     = Color(29, 32, 42)
    local C_CARTE_HOV = Color(37, 41, 54)
    local C_INPUT     = Color(29, 32, 42)
    local C_ACCENT    = Color(99, 102, 241)
    local C_ACCENT_HV = Color(120, 123, 255)
    local C_VERT      = Color(80, 210, 130)
    local C_ROUGE     = Color(235, 80, 90)
    local C_BLANC     = Color(236, 238, 245)
    local C_GRIS      = Color(132, 138, 158)
    local C_GRIS_FONC = Color(88, 94, 112)
    local C_NOM       = Color(130, 180, 255)
    local C_NOM_HOV   = Color(255, 215, 120)
    local C_RAIL      = Color(255, 255, 255, 8)
    local C_GRIP      = Color(255, 255, 255, 45)
    local C_GRIP_HOV  = Color(255, 255, 255, 80)

    -- Petits outils d'animation
    local function Anim(p, cle, cible, vitesse)
        p[cle] = Lerp(FrameTime() * (vitesse or 12), p[cle] or 0, cible)
        return p[cle]
    end

    local function Mix(a, b, t)
        return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a or 255, b.a or 255))
    end

    local function AvecAlpha(c, a) return Color(c.r, c.g, c.b, a) end

    -- Découpe un texte en plusieurs lignes selon la largeur disponible
    local function Decouper(texte, largeur)
        surface.SetFont("XLogs.Texte")
        local lignes, ligne = {}, ""
        for mot in string.gmatch(texte, "%S+") do
            local test = (ligne == "") and mot or (ligne .. " " .. mot)
            if surface.GetTextSize(test) > largeur and ligne ~= "" then
                lignes[#lignes + 1] = ligne
                ligne = mot
            else
                ligne = test
            end
        end
        if ligne ~= "" then lignes[#lignes + 1] = ligne end
        if #lignes == 0 then lignes[1] = "" end
        return lignes
    end

    -- Raccourcit un nom trop long avec "..."
    local function Couper(txt, largeur, police)
        surface.SetFont(police or "XLogs.Gras")
        if surface.GetTextSize(txt) <= largeur then return txt end
        while #txt > 1 and surface.GetTextSize(txt .. "...") > largeur do
            local o = utf8.offset(txt, -1) or #txt
            txt = string.sub(txt, 1, o - 1)
        end
        return txt .. "..."
    end

    -- 12500 -> "12 500$"
    function XLogs.FormatArgent(n)
        n = math.floor(math.abs(tonumber(n) or 0))
        local txt = string.reverse(tostring(n))
        txt = string.gsub(txt, "(%d%d%d)", "%1 ")
        txt = string.reverse(txt)
        txt = string.gsub(txt, "^ ", "")
        return txt .. "$"
    end

    -- Barre de défilement moderne et fine
    local function StyleScroll(panel)
        local vb = panel:GetVBar()
        vb:SetWide(8)
        vb:SetHideButtons(true)
        vb.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, C_RAIL) end
        vb.btnGrip.Paint = function(s, w, h)
            draw.RoundedBox(4, 0, 0, w, h, s:IsHovered() and C_GRIP_HOV or C_GRIP)
        end
    end

    -- Demande les logs au serveur (catégorie + recherche actuelles)
    function XLogs.Demander(auto)
        XLogs.RequeteAuto = auto and true or false
        net.Start("xlogs_request")
        net.WriteString(XLogs.CatActuelle)
        net.WriteString(IsValid(XLogs.Recherche) and XLogs.Recherche:GetValue() or "")
        net.SendToServer()
    end

    -- Affiche les logs reçus dans la liste
    function XLogs.Remplir(donnees, garderScroll)
        local liste = XLogs.Liste
        if not IsValid(liste) then return end

        local scroll = garderScroll and liste:GetVBar():GetScroll() or 0
        liste:Clear()

        if #donnees == 0 then
            local vide = liste:Add("DPanel")
            vide:Dock(TOP)
            vide:SetTall(140)
            vide.Paint = function(s, w, h)
                draw.SimpleText("Aucun log trouvé", "XLogs.Titre", w / 2, h / 2 - 10, C_GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("Essaie une autre catégorie ou une autre recherche.", "XLogs.Texte", w / 2, h / 2 + 18, C_GRIS_FONC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            return
        end

        local largeurTexte = liste:GetWide() - 8 - 8 - 470 - 16

        for i, l in ipairs(donnees) do
            local info = XLogs.CatInfo[l.c] or { nom = tostring(l.c), couleur = C_BLANC }
            local lignes = Decouper(l.x or "", largeurTexte)
            local hT = math.max(52, #lignes * 19 + 20)      -- hauteur de la partie texte
            local hauteur = hT + (l.m and 22 or 0)           -- + une ligne pour l'inventaire d'un mort
            local heure = os.date("%H:%M:%S", l.t or 0)
            local date = os.date("%d/%m/%Y", l.t or 0)

            -- couleurs préparées une seule fois
            local c_pastille = AvecAlpha(info.couleur, 34)
            local c_barre = info.couleur

            surface.SetFont("XLogs.PetitGras")
            local largeurPastille = surface.GetTextSize(info.nom) + 22

            local row = liste:Add("DPanel")
            row:Dock(TOP)
            row:DockMargin(0, 0, 8, 6)
            row:SetTall(hauteur)
            row.Paint = function(s, w, h)
                local hv = Anim(s, "h", (s:IsHovered() or s:IsChildHovered()) and 1 or 0, 12)
                draw.RoundedBox(10, 0, 0, w, h, Mix(C_CARTE, C_CARTE_HOV, hv))
                draw.RoundedBox(2, 0, 10, 3, h - 20, c_barre)

                -- heure + date
                draw.SimpleText(heure, "XLogs.Gras", 18, hT / 2 - 8, C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(date, "XLogs.Petit", 18, hT / 2 + 9, C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                -- pastille catégorie
                draw.RoundedBox(11, 112, hT / 2 - 11, largeurPastille, 22, c_pastille)
                draw.SimpleText(info.nom, "XLogs.PetitGras", 112 + largeurPastille / 2, hT / 2, info.couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                -- action (texte sur plusieurs lignes, centré verticalement)
                local y0 = hT / 2 - (#lignes * 19) / 2 + 9
                for k, ligne in ipairs(lignes) do
                    draw.SimpleText(ligne, "XLogs.Texte", 470, y0 + (k - 1) * 19, C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end

            -- Le NOM du joueur : clic = copie le SteamID
            local affiche = Couper(l.n or "?", 175)
            local sid = tostring(l.s or "-")

            local nom = vgui.Create("DButton", row)
            nom:SetPos(256, hT / 2 - 20)
            nom:SetSize(200, 40)
            nom:SetText("")
            nom:SetCursor("hand")
            nom:SetTooltip("Clique pour copier le SteamID : " .. sid)
            nom.OnCursorEntered = function() Son(SND_SURVOL) end
            nom.Paint = function(s, w, h)
                local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
                local copie = (s.copieJusque or 0) > CurTime()

                draw.RoundedBox(8, 0, 0, w, h, copie and AvecAlpha(C_VERT, 30) or Color(255, 255, 255, 6 + 16 * hv))
                draw.SimpleText(affiche, "XLogs.Gras", 12, 14, copie and C_VERT or Mix(C_NOM, C_NOM_HOV, hv), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(copie and "SteamID copié !" or sid, "XLogs.Petit", 12, 29, copie and C_VERT or C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            nom.DoClick = function(s)
                if sid == "-" then
                    Son(SND_RETOUR)
                    notification.AddLegacy("La console n'a pas de SteamID.", NOTIFY_ERROR, 3)
                    return
                end
                SetClipboardText(sid)
                s.copieJusque = CurTime() + 1.6
                Son(SND_OK)
                notification.AddLegacy("SteamID copié : " .. sid .. "  (" .. tostring(l.n) .. ")", NOTIFY_GENERIC, 4)
            end

            -- Mort : le NOM de la victime est cliquable -> inventaire + argent perdu
            if l.m then
                local m = l.m
                local vNom = Couper(m.n or "?", 210)
                local nbArmes = #(m.a or {})
                local argent = tonumber(m.g) or 0
                local txtInv = "Voir l'inventaire (" .. nbArmes .. (nbArmes > 1 and " items)" or " item)")
                local txtArg = (argent > 0 and "-" or "") .. XLogs.FormatArgent(argent) .. " perdus"

                surface.SetFont("XLogs.Gras")
                local wNom = surface.GetTextSize(vNom)
                surface.SetFont("XLogs.Petit")
                local wInv = surface.GetTextSize(txtInv)
                surface.SetFont("XLogs.PetitGras")
                local wArg = surface.GetTextSize(txtArg)

                local wChip = 12 + wNom + 14 + wInv + 14 + wArg + 12
                local yChip = math.floor(hT / 2 + (#lignes * 19) / 2 + 4)

                local chip = vgui.Create("DButton", row)
                chip:SetPos(470, yChip)
                chip:SetSize(wChip, 22)
                chip:SetText("")
                chip:SetCursor("hand")
                chip.OnCursorEntered = function() Son(SND_SURVOL) end
                chip.Paint = function(s, w, h)
                    local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
                    draw.RoundedBox(8, 0, 0, w, h, Color(235, 60, 70, 16 + 26 * hv))
                    local x = 12
                    draw.SimpleText(vNom, "XLogs.Gras", x, h / 2, Mix(C_NOM, C_NOM_HOV, hv), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    x = x + wNom + 14
                    draw.SimpleText(txtInv, "XLogs.Petit", x, h / 2, Mix(C_GRIS, C_BLANC, hv), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    x = x + wInv + 14
                    draw.SimpleText(txtArg, "XLogs.PetitGras", x, h / 2, argent > 0 and C_ROUGE or C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                chip.DoClick = function()
                    Son(SND_CLIC)
                    XLogs.OuvrirInventaire(m, l.t)
                end
            end
        end

        if scroll > 0 then
            timer.Simple(0, function()
                if IsValid(liste) then liste:GetVBar():SetScroll(scroll) end
            end)
        end
    end

    -- Bouton moderne réutilisable
    local function Bouton(parent, texte, x, y, w, h, couleur, survol, fonction)
        local b = vgui.Create("DButton", parent)
        b:SetPos(x, y)
        b:SetSize(w, h)
        b:SetText("")
        b:SetCursor("hand")
        b.OnCursorEntered = function() Son(SND_SURVOL) end
        b.Paint = function(s, bw, bh)
            local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
            draw.RoundedBox(10, 0, 0, bw, bh, Mix(couleur, survol, hv))
            draw.SimpleText(texte, "XLogs.Gras", bw / 2, bh / 2, C_BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function(s)
            Son(SND_CLIC)
            fonction(s)
        end
        return b
    end

    -- Ferme la fenêtre avec une petite animation
    function XLogs.Fermer()
        local f = XLogs.Fenetre
        if not IsValid(f) or f.fermeture then return end
        f.fermeture = true
        Son(SND_RETOUR)
        if IsValid(XLogs.Inventaire) then XLogs.Inventaire:Remove() end
        f:AlphaTo(0, 0.12, 0, function(_, pnl)
            if IsValid(pnl) then pnl:Remove() end
        end)
    end

    -- Ferme la fenêtre d'inventaire d'un mort
    function XLogs.FermerInventaire()
        local f = XLogs.Inventaire
        if not IsValid(f) or f.fermeture then return end
        f.fermeture = true
        Son(SND_RETOUR)
        f:AlphaTo(0, 0.1, 0, function(_, pnl)
            if IsValid(pnl) then pnl:Remove() end
        end)
    end

    -- Fenêtre : ce que la personne avait sur elle à sa mort
    function XLogs.OuvrirInventaire(m, t)
        if IsValid(XLogs.Inventaire) then XLogs.Inventaire:Remove() end

        local armes  = m.a  or {}
        local muns   = m.mu or {}
        local argent = tonumber(m.g)  or 0
        local armure = tonumber(m.ar) or 0
        local sid    = tostring(m.s or "-")

        local W = 460
        local H = math.min(ScrH() - 100, 620)

        local f = vgui.Create("DFrame")
        f:SetSize(W, H)
        f:Center()
        f:SetTitle("")
        f:ShowCloseButton(false)
        f:SetDraggable(true)
        f:MakePopup()
        f:SetAlpha(0)
        f:AlphaTo(255, 0.15, 0)
        XLogs.Inventaire = f
        Son(SND_CLIC)

        local titre = Couper(m.n or "?", W - 110, "XLogs.Titre")

        f.Paint = function(s, w, h)
            draw.RoundedBox(16, 0, 0, w, h, C_FOND)
            draw.RoundedBoxEx(16, 0, 0, w, 72, C_ENTETE, true, true, false, false)
            draw.RoundedBox(3, 20, 18, 5, 36, C_ROUGE)
            draw.SimpleText(titre, "XLogs.Titre", 38, 26, C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Mort le " .. os.date("%d/%m/%Y à %H:%M:%S", t or 0) .. "   •   " .. sid, "XLogs.Petit", 39, 52, C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        -- bouton fermer
        local x = vgui.Create("DButton", f)
        x:SetPos(W - 16 - 34, 19)
        x:SetSize(34, 34)
        x:SetText("")
        x:SetCursor("hand")
        x.OnCursorEntered = function() Son(SND_SURVOL) end
        x.Paint = function(s, w, h)
            local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
            draw.RoundedBox(17, 0, 0, w, h, Mix(Color(255, 255, 255, 10), C_ROUGE, hv))
            draw.SimpleText("X", "XLogs.Gras", w / 2, h / 2, C_BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        x.DoClick = function() XLogs.FermerInventaire() end

        local liste = vgui.Create("DScrollPanel", f)
        liste:SetPos(16, 88)
        liste:SetSize(W - 32, H - 88 - 16)
        StyleScroll(liste)

        local function Ligne(h)
            local p = liste:Add("DPanel")
            p:Dock(TOP)
            p:DockMargin(0, 0, 8, 6)
            p:SetTall(h)
            return p
        end

        local function Section(txt)
            local p = Ligne(26)
            p.Paint = function(s, w, h)
                draw.SimpleText(txt, "XLogs.PetitGras", 4, h / 2 + 4, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        local function Item(nom, sous, droite)
            local p = Ligne(sous and 44 or 36)
            local nomCoupe = Couper(nom, W - 32 - 16 - 28 - 110)
            p.Paint = function(s, w, h)
                draw.RoundedBox(8, 0, 0, w, h, C_CARTE)
                if sous then
                    draw.SimpleText(nomCoupe, "XLogs.Gras", 14, h / 2 - 8, C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(sous, "XLogs.Petit", 14, h / 2 + 9, C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText(nomCoupe, "XLogs.Gras", 14, h / 2, C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                if droite then
                    draw.SimpleText(droite, "XLogs.Gras", w - 14, h / 2, C_NOM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end
        end

        -- Carte argent
        local carte = Ligne(78)
        carte.Paint = function(s, w, h)
            draw.RoundedBox(10, 0, 0, w, h, C_CARTE)
            draw.RoundedBox(2, 0, 10, 3, h - 20, argent > 0 and C_ROUGE or C_GRIS_FONC)
            draw.SimpleText("ARGENT PERDU", "XLogs.PetitGras", 18, 22, C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(argent > 0 and ("-" .. XLogs.FormatArgent(argent)) or "0$", "XLogs.Titre", 18, 49, argent > 0 and C_ROUGE or C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Argent qu'il avait sur lui", "XLogs.Petit", w - 16, h / 2, C_GRIS_FONC, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        -- Armes / items
        if #armes > 0 then
            Section("ARMES / ITEMS  (" .. #armes .. ")")
            for _, a in ipairs(armes) do
                local nom = tostring(a.n or a.c or "?")
                if string.sub(nom, 1, 1) == "#" then
                    nom = language.GetPhrase(string.sub(nom, 2))
                end
                Item(nom, tostring(a.c or ""))
            end
        end

        -- Munitions
        if #muns > 0 then
            Section("MUNITIONS  (" .. #muns .. ")")
            for _, mu in ipairs(muns) do
                Item(tostring(mu.n or "?"), nil, "x" .. tostring(mu.q or 0))
            end
        end

        -- Armure
        if armure > 0 then
            Section("AUTRE")
            Item("Armure", nil, tostring(armure))
        end

        if #armes == 0 and #muns == 0 and armure <= 0 then
            local vide = Ligne(60)
            vide.Paint = function(s, w, h)
                draw.SimpleText("Il n'avait aucun item sur lui.", "XLogs.Texte", w / 2, h / 2, C_GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- Construit la fenêtre
    function XLogs.Ouvrir()
        if IsValid(XLogs.Fenetre) then XLogs.Fenetre:Remove() end

        local W = math.min(ScrW() - 80, 1220)
        local H = math.min(ScrH() - 80, 780)
        local debut = SysTime()

        local f = vgui.Create("DFrame")
        f:SetSize(W, H)
        f:Center()
        f:SetTitle("")
        f:ShowCloseButton(false)
        f:SetDraggable(true)
        f:MakePopup()
        f:SetAlpha(0)
        f:AlphaTo(255, 0.18, 0)
        XLogs.Fenetre = f
        Son(SND_CLIC)

        f.Paint = function(s, w, h)
            Derma_DrawBackgroundBlur(s, debut)
            draw.RoundedBox(16, 0, 0, w, h, C_FOND)
            draw.RoundedBoxEx(16, 0, 0, w, 64, C_ENTETE, true, true, false, false)
            draw.RoundedBox(3, 20, 18, 5, 28, C_ACCENT)
            draw.SimpleText("Logs du serveur", "XLogs.Titre", 38, 25, C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(GetHostName(), "XLogs.Petit", 39, 46, C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        f.Think = function(s)
            -- touche Échap = fermer
            if input.IsKeyDown(KEY_ESCAPE) and not s.fermeture and (s.escOk or 0) < CurTime() then
                s.escOk = CurTime() + 0.4
                gui.HideGameUI()
                if IsValid(XLogs.Inventaire) and not XLogs.Inventaire.fermeture then
                    XLogs.FermerInventaire()
                else
                    XLogs.Fermer()
                end
            end
            -- mode temps réel : rafraîchit toutes les 3 secondes
            if XLogs.Auto and not s.fermeture and CurTime() > (s.prochainAuto or 0) then
                s.prochainAuto = CurTime() + 3
                XLogs.Demander(true)
            end
        end

        -- Bouton fermer (rond, rouge au survol)
        local x = vgui.Create("DButton", f)
        x:SetPos(W - 16 - 34, 15)
        x:SetSize(34, 34)
        x:SetText("")
        x:SetCursor("hand")
        x.OnCursorEntered = function() Son(SND_SURVOL) end
        x.Paint = function(s, w, h)
            local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
            draw.RoundedBox(17, 0, 0, w, h, Mix(Color(255, 255, 255, 10), C_ROUGE, hv))
            draw.SimpleText("X", "XLogs.Gras", w / 2, h / 2, C_BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        x.DoClick = function() XLogs.Fermer() end

        -- ---------- Menu des catégories (à gauche) ----------
        local gauche = vgui.Create("DScrollPanel", f)
        gauche:SetPos(16, 80)
        gauche:SetSize(232, H - 96)
        StyleScroll(gauche)

        for _, cat in ipairs(XLogs.Categories) do
            local b = gauche:Add("DButton")
            b:Dock(TOP)
            b:DockMargin(0, 0, 10, 3)
            b:SetTall(36)
            b:SetText("")
            b:SetCursor("hand")
            b.OnCursorEntered = function() Son(SND_SURVOL) end

            local c_fond = cat.couleur
            b.Paint = function(s, w, h)
                local actif = Anim(s, "a", XLogs.CatActuelle == cat.id and 1 or 0, 14)
                local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)

                if actif > 0.01 or hv > 0.01 then
                    draw.RoundedBox(10, 0, 0, w, h, Color(c_fond.r, c_fond.g, c_fond.b, 12 * hv + 34 * actif))
                end
                if actif > 0.02 then
                    draw.RoundedBox(2, 0, h / 2 - 9 * actif, 3, 18 * actif, c_fond)
                end

                draw.RoundedBox(5, 16, h / 2 - 4, 8, 8, c_fond)
                draw.SimpleText(cat.nom, "XLogs.Texte", 34, h / 2, Mix(C_GRIS, C_BLANC, math.max(actif, hv)), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                -- compteur à droite
                local n = XLogs.Compteurs[cat.id]
                if n and n > 0 then
                    local txt = n > 9999 and "9999+" or tostring(n)
                    surface.SetFont("XLogs.PetitGras")
                    local tw = surface.GetTextSize(txt) + 14
                    draw.RoundedBox(9, w - tw - 8, h / 2 - 9, tw, 18, Color(255, 255, 255, 10))
                    draw.SimpleText(txt, "XLogs.PetitGras", w - 8 - tw / 2, h / 2, C_GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
            b.DoClick = function()
                if XLogs.CatActuelle == cat.id then return end
                Son(SND_CLIC)
                XLogs.CatActuelle = cat.id
                XLogs.Demander()
            end
        end

        -- ---------- Zone de droite ----------
        local xZone = 264
        local largeurZone = W - xZone - 16

        local xActu = W - 16 - 120
        local xAuto = xActu - 8 - 150
        local largeurRech = xAuto - 8 - xZone

        -- Barre de recherche
        local conteneur = vgui.Create("DPanel", f)
        conteneur:SetPos(xZone, 80)
        conteneur:SetSize(largeurRech, 40)

        local rech = vgui.Create("DTextEntry", conteneur)
        rech:Dock(FILL)
        rech:DockMargin(14, 4, 14, 4)
        rech:SetFont("XLogs.Texte")
        rech:SetPaintBackground(false)
        rech:SetUpdateOnType(true)
        rech.Paint = function(s, w, h)
            if s:GetValue() == "" and not s:HasFocus() then
                draw.SimpleText("Rechercher un joueur, un SteamID ou un mot...", "XLogs.Texte", 3, h / 2, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            s:DrawTextEntryText(C_BLANC, C_ACCENT, C_BLANC)
        end
        rech.OnChange = function()
            timer.Create("xlogs_recherche", 0.35, 1, function()
                if IsValid(XLogs.Fenetre) then XLogs.Demander() end
            end)
        end
        rech.OnEnter = function() XLogs.Demander() end
        XLogs.Recherche = rech

        conteneur.Paint = function(s, w, h)
            if rech:HasFocus() then
                draw.RoundedBox(10, 0, 0, w, h, C_ACCENT)
                draw.RoundedBox(9, 1, 1, w - 2, h - 2, C_INPUT)
            else
                draw.RoundedBox(10, 0, 0, w, h, C_INPUT)
            end
        end

        -- Interrupteur "Temps réel"
        local auto = vgui.Create("DButton", f)
        auto:SetPos(xAuto, 80)
        auto:SetSize(150, 40)
        auto:SetText("")
        auto:SetCursor("hand")
        auto.OnCursorEntered = function() Son(SND_SURVOL) end
        auto.Paint = function(s, w, h)
            local on = Anim(s, "on", XLogs.Auto and 1 or 0, 12)
            draw.RoundedBox(10, 0, 0, w, h, C_INPUT)
            draw.SimpleText("Temps réel", "XLogs.Gras", 14, h / 2, Mix(C_GRIS, C_BLANC, on), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            -- l'interrupteur
            draw.RoundedBox(10, w - 52, h / 2 - 10, 38, 20, Mix(Color(60, 64, 80), C_VERT, on))
            draw.RoundedBox(8, w - 50 + 18 * on, h / 2 - 8, 16, 16, C_BLANC)
        end
        auto.DoClick = function()
            XLogs.Auto = not XLogs.Auto
            Son(XLogs.Auto and SND_OK or SND_CLIC)
        end

        -- Bouton Actualiser
        Bouton(f, "Actualiser", xActu, 80, 120, 40, C_ACCENT, C_ACCENT_HV, function() XLogs.Demander() end)

        -- Titres des colonnes
        local entete = vgui.Create("DPanel", f)
        entete:SetPos(xZone, 130)
        entete:SetSize(largeurZone, 24)
        entete.Paint = function(s, w, h)
            draw.SimpleText("HEURE", "XLogs.PetitGras", 18, h / 2, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("CATÉGORIE", "XLogs.PetitGras", 112, h / 2, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("JOUEUR  (clic = copier le SteamID)", "XLogs.PetitGras", 268, h / 2, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("ACTION", "XLogs.PetitGras", 470, h / 2, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(XLogs.Compte .. " affichés", "XLogs.PetitGras", w - 16, h / 2, C_GRIS, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        -- Liste des logs
        local liste = vgui.Create("DScrollPanel", f)
        liste:SetPos(xZone, 158)
        liste:SetSize(largeurZone, H - 158 - 16)
        StyleScroll(liste)
        XLogs.Liste = liste
    end

    -- Réception des messages du serveur
    net.Receive("xlogs_open", function()
        XLogs.CatActuelle = "tout"
        XLogs.Ouvrir()
        XLogs.Demander()
    end)

    net.Receive("xlogs_data", function()
        local taille = net.ReadUInt(32)
        local data = net.ReadData(taille)
        local tbl = util.JSONToTable(util.Decompress(data) or "") or {}

        local donnees = tbl.l or {}
        XLogs.Compteurs = tbl.k or {}
        XLogs.Compte = #donnees

        XLogs.Remplir(donnees, XLogs.RequeteAuto)
        XLogs.RequeteAuto = false
    end)

end
