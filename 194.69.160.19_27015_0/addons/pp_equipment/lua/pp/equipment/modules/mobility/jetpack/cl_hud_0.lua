-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/mobility/jetpack/cl_hud.lua
return function()
    if not (PP and PP.UI and PP.UI.Loaded) then include("pp/interface/modules/panels/bootstrap.lua") end
    PP.UI.RegisterPackControls()
    hook.Remove("OnScreenSizeChanged", "PPPack.RebuildFonts")
    local state = {}
    hook.Add("HUDPaint", "SpectrePackHUD", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        if not ply:Alive() and not (PPReprint and PPReprint.DrawingModule and PPReprint.IsDownedHUD(ply)) then return end
        local pack = ply:GetNW2Entity("utility_pack")
        if not IsValid(pack) or not pack.IsPredictedEnt then return end
        local class = pack:GetClass()
        if class ~= "jetpack_spectre" and class ~= "jumppack_spectre" then return end
        if not isfunction(pack.GetEmergencyCooldownEnd) or not isfunction(pack.GetIsEmergencyBraking) then return end
        if class == "jetpack_spectre" and not isfunction(pack.GetFuelFraction) then return end
        if class == "jumppack_spectre" and not isfunction(pack.GetNextUseTime) then return end

        if PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(ply) then return end
        local now = CurTime()
        if class == "jetpack_spectre" then
            state.fraction = pack:GetFuelFraction()
            state.exhausted = math.max(0, (pack.GetExhaustedUntil and pack:GetExhaustedUntil() or 0) - now)
        else
            local cooldown = math.max(0, pack:GetNextUseTime() - now)
            state.fraction = 1 - cooldown / (pack.BoostCooldown or 5)
            state.exhausted = 0
        end
        state.emergencyLeft = math.max(0, pack:GetEmergencyCooldownEnd() - now)
        state.braking = pack:GetIsEmergencyBraking()
        local motion = PP.HUD and PP.HUD.DrawWithBobbing
        if motion then return motion(PP.UI.HUD.Pack, state) end
        PP.UI.HUD.Pack(state)
    end)
end

