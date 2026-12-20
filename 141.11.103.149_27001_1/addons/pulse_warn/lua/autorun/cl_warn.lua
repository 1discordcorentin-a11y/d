-- oink.industries
-- lua source: addons/pulse_warn/lua/autorun/cl_warn.lua
--[[
    ============================================================
     XWARN - Système de warns + casier (en ligne ET hors ligne)
     Staff    : !warn  (ou /warn, ou "xwarn" dans la console)
     Joueurs  : !casier  (voir ses propres warns dans le chat)
    ============================================================
     Installation : mets le dossier "xwarn" dans garrysmod/addons/
     Tout se règle dans la partie CONFIGURATION juste en dessous.
]]

XWarn = XWarn or {}

-- ============================================================
--  CONFIGURATION (tu peux modifier ici)
-- ============================================================

-- Les grades qui peuvent warn et voir les casiers.
-- L'ORDRE COMPTE : du plus petit grade au plus grand (hiérarchie).
XWarn.Grades = {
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

-- Les grades qui peuvent SUPPRIMER un warn ou vider un casier
XWarn.GradesSuppression = {
    "respstaff",
    "directeur",
    "cofonda",
    "superadmin",
}

-- true  = on ne peut pas warn un staff de grade égal ou supérieur au sien
XWarn.Hierarchie = true

-- Quand un joueur atteint ce nombre de warns, le staff en ligne est prévenu
XWarn.SeuilAlerte = 3

-- Rappelle au joueur son nombre de warns quand il se connecte
XWarn.RappelConnexion = true

-- Boutons de raisons rapides dans le menu (clique = remplit la raison)
XWarn.RaisonsRapides = {
    "FreeKill", "FreePunch", "Refus de scene", "FearRP", "NLR", "HRP",
    "Insultes", "Propblock", "Propkill", "Pub", "Cheat / Abus",
}

XWarn.MaxAffiches = 150  -- nombre max de joueurs dans la liste du menu

-- ============================================================
--  PARTIE SERVEUR
-- ============================================================
if SERVER then

    AddCSLuaFile()

    util.AddNetworkString("xwarn_open")
    util.AddNetworkString("xwarn_req")
    util.AddNetworkString("xwarn_rep")
    util.AddNetworkString("xwarn_alerte")

    -- ---------- Grades ----------
    local acces = {}   -- grade -> rang dans la hiérarchie
    for i, g in ipairs(XWarn.Grades) do acces[string.lower(g)] = i end

    local suppr = {}
    for _, g in ipairs(XWarn.GradesSuppression) do suppr[string.lower(g)] = true end

    function XWarn.EstStaff(ply)
        return IsValid(ply) and ply:IsPlayer() and acces[string.lower(ply:GetUserGroup())] ~= nil
    end

    -- ---------- Stockage ----------
    -- data.joueurs[steamid] = { n = pseudo, rp = nom rp, g = grade, v = dernière connexion }
    -- data.warns[steamid]   = { { i = id, r = raison, p = nom staff, ps = steamid staff, t = date }, ... }
    local data = { joueurs = {}, warns = {}, prochainId = 1 }
    local FICHIER = "xwarn/warns.json"

    file.CreateDir("xwarn")

    if file.Exists(FICHIER, "DATA") then
        local d = util.JSONToTable(file.Read(FICHIER, "DATA") or "")
        if istable(d) then
            data.joueurs = d.joueurs or {}
            data.warns = d.warns or {}
            data.prochainId = d.prochainId or 1
        end
    end

    local sale = false
    local function Sauver()
        sale = false
        file.Write(FICHIER, util.TableToJSON(data))
    end

    timer.Create("xwarn_sauvegarde", 60, 0, function() if sale then Sauver() end end)
    hook.Add("ShutDown", "xwarn_sauvegarde", function() Sauver() end)

    -- ---------- Outils ----------
    -- Accepte "STEAM_0:1:234" ou un SteamID64 et renvoie toujours "STEAM_0:x:y"
    local function NormaliserId(txt)
        txt = string.upper(string.Trim(txt or ""))
        if string.match(txt, "^STEAM_%d:%d:%d+$") then
            return "STEAM_0" .. string.sub(txt, 8)
        end
        if string.match(txt, "^%d+$") and #txt == 17 then
            local s = util.SteamIDFrom64(txt)
            if s and s ~= "STEAM_0:0:0" then return s end
        end
        return nil
    end

    local function NomJoueur(ply)
        if ply.getDarkRPVar then
            local rp = ply:getDarkRPVar("rpname")
            if rp and rp ~= "" then return rp end
        end
        return ply:Nick()
    end

    local function NomRP(ply)
        if ply.getDarkRPVar then
            local rp = ply:getDarkRPVar("rpname")
            if rp and rp ~= "" then return rp end
        end
        return nil
    end

    -- Garde en mémoire le nom / grade / dernière connexion (pour le hors ligne)
    local function MajJoueur(ply)
        if not IsValid(ply) or ply:IsBot() then return end
        local sid = ply:SteamID()
        local j = data.joueurs[sid] or {}
        j.n = ply:Nick()
        j.rp = NomRP(ply) or j.rp
        j.g = ply:GetUserGroup()
        j.v = os.time()
        data.joueurs[sid] = j
        sale = true
    end

    local function NomAffiche(sid)
        local p = player.GetBySteamID(sid)
        if IsValid(p) then return NomJoueur(p) end
        local j = data.joueurs[sid]
        if j then return j.rp or j.n or sid end
        return sid
    end

    local function ChatStaff(texte)
        for _, p in ipairs(player.GetHumans()) do
            if XWarn.EstStaff(p) then p:ChatPrint(texte) end
        end
    end

    -- Envoi d'une réponse compressée au client
    local function Envoyer(ply, type, tbl)
        local comp = util.Compress(util.TableToJSON(tbl))
        net.Start("xwarn_rep")
        net.WriteString(type)
        net.WriteUInt(#comp, 32)
        net.WriteData(comp, #comp)
        net.Send(ply)
    end

    local function Msg(ply, ok, texte, eff)
        Envoyer(ply, "msg", { ok = ok, t = texte, eff = eff })
    end

    -- Lien avec le système XLogs (si tu l'as installé)
    local function Journal(ply, texte)
        if XLogs and XLogs.Ajouter then XLogs.Ajouter("admin", ply, texte) end
    end

    -- ---------- Construction des réponses ----------
    local function ConstruireCasier(sid, staff)
        local j = data.joueurs[sid]
        local w = data.warns[sid] or {}
        local ply = player.GetBySteamID(sid)
        local enLigne = IsValid(ply)

        local liste = {}
        for i = #w, 1, -1 do
            liste[#liste + 1] = w[i]
            if #liste >= 100 then break end
        end

        local c = {
            s = sid,
            o = enLigne,
            total = #w,
            w = liste,
            sup = IsValid(staff) and suppr[string.lower(staff:GetUserGroup())] == true,
        }

        if enLigne then
            c.n = ply:Nick()
            c.rp = NomRP(ply)
            c.g = ply:GetUserGroup()
        elseif j then
            c.n = j.n
            c.rp = j.rp
            c.g = j.g
            c.v = j.v
        else
            c.n = "Joueur inconnu"
            c.inconnu = true
        end

        return c
    end

    local function ConstruireListe(mode, recherche)
        recherche = string.lower(string.Trim(recherche or ""))
        local idRech = NormaliserId(recherche)
        local sortie = {}
        local vus = {}

        local function Correspond(sid, n, rp)
            if recherche == "" then return true end
            if idRech and sid == idRech then return true end
            if string.find(string.lower(sid), recherche, 1, true) then return true end
            if n and string.find(string.lower(n), recherche, 1, true) then return true end
            if rp and string.find(string.lower(rp), recherche, 1, true) then return true end
            return false
        end

        -- joueurs en ligne
        for _, p in ipairs(player.GetHumans()) do
            local sid = p:SteamID()
            vus[sid] = true
            local rp = NomRP(p)
            if Correspond(sid, p:Nick(), rp) then
                sortie[#sortie + 1] = {
                    s = sid, n = p:Nick(), rp = rp, o = true,
                    w = #(data.warns[sid] or {}), g = p:GetUserGroup(),
                }
            end
        end

        -- joueurs hors ligne (onglet "Tous")
        if mode ~= "ligne" then
            for sid, j in pairs(data.joueurs) do
                if not vus[sid] and Correspond(sid, j.n, j.rp) then
                    sortie[#sortie + 1] = {
                        s = sid, n = j.n, rp = j.rp, o = false, v = j.v,
                        w = #(data.warns[sid] or {}), g = j.g,
                    }
                end
                vus[sid] = true
            end

            -- steamid avec des warns mais jamais vu
            for sid, w in pairs(data.warns) do
                if not vus[sid] and #w > 0 and Correspond(sid, nil, nil) then
                    sortie[#sortie + 1] = { s = sid, n = "Joueur inconnu", o = false, w = #w, inconnu = true }
                    vus[sid] = true
                end
            end
        end

        table.sort(sortie, function(a, b)
            if a.o ~= b.o then return a.o end
            if a.o then return string.lower(a.rp or a.n or "") < string.lower(b.rp or b.n or "") end
            return (a.v or 0) > (b.v or 0)
        end)

        while #sortie > XWarn.MaxAffiches do table.remove(sortie) end

        -- SteamID tapé mais jamais vu : on propose de l'utiliser quand même
        if mode ~= "ligne" and idRech and not vus[idRech] then
            table.insert(sortie, 1, {
                s = idRech, n = "SteamID inconnu", o = false,
                w = #(data.warns[idRech] or {}), inconnu = true,
            })
        end

        return sortie
    end

    -- ---------- Connexions ----------
    hook.Add("PlayerInitialSpawn", "xwarn_connexion", function(ply)
        MajJoueur(ply)

        if XWarn.RappelConnexion and not ply:IsBot() then
            timer.Simple(12, function()
                if not IsValid(ply) then return end
                local n = #(data.warns[ply:SteamID()] or {})
                if n > 0 then
                    ply:ChatPrint("[Casier] Rappel : tu as " .. n .. " warn(s). Tape !casier pour les voir.")
                end
            end)
        end
    end)

    hook.Add("PlayerDisconnected", "xwarn_deconnexion", function(ply)
        MajJoueur(ply)
    end)

    -- ---------- Commandes ----------
    local function OuvrirMenu(ply)
        if not XWarn.EstStaff(ply) then
            ply:ChatPrint("[Warn] Tu n'as pas accès à cette commande.")
            return
        end
        net.Start("xwarn_open")
        net.Send(ply)
    end

    concommand.Add("xwarn", function(ply)
        if IsValid(ply) then OuvrirMenu(ply) end
    end)

    local function AfficherCasierPerso(ply)
        local w = data.warns[ply:SteamID()] or {}
        if #w == 0 then
            ply:ChatPrint("[Casier] Ton casier est vierge, aucun warn.")
            return
        end
        ply:ChatPrint("[Casier] Tu as " .. #w .. " warn(s) :")
        for i = #w, math.max(1, #w - 4), -1 do
            ply:ChatPrint("  #" .. w[i].i .. " - " .. os.date("%d/%m/%Y", w[i].t) .. " : " .. w[i].r)
        end
        if #w > 5 then ply:ChatPrint("  ... et " .. (#w - 5) .. " plus ancien(s).") end
    end

    hook.Add("PlayerSay", "xwarn_commandes", function(ply, txt)
        local bas = string.lower(string.Trim(txt))
        if bas == "!warn" or bas == "/warn" then
            OuvrirMenu(ply)
            return ""
        elseif bas == "!casier" or bas == "/casier" then
            AfficherCasierPerso(ply)
            return ""
        end
    end)

    -- ---------- Requêtes du menu ----------
    local ACTIONS_MODIF = { warn = true, suppr = true, vider = true }

    net.Receive("xwarn_req", function(_, ply)
        if not XWarn.EstStaff(ply) then return end

        local action = net.ReadString()
        local a1 = string.sub(net.ReadString(), 1, 300)
        local a2 = string.sub(net.ReadString(), 1, 300)

        -- anti-spam
        if ACTIONS_MODIF[action] then
            if (ply.xwarn_tm or 0) > CurTime() then return end
            ply.xwarn_tm = CurTime() + 0.5
        else
            if (ply.xwarn_t or 0) > CurTime() then return end
            ply.xwarn_t = CurTime() + 0.04
        end

        -- ===== Liste des joueurs =====
        if action == "liste" then
            Envoyer(ply, "liste", { l = ConstruireListe(a1, a2) })

        -- ===== Casier d'un joueur =====
        elseif action == "casier" then
            local sid = NormaliserId(a1)
            if not sid then return end
            Envoyer(ply, "casier", ConstruireCasier(sid, ply))

        -- ===== Ajouter un warn =====
        elseif action == "warn" then
            local sid = NormaliserId(a1)
            if not sid then Msg(ply, false, "SteamID invalide.") return end

            local raison = string.sub(string.Trim(a2), 1, 200)
            if #raison < 3 then
                Msg(ply, false, "La raison est trop courte (3 caractères minimum).")
                return
            end

            local cible = player.GetBySteamID(sid)

            if sid == ply:SteamID() then
                Msg(ply, false, "Tu ne peux pas te warn toi-même.")
                return
            end

            if XWarn.Hierarchie then
                local rangStaff = acces[string.lower(ply:GetUserGroup())]
                local grade = IsValid(cible) and cible:GetUserGroup() or (data.joueurs[sid] and data.joueurs[sid].g)
                local rangCible = grade and acces[string.lower(grade)]
                if rangCible and rangCible >= rangStaff then
                    Msg(ply, false, "Tu ne peux pas warn un grade supérieur ou égal au tien.")
                    return
                end
            end

            data.warns[sid] = data.warns[sid] or {}
            local w = {
                i = data.prochainId,
                r = raison,
                p = NomJoueur(ply),
                ps = ply:SteamID(),
                t = os.time(),
            }
            data.prochainId = data.prochainId + 1
            table.insert(data.warns[sid], w)

            if IsValid(cible) then MajJoueur(cible) end
            Sauver()

            local total = #data.warns[sid]
            local nomCible = NomAffiche(sid)

            -- prévenir le staff
            ChatStaff("[Warn] " .. NomJoueur(ply) .. " a warn " .. nomCible .. " (" .. sid .. ") : " .. raison .. "  [" .. total .. " warn(s)]")
            if total >= XWarn.SeuilAlerte then
                ChatStaff("[Warn] ATTENTION : " .. nomCible .. " a atteint " .. total .. " warns !")
            end

            -- prévenir le joueur s'il est en ligne
            if IsValid(cible) then
                cible:ChatPrint("[Warn] Tu as reçu un avertissement : " .. raison .. "  (total : " .. total .. ")")
                net.Start("xwarn_alerte")
                net.WriteString(raison)
                net.WriteUInt(math.min(total, 65535), 16)
                net.WriteString(NomJoueur(ply))
                net.Send(cible)
            end

            Journal(ply, "a warn " .. nomCible .. " (" .. sid .. ") : " .. raison)

            local c = ConstruireCasier(sid, ply)
            c.maj = true
            Envoyer(ply, "casier", c)
            Msg(ply, true, "Warn ajouté à " .. nomCible .. " (" .. total .. " au total).", true)

        -- ===== Supprimer un warn =====
        elseif action == "suppr" then
            if not suppr[string.lower(ply:GetUserGroup())] then
                Msg(ply, false, "Tu n'as pas le droit de supprimer un warn.")
                return
            end

            local sid = NormaliserId(a1)
            local id = tonumber(a2)
            local w = sid and data.warns[sid]
            if not w or not id then return end

            for i, e in ipairs(w) do
                if e.i == id then
                    table.remove(w, i)
                    if #w == 0 then data.warns[sid] = nil end
                    Sauver()

                    Journal(ply, "a supprimé le warn n°" .. id .. " de " .. NomAffiche(sid) .. " (" .. sid .. ")")

                    local c = ConstruireCasier(sid, ply)
                    c.maj = true
                    Envoyer(ply, "casier", c)
                    Msg(ply, true, "Warn n°" .. id .. " supprimé.")
                    return
                end
            end

        -- ===== Vider un casier =====
        elseif action == "vider" then
            if not suppr[string.lower(ply:GetUserGroup())] then
                Msg(ply, false, "Tu n'as pas le droit de vider un casier.")
                return
            end

            local sid = NormaliserId(a1)
            if not sid or not data.warns[sid] then return end

            local nb = #data.warns[sid]
            data.warns[sid] = nil
            Sauver()

            Journal(ply, "a vidé le casier de " .. NomAffiche(sid) .. " (" .. sid .. ") - " .. nb .. " warn(s) supprimé(s)")

            local c = ConstruireCasier(sid, ply)
            c.maj = true
            Envoyer(ply, "casier", c)
            Msg(ply, true, "Casier vidé (" .. nb .. " warn(s) supprimé(s)).")
        end
    end)

end

-- ============================================================
--  PARTIE CLIENT (le menu)
-- ============================================================
if CLIENT then

    surface.CreateFont("XWarn.Titre",     { font = "Roboto", size = 26, weight = 800 })
    surface.CreateFont("XWarn.Grand",     { font = "Roboto", size = 34, weight = 800 })
    surface.CreateFont("XWarn.Gras",      { font = "Roboto", size = 16, weight = 700 })
    surface.CreateFont("XWarn.Texte",     { font = "Roboto", size = 16, weight = 500 })
    surface.CreateFont("XWarn.Petit",     { font = "Roboto", size = 13, weight = 600 })
    surface.CreateFont("XWarn.PetitGras", { font = "Roboto", size = 13, weight = 800 })

    XWarn.Mode = "ligne"      -- "ligne" ou "tous"
    XWarn.Selection = nil     -- steamid du joueur sélectionné
    XWarn.Casier = nil
    XWarn.UI = {}

    -- Sons
    local SND_CLIC   = "garrysmod/ui_click.wav"
    local SND_SURVOL = "garrysmod/ui_hover.wav"
    local SND_RETOUR = "garrysmod/ui_return.wav"
    local SND_OK     = "buttons/button14.wav"
    local SND_ALERTE = "ambient/alarms/warningbell1.wav"

    local function Son(s) surface.PlaySound(s) end
    local function Survol() Son(SND_SURVOL) end

    -- Palette
    local C_FOND      = Color(17, 19, 25)
    local C_ENTETE    = Color(22, 25, 33)
    local C_PANNEAU   = Color(24, 27, 35)
    local C_CARTE     = Color(29, 32, 42)
    local C_CARTE_HOV = Color(37, 41, 54)
    local C_ACCENT    = Color(99, 102, 241)
    local C_ACCENT_HV = Color(120, 123, 255)
    local C_VERT      = Color(80, 210, 130)
    local C_ORANGE    = Color(250, 165, 60)
    local C_ORANGE_HV = Color(255, 185, 90)
    local C_ROUGE     = Color(235, 80, 90)
    local C_BLANC     = Color(236, 238, 245)
    local C_GRIS      = Color(132, 138, 158)
    local C_GRIS_FONC = Color(88, 94, 112)
    local C_NOM       = Color(130, 180, 255)
    local C_NOM_HOV   = Color(255, 215, 120)
    local C_RAIL      = Color(255, 255, 255, 8)
    local C_GRIP      = Color(255, 255, 255, 45)
    local C_GRIP_HOV  = Color(255, 255, 255, 80)

    -- Outils d'animation / dessin
    local function Anim(p, cle, cible, vitesse)
        p[cle] = Lerp(FrameTime() * (vitesse or 12), p[cle] or 0, cible)
        return p[cle]
    end

    local function Mix(a, b, t)
        return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a or 255, b.a or 255))
    end

    local function AvecAlpha(c, a) return Color(c.r, c.g, c.b, a) end

    -- Couleur selon le nombre de warns
    local function CouleurWarn(n)
        if n >= 3 then return C_ROUGE end
        if n >= 1 then return C_ORANGE end
        return C_VERT
    end

    local function Aff(j)
        if j.inconnu then return j.n or "Joueur inconnu" end
        if j.rp and j.rp ~= "" then return j.rp end
        return j.n or "?"
    end

    local function Initiale(nom)
        if not nom or nom == "" then return "?" end
        local o = utf8.offset(nom, 2)
        return string.upper(o and string.sub(nom, 1, o - 1) or nom)
    end

    local function CouleurNom(nom)
        local somme = 0
        for i = 1, #nom do somme = somme + string.byte(nom, i) * i end
        return HSVToColor(somme % 360, 0.45, 0.78)
    end

    local function Decouper(texte, largeur)
        surface.SetFont("XWarn.Texte")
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

    local function Couper(txt, largeur)
        surface.SetFont("XWarn.Gras")
        if surface.GetTextSize(txt) <= largeur then return txt end
        while #txt > 1 and surface.GetTextSize(txt .. "...") > largeur do
            local o = utf8.offset(txt, -1) or #txt
            txt = string.sub(txt, 1, o - 1)
        end
        return txt .. "..."
    end

    local function StyleScroll(panel)
        local vb = panel:GetVBar()
        vb:SetWide(8)
        vb:SetHideButtons(true)
        vb.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, C_RAIL) end
        vb.btnGrip.Paint = function(s, w, h)
            draw.RoundedBox(4, 0, 0, w, h, s:IsHovered() and C_GRIP_HOV or C_GRIP)
        end
    end

    local function Bouton(parent, texte, x, y, w, h, couleur, survol, fonction)
        local b = vgui.Create("DButton", parent)
        b:SetPos(x, y)
        b:SetSize(w, h)
        b:SetText("")
        b:SetCursor("hand")
        b.OnCursorEntered = Survol
        b.Paint = function(s, bw, bh)
            local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
            draw.RoundedBox(10, 0, 0, bw, bh, Mix(couleur, survol, hv))
            draw.SimpleText(texte, "XWarn.Gras", bw / 2, bh / 2, C_BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function(s)
            Son(SND_CLIC)
            fonction(s)
        end
        return b
    end

    -- ---------- Requêtes vers le serveur ----------
    local function Req(action, a1, a2)
        net.Start("xwarn_req")
        net.WriteString(action)
        net.WriteString(a1 or "")
        net.WriteString(a2 or "")
        net.SendToServer()
    end

    function XWarn.DemanderListe(auto)
        XWarn.ListeAuto = auto and true or false
        Req("liste", XWarn.Mode, IsValid(XWarn.Recherche) and XWarn.Recherche:GetValue() or "")
    end

    function XWarn.DemanderCasier()
        if XWarn.Selection then Req("casier", XWarn.Selection) end
    end

    -- Affiche / cache les éléments selon qu'un joueur est sélectionné
    function XWarn.MajSelection()
        local ui = XWarn.UI
        local a = XWarn.Selection ~= nil
        for _, k in ipairs({ "form", "chipSid", "listeWarns", "entete" }) do
            if IsValid(ui[k]) then ui[k]:SetVisible(a) end
        end
        if IsValid(ui.vide) then ui.vide:SetVisible(not a) end
    end

    function XWarn.Selectionner(sid)
        XWarn.Selection = sid
        XWarn.Casier = nil
        if IsValid(XWarn.UI.listeWarns) then XWarn.UI.listeWarns:Clear() end
        XWarn.MajSelection()
        XWarn.DemanderCasier()
    end

    local function EnvoyerWarn()
        if not XWarn.Selection then return end
        local r = string.Trim(IsValid(XWarn.Raison) and XWarn.Raison:GetValue() or "")
        if #r < 3 then
            Son(SND_RETOUR)
            notification.AddLegacy("Écris une raison (3 caractères minimum).", NOTIFY_ERROR, 3)
            return
        end
        Req("warn", XWarn.Selection, r)
    end

    -- ---------- Liste des joueurs (à gauche) ----------
    function XWarn.RemplirListe(donnees, garder)
        local liste = XWarn.UI.listeJoueurs
        if not IsValid(liste) then return end

        local scroll = garder and liste:GetVBar():GetScroll() or 0
        liste:Clear()

        if #donnees == 0 then
            local vide = liste:Add("DPanel")
            vide:Dock(TOP)
            vide:SetTall(120)
            vide.Paint = function(s, w, h)
                draw.SimpleText("Aucun joueur trouvé", "XWarn.Gras", w / 2, h / 2 - 8, C_GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("Tape un SteamID pour warn hors ligne.", "XWarn.Petit", w / 2, h / 2 + 12, C_GRIS_FONC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            return
        end

        for _, j in ipairs(donnees) do
            local nom = Aff(j)
            local affiche = Couper(nom, 190)
            local initiale = Initiale(nom)
            local couleurAv = CouleurNom(nom)
            local nb = j.w or 0
            local cNb = CouleurWarn(nb)
            local cNbFond = AvecAlpha(cNb, 38)
            local texteNb = tostring(nb)

            local statut, cStatut
            if j.inconnu then
                statut, cStatut = "Jamais vu sur le serveur", C_GRIS_FONC
            elseif j.o then
                statut, cStatut = "En ligne", C_VERT
            else
                statut, cStatut = "Hors ligne  •  vu le " .. os.date("%d/%m/%y", j.v or 0), C_GRIS
            end

            local b = liste:Add("DButton")
            b:Dock(TOP)
            b:DockMargin(0, 0, 8, 5)
            b:SetTall(68)
            b:SetText("")
            b:SetCursor("hand")
            b.OnCursorEntered = Survol
            b.Paint = function(s, w, h)
                local sel = Anim(s, "a", XWarn.Selection == j.s and 1 or 0, 14)
                local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)

                if sel > 0.02 then draw.RoundedBox(12, 0, 0, w, h, AvecAlpha(C_ACCENT, 255 * sel)) end
                local m = 1.5 * sel
                draw.RoundedBox(11, m, m, w - 2 * m, h - 2 * m, Mix(C_CARTE, C_CARTE_HOV, math.max(hv, sel * 0.7)))

                -- avatar (initiale)
                draw.RoundedBox(21, 14, h / 2 - 21, 42, 42, couleurAv)
                draw.SimpleText(initiale, "XWarn.Titre", 35, h / 2, Color(20, 22, 30), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                if not j.inconnu then
                    draw.RoundedBox(7, 42, h / 2 + 8, 14, 14, C_CARTE)
                    draw.RoundedBox(5, 44, h / 2 + 10, 10, 10, j.o and C_VERT or C_GRIS_FONC)
                end

                draw.SimpleText(affiche, "XWarn.Gras", 68, 16, C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(j.s, "XWarn.Petit", 68, 34, C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(statut, "XWarn.Petit", 68, 51, cStatut, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                -- pastille du nombre de warns
                surface.SetFont("XWarn.PetitGras")
                local tw = math.max(24, surface.GetTextSize(texteNb) + 16)
                draw.RoundedBox(11, w - tw - 12, 12, tw, 22, cNbFond)
                draw.SimpleText(texteNb, "XWarn.PetitGras", w - 12 - tw / 2, 23, cNb, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                Son(SND_CLIC)
                XWarn.Selectionner(j.s)
            end
        end

        if scroll > 0 then
            timer.Simple(0, function()
                if IsValid(liste) then liste:GetVBar():SetScroll(scroll) end
            end)
        end
    end

    -- ---------- Casier (à droite) ----------
    function XWarn.RemplirCasier(c)
        local liste = XWarn.UI.listeWarns
        if not IsValid(liste) then return end
        liste:Clear()

        local warns = c.w or {}

        if #warns == 0 then
            local vide = liste:Add("DPanel")
            vide:Dock(TOP)
            vide:SetTall(150)
            vide.Paint = function(s, w, h)
                draw.SimpleText("Casier vierge", "XWarn.Titre", w / 2, h / 2 - 10, C_VERT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("Ce joueur n'a aucun warn.", "XWarn.Texte", w / 2, h / 2 + 18, C_GRIS_FONC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            return
        end

        local largeurTexte = liste:GetWide() - 8 - 8 - 40

        for _, w in ipairs(warns) do
            local lignes = Decouper(w.r or "", largeurTexte)
            local hauteur = 46 + #lignes * 19 + 38
            local titre = "Warn n°" .. tostring(w.i)
            local date = os.date("%d/%m/%Y à %H:%M", w.t or 0)

            surface.SetFont("XWarn.Gras")
            local largeurTitre = surface.GetTextSize(titre)
            surface.SetFont("XWarn.Petit")
            local largeurPar = surface.GetTextSize("Par")

            local row = liste:Add("DPanel")
            row:Dock(TOP)
            row:DockMargin(0, 0, 8, 6)
            row:SetTall(hauteur)
            row.Paint = function(s, rw, rh)
                local hv = Anim(s, "h", (s:IsHovered() or s:IsChildHovered()) and 1 or 0, 12)
                draw.RoundedBox(10, 0, 0, rw, rh, Mix(C_CARTE, C_CARTE_HOV, hv))
                draw.RoundedBox(2, 0, 10, 3, rh - 20, C_ORANGE)

                draw.SimpleText(titre, "XWarn.Gras", 18, 22, C_ORANGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(date, "XWarn.Petit", 18 + largeurTitre + 12, 22, C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                for k, ligne in ipairs(lignes) do
                    draw.SimpleText(ligne, "XWarn.Texte", 18, 46 + (k - 1) * 19 + 9, C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                draw.SimpleText("Par", "XWarn.Petit", 18, rh - 19, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            -- nom du staff : clic = copie son SteamID
            local staff = Couper(w.p or "?", 190)
            surface.SetFont("XWarn.Gras")
            local largeurStaff = surface.GetTextSize(staff) + 20

            local chip = vgui.Create("DButton", row)
            chip:SetPos(18 + largeurPar + 6, hauteur - 31)
            chip:SetSize(largeurStaff, 24)
            chip:SetText("")
            chip:SetCursor("hand")
            chip:SetTooltip("Clique pour copier le SteamID du staff : " .. tostring(w.ps))
            chip.OnCursorEntered = Survol
            chip.Paint = function(s, cw, ch)
                local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
                local copie = (s.copieJusque or 0) > CurTime()
                draw.RoundedBox(8, 0, 0, cw, ch, copie and AvecAlpha(C_VERT, 30) or Color(255, 255, 255, 6 + 14 * hv))
                draw.SimpleText(copie and "Copié !" or staff, "XWarn.Gras", cw / 2, ch / 2, copie and C_VERT or Mix(C_NOM, C_NOM_HOV, hv), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            chip.DoClick = function(s)
                SetClipboardText(tostring(w.ps))
                s.copieJusque = CurTime() + 1.6
                Son(SND_OK)
                notification.AddLegacy("SteamID copié : " .. tostring(w.ps), NOTIFY_GENERIC, 3)
            end

            -- bouton supprimer (avec confirmation)
            if c.sup then
                local del = vgui.Create("DButton", row)
                del:SetSize(104, 28)
                del:SetPos(0, 8)
                del:SetText("")
                del:SetCursor("hand")
                del.OnCursorEntered = Survol
                del.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 104 - 12, 8) end
                del.Paint = function(s, dw, dh)
                    local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
                    local conf = (s.confirme or 0) > CurTime()
                    if conf then
                        draw.RoundedBox(8, 0, 0, dw, dh, C_ROUGE)
                        draw.SimpleText("Confirmer ?", "XWarn.Gras", dw / 2, dh / 2, C_BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    else
                        draw.RoundedBox(8, 0, 0, dw, dh, Color(235, 80, 90, 20 + 40 * hv))
                        draw.SimpleText("Supprimer", "XWarn.Gras", dw / 2, dh / 2, C_ROUGE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                end
                del.DoClick = function(s)
                    if (s.confirme or 0) > CurTime() then
                        Son(SND_CLIC)
                        Req("suppr", XWarn.Selection, tostring(w.i))
                    else
                        s.confirme = CurTime() + 3
                        Son(SND_CLIC)
                    end
                end
            end
        end
    end

    -- ---------- Alerte affichée au joueur qui reçoit un warn ----------
    net.Receive("xwarn_alerte", function()
        local raison = net.ReadString()
        local total = net.ReadUInt(16)
        local staff = net.ReadString()

        XWarn.Alerte = {
            debut = CurTime(),
            raison = raison,
            total = total,
            staff = staff,
            lignes = Decouper(raison, 500),
        }
        Son(SND_ALERTE)
    end)

    hook.Add("HUDPaint", "xwarn_alerte", function()
        local a = XWarn.Alerte
        if not a then return end

        local duree = 10
        local t = CurTime() - a.debut
        if t > duree then XWarn.Alerte = nil return end

        local f = math.Clamp(math.min(t / 0.4, (duree - t) / 0.8, 1), 0, 1)
        local al = 255 * f

        local w = 560
        local h = 120 + #a.lignes * 19
        local x = ScrW() / 2 - w / 2
        local y = 50 - (1 - f) * 30

        draw.RoundedBox(14, x, y, w, h, Color(22, 25, 33, 245 * f))
        draw.RoundedBoxEx(14, x, y, w, 8, Color(235, 80, 90, al), true, true, false, false)
        draw.SimpleText("AVERTISSEMENT", "XWarn.Titre", x + w / 2, y + 36, Color(235, 80, 90, al), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Tu as reçu un warn  •  total : " .. a.total, "XWarn.Petit", x + w / 2, y + 58, Color(132, 138, 158, al), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        for k, ligne in ipairs(a.lignes) do
            draw.SimpleText(ligne, "XWarn.Texte", x + w / 2, y + 84 + (k - 1) * 19, Color(236, 238, 245, al), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        draw.SimpleText("Donné par " .. a.staff, "XWarn.Petit", x + w / 2, y + h - 18, Color(132, 138, 158, al), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)

    -- ---------- Fermeture ----------
    function XWarn.Fermer()
        local f = XWarn.Fenetre
        if not IsValid(f) or f.fermeture then return end
        f.fermeture = true
        Son(SND_RETOUR)
        f:AlphaTo(0, 0.12, 0, function(_, pnl)
            if IsValid(pnl) then pnl:Remove() end
        end)
    end

    -- ---------- Construction de la fenêtre ----------
    function XWarn.Ouvrir()
        if IsValid(XWarn.Fenetre) then XWarn.Fenetre:Remove() end

        XWarn.Mode = "ligne"
        XWarn.Selection = nil
        XWarn.Casier = nil
        XWarn.UI = {}
        local ui = XWarn.UI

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
        XWarn.Fenetre = f
        Son(SND_CLIC)

        f.Paint = function(s, w, h)
            Derma_DrawBackgroundBlur(s, debut)
            draw.RoundedBox(16, 0, 0, w, h, C_FOND)
            draw.RoundedBoxEx(16, 0, 0, w, 64, C_ENTETE, true, true, false, false)
            draw.RoundedBox(3, 20, 18, 5, 28, C_ORANGE)
            draw.SimpleText("Casiers de warns", "XWarn.Titre", 38, 25, C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Gestion des avertissements  •  " .. GetHostName(), "XWarn.Petit", 39, 46, C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        f.Think = function(s)
            if input.IsKeyDown(KEY_ESCAPE) and not s.fermeture then
                gui.HideGameUI()
                XWarn.Fermer()
            end
            -- rafraîchit la liste toutes les 8 secondes
            if not s.fermeture and CurTime() > (s.prochaineListe or 0) then
                s.prochaineListe = CurTime() + 8
                XWarn.DemanderListe(true)
            end
        end

        -- Bouton fermer
        local x = vgui.Create("DButton", f)
        x:SetPos(W - 16 - 34, 15)
        x:SetSize(34, 34)
        x:SetText("")
        x:SetCursor("hand")
        x.OnCursorEntered = Survol
        x.Paint = function(s, w, h)
            local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
            draw.RoundedBox(17, 0, 0, w, h, Mix(Color(255, 255, 255, 10), C_ROUGE, hv))
            draw.SimpleText("X", "XWarn.Gras", w / 2, h / 2, C_BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        x.DoClick = function() XWarn.Fermer() end

        -- ================= GAUCHE : liste des joueurs =================
        local largeurGauche = 340

        local function Onglet(texte, mode, px, pw)
            local b = vgui.Create("DButton", f)
            b:SetPos(px, 80)
            b:SetSize(pw, 38)
            b:SetText("")
            b:SetCursor("hand")
            b.OnCursorEntered = Survol
            b.Paint = function(s, w, h)
                local a = Anim(s, "a", XWarn.Mode == mode and 1 or 0, 14)
                local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
                draw.RoundedBox(10, 0, 0, w, h, Mix(Mix(C_CARTE, C_CARTE_HOV, hv), C_ACCENT, a))
                draw.SimpleText(texte, "XWarn.Gras", w / 2, h / 2, Mix(C_GRIS, C_BLANC, math.max(a, hv)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                if XWarn.Mode == mode then return end
                Son(SND_CLIC)
                XWarn.Mode = mode
                XWarn.DemanderListe()
            end
        end

        Onglet("En ligne", "ligne", 16, 166)
        Onglet("Tous les joueurs", "tous", 16 + 166 + 8, 166)

        -- Recherche
        local conteneur = vgui.Create("DPanel", f)
        conteneur:SetPos(16, 126)
        conteneur:SetSize(largeurGauche, 40)

        local rech = vgui.Create("DTextEntry", conteneur)
        rech:Dock(FILL)
        rech:DockMargin(14, 4, 14, 4)
        rech:SetFont("XWarn.Texte")
        rech:SetPaintBackground(false)
        rech:SetUpdateOnType(true)
        rech.Paint = function(s, w, h)
            if s:GetValue() == "" and not s:HasFocus() then
                draw.SimpleText("Nom, pseudo ou SteamID...", "XWarn.Texte", 3, h / 2, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            s:DrawTextEntryText(C_BLANC, C_ACCENT, C_BLANC)
        end
        rech.OnChange = function(s)
            -- si on tape un SteamID, on passe automatiquement sur "Tous les joueurs"
            local v = string.upper(string.Trim(s:GetValue()))
            if XWarn.Mode == "ligne" and (string.sub(v, 1, 6) == "STEAM_" or (#v >= 15 and string.match(v, "^%d+$"))) then
                XWarn.Mode = "tous"
            end
            timer.Create("xwarn_recherche", 0.3, 1, function()
                if IsValid(XWarn.Fenetre) then XWarn.DemanderListe() end
            end)
        end
        rech.OnEnter = function() XWarn.DemanderListe() end
        XWarn.Recherche = rech

        conteneur.Paint = function(s, w, h)
            if rech:HasFocus() then
                draw.RoundedBox(10, 0, 0, w, h, C_ACCENT)
                draw.RoundedBox(9, 1, 1, w - 2, h - 2, C_CARTE)
            else
                draw.RoundedBox(10, 0, 0, w, h, C_CARTE)
            end
        end

        -- Liste
        local listeJoueurs = vgui.Create("DScrollPanel", f)
        listeJoueurs:SetPos(16, 176)
        listeJoueurs:SetSize(largeurGauche, H - 176 - 16)
        StyleScroll(listeJoueurs)
        ui.listeJoueurs = listeJoueurs

        -- ================= DROITE : casier =================
        local xD = 16 + largeurGauche + 16
        local wD = W - xD - 16

        -- Carte d'infos du joueur
        local info = vgui.Create("DPanel", f)
        info:SetPos(xD, 80)
        info:SetSize(wD, 116)
        info.Paint = function(s, w, h)
            draw.RoundedBox(14, 0, 0, w, h, C_PANNEAU)
            local c = XWarn.Casier

            if not XWarn.Selection then
                draw.SimpleText("Aucun joueur sélectionné", "XWarn.Titre", w / 2, h / 2 - 10, C_GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("Choisis un joueur à gauche, ou tape un SteamID pour warn quelqu'un hors ligne.", "XWarn.Texte", w / 2, h / 2 + 20, C_GRIS_FONC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return
            end

            if not c then
                draw.SimpleText("Chargement...", "XWarn.Titre", w / 2, h / 2, C_GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return
            end

            local nom = Aff(c)
            draw.RoundedBox(28, 20, h / 2 - 28, 56, 56, CouleurNom(nom))
            draw.SimpleText(Initiale(nom), "XWarn.Grand", 48, h / 2, Color(20, 22, 30), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            draw.SimpleText(nom, "XWarn.Titre", 92, 30, C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if c.rp and c.rp ~= "" and c.n and c.rp ~= c.n then
                surface.SetFont("XWarn.Titre")
                local nw = surface.GetTextSize(nom)
                draw.SimpleText("Pseudo Steam : " .. c.n, "XWarn.Petit", 92 + nw + 12, 34, C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            -- statut
            local y = 94
            if c.inconnu then
                draw.SimpleText("Jamais vu sur le serveur  •  le casier sera créé au premier warn", "XWarn.Petit", 92, y, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            elseif c.o then
                draw.RoundedBox(5, 92, y - 5, 10, 10, C_VERT)
                draw.SimpleText("En ligne" .. (c.g and ("  •  " .. c.g) or ""), "XWarn.Petit", 110, y, C_VERT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw.RoundedBox(5, 92, y - 5, 10, 10, C_GRIS_FONC)
                draw.SimpleText("Hors ligne  •  vu le " .. os.date("%d/%m/%Y à %H:%M", c.v or 0) .. (c.g and ("  •  " .. c.g) or ""), "XWarn.Petit", 110, y, C_GRIS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            -- gros compteur de warns
            local total = c.total or 0
            local col = CouleurWarn(total)
            draw.RoundedBox(12, w - 144, h / 2 - 38, 128, 76, AvecAlpha(col, 28))
            draw.SimpleText(tostring(total), "XWarn.Grand", w - 80, h / 2 - 8, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(total > 1 and "warns" or "warn", "XWarn.PetitGras", w - 80, h / 2 + 22, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        ui.info = info

        -- Bouton SteamID (clic = copier)
        local chipSid = vgui.Create("DButton", info)
        chipSid:SetPos(90, 46)
        chipSid:SetSize(210, 28)
        chipSid:SetText("")
        chipSid:SetCursor("hand")
        chipSid:SetTooltip("Clique pour copier le SteamID")
        chipSid.OnCursorEntered = Survol
        chipSid.Paint = function(s, w, h)
            local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
            local copie = (s.copieJusque or 0) > CurTime()
            draw.RoundedBox(8, 0, 0, w, h, copie and AvecAlpha(C_VERT, 30) or Color(255, 255, 255, 6 + 14 * hv))
            draw.SimpleText(copie and "SteamID copié !" or tostring(XWarn.Selection), "XWarn.Gras", 12, h / 2, copie and C_VERT or Mix(C_NOM, C_NOM_HOV, hv), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        chipSid.DoClick = function(s)
            if not XWarn.Selection then return end
            SetClipboardText(XWarn.Selection)
            s.copieJusque = CurTime() + 1.6
            Son(SND_OK)
            notification.AddLegacy("SteamID copié : " .. XWarn.Selection, NOTIFY_GENERIC, 3)
        end
        ui.chipSid = chipSid

        -- ---------- Formulaire "Nouveau warn" ----------
        local yForm = 80 + 116 + 10

        -- calcul de la disposition des raisons rapides
        surface.SetFont("XWarn.Petit")
        local chipsPos = {}
        local cx, cy = 16, 0
        local largeurMax = wD - 32
        for _, r in ipairs(XWarn.RaisonsRapides) do
            local cw = surface.GetTextSize(r) + 24
            if cx + cw > 16 + largeurMax then
                cx = 16
                cy = cy + 32
            end
            chipsPos[#chipsPos + 1] = { texte = r, x = cx, y = cy, w = cw }
            cx = cx + cw + 8
        end
        local rangees = (#chipsPos > 0) and (cy / 32 + 1) or 0
        local hForm = 84 + rangees * 32 + 10

        local form = vgui.Create("DPanel", f)
        form:SetPos(xD, yForm)
        form:SetSize(wD, hForm)
        form.Paint = function(s, w, h)
            draw.RoundedBox(14, 0, 0, w, h, C_PANNEAU)
            draw.SimpleText("NOUVEAU WARN", "XWarn.PetitGras", 18, 18, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        ui.form = form

        local boiteRaison = vgui.Create("DPanel", form)
        boiteRaison:SetPos(16, 34)
        boiteRaison:SetSize(wD - 32 - 8 - 140, 42)

        local raison = vgui.Create("DTextEntry", boiteRaison)
        raison:Dock(FILL)
        raison:DockMargin(14, 5, 14, 5)
        raison:SetFont("XWarn.Texte")
        raison:SetPaintBackground(false)
        raison:SetMaximumCharCount(200)
        raison.Paint = function(s, w, h)
            if s:GetValue() == "" and not s:HasFocus() then
                draw.SimpleText("Raison du warn (ou clique sur une raison rapide)...", "XWarn.Texte", 3, h / 2, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            s:DrawTextEntryText(C_BLANC, C_ORANGE, C_BLANC)
        end
        raison.OnEnter = function() EnvoyerWarn() end
        XWarn.Raison = raison

        boiteRaison.Paint = function(s, w, h)
            if raison:HasFocus() then
                draw.RoundedBox(10, 0, 0, w, h, C_ORANGE)
                draw.RoundedBox(9, 1, 1, w - 2, h - 2, C_CARTE)
            else
                draw.RoundedBox(10, 0, 0, w, h, C_CARTE)
            end
        end

        Bouton(form, "Avertir", wD - 16 - 140, 34, 140, 42, C_ORANGE, C_ORANGE_HV, EnvoyerWarn)

        -- boutons de raisons rapides
        for _, p in ipairs(chipsPos) do
            local b = vgui.Create("DButton", form)
            b:SetPos(p.x, 84 + p.y)
            b:SetSize(p.w, 26)
            b:SetText("")
            b:SetCursor("hand")
            b.OnCursorEntered = Survol
            b.Paint = function(s, w, h)
                local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
                draw.RoundedBox(13, 0, 0, w, h, Mix(Color(255, 255, 255, 10), AvecAlpha(C_ORANGE, 60), hv))
                draw.SimpleText(p.texte, "XWarn.Petit", w / 2, h / 2, Mix(C_GRIS, C_ORANGE_HV, hv), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                Son(SND_CLIC)
                raison:SetValue(p.texte)
                raison:RequestFocus()
                raison:SetCaretPos(#p.texte)
            end
        end

        -- ---------- En-tête du casier ----------
        local yEntete = yForm + hForm + 10

        local entete = vgui.Create("DPanel", f)
        entete:SetPos(xD, yEntete)
        entete:SetSize(wD, 30)
        entete.Paint = function(s, w, h)
            local c = XWarn.Casier
            local total = c and c.total or 0
            draw.SimpleText("CASIER JUDICIAIRE", "XWarn.PetitGras", 4, h / 2, C_GRIS_FONC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if c then
                local txt = total .. (total > 1 and " warns" or " warn")
                if total > 100 then txt = txt .. "  (100 derniers affichés)" end
                draw.SimpleText(txt, "XWarn.PetitGras", 140, h / 2, CouleurWarn(total), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        ui.entete = entete

        -- bouton "Vider le casier" (avec confirmation)
        local vider = vgui.Create("DButton", entete)
        vider:SetSize(140, 26)
        vider:SetText("")
        vider:SetCursor("hand")
        vider.OnCursorEntered = Survol
        vider.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 140 - 8, 2) end
        vider.Think = function(s)
            local c = XWarn.Casier
            s:SetVisible(c ~= nil and c.sup == true and (c.total or 0) > 0)
        end
        vider.Paint = function(s, w, h)
            local hv = Anim(s, "h", s:IsHovered() and 1 or 0, 14)
            local conf = (s.confirme or 0) > CurTime()
            if conf then
                draw.RoundedBox(8, 0, 0, w, h, C_ROUGE)
                draw.SimpleText("Confirmer ?", "XWarn.Gras", w / 2, h / 2, C_BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                draw.RoundedBox(8, 0, 0, w, h, Color(235, 80, 90, 20 + 40 * hv))
                draw.SimpleText("Vider le casier", "XWarn.Gras", w / 2, h / 2, C_ROUGE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        vider.DoClick = function(s)
            if (s.confirme or 0) > CurTime() then
                Son(SND_CLIC)
                Req("vider", XWarn.Selection)
            else
                s.confirme = CurTime() + 3
                Son(SND_CLIC)
            end
        end

        -- ---------- Liste des warns ----------
        local yListe = yEntete + 34

        local listeWarns = vgui.Create("DScrollPanel", f)
        listeWarns:SetPos(xD, yListe)
        listeWarns:SetSize(wD, H - yListe - 16)
        StyleScroll(listeWarns)
        ui.listeWarns = listeWarns

        -- Message quand rien n'est sélectionné
        local vide = vgui.Create("DPanel", f)
        vide:SetPos(xD, yForm)
        vide:SetSize(wD, H - yForm - 16)
        vide.Paint = function(s, w, h)
            draw.SimpleText("Le casier du joueur s'affichera ici", "XWarn.Gras", w / 2, h / 2 - 8, C_GRIS_FONC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Tu pourras voir, ajouter et supprimer ses warns.", "XWarn.Petit", w / 2, h / 2 + 14, C_GRIS_FONC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        ui.vide = vide

        XWarn.MajSelection()
    end

    -- ---------- Réception des réponses du serveur ----------
    net.Receive("xwarn_open", function()
        XWarn.Ouvrir()
        XWarn.DemanderListe()
    end)

    net.Receive("xwarn_rep", function()
        local type = net.ReadString()
        local taille = net.ReadUInt(32)
        local data = net.ReadData(taille)
        local tbl = util.JSONToTable(util.Decompress(data) or "") or {}

        if not IsValid(XWarn.Fenetre) then return end

        if type == "liste" then
            XWarn.RemplirListe(tbl.l or {}, XWarn.ListeAuto)
            XWarn.ListeAuto = false

        elseif type == "casier" then
            if tbl.s ~= XWarn.Selection then return end
            XWarn.Casier = tbl
            XWarn.RemplirCasier(tbl)
            if tbl.maj then XWarn.DemanderListe(true) end

        elseif type == "msg" then
            if tbl.ok then
                Son(SND_OK)
                notification.AddLegacy(tostring(tbl.t), NOTIFY_GENERIC, 4)
                if tbl.eff and IsValid(XWarn.Raison) then XWarn.Raison:SetValue("") end
            else
                Son(SND_RETOUR)
                notification.AddLegacy(tostring(tbl.t), NOTIFY_ERROR, 5)
            end
        end
    end)

end
