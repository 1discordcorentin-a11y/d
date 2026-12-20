-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_16_tfa_base_fix.lua
-- ============================================================================
-- IRONCLAD TFA BASE HOTFIX V4.0 (SURGICAL — ZERO VIEWMODEL / SCOPE INTERFERENCE!)
-- Устраняет ТОЛЬКО ошибку TFA Base utils.lua:766 (nil в FireModes / GetFireModeName)
-- НЕ трогает ViewModel, 3D-прицелы, анимации, CalcViewModelView и GetStat!
-- ============================================================================

AddCSLuaFile()

local IsValid    = IsValid
local istable    = istable
local isfunction = isfunction
local isstring   = isstring
local ipairs     = ipairs
local tonumber   = tonumber
local tostring   = tostring
local pcall      = pcall

local function IsTFAWeapon(ent)
    if not istable(ent) and not IsValid(ent) then return false end
    if ent.IsTFAWeapon then return true end
    local base = ent.Base
    if isstring(base) and string.find(string.lower(base), "tfa", 1, true) then return true end
    if isfunction(ent.GetFireModeName) then return true end
    return false
end

local function PatchTFAFireModeOnly(swep)
    if not istable(swep) then
        if IsValid(swep) and isfunction(swep.GetTable) then
            swep = swep:GetTable()
        end
    end
    if not istable(swep) or swep._IronTFAPatchedV4 then return end

    -- 1. Безопасный GetFireMode (никогда не возвращает nil / 0)
    if isfunction(swep.GetFireMode) then
        local origFM = swep.GetFireMode
        swep.GetFireMode = function(self, ...)
            if not IsValid(self) then return 1 end
            local ok, res = pcall(origFM, self, ...)
            local n = ok and tonumber(res) or 1
            if not n or n < 1 then n = 1 end
            return n
        end
    end

    -- 2. Защита GetFireModeName от nil в FireModes (ошибка utils.lua:766)
    if isfunction(swep.GetFireModeName) then
        local origGetFM = swep.GetFireModeName
        swep.GetFireModeName = function(self, fm)
            if not IsValid(self) then return "Semi" end
            local fms = self.FireModes
            if not istable(fms) or #fms == 0 then
                return (self.Primary and self.Primary.Automatic) and "Automatic" or "Semi-Auto"
            end

            local idx = tonumber(fm or (self.GetFireMode and self:GetFireMode()) or 1) or 1
            if not isstring(fms[idx]) or fms[idx] == "" then
                local fallbackIdx = nil
                for k, v in ipairs(fms) do
                    if isstring(v) and v ~= "" then fallbackIdx = k; break end
                end
                if not fallbackIdx then
                    return (self.Primary and self.Primary.Automatic) and "Automatic" or "Semi-Auto"
                end
                idx = fallbackIdx
            end

            local ok, res = pcall(origGetFM, self, idx)
            if ok and isstring(res) and res ~= "" then return res end
            return tostring(fms[idx] or ((self.Primary and self.Primary.Automatic) and "Automatic" or "Semi-Auto"))
        end
    end

    swep._IronTFAPatchedV4 = true
end

local function ApplyCleanTFAPatch()
    for _, bName in ipairs({ "tfa_gun_base", "tfa_bash_base", "tfa_scoped_base", "tfa_shotty_base", "tfa_melee_base", "tfa_bow_base", "tfa_nade_base" }) do
        local stBase = weapons.GetStored(bName)
        if istable(stBase) then PatchTFAFireModeOnly(stBase) end
        if baseclass and baseclass.Get then
            local ok, bc = pcall(baseclass.Get, bName)
            if ok and istable(bc) then PatchTFAFireModeOnly(bc) end
        end
    end

    local allSweps = weapons.GetList()
    if istable(allSweps) then
        for i = 1, #allSweps do
            local st = allSweps[i]
            if istable(st) and st.ClassName and IsTFAWeapon(st) then
                local stored = weapons.GetStored(st.ClassName)
                if istable(stored) then PatchTFAFireModeOnly(stored) end
            end
        end
    end
end

hook.Add("InitPostEntity", "Ironclad_TFAFix_Init", function()
    ApplyCleanTFAPatch()
    timer.Simple(2, ApplyCleanTFAPatch)
end)

hook.Add("OnReloaded", "Ironclad_TFAFix_Reload", function()
    timer.Simple(0.5, ApplyCleanTFAPatch)
end)

if SERVER then
    local function RegTFAMod()
        if _G.Ironclad and _G.Ironclad.RegisterModule then
            _G.Ironclad.RegisterModule("tfa_base_fix", {
                name = "TFA Base Surgical Hotfix V4 (Clean ViewModel & Scopes)",
                version = "4.0.0",
                author = "Дедушка | Ironclad Omega"
            })
        end
    end
    hook.Add("Ironclad_CoreReady", "Ironclad_TFAFix_Reg", RegTFAMod)
    timer.Simple(3, RegTFAMod)
end

