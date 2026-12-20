-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/shared/sh_util.lua
--[[-------------------------------------------------------------------------
    Fonctions utilitaires partagées (client + serveur)
---------------------------------------------------------------------------]]

local C = PulseDL.Config

PulseDL.Settings     = PulseDL.Settings or {}     -- surcharges des paramètres (synchronisées)
PulseDL.Categories   = PulseDL.Categories or {}   -- liste triée des catégories
PulseDL.CategoryById = PulseDL.CategoryById or {}

-- ---------------------------------------------------------------------------
--  Paramètres
-- ---------------------------------------------------------------------------
function PulseDL.Cfg(key)
    local v = PulseDL.Settings[key]
    if v == nil then return C[key] end
    return v
end

-- Durée effective (secondes) de l'examen pratique d'une catégorie
function PulseDL.PracticalTime(c)
    local m = tonumber(PulseDL.Cfg("PracticalDurationMin")) or 0
    if m > 0 then return math.floor(m * 60) end
    return (c and c.practical and tonumber(c.practical.timeLimit)) or 480
end

-- Difficulté d'une question : 1 = simple, 2 = moyenne, 3 = complexe.
-- 0 (auto) = estimation selon la longueur du texte et le choix multiple.
PulseDL.DifficultyNames = { [0] = "Automatique", "Simple", "Moyenne", "Complexe" }

function PulseDL.EstimateDifficulty(q)
    local len = #(q.question or "")
    for _, a in ipairs(q.answers or {}) do len = len + #tostring(a) end
    local lvl = len < 170 and 1 or (len < 300 and 2 or 3)
    if istable(q.correct) and #q.correct > 1 then lvl = lvl + 1 end
    return math.Clamp(lvl, 1, 3)
end

function PulseDL.QuestionDifficulty(q)
    local d = tonumber(q.difficulty) or 0
    if d >= 1 and d <= 3 then return math.floor(d) end
    return PulseDL.EstimateDifficulty(q)
end

function PulseDL.QuestionTime(q)
    local key = ({ "TheoryTimeEasy", "TheoryTimeMedium", "TheoryTimeHard" })[PulseDL.QuestionDifficulty(q)]
    return math.Clamp(tonumber(PulseDL.Cfg(key)) or 20, 5, 300)
end

function PulseDL.ToColor(c, fallback)
    if IsColor and IsColor(c) then return c end
    if istable(c) then
        local r = tonumber(c.r or c[1])
        local g = tonumber(c.g or c[2])
        local b = tonumber(c.b or c[3])
        if r and g and b then
            return Color(math.Clamp(r, 0, 255), math.Clamp(g, 0, 255), math.Clamp(b, 0, 255), tonumber(c.a or c[4]) or 255)
        end
    end
    return fallback or Color(56, 132, 255)
end

function PulseDL.GetAccent()
    return PulseDL.ToColor(PulseDL.Cfg("AccentColor"), C.Theme.Accent)
end

function PulseDL.ColorToHex(col)
    col = PulseDL.ToColor(col)
    return string.format("#%02X%02X%02X", col.r, col.g, col.b)
end

function PulseDL.HexToColor(hex)
    hex = string.gsub(tostring(hex or ""), "[^%x]", "")
    if #hex ~= 6 then return nil end
    return Color(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
end

-- ---------------------------------------------------------------------------
--  Catégories
-- ---------------------------------------------------------------------------
function PulseDL.SetCategories(list)
    local sorted = {}
    for _, c in ipairs(list or {}) do sorted[#sorted + 1] = c end
    table.sort(sorted, function(a, b)
        local oa, ob = tonumber(a.order) or 99, tonumber(b.order) or 99
        if oa == ob then return tostring(a.name) < tostring(b.name) end
        return oa < ob
    end)
    PulseDL.Categories = sorted
    PulseDL.CategoryById = {}
    for _, c in ipairs(sorted) do PulseDL.CategoryById[c.id] = c end
end

function PulseDL.GetCategory(id)
    return PulseDL.CategoryById[id]
end

function PulseDL.CategoryName(id)
    local c = PulseDL.CategoryById[id]
    return c and c.name or ("Catégorie supprimée (" .. tostring(id) .. ")")
end

-- Parcours utilisé par une catégorie : le sien s'il est prêt, sinon celui de
-- secours défini dans Config.RouteFallbacks. isReady(cat) -> bool.
function PulseDL.ResolveRouteSource(cat, isReady)
    if isReady(cat) then return cat end
    local fb = (PulseDL.Config.RouteFallbacks or {})[cat]
    if isstring(fb) and fb ~= cat and PulseDL.CategoryById[fb] and isReady(fb) then return fb end
    return nil
end

function PulseDL.CategoryColor(id)
    local c = PulseDL.CategoryById[id]
    return PulseDL.ToColor(c and c.color, Color(120, 120, 130))
end

-- ---------------------------------------------------------------------------
--  Formatage
-- ---------------------------------------------------------------------------
function PulseDL.FormatDate(ts)
    ts = tonumber(ts)
    if not ts or ts <= 0 then return "—" end
    return os.date("%d/%m/%Y", ts)
end

function PulseDL.FormatDateTime(ts)
    ts = tonumber(ts)
    if not ts or ts <= 0 then return "—" end
    return os.date("%d/%m/%Y %H:%M", ts)
end

function PulseDL.FormatDuration(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    if sec < 60 then return sec .. " s" end
    local d = math.floor(sec / 86400)
    local h = math.floor((sec % 86400) / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    if d > 0 then return d .. " j " .. h .. " h" end
    if h > 0 then return h .. " h " .. string.format("%02d", m) .. " min" end
    return m .. " min " .. string.format("%02d", s) .. " s"
end

function PulseDL.FormatMoney(n)
    n = math.floor(tonumber(n) or 0)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    local s = tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return string.Trim(s) .. " $"
end

-- ---------------------------------------------------------------------------
--  Joueurs / DarkRP
-- ---------------------------------------------------------------------------
function PulseDL.GetRPName(ply)
    if not IsValid(ply) then return "Inconnu" end
    if ply.getDarkRPVar then
        local n = ply:getDarkRPVar("rpname")
        if isstring(n) and n ~= "" then return n end
    end
    return ply:Nick()
end

function PulseDL.GetJobCommand(ply)
    if not IsValid(ply) then return nil end
    if ply.getJobTable then
        local jt = ply:getJobTable()
        if jt and jt.command then return jt.command end
    end
    if RPExtraTeams then
        local t = RPExtraTeams[ply:Team()]
        if t and t.command then return t.command end
    end
    return nil
end

function PulseDL.GetJobName(ply)
    if not IsValid(ply) then return "—" end
    if ply.getDarkRPVar then
        local j = ply:getDarkRPVar("job")
        if isstring(j) and j ~= "" then return j end
    end
    return team.GetName(ply:Team()) or "—"
end

function PulseDL.PolicePerms(ply)
    local cmd = PulseDL.GetJobCommand(ply)
    if not cmd then return nil end
    return C.PoliceJobs[cmd]
end

function PulseDL.IsPolice(ply)
    return PulseDL.PolicePerms(ply) ~= nil
end

PulseDL.AdminPermList = { "menu", "give", "revoke", "edit", "points", "suspend", "history", "config" }

local function RegisterCAMI()
    if not (CAMI and C.UseCAMI and CAMI.RegisterPrivilege) or PulseDL.CAMIRegistered then return end
    PulseDL.CAMIRegistered = true
    for _, p in ipairs(PulseDL.AdminPermList) do
        CAMI.RegisterPrivilege({
            Name = "PulseDL." .. p,
            MinAccess = (p == "config") and "superadmin" or "admin",
            Description = "Pulse RP - Permis : " .. p,
        })
    end
end
RegisterCAMI()
hook.Add("PostGamemodeLoaded", "PulseDL_CAMI", RegisterCAMI)

function PulseDL.HasAdminPerm(ply, perm)
    if not IsValid(ply) then return SERVER end -- la console serveur a tous les droits
    if ply:IsSuperAdmin() then return true end
    local g = C.AdminGroups[ply:GetUserGroup()]
    if g and (g.all or g[perm]) then return true end
    if CAMI and C.UseCAMI and CAMI.PlayerHasAccess then
        local ok, res = pcall(CAMI.PlayerHasAccess, ply, "PulseDL." .. perm, nil)
        if ok and res == true then return true end
    end
    return false
end

function PulseDL.AdminPerms(ply)
    local t = {}
    for _, p in ipairs(PulseDL.AdminPermList) do t[p] = PulseDL.HasAdminPerm(ply, p) end
    return t
end

-- ---------------------------------------------------------------------------
--  Statuts des permis (synchronisés en NW pour tous les joueurs)
--  Format : "b:valid;a:suspended"
-- ---------------------------------------------------------------------------
PulseDL.Status = {
    valid     = { label = "Valide",   color = "Success" },
    suspended = { label = "Suspendu", color = "Danger" },
    expired   = { label = "Expiré",   color = "Warning" },
}

function PulseDL.StatusLabel(s)
    local t = PulseDL.Status[s]
    return t and t.label or tostring(s)
end

function PulseDL.StatusColor(s)
    local t = PulseDL.Status[s]
    return C.Theme[t and t.color or "TextDim"] or color_white
end

function PulseDL.GetLicenseStates(ply)
    local out = {}
    if not IsValid(ply) then return out end
    local s = ply:GetNWString("PulseDL_Lic", "")
    for cat, st in string.gmatch(s, "([%w_]+):(%a+)") do out[cat] = st end
    return out
end

function PulseDL.HasValidLicense(ply, cat)
    return PulseDL.GetLicenseStates(ply)[cat] == "valid"
end

function PulseDL.ValidLicenseLetters(ply)
    local states, out = PulseDL.GetLicenseStates(ply), {}
    for _, c in ipairs(PulseDL.Categories) do
        if states[c.id] == "valid" then out[#out + 1] = c.short end
    end
    return out
end

-- Validation d'un SteamID64
function PulseDL.IsSteamID64(s)
    return isstring(s) and string.match(s, "^7656119%d%d%d%d%d%d%d%d%d%d$") ~= nil
end

