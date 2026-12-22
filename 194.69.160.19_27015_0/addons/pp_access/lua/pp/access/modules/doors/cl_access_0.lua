-- oink.industries
-- lua source: addons/pp_access/lua/pp/access/modules/doors/cl_access.lua
PPAccess=PPAccess or {}
PPAccess.Client=PPAccess.Client or {scan=nil}
if not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local H=PP.UI.HUD
local C=PPAccess.Config
local function playStatusSound(status)
    local soundPath = status == "scanning" and PPAccess.FIMNetSound("scan",C.Sounds.scan)
        or status == "granted" and PPAccess.FIMNetSound("complete",C.Sounds.granted)
        or status == "denied" and C.Sounds.denied
    if not soundPath then return end

    if PP and PP.HUD and PP.HUD.Theme and isfunction(PP.HUD.Theme.PlayFileSound) then
        PP.HUD.Theme.PlayFileSound(soundPath, 0.18, 100, 42)
    elseif IsValid(LocalPlayer()) then
        LocalPlayer():EmitSound(soundPath, 42, 100, 0.18, CHAN_AUTO)
    end
end

net.Receive("pp_access_scan", function()
    local payload = net.ReadTable() or {}
    payload.start = CurTime()
    payload.duration = math.max(.001,tonumber(payload.duration) or 1)
    payload.finish = payload.start + payload.duration + (payload.status=="scanning" and .12 or .55)
    PPAccess.Client.scan = payload
    playStatusSound(payload.status)
end)

function PPAccess.GetScanHUDRect()
    local data=PPAccess.Client.scan
    local layout=data and CurTime()<data.finish and H.GetRect("access")
    if layout then return layout.x,layout.y,layout.w,layout.h end
end

hook.Remove("HUDPaint","PPAccess_HUDPaint")
function PPAccess.DrawScanNotice()
    local data=PPAccess.Client.scan
    if not data then return end
    local now=CurTime()
    if now>=data.finish then PPAccess.Client.scan=nil return end
    local denied=data.status=="denied"
    local granted=data.status=="granted"
    local title=denied and "ACCÈS REFUSÉ" or granted and (data.hackedAccess and "ACCÈS COMPROMIS" or "ACCÈS AUTORISÉ")
        or "ANALYSE D’ACCÈS"
    local detail=denied and tostring(data.reason or "Autorisation insuffisante")
        or granted and tostring(data.hackedAccess and (data.label or "") or data.levelLabel or data.label or "") or nil
    local tint=denied and "danger" or data.hackedAccess and "amber" or granted and "success" or "cyan"
    local icon=denied and "alert" or granted and "granted" or "scan"
    local remaining=data.duration-(now-data.start)
    return H.FIMNetBanner("access",title,detail,tint,icon,nil,math.Clamp((data.finish-now)/.22,0,1),
        nil,data.status=="scanning" and H.FIMNetProgress(remaining,data.duration) or nil)
end

local scannerMaterial=CreateMaterial("pp_fimnet_scan_projection_v4","UnlitGeneric",{
    ["$basetexture"]="color/white",["$translucent"]=1,["$additive"]=1,
    ["$vertexalpha"]=1,["$vertexcolor"]=1,["$nocull"]=1
})
local sensors = PP.UI.Themes.sensors
local edge, core, guide, grain = Color(0,0,0), Color(0,0,0), Color(0,0,0), Color(0,0,0)
local function syncSensors(group)
    if group and group ~= "sensors" then return end
    for target, source in pairs({[edge]=sensors.scanEdge, [core]=sensors.scanCore, [guide]=sensors.scanGuide, [grain]=sensors.scanGrain}) do
        target.r, target.g, target.b = source.r, source.g, source.b
    end
end
syncSensors()
hook.Add("PP.UI.ThemeChanged","pp/access/scan-theme",syncSensors)
local projectionUp=Vector(0,0,1)
local maxRangeSqr,maxViewRangeSqr=290*290,950*950
local flare = Material("pp_ui/effects/optique.png","smooth mips")
local soft = Material("sprites/light_glow02_add")
local lastFrame,rayBudget
local function contactDepth(scan,source,center,side,radius,now,close)
    local frame=FrameNumber()
    if frame~=lastFrame then lastFrame,rayBudget=frame,42 end
    local samples=close and 10 or 4
    if scan.profile and now<(scan.nextContact or 0) then return scan.profile end
    if rayBudget<samples+1 then return scan.profile end
    rayBudget=rayBudget-samples-1
    scan.nextContact=now+(close and .033 or .075)
    local p=scan.profile or {line={}}
    scan.profile=p
    local pad=(center-source):GetNormalized()*2
    local ray=scan.ray or {mask=MASK_SHOT}
    scan.ray=ray
    ray.start=source+pad
    p.count=samples
    for j=0,samples do
        local point=center+side*((j/samples*2-1)*radius)
        local direction=point-ray.start
        local size=direction:Length()
        ray.endpos=point+direction:GetNormalized()*13
        local hit=util.TraceLine(ray)
        local depth=not hit.StartSolid and hit.Hit and math.max(0,ray.start:Distance(hit.HitPos)-.48)
        -- Limiter la nappe à la première surface. À défaut, suivre la silhouette
        -- quand le client ne dessine pas son propre modèle.
        local profile=1-.76*((j/samples*2-1)^2)
        local contour=math.max(0,size-profile*math.min(8,size*.25))
        p[j]=math.Clamp(((depth or contour)+2)/math.max(1,size+2),.04,1.08)
    end
    return p
end
local scans={}
local worldHook="PPAccess_DoorScanVolume"

local function scannerHead(scan,eyes,firstPerson)
    local actor=scan.actor
    if firstPerson then return eyes-projectionUp*4 end
    local model=actor:GetModel()
    if scan.headModel~=model then
        scan.headModel=model
        scan.headBone=actor:LookupBone("ValveBiped.Bip01_Head1")
    end
    local matrix=scan.headBone and actor:GetBoneMatrix(scan.headBone)
    local head=matrix and matrix:GetTranslation()
    if head and head:DistToSqr(eyes)<=24*24 then return head+projectionUp*3 end
    return eyes
end

local function projectionVertex(position,alpha)
    mesh.Position(position)
    mesh.Color(sensors.scanMesh.r,sensors.scanMesh.g,sensors.scanMesh.b,math.floor(alpha+.5))
    mesh.TexCoord(0,0,0)
    mesh.AdvanceVertex()
end

local function projectionQuad(a,b,c,d,aa,ab,ac,ad)
    projectionVertex(a,aa)
    projectionVertex(b,ab)
    projectionVertex(c,ac)
    projectionVertex(a,aa)
    projectionVertex(c,ac)
    projectionVertex(d,ad)
end

local function projectionSheet(source,contact,side,span,alpha,profile,pulse)
    local n=profile.count
    local startA=source-side*.66
    local targetA=LerpVector(profile[0],source,contact-side*span)
    local across=side*(span*2/n)
    local thickness=projectionUp*2.35
    local first=contact-side*span
    local previous=0
    local half
    render.SetMaterial(scannerMaterial)
    mesh.Begin(MATERIAL_TRIANGLES,n*6)
    for i=1,n do
        local fraction=i/n
        local startB=source+side*((fraction-.5)*1.32)
        local targetB=LerpVector(profile[i],source,first+across*i)
        local brightness=math.sin(fraction*math.pi)^.55
        projectionQuad(startA,startB,targetB,targetA,alpha*previous*27,alpha*brightness*27,
            alpha*brightness*39,alpha*previous*39)
        local left,right=previous*alpha*91*pulse,brightness*alpha*91*pulse
        projectionQuad(targetA+thickness,targetB+thickness,targetB,targetA,0,0,right,left)
        projectionQuad(targetA,targetB,targetB-thickness,targetA-thickness,left,right,0,0)
        if i==n/2 then half=targetB end
        profile.line[i]=targetA
        previous,startA,targetA=brightness,startB,targetB
    end
    mesh.End()
    profile.line[n+1]=targetA
    for i=1,n do
        local k=math.sin((i-.5)/n*math.pi)^.42
        local a,b=profile.line[i],profile.line[i+1]
        if a:DistToSqr(b) < 169 then
            edge.a=alpha*k*76*pulse
            render.DrawBeam(a,b,1.65,0,1,edge)
            core.a=alpha*k*251
            render.DrawBeam(a,b,.36,0,1,core)
        end
    end
    return half
end

local function scannerSweep(scan,now,viewer,viewOrigin)
    local actor,source=scan.actor,scan.source
    if not IsValid(actor) or actor:IsDormant() or not actor:Alive() or actor:GetNoDraw() then return end
    local eyes=actor:EyePos()
    if eyes:DistToSqr(source)>maxRangeSqr or viewOrigin:DistToSqr(source)>maxViewRangeSqr then return end
    local progress=math.Clamp((now-scan.start)/scan.duration,0,1)
    local alpha=math.Clamp(math.min(progress*26,(1-progress)*12),0,1)
    if alpha<=0 then return end

    local firstPerson=actor==viewer and not actor:ShouldDrawLocalPlayer()
    local head=scannerHead(scan,eyes,firstPerson)
    local delta=head-source
    local horizontal=math.sqrt(delta.x*delta.x+delta.y*delta.y)
    local forward=horizontal>=1 and Vector(delta.x/horizontal,delta.y/horizontal,0) or actor:GetForward()
    local side=Vector(-forward.y,forward.x,0)
    local origin=actor:GetPos()
    local mins,maxs=actor:OBBMins(),actor:OBBMaxs()
    local foot=Vector(origin.x,origin.y,math.min(origin.z+mins.z+3,head.z-8))
    local bodyRadius=math.Clamp(math.max(maxs.x-mins.x,maxs.y-mins.y)*.5,10,22)
    local sweep=.5-.5*math.cos(math.pi*math.Clamp((progress-.025)/.93,0,1))
    local span=bodyRadius*(.49+.50*math.sin(math.pi*sweep)^.52)
    local contact=LerpVector(sweep,head,foot)
    local near=viewOrigin:DistToSqr(source)<450^2
    local profile=contactDepth(scan,source,contact,side,span,now,near)
    if not profile then return end
    local reduced=PP.UI.ReducedMotion()
    local pulse=reduced and 1 or .94+.06*math.cos(progress*math.pi*7)
    if firstPerson then alpha=alpha*.78 end
    local middle=projectionSheet(source,contact,side,span,alpha,profile,pulse)
    guide.a=alpha*124*pulse
    render.DrawBeam(source-side*.9,source+side*.9,.52,0,1,guide)
    if not reduced then
        local line=math.floor((progress*4%1)*profile.count)+1
        local p=profile.line[line]
        local along=(progress*18)%1
        grain.a=alpha*65
        render.DrawBeam(LerpVector(along*.89,source,p),LerpVector(along*.89+.06,source,p),.19,0,1,grain)
    end
    render.SetMaterial(soft)
    edge.a=alpha*145
    render.DrawSprite(source,11,11,edge)
    core.a=alpha*226*pulse
    render.DrawSprite(source,3.8,3.8,core)
    if not flare:IsError() then
        render.SetMaterial(flare)
        guide.a=alpha*204*pulse
        render.DrawSprite(source,23,5.75,guide)
        if near and not firstPerson then
            core.a=alpha*115
            render.DrawSprite(middle,span*1.9,4,core)
        end
    end
end

local function drawWorldScans(depth,sky,sky3D)
    if depth or sky or sky3D or render.GetRenderTarget()~=nil then return end
    if ARC9 and (ARC9.OverDraw or ARC9.RTScopeRender) or PP_SquadView and PP_SquadView.Rendering then return end
    local now=CurTime()
    local viewer,viewOrigin=LocalPlayer(),EyePos()
    for index=#scans,1,-1 do
        local scan=scans[index]
        if now>=scan.start+scan.duration or not IsValid(scan.actor) then table.remove(scans,index)
        else scannerSweep(scan,now,viewer,viewOrigin) end
    end
    if #scans==0 then hook.Remove("PostDrawTranslucentRenderables",worldHook) end
end

hook.Remove("PostDrawTranslucentRenderables",worldHook)
hook.Add("PreCleanupMap",worldHook,function()
    scans={}
    PPAccess.Client.scan=nil
    hook.Remove("PostDrawTranslucentRenderables",worldHook)
end)
net.Receive("pp_access_pulse",function()
    local source,actor,duration=net.ReadVector(),net.ReadEntity(),net.ReadUInt(12)*.001
    if not IsValid(actor) or not actor:IsPlayer() or duration<.12 or duration>4 then return end
    local start=CurTime()
    for index=#scans,1,-1 do
        if scans[index].actor==actor then table.remove(scans,index) break end
    end
    if #scans>=16 then table.remove(scans,1) end
    if #scans==0 then hook.Add("PostDrawTranslucentRenderables",worldHook,drawWorldScans) end
    scans[#scans+1]={actor=actor,source=source,start=start,duration=duration}
    if actor~=LocalPlayer() and EyePos():DistToSqr(source)<=460*460 then
        sound.Play(PPAccess.FIMNetSound("scan",C.Sounds.scan),source,64,100,.42)
    end
end)

