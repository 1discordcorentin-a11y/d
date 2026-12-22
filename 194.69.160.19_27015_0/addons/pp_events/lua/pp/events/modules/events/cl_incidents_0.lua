-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/cl_incidents.lua
local ME=PPMiniEvents
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local U=PP.UI
local C=ME.Config.GasLeak
local visions,impostors={},{}
local nextSmoke,nextVision,nextNoise,nextSwap=0,0,0,0
local flash,whisper
local drawImpostor
local gasSources = {}
local function register(gas)
    if IsValid(gas) and gas:GetClass() == "pp_minievent_gas" then gasSources[gas] = true end
end
local function rebuild()
    gasSources = {}
    for _, gas in ipairs(ents.FindByClass("pp_minievent_gas")) do gasSources[gas] = true end
end
local function remove(gas) gasSources[gas] = nil end
hook.Add("NetworkEntityCreated", "PPME.GasSources", register)
hook.Add("EntityRemoved", "PPME.GasSources", remove)
hook.Add("InitPostEntity", "PPME.GasSources", rebuild)
hook.Add("OnReloaded", "PPME.GasSources", rebuild)
hook.Add("PostCleanupMap", "PPME.GasSources", rebuild)

local sampled, viewer, amount
local function exposureForFrame()
    local frame, ply = FrameNumber(), LocalPlayer()
    if sampled ~= frame or viewer ~= ply then
        sampled, viewer = frame, ply
        amount = ME.GetGasHUDStrength()
    end
    return amount
end
local function removeModel(m) ME.RemoveGasModel(m) end
local function clear()
    if not flash and not whisper and not next(visions) and not next(impostors) then return end
    for _,v in ipairs(visions) do removeModel(v.model) end visions={}
    for _,v in pairs(impostors) do removeModel(v.model) end impostors={}
    hook.Remove("PrePlayerDraw", "PPME.GasImpostor")
    flash=nil
    if whisper then whisper:Stop() whisper=nil end
end
for _,event in ipairs({"ShutDown","PreCleanupMap","PPChar_CharacterMenuOpened","OnReloaded"}) do
    hook.Add(event,"PPME.Incidents",clear)
end
local function hudAllowed()
    return not gui.IsGameUIVisible() and (not PPChar or not PPChar.IsEntireHUDEnabled or PPChar.IsEntireHUDEnabled())
end
local function gasFX()
    if C.Hallucinations and C.Hallucinations.Enabled==false then return 0 end
    local amount = exposureForFrame()
    if amount <= 0 then return 0 end
    local mild=GetConVar("pp_raven_fx_intensity")
    return amount*(mild and mild:GetFloat()==0 and .35 or 1)
end
local function visiblePlayer(p)
    return IsValid(p) and p:IsPlayer() and p:Alive() and p~=LocalPlayer() and ME.InWorld(p)
        and not p:IsDormant() and not p:GetNoDraw() and p:GetColor().a>20
        and not ME.IsIncidentStaff(p) and not PPChar.ReadPlayerState(p, "PPChar_NoActiveCharacter", false)
        and not p:GetNWBool("CloakActive") and not p:GetNW2Bool("PP_Aug_Cloak")
        and not (PPPathfinder and PPPathfinder.IsInvisible and PPPathfinder.IsInvisible(p))
        and not p:GetNWBool("WZM_IsSleeping",false) and not p:GetNW2Bool("CH_AdvMedic_IsUnconscious",false)
end
local pool,nextPool={},0
local function models()
    if #pool>0 and CurTime()<nextPool then return pool end
    nextPool=CurTime()+60 pool={}
    local seen={}
    local function add(path)
        if not isstring(path) or seen[path] or not file.Exists(path,"GAME") then return end
        seen[path]=true pool[#pool+1]=path
    end
    for _,p in player.Iterator() do add(p:GetModel()) end
    for _,job in ipairs(Aden_DC and Aden_DC.JobList or {}) do
        if istable(job.model) then for _,path in ipairs(job.model) do add(path) end else add(job.model) end
    end
    for _,path in pairs(player_manager.AllValidModels()) do add(path) end
    if #pool==0 then add("models/Humans/Group01/male_07.mdl") end
    return pool
end
local function idle(m)
    local seq=m:SelectWeightedSequence(ACT_IDLE)
    if not seq or seq<0 then
        for _,name in ipairs({"idle_all_01","idle_subtle","idle","Idle01","idle_unarmed"}) do
            local found=m:LookupSequence(name)
            if found and found>=0 then seq=found break end
        end
    end
    if not seq or seq<0 then return false end
    m:ResetSequence(seq) m:SetCycle(math.Rand(0,1)) m:SetPlaybackRate(1)
    return true
end
local function buildModel(source,randomize)
    local available=models()
    local path=IsValid(source) and source:GetModel() or available[math.random(math.max(1,#available))]
    if not path then return end
    local m=ClientsideModel(path,RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    if not ME.GasModelHasBody(m) then
        m:Remove()
        if IsValid(source) then return end
        m=ClientsideModel("models/Humans/Group01/male_07.mdl",RENDERGROUP_OPAQUE)
        if not IsValid(m) then return end
    end
    m:SetNoDraw(true)
    if not idle(m) then m:Remove() return end
    ME.CopyGasAppearance(m,source)
    if randomize then ME.SafeGasRandomAppearance(m) end
    ME.SanitizeGasMaterials(m)
    if IsValid(source) then m:SetModelScale(source:GetModelScale(),0) end
    return m
end
local function groundPosition(p,distance)
    local a=Angle(0,p:EyeAngles().y+math.Rand(-65,65),0)
    local desired=p:GetPos()+a:Forward()*distance
    local tr=util.TraceLine({start=desired+Vector(0,0,100),endpos=desired-Vector(0,0,240),mask=MASK_SOLID,
        filter=function(ent) return not ent:IsPlayer() and not ent:IsNPC() end})
    if not tr.Hit or tr.HitSky or tr.StartSolid or tr.HitNormal.z<.65 then return end
    local sight=util.TraceLine({start=p:EyePos(),endpos=tr.HitPos+Vector(0,0,52),filter=p,mask=MASK_SOLID_BRUSHONLY})
    if sight.Hit then return end
    return tr.HitPos
end
local function apparition(p,strength)
    local pos=groundPosition(p,math.Rand(100,420))
    if not pos then return end
    local people={}
    for _,other in player.Iterator() do
        if other~=p and other:Alive() and ME.InWorld(other) and not ME.IsIncidentStaff(other) then people[#people+1]=other end
    end
    local source=#people>0 and math.random(2)==1 and people[math.random(#people)] or nil
    local m=buildModel(source,not IsValid(source))
    if not IsValid(m) then return end
    pos.z=pos.z-m:OBBMins().z+1
    m:SetPos(pos) m:SetAngles(Angle(0,(p:EyePos()-pos):Angle().y,0))
    local info=IsValid(source) and (PPChar.GetPresentationIdentity and PPChar.GetPresentationIdentity(source,p) or PPChar.GetPlayerCharacterInfo(source))
    local name=info and info.display_name or nil
    visions[#visions+1]={model=m,started=CurTime(),ends=CurTime()+math.Rand(3,7),name=name,
        branch=info and info.branch_name or "",rush=strength>.65 and math.random(3)==1}
    while #visions>math.Clamp((C.Hallucinations or {}).MaxModels or 3,1,4) do removeModel(table.remove(visions,1).model) end
end
local function swapIdentity(p,strength)
    if strength<.32 then return end
    local nearby,donors={},{}
    for _,other in player.Iterator() do
        if visiblePlayer(other) then
            donors[#donors+1]=other
            if p:GetPos():DistToSqr(other:GetPos())<1800^2 then nearby[#nearby+1]=other end
        end
    end
    if #nearby==0 or #donors<2 then return end
    local target=nearby[math.random(#nearby)] local source=donors[math.random(#donors)]
    if target==source then return end
    local m=buildModel(source,false) if not IsValid(m) then return end
    if impostors[target] then removeModel(impostors[target].model) end
    if not next(impostors) then hook.Add("PrePlayerDraw", "PPME.GasImpostor", drawImpostor) end
    impostors[target]={model=m,identity=source,ends=CurTime()+math.Rand(5,12),moved=CurTime()}
end
function ME.GetGasImpostor(p)
    local v=impostors[p]
    if v and IsValid(v.model) and v.ends>CurTime() and visiblePlayer(p) and visiblePlayer(v.identity)
        and gasFX()>0 and hudAllowed() then return v.identity end
end
function ME.ShouldHideGasOriginalLimbs(p)
    local v=impostors[p]
    return ME.GetGasImpostor(p)~=nil and v.drawnFrame==FrameNumber()
end
local noises={
    "weapons/knife/knife_hitwall1.wav","weapons/357/357_fire2.wav",
    "weapons/explode3.wav","ambient/creatures/town_child_scream1.wav",
    "ambient/creatures/town_scared_breathing1.wav","npc/zombie/zombie_pain6.wav",
    "ambient/voices/citizen_beaten3.wav",
}
local screams={"npc/stalker/go_alert2a.wav","npc/stalker/go_alert2.wav","ambient/creatures/town_child_scream1.wav"}
hook.Add("Think","PPME.GasVisuals",function()
    local p=LocalPlayer() if not IsValid(p) then clear() return end
    local strength = gasFX()
    if strength <= 0 and not next(gasSources) then clear() return end
    local visible = strength > 0 and hudAllowed()
    if not visible then clear() end
    for i=#visions,1,-1 do
        local v=visions[i]
        if not IsValid(v.model) or CurTime()>v.ends then removeModel(v.model) table.remove(visions,i)
        else v.model:FrameAdvance(FrameTime()) end
    end
    if next(impostors) then
        for target,v in pairs(impostors) do
            if CurTime()>v.ends or not IsValid(v.model) or not visiblePlayer(target) or not visiblePlayer(v.identity) then removeModel(v.model) impostors[target]=nil end
        end
        if not next(impostors) then hook.Remove("PrePlayerDraw", "PPME.GasImpostor") end
    end
    if strength>.15 and visible then
        if CurTime()>nextVision then
            nextVision=CurTime()+Lerp(strength,22,4)
            apparition(p,strength)
        end
        if CurTime()>nextSwap then nextSwap=CurTime()+math.Rand(9,19) swapIdentity(p,strength) end
        if CurTime()>nextNoise then
            nextNoise=CurTime()+Lerp(strength,28,6)
            local path=noises[math.random(#noises)]
            if file.Exists("sound/"..path,"GAME") then
                sound.Play(path,p:EyePos()+VectorRand()*math.Rand(70,240),75,math.random(60,105),.3+strength*.4)
            end
            if strength>.6 and math.random(3)~=1 then
                flash={started=CurTime(),ends=CurTime()+1.6,variant=math.random(3)}
                local scream=screams[math.random(#screams)]
                if file.Exists("sound/"..scream,"GAME") then sound.Play(scream,p:EyePos(),75,math.random(65,90),.8) end
            end
        end
    end
    if CurTime()<nextSmoke then return end nextSmoke=CurTime()+.15
    local eye = p:EyePos()
    for gas in pairs(gasSources) do
        if not IsValid(gas) then gasSources[gas] = nil continue end
        local pos = gas:GetPos()
        if pos:DistToSqr(eye)>2500^2 then continue end
        local emitter=ParticleEmitter(pos) if not emitter then continue end
        for i=1,2 do
            local particle=emitter:Add("particle/particle_smokegrenade",pos+VectorRand()*30+Vector(0,0,20))
            if particle then
                particle:SetVelocity(VectorRand()*25+Vector(0,0,18)) particle:SetDieTime(6)
                particle:SetStartAlpha(30) particle:SetEndAlpha(0)
                particle:SetStartSize(40) particle:SetEndSize(math.min(240,gas:GetGasRadius()*.75))
                particle:SetRoll(math.Rand(-180,180)) particle:SetColor(150,165,100)
                particle:SetCollide(true) particle:SetAirResistance(5)
            end
        end
        emitter:Finish()
    end
end)

hook.Remove("PostDrawOpaqueRenderables","PPME.GasImpostor")
hook.Remove("PrePlayerDraw", "PPME.GasImpostor")
drawImpostor = function(p,flags)
    if not ME.GetGasImpostor(p) then return end
    local v=impostors[p]
    local A=PP_Augmentations
    if A and A.RestoreLimbBones then A.RestoreLimbBones(p) end
    if ME.DrawGasModel(v.model,p,flags) then v.drawnFrame=FrameNumber() return true end

    removeModel(v.model) impostors[p]=nil
    if not next(impostors) then hook.Remove("PrePlayerDraw", "PPME.GasImpostor") end
end
hook.Add("RenderScreenspaceEffects","PPME.GasVision",function()
    local s=gasFX() if s<=0 or not hudAllowed() then return end
    U.Vision.Gas(s)
end)
hook.Add("PostDrawTranslucentRenderables","PPME.GasHallucination",function(depth,sky)
    if depth or sky or #visions == 0 or not hudAllowed() then return end
    local strength=gasFX() if strength<=0 then return end
    local old=render.GetBlend()
    for _,v in ipairs(visions) do
        if not IsValid(v.model) then continue end
        local alpha=math.Clamp(math.min((CurTime()-v.started)*2,(v.ends-CurTime())*2),0,1)
        render.SetBlend(alpha*(.5+strength*.5))
        if v.rush then

            local toward=LocalPlayer():GetPos()-v.model:GetPos()
            if toward:Length2D()>70 then
                local step=toward:GetNormalized()*FrameTime()*75
                step.z=0 v.model:SetPos(v.model:GetPos()+step)
            end
        end
        ME.DrawGasModel(v.model)
        if v.name then
            cam.Start3D2D(v.model:GetPos()+Vector(0,0,v.model:OBBMaxs().z+12),Angle(0,EyeAngles().y-90,90),.06)
                U.World.ActorLabel(v.name,v.branch,alpha)
            cam.End3D2D()
        end
    end
    render.SetBlend(old)
end)
hook.Add("HUDPaint","PPME.GasTerror",function()
    if not flash or not hudAllowed() or gasFX()<=0 then return end
    local t=CurTime()-flash.started
    if CurTime()>flash.ends then flash=nil return end
    local a=math.Clamp(math.min(t*9,(flash.ends-CurTime())*2),0,1)*gasFX()
    U.Vision.GasTerror(flash.variant,a)
end)
hook.Add("PostDrawHUD","PPME.GasTerrorMessage",function()
    if not flash or CurTime()>flash.ends or not hudAllowed() or gasFX()<=0 then return end
    local a=math.Clamp(math.min((CurTime()-flash.started)*9,(flash.ends-CurTime())*2),0,1)*gasFX()
    U.Vision.GasMessage(flash.variant==2 and "ILS PORTENT NOS VISAGES" or "NE TE RETOURNE PAS",a)
end)

hook.Add("HUDPaint","PPME.IncidentHUD",function()
    local p=LocalPlayer()
    if not IsValid(p) then return end
    local exposure = exposureForFrame()
    local inside = p:GetNWBool("PPME_InGas")
    local ends, seal = p:GetNWFloat("PPME_PowerRepairEnd",0), p:GetNWFloat("PPME_GasSealEnd",0)
    local now = CurTime()
    local target = next(gasSources) and p:GetNWEntity("PPME_GasSealTarget")
    if exposure <= 0 and not inside and ends <= now and seal <= now and not IsValid(target) then return end
    if not hudAllowed() or ME.IsIncidentStaff(p) or PPGM.EMP.LocalActive() then return end
    local entries
    local function add(title,detail,progress,color,icon,countdown)
        entries = entries or {}
        entries[#entries+1]={title=title,detail=detail,progress=progress,color=color,icon=icon,countdown=countdown}
    end
    if exposure>0 then
        add("Exposition neurotoxique",inside and "Quittez la zone · confusion et hallucinations progressives."
            or "Air sain · récupération en cours",exposure,"amber","alert")
    elseif inside and ME.GasProtected(p) then
        add("Protection respiratoire","Masque à gaz porté · filtration active",1,"text","oxygen")
    end
    if ends>now then
        add("Réparation du générateur","Restez près du panneau.",
            1-(ends-now)/math.max(1,ME.Config.PowerOutage.RepairDuration),"text","repair",math.ceil(ends-now).." s")
    end
    if IsValid(target) and target:GetClass()=="pp_minievent_gas" and target.GetRepairProgress then
        add("Scellement chimique","Restez près du dispositif.",target:GetRepairProgress(),"cyan","chemical_seal")
    elseif seal>now then
        add("Scellement chimique","Restez près du dispositif.",
            1-(seal-now)/math.max(1,p:GetNWFloat("PPME_GasSealDuration",30)),"text","chemical_seal",math.ceil(seal-now).." s")
    end
    if entries then U.HUD.IncidentStack(entries) end
end)
net.Receive("PPME.GeneratorTransition",function()
    local powered=net.ReadBool()
    local p=LocalPlayer()
    if not IsValid(p) or not ME.InWorld(p) then return end
    local c=ME.Config.PowerOutage
    util.ScreenShake(p:EyePos(),c.ShakeAmplitude,c.ShakeFrequency,c.ShakeDuration,c.ShakeRadius,true)
    surface.PlaySound(powered and "ambient/machines/thumper_startup1.wav" or "ambient/machines/thumper_shutdown1.wav")
end)

