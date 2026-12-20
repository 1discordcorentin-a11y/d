-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_core.lua
--[[-------------------------------------------------------------------------
    Données client synchronisées par le serveur (lecture seule)
---------------------------------------------------------------------------]]

PulseDL.My = PulseDL.My or { licenses = {}, progress = {}, routes = {}, history = {}, courseWait = 0, receivedAt = 0 }

PulseDL.NetReceive("categories", function(d)
    PulseDL.SetCategories(d.list or {})
    hook.Run("PulseDL_DataUpdated", "categories")
end)

PulseDL.NetReceive("settings", function(d)
    PulseDL.Settings = istable(d) and d or {}
    hook.Run("PulseDL_DataUpdated", "settings")
end)

PulseDL.NetReceive("mydata", function(d)
    local my = { licenses = {}, progress = {}, routes = d.routes or {}, history = d.history or {}, courseWait = tonumber(d.courseWait) or 0, receivedAt = CurTime() }
    for _, l in ipairs(d.licenses or {}) do my.licenses[l.category] = l end
    for _, p in ipairs(d.progress or {}) do my.progress[p.category] = p end
    PulseDL.My = my
    hook.Run("PulseDL_DataUpdated", "mydata")
end)

-- État des parcours mis à jour en direct (placement / suppression par un admin)
PulseDL.NetReceive("route_states", function(d)
    PulseDL.My.routes = istable(d.routes) and d.routes or {}
    hook.Run("PulseDL_DataUpdated", "mydata")
end)

function PulseDL.MyLicense(cat)
    return PulseDL.My.licenses[cat]
end

function PulseDL.MyProgress(cat)
    return PulseDL.My.progress[cat] or { theory_passed = false, theory_wait = 0, practical_wait = 0, theory_attempts = 0, practical_attempts = 0, best_theory = 0 }
end

-- Temps d'attente restant, recalculé localement depuis la dernière synchronisation
function PulseDL.WaitRemaining(seconds)
    return math.max(0, math.floor((tonumber(seconds) or 0) - (CurTime() - (PulseDL.My.receivedAt or 0))))
end

function PulseDL.MyLicenseCount()
    return table.Count(PulseDL.My.licenses)
end

hook.Add("InitPostEntity", "PulseDL_Sync", function()
    timer.Simple(4, function() PulseDL.Request("sync_request", {}) end)
end)

-- Rechargement à chaud
if IsValid(LocalPlayer()) then
    timer.Simple(1, function() PulseDL.Request("sync_request", {}) end)
end

