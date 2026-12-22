-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/reprinting/cl_cinematic.lua
local R = PPReprint
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local U=PP.UI
if R.ReleaseSenses then R.ReleaseSenses() end
local dspOwned, previousDSP, lastDSP, lastPulse

local transientDSP={[15]=true,[24]=true,[30]=true,[31]=true}
local function baselineDSP(value) return transientDSP[value] and 0 or (value or 0) end
local function state()
    local ply = LocalPlayer()
    if not IsValid(ply) then return nil, 0 end
    return ply, R.PrintPhase(ply)
end
function R.GetSensoryStrength()
    local ply, phase = state()
    if phase < 2 then return 0 end
    local ends = R.PrintTime(ply, "ending", 0)
    if ends <= 0 then return phase == 2 and 1 or 0 end
    if CurTime() < ends then
        local started = R.PrintTime(ply, "started", CurTime())
        return Lerp(math.Clamp((CurTime()-started)/R.ActiveDuration(ply),0,1), 1, 0.45)
    end
    return 0.45 * math.Clamp((R.PrintTime(ply, "recovery", 0)-CurTime())/R.Config.RecoveryDuration, 0, 1)
end
function R.GetHearingGain()
    local angel = PPAngelReturn and PPAngelReturn.GetSensoryStrength and PPAngelReturn.GetSensoryStrength() or 0
    return 1 - math.max(R.GetSensoryStrength(), angel) * 0.7
end
local function restoreDSP()
    if dspOwned and IsValid(LocalPlayer()) then
        local cv = GetConVar("dsp_player")

        if not cv or cv:GetInt() == lastDSP or transientDSP[cv:GetInt()] then
            LocalPlayer():SetDSP(baselineDSP(previousDSP), true)
        end
    end
    dspOwned, previousDSP, lastDSP, lastPulse = nil, nil, nil, nil
end
R.ReleaseSenses = restoreDSP
hook.Add("ShutDown", "PPReprint.Senses", restoreDSP)
hook.Add("PreCleanupMap", "PPReprint.Senses", restoreDSP)
hook.Add("PPChar_CharacterMenuOpened", "PPReprint.Senses", restoreDSP)
hook.Add("InitPostEntity", "PPReprint.Senses", function()
    local p=LocalPlayer()
    local cv=GetConVar("dsp_player")
    if IsValid(p) and cv and transientDSP[cv:GetInt()] then p:SetDSP(0,true) end
end)
hook.Add("Think", "PPReprint.Senses", function()
    local strength = R.GetSensoryStrength()
    if strength <= 0 then if dspOwned then restoreDSP() end return end
    if not dspOwned then
        local cv = GetConVar("dsp_player")
        previousDSP = baselineDSP(cv and cv:GetInt())
        dspOwned = true
    end
    local desired = strength > 0.65 and 15 or (strength > 0.22 and 31 or 30)
    local cv = GetConVar("dsp_player")
    if lastDSP and cv and cv:GetInt() ~= lastDSP then

        previousDSP = baselineDSP(cv:GetInt())
    end
    if lastDSP ~= desired or (cv and cv:GetInt() ~= desired) then
        LocalPlayer():SetDSP(desired, false)
        lastDSP = desired
    end
    local ply, phase = state()
    local pulse = math.floor(CurTime() / (phase == 2 and 2.4 or 4))
    if pulse ~= lastPulse then
        lastPulse = pulse
        surface.PlaySound(phase == 2 and "buttons/blip1.wav" or "buttons/blip2.wav")
    end
end)
hook.Add("RenderScreenspaceEffects", "PPReprint.Senses", function()
    local strength = R.GetSensoryStrength()
    if strength <= 0 then return end
    local ply, phase = state()
    local elapsed = CurTime() - R.PrintTime(ply, "started", CurTime())
    local dark = phase == 2 and math.Clamp(1 - elapsed / 44, 0, 1) or 0
    U.Vision.Reprint(strength,dark)
end)
function R.CapsuleView(ply, fov, zfar)
    if not R.IsPrinting(ply) then return end
    local capsule = ply:GetNW2Entity("PPReprint_Capsule")
    if not IsValid(capsule) then return end
    local ang = capsule:LocalToWorldAngles(R.Config.CameraAngles or angle_zero)
    ang = Angle(ang.p + math.sin(CurTime()*0.7)*0.3, ang.y, math.sin(CurTime())*R.GetSensoryStrength()*0.5)
    return {origin=capsule:LocalToWorld(R.Config.CameraOffset or Vector(4,0,74)),
        angles=ang, fov=90, znear=1, zfar=zfar, drawviewer=false}
end
hook.Add("CalcVehicleView", "PPReprint.FirstPerson", function(_, ply, view)
    return R.CapsuleView(ply, view.fov, view.zfar)
end)
hook.Add("CalcView", "PPReprint.FirstPerson", function(ply, _, _, fov, _, zfar)
    return R.CapsuleView(ply, fov, zfar)
end)
hook.Add("PreDrawViewModel", "PPReprint.NoWeapon", function()
    if R.IsPrinting(LocalPlayer()) then return true end
end)

hook.Remove("HUDPaint", "PPReprint.Cinematic")
local function displayTime(data,deadline,duration,now)
    local remaining=math.max(0,deadline-now)
    data.remaining=math.ceil(remaining)
    data.progress=math.Clamp(1-remaining/math.max(.001,duration),0,1)
end

local function drawCinematic()
    local ply,phase=state()
    if phase==0 or not ply or gui.IsGameUIVisible() then return end
    local data={phase=phase,strength=R.GetSensoryStrength()}
    local now=CurTime()
    if phase==1 then
        data.queue=R.PrintTime(ply, "queue", 0)
    elseif phase==2 then
        local started=R.PrintTime(ply, "started", now)
        local ending=R.PrintTime(ply, "ending", 0)
        if ending<=started then ending=started+R.Config.Duration end
        local elapsed=math.max(0,now-started)
        local stage=R.GetStage(elapsed, ending - started)
        data.label,data.status=stage.label,stage.status
        displayTime(data,ending,ending-started,now)
    elseif phase==3 then
        displayTime(data,R.PrintTime(ply, "ending", 0)+R.Config.ExitGrace,R.Config.ExitGrace,now)
    elseif phase==4 then
        displayTime(data,R.PrintTime(ply, "recovery", 0),R.Config.RecoveryDuration,now)
    end
    U.HUD.ReprintFlow(data)
end
hook.Add("PostDrawHUD","PPReprint.Cinematic",function()
    U.DrawOverlay(drawCinematic)
end)

