-- oink.industries
-- lua source: addons/pulse_staff/lua/pulse_staff/cl_menu.lua
if SERVER then return end

local cfg = PulseStaff.Config
local UI = PulseStaff.UI
local accent = cfg.Accent
local S = UI.S

PulseStaff.ClientReports = PulseStaff.ClientReports or {}

local GREEN  = Color(52, 199, 120)
local ORANGE = Color(255, 159, 67)
local RED    = Color(235, 77, 90)
local GRAY   = Color(110, 110, 130)

-- ------------------------------------------------------------
--  Helpers
-- ------------------------------------------------------------
local function FormatTime(sec)
    sec = math.ceil(math.max(sec, 0))
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

local function FormatSince(sec)
    sec = math.max(sec, 0)
    if sec < 60 then return "moins d'1 min" end
    local m = math.floor(sec / 60)
    if m < 60 then return m .. " min" end
    return string.format("%d h %02d", math.floor(m / 60), m % 60)
end

local function FormatMoney(n)
    if n == nil then return "?" end
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    return string.Comma(math.floor(n)) .. " $"
end

local function Act(act, arg)
    net.Start("PulseStaff_Action")
    net.WriteString(act)
    net.WriteInt(arg or 0, 32)
    net.SendToServer()
end

local function FindReport(id)
    for _, r in ipairs(PulseStaff.ClientReports) do
        if r.id == id then return r end
    end
end

local function MenuUnlocked()
    return (not cfg.MenuNeedsStaffMode) or LocalPlayer():GetNWBool("PulseStaffOn")
end

local function Job(pl) return PulseStaff.Job(pl) end

-- Étoile pleine
local function DrawStar(cx, cy, r, col)
    local pts = {}
    for i = 0, 9 do
        local a = math.rad(-90 + i * 36)
        local rad = (i % 2 == 0) and r or r * 0.45
        pts[i + 1] = { x = cx + math.cos(a) * rad, y = cy + math.sin(a) * rad }
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 1, 10 do
        surface.DrawPoly({ { x = cx, y = cy }, pts[i], pts[i % 10 + 1] })
    end
end

-- Saisie texte (le menu se met en pause tant que la fenêtre de saisie est ouverte)
local function AskMessage(uid)
    Derma_StringRequest("Message au joueur", "Que voulez-vous lui dire ?", "", function(txt)
        txt = string.Trim(txt or "")
        if txt == "" then return end
        net.Start("PulseStaff_Msg")
        net.WriteInt(uid, 32)
        net.WriteString(txt)
        net.SendToServer()
    end, nil, "Envoyer", "Annuler")
end

local function AddTargetItems(items, uid)
    local function add(t) items[#items + 1] = t end
    add({ key = "tpto",   label = "Se TP au joueur",             desc = "Vous téléporte à côté du joueur.",
          onSelect = function() Act("tpto", uid) end })
    add({ key = "tpcar",  label = "Se TP à son véhicule",        desc = "Vous téléporte à son véhicule sorti (ou celui où il est assis).",
          onSelect = function() Act("tpcar", uid) end })
    add({ key = "bring",  label = "TP le joueur vers moi",       desc = "Ramène le joueur à vous. Sa position est mémorisée pour pouvoir le renvoyer.",
          onSelect = function() Act("bring", uid) end })
    add({ key = "back",   label = "Renvoyer à sa dernière pos.", desc = "Remet le joueur là où il était avant le dernier TP vers vous.",
          onSelect = function() Act("back", uid) end })
    add({ key = "revive", label = "Revive", dot = GREEN,         desc = "Réanime le joueur à l'endroit où il est mort.",
          onSelect = function() Act("revive", uid) end })
    add({ key = "heal",   label = "Heal (vie à " .. cfg.HealAmount .. ")", dot = GREEN,
          desc = "Remet uniquement la vie à " .. cfg.HealAmount .. " (comme !sethp).",
          onSelect = function() Act("heal", uid) end })
    add({ key = "msg",    label = "Envoyer un message",          desc = "Envoie un message staff visible dans le chat du joueur.",
          onSelect = function() AskMessage(uid) end })
end

-- ------------------------------------------------------------
--  Pages
-- ------------------------------------------------------------
UI.Page("home", {
    subtitle = function()
        local ply = LocalPlayer()
        if not ply:GetNWBool("PulseStaffOn") then return "Mode joueur" end
        local since = ply:GetNWFloat("PulseStaffSince", 0)
        local s = "Mode admin actif"
        if since > 0 then s = s .. "  •  depuis " .. FormatSince(CurTime() - since) end
        return s
    end,
    build = function()
        local ply = LocalPlayer()
        local on = ply:GetNWBool("PulseStaffOn")
        local left = ply:GetNWFloat("PulseStaffUnlock", 0) - CurTime()
        local items = {}

        local desc
        if not on then
            desc = "Active le mode admin : cloak automatique et noms des joueurs visibles partout. Durée minimale une fois activé : "
                .. FormatTime(cfg.MinStaffTime) .. "."
        elseif left > 0 then
            desc = "Vous devez rester encore " .. FormatTime(left) .. " en mode admin avant de pouvoir le quitter."
        else
            desc = "Décochez pour quitter le mode admin (retour en joueur)."
        end
        items[#items + 1] = {
            key = "toggle", type = "check", label = "Mode admin", value = on, desc = desc,
            right = (on and left > 0) and FormatTime(left) or nil, rcolor = ORANGE,
            onSelect = function() Act("toggle") end,
        }

        if not MenuUnlocked() then
            items[#items + 1] = { type = "sep", label = "Activez le mode admin pour les outils" }
            return items
        end

        local nrep = #PulseStaff.ClientReports
        local nstaff = 0
        for _, pl in ipairs(player.GetAll()) do if pl:GetNWBool("PulseStaffOn") then nstaff = nstaff + 1 end end

        items[#items + 1] = { type = "sep", label = "Outils" }
        items[#items + 1] = {
            key = "reports", label = "Reports", sub = "reports", dot = nrep > 0 and ORANGE or nil,
            right = tostring(nrep), rcolor = nrep > 0 and ORANGE or nil,
            desc = "Liste des reports en attente et pris en charge.",
        }
        items[#items + 1] = {
            key = "players", label = "Joueurs en ligne", sub = "players", right = tostring(#player.GetAll() - 1),
            desc = "Voir un joueur : infos, TP, bring, revive, heal, message.",
        }
        items[#items + 1] = {
            key = "staff", label = "Staff en service", sub = "staff", right = tostring(nstaff),
            desc = "Qui est en mode admin et qui est connecté hors service.",
        }
        items[#items + 1] = {
            key = "stats", label = "Statistiques staff", sub = "stats",
            desc = "Reports traités (semaine / mois / total) et notes des joueurs.",
        }
        return items
    end,
})

-- ---- Reports ------------------------------------------------
UI.Page("reports", {
    subtitle = "Reports",
    desc = "Sélectionnez un report pour le voir ou le prendre en charge.",
    build = function()
        if not MenuUnlocked() then return {}, "back" end
        local me = LocalPlayer():UserID()
        local reps = {}
        for _, r in ipairs(PulseStaff.ClientReports) do reps[#reps + 1] = r end
        table.sort(reps, function(a, b)
            local ca, cb = a.cname ~= nil, b.cname ~= nil
            if ca ~= cb then return not ca end
            return a.id < b.id
        end)

        local items = {}
        for _, r in ipairs(reps) do
            local claimed = r.cname ~= nil
            local mine = r.cuid == me
            items[#items + 1] = {
                key = "r" .. r.id, label = "#" .. r.id .. "  " .. r.rname, sub = "report", subdata = r.id,
                dot = claimed and GREEN or ORANGE,
                right = claimed and (mine and "VOUS" or "PRIS") or "EN ATTENTE",
                rcolor = claimed and GREEN or ORANGE,
                desc = "Report #" .. r.id .. " de " .. r.rname .. " (" .. (r.rjob or "?") .. ")"
                    .. (claimed and ("\nPris en charge par " .. r.cname .. (mine and " (vous)" or "")) or "")
                    .. "\n" .. r.reason,
            }
        end
        if #items == 0 then items[1] = { type = "sep", label = "Aucun report en attente" } end
        return items
    end,
})

UI.Page("report", {
    subtitle = function(id) return "Report #" .. tostring(id) end,
    build = function(f)
        local r = FindReport(f.data)
        if not r or not MenuUnlocked() then return {}, "back" end
        local claimed = r.cname ~= nil
        local mine = r.cuid == LocalPlayer():UserID()
        local isOwn = r.ruid == LocalPlayer():UserID()
        local online = IsValid(Player(r.ruid))
        local items = {}

        items[#items + 1] = {
            key = "reason", label = "Raison du report", right = r.rname,
            desc = "Report #" .. r.id .. " de " .. r.rname .. " (" .. (r.rjob or "?") .. ")" .. (online and "" or " — DÉCONNECTÉ")
                .. (claimed and ("\nPris en charge par " .. r.cname .. (mine and " (vous)" or "")) or "")
                .. "\n" .. r.reason,
        }

        if not online then
            items[#items + 1] = { type = "sep", label = "Joueur déconnecté", tint = RED }
        else
            items[#items + 1] = { key = "info", label = "Infos du joueur", sub = "info", subdata = r.ruid,
                desc = "Métier, argent liquide, banque et vie du joueur." }
        end

        if not claimed then
            if isOwn then
                items[#items + 1] = { type = "sep", label = "Vous ne pouvez pas prendre votre report" }
            else
                items[#items + 1] = {
                    key = "claim", label = "Prendre en charge", dot = GREEN,
                    desc = "Vous prenez ce report : cloak activé et TP auprès du joueur.",
                    onSelect = function() Act("claim", r.id) end,
                }
            end
        elseif mine then
            if online then AddTargetItems(items, r.ruid) end
            items[#items + 1] = {
                key = "close", label = "Clôturer le report", tint = RED, dot = RED,
                desc = "Ferme le report. Le joueur pourra noter votre prise en charge.",
                onSelect = function() Act("close", r.id) UI.Back(true) end,
            }
        else
            items[#items + 1] = { key = "other", label = "Géré par", right = r.cname, rcolor = GREEN,
                desc = "Ce report est géré par " .. r.cname .. "." }
        end
        return items
    end,
})

-- ---- Joueurs ------------------------------------------------
UI.Page("players", {
    subtitle = "Joueurs en ligne",
    desc = "Sélectionnez un joueur.",
    build = function()
        if not MenuUnlocked() then return {}, "back" end
        local nearby = UI.State.nearby == true
        local items = {}

        items[1] = {
            key = "filter", type = "list", label = "Filtre", values = { "Tous", "Proches" }, index = nearby and 2 or 1,
            desc = "Proches = joueurs dans un rayon d'environ " .. math.floor(cfg.NearbyRadius / 52.49) .. " m.",
            onChange = function(i) UI.State.nearby = (i == 2) end,
        }

        local me = LocalPlayer()
        local mypos = me:GetPos()
        local rows = {}
        for _, pl in ipairs(player.GetAll()) do
            if pl ~= me then
                local d = pl:GetPos():Distance(mypos)
                if not nearby or d <= cfg.NearbyRadius then rows[#rows + 1] = { pl = pl, d = d } end
            end
        end
        table.sort(rows, function(a, b)
            if nearby then return a.d < b.d end
            return string.lower(a.pl:Nick()) < string.lower(b.pl:Nick())
        end)

        for _, row in ipairs(rows) do
            local pl = row.pl
            items[#items + 1] = {
                key = "p" .. pl:UserID(), label = pl:Nick(), sub = "player", subdata = pl:UserID(),
                right = nearby and string.format("%d m", row.d / 52.49) or Job(pl),
                rcolor = nearby and accent or nil,
                desc = pl:Nick() .. " (" .. Job(pl) .. ")\n" .. string.upper(PulseStaff.Rank(pl)) .. "  •  " .. pl:SteamID(),
            }
        end
        if #rows == 0 then
            items[#items + 1] = { type = "sep", label = nearby and "Aucun joueur à proximité" or "Aucun autre joueur en ligne" }
        end
        return items
    end,
})

UI.Page("player", {
    subtitle = function(uid)
        local pl = Player(uid)
        return IsValid(pl) and pl:Nick() or "Joueur"
    end,
    desc = function(uid)
        local pl = Player(uid)
        if not IsValid(pl) then return "" end
        local state = pl:Alive() and ("Vie : " .. pl:Health() .. "   Armure : " .. pl:Armor()) or "MORT"
        return pl:Nick() .. " (" .. Job(pl) .. ")  •  " .. string.upper(PulseStaff.Rank(pl))
            .. "\n" .. pl:SteamID() .. "\n" .. state
    end,
    build = function(f)
        local pl = Player(f.data)
        if not IsValid(pl) or not MenuUnlocked() then return {}, "back" end
        local items = {
            { key = "info", label = "Infos du joueur", sub = "info", subdata = f.data,
              desc = "Métier, argent liquide, banque et vie du joueur." },
        }
        AddTargetItems(items, f.data)
        return items
    end,
})

-- ---- Infos joueur (rafraîchi toutes les 2 s) -----------------
UI.Page("info", {
    subtitle = "Infos du joueur",
    onOpen = function() PulseStaff.Info = nil end,
    onThink = function(f)
        if (f.nextAsk or 0) < CurTime() then
            f.nextAsk = CurTime() + 2
            Act("info", f.data)
        end
    end,
    build = function(f)
        local d = PulseStaff.Info
        if not d or d.uid ~= f.data then
            return { { type = "sep", label = "Chargement..." } }
        end
        return {
            { key = "name",  label = "Nom",            right = d.name },
            { key = "job",   label = "Métier",         right = d.job or "?" },
            { key = "cash",  label = "Argent liquide", right = FormatMoney(d.cash), rcolor = GREEN },
            { key = "bank",  label = "Banque (CH ATM)",
              right = d.bank ~= nil and FormatMoney(d.bank) or "Indisponible", rcolor = d.bank ~= nil and GREEN or RED },
            { key = "hp",    label = "Vie actuelle",
              right = d.alive and (d.hp .. " / " .. d.maxhp) or "MORT", rcolor = (not d.alive) and RED or nil },
        }
    end,
})

-- ---- Statistiques -------------------------------------------
UI.Page("stats", {
    subtitle = "Statistiques staff",
    onOpen = function()
        PulseStaff.Stats = nil
        net.Start("PulseStaff_StatsReq")
        net.SendToServer()
    end,
    build = function()
        if not MenuUnlocked() then return {}, "back" end
        local data = PulseStaff.Stats
        if not data then return { { type = "sep", label = "Chargement..." } } end
        if #data == 0 then return { { type = "sep", label = "Aucune statistique pour le moment" } } end

        local items = {}
        for _, e in ipairs(data) do
            items[#items + 1] = {
                key = "s" .. e.sid, label = e.name,
                right = e.nrat > 0 and string.format("%.2f/5", e.avg) or "pas noté",
                rcolor = e.nrat > 0 and ORANGE or nil,
                desc = e.name .. "  •  " .. string.upper(e.rank)
                    .. "\nSemaine : " .. e.week .. "  •  Mois : " .. e.month .. "  •  Total : " .. e.total
                    .. "\n" .. (e.nrat > 0 and string.format("Note moyenne : %.2f/5 (%d avis)", e.avg, e.nrat) or "Pas encore noté"),
            }
        end
        return items
    end,
})

-- ---- Staff en service ---------------------------------------
UI.Page("staff", {
    subtitle = "Staff en service",
    build = function()
        if not MenuUnlocked() then return {}, "back" end
        local on, off = {}, {}
        for _, pl in ipairs(player.GetAll()) do
            if pl:GetNWBool("PulseStaffOn") then on[#on + 1] = pl
            elseif PulseStaff.CanUse(pl) then off[#off + 1] = pl end
        end
        local function byName(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end
        table.sort(on, byName)
        table.sort(off, byName)

        local items = {}
        items[#items + 1] = { type = "sep", label = "En service (" .. #on .. ")" }
        if #on == 0 then items[#items + 1] = { type = "sep", label = "Aucun staff en mode admin", tint = GRAY } end
        for _, pl in ipairs(on) do
            items[#items + 1] = { key = "on" .. pl:UserID(), label = pl:Nick(), dot = GREEN, right = string.upper(PulseStaff.Rank(pl)) }
        end
        items[#items + 1] = { type = "sep", label = "Connectés hors service (" .. #off .. ")" }
        if #off == 0 then items[#items + 1] = { type = "sep", label = "Aucun autre staff connecté", tint = GRAY } end
        for _, pl in ipairs(off) do
            items[#items + 1] = { key = "off" .. pl:UserID(), label = pl:Nick(), dot = GRAY, right = string.upper(PulseStaff.Rank(pl)) }
        end
        return items
    end,
})

-- ---- Notation du staff --------------------------------------
UI.Page("rate", {
    subtitle = "Report clôturé",
    desc = function(d) return "Comment s'est passée la prise en charge par " .. tostring(d.name) .. " ?" end,
    build = function(f)
        local d = f.data
        if CurTime() > d.expire then return {}, "back" end

        local labels = { [5] = "Excellent", [4] = "Bien", [3] = "Moyen", [2] = "Mauvais", [1] = "Très mauvais" }
        local items = {}
        for score = 5, 1, -1 do
            items[#items + 1] = {
                key = "star" .. score, label = labels[score],
                paintRight = function(rx, y, h, sel)
                    local r, gap = S(8), S(20)
                    for i = 5, 1, -1 do
                        local cx = rx - (5 - i) * gap - r
                        local col = i <= score and Color(255, 190, 40) or (sel and Color(190, 190, 190) or Color(85, 85, 100))
                        DrawStar(cx, y + h / 2, r, col)
                    end
                    return 5 * gap
                end,
                onSelect = function()
                    net.Start("PulseStaff_RateSubmit")
                    net.WriteUInt(score, 3)
                    net.SendToServer()
                    UI.Close()
                end,
            }
        end
        items[#items + 1] = { key = "later", label = "Plus tard", tint = GRAY, onSelect = function() UI.Close() end }
        return items
    end,
})

-- ------------------------------------------------------------
--  Ouverture / fermeture
-- ------------------------------------------------------------
function PulseStaff.CloseMenu() UI.Close() end

function PulseStaff.OpenMenu()
    if UI.Active then UI.Close() return end
    if not PulseStaff.CanUse(LocalPlayer()) then return end
    UI.Open("home")
    if MenuUnlocked() then Act("sync") end
end

hook.Add("PlayerButtonDown", "PulseStaff_Key", function(_, btn)
    if btn ~= cfg.OpenKey or not IsFirstTimePredicted() then return end
    if gui.IsGameUIVisible() or vgui.CursorVisible() then return end
    if UI.Active then UI.Close() return end
    if CurTime() - (PulseStaff.LastClose or 0) < 0.25 then return end
    if not PulseStaff.CanUse(LocalPlayer()) then return end
    PulseStaff.OpenMenu()
end)

-- Une notation reçue pendant que le menu est ouvert attend sa fermeture
hook.Add("Think", "PulseStaff_PendingRate", function()
    local p = PulseStaff.PendingRate
    if not p then return end
    if CurTime() > p.expire then PulseStaff.PendingRate = nil return end
    if not UI.Active and UI.Alpha <= 0 then
        PulseStaff.PendingRate = nil
        UI.Open("rate", p)
    end
end)

-- ------------------------------------------------------------
--  Réseau
-- ------------------------------------------------------------
net.Receive("PulseStaff_Reports", function()
    PulseStaff.ClientReports = net.ReadTable()
end)

net.Receive("PulseStaff_OpenMenu", function()
    PulseStaff.OpenMenu()
end)

net.Receive("PulseStaff_Alert", function()
    local msg = net.ReadString()
    chat.AddText(accent, "[STAFF] ", color_white, msg)
    surface.PlaySound("buttons/button17.wav")
end)

net.Receive("PulseStaff_ReportPrompt", function()
    Derma_StringRequest("Report", "Quelle est la raison de votre report ?", "", function(txt)
        net.Start("PulseStaff_SubmitReport")
        net.WriteString(txt)
        net.SendToServer()
    end, nil, "Envoyer", "Annuler")
end)

net.Receive("PulseStaff_Info", function()
    PulseStaff.Info = net.ReadTable()
end)

net.Receive("PulseStaff_Stats", function()
    PulseStaff.Stats = net.ReadTable()
end)

net.Receive("PulseStaff_Rate", function()
    local name = net.ReadString()
    local id = net.ReadUInt(16)
    local data = { id = id, name = name, expire = CurTime() + cfg.RatingTimeout }

    chat.AddText(accent, "[STAFF] ", color_white, "Votre report a été clôturé. Notez la prise en charge de " .. name .. " dans le menu qui s'affiche.")
    surface.PlaySound("buttons/button17.wav")

    if UI.Active then
        PulseStaff.PendingRate = data
    else
        UI.Open("rate", data)
    end
end)

