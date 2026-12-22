-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/avatar/draconic/entries/sh_pp_draconic_guard.lua
return function(...)
if SERVER then AddCSLuaFile("pp/equipment/modules/avatar/draconic/entries/sh_pp_draconic_guard.lua") end
PPDraconicGuard = PPDraconicGuard or {}
local S = PPDraconicGuard
S.Wrappers = S.Wrappers or {}
local function allowed(ply) return IsValid(ply) and ply:IsPlayer() and ply:IsSuperAdmin() end
S.Allowed = allowed

local function install()
    if SERVER then
        for _, name in ipairs({"drc_applyplayermodel", "drcvoiceset_cl"}) do
            local original = net.Receivers[name]
            if original and original ~= S.Wrappers[name] then
                local wrapped = function(len, ply)
                    if not allowed(ply) then return end
                    return original(len, ply)
                end
                S.Wrappers[name] = wrapped
                net.Receive(name, wrapped)
            end
        end
        if DRC then

            for _, name in ipairs({"UpdatePlayerColours", "SetCamo", "RefreshCamoMats"}) do
                local original = DRC[name]
                if original and original ~= S.Wrappers[name] then
                    local wrapped = function(self, ent, ...)
                        if IsValid(ent) and ent:IsPlayer() and not allowed(ent) then return end
                        return original(self, ent, ...)
                    end
                    S.Wrappers[name] = wrapped
                    DRC[name] = wrapped
                end
            end
        end
    else
        if DRC and DRC.GetCustomizationAllowed ~= S.Wrappers.customization then
            S.Wrappers.customization = function() return allowed(LocalPlayer()), 0 end
            DRC.GetCustomizationAllowed = S.Wrappers.customization
        end
        if DRCMenu and DRCMenu ~= S.Wrappers.menu then
            local original = DRCMenu
            S.Wrappers.menu = function(...)
                if not allowed(LocalPlayer()) then
                    notification.AddLegacy("Personnalisation Draconic réservée aux superadmins.", NOTIFY_ERROR, 4)
                    return
                end
                return original(...)
            end
            DRCMenu = S.Wrappers.menu
        end
    end
end
S.Install=install
hook.Add("InitPostEntity", "PPDraconicGuard.Install", install)
hook.Add("OnReloaded", "PPDraconicGuard.Reload", install)

timer.Remove("PPDraconicGuard.LateLoad")
timer.Simple(0,install)
install()

if SERVER then
    hook.Add("PlayerSpawn", "PPDraconicGuard.IgnoreClientSticker", function(ply)
        if not DRC then return end
        timer.Simple(0.2, function()
            if IsValid(ply) and not allowed(ply) then
                ply:SetNWString("DRC_StickerOverride", "")
                ply:SetNWFloat("DRC_PlayerCamoScale", 1)
            end
        end)
    end)
end

end

