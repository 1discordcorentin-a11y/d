-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/quality/entries/sh_pp_m1151_ammo.lua
if SERVER then AddCSLuaFile("pp/lvs/modules/quality/entries/sh_pp_m1151_ammo.lua") end

PPLVSM1151Ammo = PPLVSM1151Ammo or {}
local M = PPLVSM1151Ammo
M.Class = "sw_m1151"
M.Wrappers = M.Wrappers or setmetatable({}, {__mode = "k"})
M.Wrapped = M.Wrapped or setmetatable({}, {__mode = "k"})

function M.ScaleDefinition(data)
    if not istable(data) or not isnumber(data.Ammo) or data.Ammo ~= data.Ammo or data.Ammo <= 0 or data.Ammo == math.huge then return data end
    local scaled = table.Copy(data)
    scaled.Ammo = data.Ammo * 3
    return scaled
end

function M.WrapAddWeapon(target)
    local original = target.AddWeapon
    if not isfunction(original) or M.Wrapped[original] then return end
    local wrapped = M.Wrappers[original]
    if not wrapped then
        wrapped = function(self, data, ...)
            return original(self, self:GetClass() == M.Class and M.ScaleDefinition(data) or data, ...)
        end
        M.Wrappers[original], M.Wrapped[wrapped] = wrapped, true
    end
    target.AddWeapon = wrapped
end

function M.InstallDefinition(target)
    local original = target and target.InitWeapons
    if not isfunction(original) or M.Wrapped[original] then return end
    local wrapped = M.Wrappers[original]
    if not wrapped then
        wrapped = function(self, ...)
            M.WrapAddWeapon(self)
            return original(self, ...)
        end
        M.Wrappers[original], M.Wrapped[wrapped] = wrapped, true
    end
    target.InitWeapons = wrapped
end

function M.Install()
    local stored = scripted_ents.GetStored(M.Class)
    if stored then M.InstallDefinition(stored.t) end
    for _, ent in ipairs(ents.FindByClass(M.Class)) do
        M.WrapAddWeapon(ent)
        M.InstallDefinition(ent)
    end
end

hook.Add("OnEntityCreated", "PP.LVS.M1151Ammo", function(ent)
    if not IsValid(ent) or ent:GetClass() ~= M.Class then return end
    M.WrapAddWeapon(ent)
    M.InstallDefinition(ent)
    timer.Simple(0, function()
        if not IsValid(ent) then return end
        M.WrapAddWeapon(ent)
        M.InstallDefinition(ent)
    end)
end)
hook.Add("InitPostEntity", "PP.LVS.M1151Ammo", M.Install)
hook.Add("OnReloaded", "PP.LVS.M1151Ammo", M.Install)
timer.Simple(0, M.Install)

return true

