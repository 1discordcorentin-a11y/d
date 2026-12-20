-- oink.industries
-- lua source: addons/tfa_base/lua/autorun/sh_tfa_ironclad_opt.lua
-- ============================================================================
-- IRONCLAD TFA BASE OPTIMIZER V1.0 (NO SAFETY + NO SMOKE/SHELLS/BLUR + MAX FPS)
-- Автоматически загружается вместе с addons/tfa_base/
-- ============================================================================

AddCSLuaFile()

local function StripHeavyTFAMethods()
    for _, bName in ipairs({ "tfa_gun_base", "tfa_bash_base", "tfa_scoped_base", "tfa_shotty_base" }) do
        local st = weapons.GetStored(bName)
        if istable(st) then
            st.IsSafety = function() return false end
            st.CycleSafety = function(self)
                if IsValid(self) and self.SetFireMode then self:SetFireMode(1) end
            end
            -- Убираем спавн 3D-гильз и лишнего дыма (анимации и звуки стрельбы НЕ трогаем!)
            st.MakeShell = function() end
            st.EventShell = function() end
        end
        if baseclass and baseclass.Get then
            local ok, bc = pcall(baseclass.Get, bName)
            if ok and istable(bc) then
                bc.IsSafety = function() return false end
                bc.CycleSafety = function(self)
                    if IsValid(self) and self.SetFireMode then self:SetFireMode(1) end
                end
                bc.MakeShell = function() end
                bc.EventShell = function() end
            end
        end
    end
end

if SERVER then
    hook.Add("InitPostEntity", "Ironclad_TFAOpt_SV", function()
        StripHeavyTFAMethods()
        timer.Simple(2, function()
            StripHeavyTFAMethods()
            -- Отключаем тяжёлое заклинивание и лишние рикошеты на сервере
            if GetConVar("sv_tfa_jamming") then RunConsoleCommand("sv_tfa_jamming", "0") end
            if GetConVar("sv_tfa_bullet_ricochet") then RunConsoleCommand("sv_tfa_bullet_ricochet", "0") end
            if GetConVar("sv_tfa_fx_penetration_decal") then RunConsoleCommand("sv_tfa_fx_penetration_decal", "0") end
            if GetConVar("sv_tfa_allow_dryfire") then RunConsoleCommand("sv_tfa_allow_dryfire", "1") end
        end)
    end)

    -- Гарантируем, что любая TFA-пушка при спавне стартует в боевом режиме 1 (никогда не Safe!)
    hook.Add("WeaponEquip", "Ironclad_TFAOpt_ForceCombatMode", function(wep)
        if not IsValid(wep) or not wep.IsTFAWeapon then return end
        timer.Simple(0, function()
            if IsValid(wep) and wep.SetFireMode then
                local fm = wep.GetFireMode and wep:GetFireMode() or 0
                if not fm or fm < 1 then wep:SetFireMode(1) end
                if wep.SetIsCyclingSafety then wep:SetIsCyclingSafety(false) end
            end
        end)
    end)
end

if CLIENT then
    local OPT_CVARS = {
        { "cl_tfa_fx_ejectionsmoke",         "0" }, -- дым от гильз OFF
        { "cl_tfa_fx_muzzlesmoke",           "0" }, -- дым из ствола OFF
        { "cl_tfa_fx_muzzlesmoke_limited",   "1" }, -- лимит дыма ON
        { "cl_tfa_fx_gasblur",               "0" }, -- газовый блюр OFF
        { "cl_tfa_fx_impact_enabled",        "0" }, -- тяжёлые партиклы попаданий OFF
        { "cl_tfa_fx_impact_ricochet_enabled","0"}, -- лишние искры рикошетов OFF
        { "cl_tfa_fx_rtscopeblur_mode",      "0" }, -- блюр оптики OFF
        { "cl_tfa_fx_ads_dof",               "0" }, -- DOF при прицеливании OFF
        { "cl_tfa_fx_ads_dof_hd",            "0" }, -- HD DOF OFF
        { "cl_tfa_legacy_shells",            "0" }, -- старые 3D гильзы OFF
        { "cl_tfa_3dscope_quality",          "0" }, -- облегчённый 3D прицел
    }

    local function ApplyClientTFAOpt()
        StripHeavyTFAMethods()
        for i = 1, #OPT_CVARS do
            local name, val = OPT_CVARS[i][1], OPT_CVARS[i][2]
            if GetConVar(name) then
                RunConsoleCommand(name, val)
            end
        end
        -- Убираем прожорливый блюр рук от cl_tfa_vm_blur.lua (+15..30 FPS!)
        hook.Remove("PreDrawViewModel", "TFA_DrawViewModel")
        hook.Remove("PostDrawViewModel", "TFA_DrawViewModel")
    end

    hook.Add("InitPostEntity", "Ironclad_TFAOpt_CL", function()
        timer.Simple(1.5, ApplyClientTFAOpt)
        timer.Simple(5.0, ApplyClientTFAOpt)
    end)
end

