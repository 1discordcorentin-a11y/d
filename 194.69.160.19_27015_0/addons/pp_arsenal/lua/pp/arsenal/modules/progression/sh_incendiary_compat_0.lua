-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/sh_incendiary_compat.lua
local targets = {cod2019_ammo_db = true, cod2019_ammo_sg_db = true}
local function protect(att, id)
    if not targets[id] or not istable(att) then return end

    if not isfunction(att.Hook_BulletImpact) then return end
    if att.Hook_BulletImpact == att.PP_IncendiarySafeHook then return end
    local original = att.Hook_BulletImpact
    att.PP_IncendiarySafeHook = function(wep, data)

        if CLIENT then return end
        if not istable(data) or not istable(data.tr) or not IsValid(data.tr.Entity) or not data.dmg then return end
        return original(wep, data)
    end
    att.Hook_BulletImpact = att.PP_IncendiarySafeHook
end
hook.Add("ARC9_LoadAttachment", "PP_ARC9.IncendiaryRealm", protect)
local function installed()
    if not ARC9 or not istable(ARC9.Attachments) then return end
    for id in pairs(targets) do protect(ARC9.Attachments[id], id) end
end
installed()
hook.Add("InitPostEntity", "PP_ARC9.IncendiaryRealm", installed)
hook.Add("OnReloaded", "PP_ARC9.IncendiaryRealm", installed)

