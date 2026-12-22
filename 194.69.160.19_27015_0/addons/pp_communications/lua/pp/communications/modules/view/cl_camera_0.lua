-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/view/cl_camera.lua
return {Install=function(V)
    local cyan,amber=Color(40,212,230),Color(255,185,75)
    local rt,mat,nextFrame,frameTarget,frameLease
    local function visible(p)
        p=p or LocalPlayer()
        return V.Owns(p) and PP and PP.HUD and PP.HUD.IsGameplayHUDVisible(p,true,true)
    end
    local nextPreviewCheck=0
    local function reportPreviewHidden(hidden)
        if util.NetworkStringToID("PP_SquadView.PreviewHidden")==0 then return end
        net.Start("PP_SquadView.PreviewHidden")
        net.WriteBool(hidden)
        net.SendToServer()
        V.PreviewHiddenSent=hidden or nil
        return true
    end

    if IsValid(V.Menu) then V.Menu:Remove() end
    V.OpenMenu=nil
    function V.SendGesture(held)
        if (V.NextCycle or 0)>RealTime() then return end
        V.NextCycle=RealTime()+math.max(1,V.Config.CycleCooldown)
        net.Start(held and "PP_SquadView.Fullscreen" or "PP_SquadView.Cycle") net.SendToServer()
    end
    local function inputBlocked(ply)
        local downed=PPReprint and PPReprint.IsDownedHUD and PPReprint.IsDownedHUD(ply)
        return PPChar.CapturingControl or gui.IsGameUIVisible() or gui.IsConsoleVisible() or (vgui.CursorVisible() and not downed)
    end
    local function eyeControl(ply,pressed)
        if not V.Owns(ply) then return end
        if inputBlocked(ply) then V.HeldAt=nil V.HoldTriggered=nil return true end
        if not pressed then
            if PPChar.AdmitEyeControl then PPChar.AdmitEyeControl(ply,false) end
            if V.HeldAt then if not V.HoldTriggered then V.SendGesture(false) end V.HeldAt=nil V.HoldTriggered=nil return true end
            return
        end
        local custom=PPChar.IsEyeControlBind and not PPChar.IsEyeControlBind("+zoom")
        if not custom and PP_Augmentations.WeaponOwnsZoom(ply) then return end
        if not V.CanObserve(ply) or not visible() then return true end
        if not V.HeldAt then
            if PPChar.AdmitEyeControl and PPChar.AdmitEyeControl(ply,true)~=true then return true end
            V.HeldAt=RealTime() V.HoldTriggered=false
        end
        return true
    end
    hook.Add("PP.Eyes.Control","PP.SquadView.EyeControl",eyeControl)
    hook.Add("PP.Eyes.ControlCancelled","PP.SquadView.EyeControlCancelled",function(ply)
        if ply==LocalPlayer() then V.HeldAt=nil V.HoldTriggered=nil end
    end)
    hook.Add("PlayerBindPress","PP.SquadView.Zoom",function(ply,bind,pressed)
        local matches=PPChar.IsEyeControlBind and PPChar.IsEyeControlBind(bind)
        if not PPChar.IsEyeControlBind then matches=bind and bind:lower():find("+zoom",1,true)~=nil end
        if matches then return eyeControl(ply,pressed) end
    end)
    hook.Add("Think","PP.SquadView.HoldZoom",function()
        if not V.HeldAt then return end
        if not V.CanObserve(LocalPlayer()) or inputBlocked(LocalPlayer()) then
            V.HeldAt=nil V.HoldTriggered=nil return
        end
        local down
        if PPChar.IsEyeControlDown then down=PPChar.IsEyeControlDown()
        else
            local binding=input.LookupBinding("+zoom")
            local key=binding and input.GetKeyCode(binding)
            down=key and key>0 and input.IsKeyDown(key)
        end
        if not V.HeldAt then return end
        if not down then
            if not V.HoldTriggered then V.SendGesture(false) end
            V.HeldAt=nil V.HoldTriggered=nil return
        end
        if not V.HoldTriggered and RealTime()-V.HeldAt>=V.Config.HoldTime then
            V.HoldTriggered=true V.SendGesture(true)
        end
    end)
    local function cameraOrigin(target)
        local eyes = target:EyePos()
        local center = target:WorldSpaceCenter()
        if target:InVehicle() and eyes:DistToSqr(target:GetPos()) > 16 then return eyes end
        -- La vue distante peut recevoir une position des yeux à l’origine du modèle.
        local height = target:OBBMaxs().z - target:OBBMins().z
        local offset = eyes.z - center.z
        if offset < height * 0.1 or offset > height then
            return center + target:GetUp() * (height * 0.18)
        end

        return LerpVector(0.55, center, eyes)
    end

    hook.Add("CalcView","PP.SquadView.FullscreenCamera",function()
        local target = V.AudioPlayer(LocalPlayer())
        if IsValid(target) and not V.Rendering then
            return {origin=cameraOrigin(target), angles=target:EyeAngles(), fov=target:GetFOV(),
                drawviewer=true, drawviewmodel=false}
        end
    end)
    hook.Add("PreDrawViewModel","PP.SquadView.FullscreenWeapon",function() if V.AudioPlayer(LocalPlayer()) then return true end end)
    function V.HideFirstPersonBodies(hidden)
        hidden=hidden or {}

        for _,key in ipairs({"CSPlayerModel","CSShadowModel","CSWeaponShadow"}) do
            local ent=DRC and DRC[key]
            if IsValid(ent) then hidden[ent]=ent:GetNoDraw() ent:SetNoDraw(true) end
        end
        return hidden
    end
    function V.RestoreFirstPersonBodies(hidden)
        for ent,old in pairs(hidden or {}) do if IsValid(ent) then ent:SetNoDraw(old) end end
    end
    hook.Add("ShouldDrawLocalPlayer","PP.SquadView.FullBody",function()
        if V.Rendering or V.AudioPlayer(LocalPlayer()) then return true end
    end)
    hook.Add("ShouldDisableLegs","PP.SquadView.FullBody",function()

        if V.Rendering or V.AudioPlayer(LocalPlayer()) then return true end
    end)

    hook.Remove("RenderScene","PP.SquadView.Render")
    hook.Add("PreRender","PP.SquadView.Render",function()
        if V.Rendering or (ARC9 and (ARC9.OverDraw or ARC9.RTScopeRender)) or render.GetRenderTarget()~=nil then return end
        local p=LocalPlayer()
        if not IsValid(p) then return end
        local target=p:GetNW2Entity("PP_SquadView.Target")
        -- Hors consultation, ne pas interroger les implants à chaque image.
        -- Si la cible sort de la PVS, garder la possibilité de signaler la
        -- réouverture du HUD pour que le serveur recommence à l'alimenter.
        if not IsValid(target) and not V.PreviewHiddenSent then
            frameTarget,frameLease=nil,nil
            return
        end
        if not visible(p) then
            frameTarget=nil frameLease=nil
            if not V.PreviewHiddenSent then
                local now=RealTime()
                if now>=nextPreviewCheck then
                    nextPreviewCheck=now+0.1
                    if V.Owns(p) and not p:GetNW2Bool("PP_SquadView.Fullscreen",false) then
                        reportPreviewHidden(true)
                    end
                end
            end
            return
        end
        if V.PreviewHiddenSent and reportPreviewHidden(false) then nextFrame=0 end
        if PP.HUD.IsTabletFocusActive and PP.HUD.IsTabletFocusActive(p) then
            frameTarget,frameLease,nextFrame=nil,nil,0
            return
        end
        if V.AudioPlayer(p) then frameTarget=nil frameLease=nil return end
        local now = RealTime()
        if not IsValid(target) or target:IsDormant() then frameTarget=nil frameLease=nil return end
        if (nextFrame or 0)>now then return end
        nextFrame=now+1/math.Clamp(V.Config.FPS,1,12)
        if not V.CanStream(p,target) then frameTarget=nil frameLease=nil return end
        rt=rt or GetRenderTargetEx("PP_SquadView_384x216_SeparateV2",384,216,RT_SIZE_LITERAL,
            MATERIAL_RT_DEPTH_SEPARATE,bit.bor(4,8,256,512),0,IMAGE_FORMAT_RGB888)
        mat=mat or CreateMaterial("PP_SquadView_SeparateV2","UnlitGeneric",{["$basetexture"]=rt:GetName(),["$ignorez"]=1,["$vertexcolor"]=1,["$vertexalpha"]=1})
        local oldRendering,oldTarget=V.Rendering,V.RenderTarget
        local hidden,pushed={},false
        local blend=render.GetBlend() local red,green,blue=render.GetColorModulation()
        local renderedLease={target=target,observerActor=V.Actor(p),targetActor=V.Actor(target)}
        V.Rendering=true V.RenderTarget=target
        local ok,err=xpcall(function()
            V.HideFirstPersonBodies(hidden)
            if PP_Augmentations and PP_Augmentations.RestoreLimbBones then PP_Augmentations.RestoreLimbBones(p) end
            p:InvalidateBoneCache()
            render.PushRenderTarget(rt) pushed=true
            render.Clear(0,0,0,255,true,true)
            local camera={origin=cameraOrigin(target),angles=target:EyeAngles(),fov=target:GetFOV(),x=0,y=0,w=384,h=216,
                aspect=16/9,viewid=VIEW_MONITOR,drawviewer=true,drawhud=false,drawviewmodel=false,dopostprocess=false,drawmonitors=false}
            if PPClientPerformance and PPClientPerformance.Fog and isfunction(PPClientPerformance.Fog.ApplyView) then camera=PPClientPerformance.Fog.ApplyView(camera) end
            local culling=PPPerformanceCulling
            if culling and culling.RenderEvaluationEnabled and culling.RenderEvaluationEnabled() then
                local rendered,failure=culling.WithRenderView(camera,"pp.squad.view","squad",{},function() render.RenderView(camera) end)
                if not rendered then error(failure,0) end
            else render.RenderView(camera) end
        end,debug.traceback)
        if pushed then render.PopRenderTarget() end
        render.SetStencilEnable(false) render.SuppressEngineLighting(false)
        render.MaterialOverride() render.BrushMaterialOverride() cam.IgnoreZ(false)
        render.SetBlend(blend) render.SetColorModulation(red,green,blue)
        V.RestoreFirstPersonBodies(hidden)
        p:InvalidateBoneCache()
        V.Rendering,V.RenderTarget=oldRendering,oldTarget
        frameLease=ok and V.LeaseCurrent(p,renderedLease) and renderedLease or nil
        frameTarget=frameLease and target or nil
        if not ok then nextFrame=RealTime()+5 ErrorNoHalt("[PP relais visuel] "..tostring(err).."\n") end
    end)
    hook.Add("PrePlayerDraw","PP.SquadView.HideCameraHead",function(ply)
        if V.Rendering and ply==V.RenderTarget or ply==V.AudioPlayer(LocalPlayer()) then return true end
    end)

    local context={}
    context.Visible=visible
    context.Frame=function()
        if frameLease and IsValid(frameTarget) and frameTarget==frameLease.target and not frameTarget:IsDormant()
            and V.LeaseCurrent(LocalPlayer(),frameLease) then return frameTarget,mat end
    end
    context.Reset=function()frameTarget=nil frameLease=nil nextFrame=0 if IsValid(V.Menu) then V.Menu:Remove() end end
    local function resetStream()
        context.Reset()
        if V.StopSoundLoops then V.StopSoundLoops() end
    end
    local function actorChanged(ply,actor)
        local me=LocalPlayer()
        local target=IsValid(me) and me:GetNW2Entity("PP_SquadView.Target")
        local selectedAccount=actor and IsValid(target) and target:UserID()==actor.user_id and target:SteamID64()==actor.steam_id
        local capturedAccount=actor and frameLease and frameLease.targetActor and frameLease.targetActor.user_id==actor.user_id and frameLease.targetActor.steam_id==actor.steam_id
        local suspended=V.LocalAudioSuspended
        local suspendedAccount=actor and suspended and suspended.targetActor.user_id==actor.user_id and suspended.targetActor.steam_id==actor.steam_id
        if ply==me or ply==target or selectedAccount or capturedAccount or suspendedAccount then
            local C=PP_Core and PP_Core.Critical
            if ply~=me and suspendedAccount and C and C.SameActor(suspended.targetActor,actor) then context.Reset()
            else resetStream() end
        end
    end
    hook.Add("PP_Critical_ActorChanged","PP.SquadView.ClientActor",actorChanged)
    hook.Add("PP_Critical_PeerActorChanged","PP.SquadView.ClientPeerActor",actorChanged)
    hook.Add("EntityRemoved","PP.SquadView.ClientTargetRemoved",function(ent,fullUpdate)
        local me=LocalPlayer()
        if ent==me then resetStream() return end
        if ent==V.LocalAudioTarget or ent==frameTarget or frameLease and ent==frameLease.target or IsValid(me) and ent==me:GetNW2Entity("PP_SquadView.Target") then
            if fullUpdate and V.SuspendSoundLoops then
                V.SuspendSoundLoops(frameLease and frameLease.observerActor,frameLease and frameLease.targetActor)
                context.Reset()
            else resetStream() end
        end
    end)
    return context
end}

