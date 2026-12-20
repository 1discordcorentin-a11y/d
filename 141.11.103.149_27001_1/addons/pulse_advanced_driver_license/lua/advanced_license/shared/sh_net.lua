-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/shared/sh_net.lua
--[[-------------------------------------------------------------------------
    Couche réseau
    Un seul message réseau "PulseDL_Net" transporte une action + une table
    sérialisée en JSON compressé.
    - Serveur : limitation de débit par joueur, taille maximale, gestion des
      erreurs. Chaque gestionnaire revalide TOUTES les données reçues.
    - Client  : simple distribution vers les gestionnaires enregistrés.
---------------------------------------------------------------------------]]

local NET = "PulseDL_Net"
PulseDL.NetHandlers = PulseDL.NetHandlers or {}

if SERVER then util.AddNetworkString(NET) end

function PulseDL.NetReceive(action, fn)
    PulseDL.NetHandlers[action] = fn
end

local function Encode(tbl)
    local json = util.TableToJSON(tbl or {}) or "{}"
    return util.Compress(json) or ""
end

local MAX_IN = 60000          -- octets compressés max reçus d'un client
local MAX_DECOMPRESSED = 262144

local function Decode(data)
    if not data or data == "" then return {} end
    local raw
    local ok = pcall(function() raw = util.Decompress(data, MAX_DECOMPRESSED) end)
    if not ok or not raw or raw == "" then return nil end
    local tbl = util.JSONToTable(raw)
    if not istable(tbl) then return nil end
    return tbl
end

if SERVER then
    -- Envoie une action à un joueur, une liste de joueurs, ou tout le monde (nil)
    function PulseDL.Send(target, action, tbl)
        local data = Encode(tbl)
        if #data > 65000 then
            PulseDL.Log("Paquet trop volumineux pour l'action " .. action .. " (" .. #data .. " octets), envoi annulé.")
            return
        end
        net.Start(NET)
        net.WriteString(action)
        net.WriteUInt(#data, 16)
        net.WriteData(data, #data)
        if target == nil then net.Broadcast() else net.Send(target) end
    end

    -- Limitation de débit : seau de jetons par joueur
    local BUCKET_MAX, REFILL = 20, 8   -- 20 messages en rafale, 8 / seconde ensuite

    local function Allow(ply)
        local now = SysTime()
        local b = ply.PulseDL_Bucket
        if not b then
            b = { tokens = BUCKET_MAX, last = now }
            ply.PulseDL_Bucket = b
        end
        b.tokens = math.min(BUCKET_MAX, b.tokens + (now - b.last) * REFILL)
        b.last = now
        if b.tokens < 1 then return false end
        b.tokens = b.tokens - 1
        return true
    end

    net.Receive(NET, function(len, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if not Allow(ply) then
            if (ply.PulseDL_SpamWarn or 0) < CurTime() then
                ply.PulseDL_SpamWarn = CurTime() + 10
                PulseDL.Log("Limitation réseau atteinte pour " .. ply:Nick() .. " (" .. ply:SteamID64() .. ").")
            end
            return
        end

        local action = net.ReadString()
        if #action == 0 or #action > 48 then return end
        local size = net.ReadUInt(16)
        if size > MAX_IN then return end
        local data = size > 0 and net.ReadData(size) or ""

        local fn = PulseDL.NetHandlers[action]
        if not fn then return end

        local tbl = Decode(data)
        if not tbl then return end

        local ok, err = xpcall(fn, debug.traceback, ply, tbl)
        if not ok then
            PulseDL.Log("Erreur dans l'action '" .. action .. "' : " .. tostring(err))
        end
    end)
else
    function PulseDL.Request(action, tbl)
        local data = Encode(tbl)
        if #data > MAX_IN then
            if PulseDL.Notify then PulseDL.Notify("Données trop volumineuses.", "error") end
            return
        end
        net.Start(NET)
        net.WriteString(action)
        net.WriteUInt(#data, 16)
        net.WriteData(data, #data)
        net.SendToServer()
    end

    net.Receive(NET, function()
        local action = net.ReadString()
        local size = net.ReadUInt(16)
        local data = size > 0 and net.ReadData(size) or ""
        local fn = PulseDL.NetHandlers[action]
        if not fn then return end
        local tbl = Decode(data) or {}
        local ok, err = xpcall(fn, debug.traceback, tbl)
        if not ok then ErrorNoHalt("[Pulse RP - Permis] Erreur client (" .. action .. ") : " .. tostring(err) .. "\n") end
    end)
end

-- ---------------------------------------------------------------------------
--  Lecture sécurisée des données reçues (serveur)
-- ---------------------------------------------------------------------------
PulseDL.Read = PulseDL.Read or {}
local R = PulseDL.Read

function R.Str(v, max, default)
    if v == nil then return default or "" end
    if not isstring(v) and not isnumber(v) then return default or "" end
    v = string.Trim(tostring(v))
    v = string.gsub(v, "[%c]", " ")
    return string.sub(v, 1, max or 128)
end

function R.Text(v, max)
    if not isstring(v) then return "" end
    v = string.gsub(v, "[%z\1-\9\11-\31]", "")
    return string.sub(string.Trim(v), 1, max or 1000)
end

function R.Int(v, min, max, default)
    v = tonumber(v)
    if not v or v ~= v or v == math.huge or v == -math.huge then return default or min or 0 end
    v = math.floor(v)
    if min then v = math.max(min, v) end
    if max then v = math.min(max, v) end
    return v
end

function R.Bool(v)
    return v == true or v == 1 or v == "1" or v == "true"
end

function R.Id(v)
    local s = string.lower(R.Str(v, 24))
    s = string.gsub(s, "[^%w_]", "")
    return s
end

function R.SteamID64(v)
    local s = R.Str(v, 20)
    if PulseDL.IsSteamID64(s) then return s end
    return nil
end

function R.Color(v, default)
    if not istable(v) then return default end
    return {
        R.Int(v.r or v[1], 0, 255, 255),
        R.Int(v.g or v[2], 0, 255, 255),
        R.Int(v.b or v[3], 0, 255, 255),
    }
end

function R.List(v, maxItems, maxLen)
    local out = {}
    if not istable(v) then return out end
    for _, s in ipairs(v) do
        if #out >= (maxItems or 32) then break end
        local str = R.Str(s, maxLen or 64)
        if str ~= "" then out[#out + 1] = str end
    end
    return out
end

