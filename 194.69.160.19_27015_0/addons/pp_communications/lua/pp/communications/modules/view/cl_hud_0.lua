-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/view/cl_hud.lua
return {Install=function(V,context)
    local visible=context.Visible

    local function drawHUD()
        local hud=PP and PP.HUD
        if (hud and hud.IsTabletFocusActive and hud.IsTabletFocusActive()) or not visible() then
            local hud=PP and PP.UI and PP.UI.HUD
            if hud and hud.rects then hud.rects.squadRelay=nil end
            return
        end
        if not (PP and PP.UI and PP.UI.Loaded) then
            include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("ui")
        end
        local p=LocalPlayer()
        if IsValid(V.AudioPlayer(p)) then
            PP.UI.HUD.CameraFeed(nil,true)
            return
        end
        local target=p:GetNW2Entity("PP_SquadView.Target")
        local material
        if IsValid(target) and target:Alive() and V.CanStream(p,target) then
            local frameTarget,frameMaterial=context.Frame()
            if frameTarget==target then material=frameMaterial end
        end
        PP.UI.HUD.CameraFeed(material)
    end
    hook.Remove("HUDPaint","PP.SquadView.HUD")
    hook.Add("PostDrawHUD","PP.SquadView.HUD",function()
        if V.Rendering or (ARC9 and (ARC9.OverDraw or ARC9.RTScopeRender)) or render.GetRenderTarget()~=nil then return end
        if PPReprint and PPReprint.DrawHUDModule then return PPReprint.DrawHUDModule("PP.SquadView.HUD",drawHUD) end
        drawHUD()
    end)
    hook.Add("PreCleanupMap","PP.SquadView.Cleanup",context.Reset)
    return true
end}

