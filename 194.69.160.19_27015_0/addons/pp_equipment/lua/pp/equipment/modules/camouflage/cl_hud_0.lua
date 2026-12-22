-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/camouflage/cl_hud.lua
return function(WEAPON_CLASS,NET_ACTIVE,NET_TRANSITION_START,NET_COOLDOWN_END,DEFAULT_TRANSITION_DURATION,DEFAULT_COOLDOWN_DURATION,MOVE_REVEAL_SPEED_SQR,BOT_REVEAL_DELAY,BOT_VIEW_CHECK_INTERVAL,BOT_VIEW_DISTANCE,BOT_VIEW_DOT,NET_BOT_EXPOSED,ALPHA_VISIBLE,ALPHA_CLOAKED,ALPHA_MOVING,GetTransitionDuration,GetCooldownDuration,IsCamoWeapon,GetCamoWeapon,CaptureEntityVisuals,RestoreEntityVisuals,SetEntityAlpha,ResetWeaponVisuals,SetPlayerCloakAlpha,ResetPlayerVisuals,ResetPlayerCloakState)
if CLIENT then
    if not (PP and PP.UI and PP.UI.Loaded) then include("pp/interface/modules/panels/bootstrap.lua") end
    hook.Remove("Initialize","PP.Camouflage.CreateFonts")
    hook.Remove("OnScreenSizeChanged","PP.Camouflage.RecreateFonts")

    hook.Add("RenderScreenspaceEffects", "PP.Camouflage.ScreenOverlay", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:GetNWBool(NET_ACTIVE, false) then return end

        if (PPLimbo and PPLimbo.InDimension(ply))
            or (ARC9 and (ARC9.OverDraw or ARC9.RTScopeRender)) or render.GetRenderTarget() then return end

        local moving = ply:GetVelocity():LengthSqr() > MOVE_REVEAL_SPEED_SQR
        DrawColorModify({
            ["$pp_colour_addr"] = 0,
            ["$pp_colour_addg"] = 0.008,
            ["$pp_colour_addb"] = 0.014,
            ["$pp_colour_brightness"] = moving and -0.065 or -0.095,
            ["$pp_colour_contrast"] = moving and 1.14 or 1.2,
            ["$pp_colour_colour"] = moving and 0.15 or 0.02,
            ["$pp_colour_mulr"] = 0,
            ["$pp_colour_mulg"] = 0,
            ["$pp_colour_mulb"] = 0
        })

        DrawMotionBlur(0.045, moving and 0.18 or 0.11, 0.02)
    end)

    local function cloakState(ply, now)
        local remaining = ply:GetNWFloat(NET_COOLDOWN_END, 0) - now
        if remaining > 0 then return "waiting", remaining end
        local start = ply:GetNWFloat(NET_TRANSITION_START, 0)
        if start > 0 and now - start < GetTransitionDuration(GetCamoWeapon(ply)) then return "moving", 0 end
        if not ply:GetNWBool(NET_ACTIVE, false) then return "ready", 0 end
        if ply:GetVelocity():LengthSqr() > MOVE_REVEAL_SPEED_SQR then return "moving", 0 end
        return "active", 0
    end

    hook.Add("HUDPaint","PP.Camouflage.StatusHUD",function()
        if render.GetRenderTarget()~=nil then return end
        local ply=LocalPlayer()
        if not IsValid(ply) then return end
        local state, seconds = cloakState(ply, CurTime())
        if state == "ready" and not ply:HasWeapon(WEAPON_CLASS) then return end
        local downed=PPReprint and PPReprint.DrawingModule and PPReprint.IsDownedHUD(ply)
        if not ply:Alive() and not downed then return end
        local hud=PP.HUD
        if hud and hud.IsGameplayHUDVisible and not hud.IsGameplayHUDVisible(ply,downed==true) then return end
        local UI=PP.UI.Modern or PP.UI
        if hud and hud.DrawWithBobbing then hud.DrawWithBobbing(UI.HUD.Camouflage, state, seconds)
        else UI.HUD.Camouflage(state, seconds) end
    end)
end

end

