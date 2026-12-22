-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/cl_effects.lua
local A=PP_Augmentations
if not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local V=PP.UI.Vision
local lastMode
local function readMode(ply)
    if not A.Powered(ply) or ply:InVehicle() or not A.OwnsZoom(ply) then return 0 end
    if A.ReadState(ply,"PP_Aug_EyeBattery","Float",100)<=0 or A.ReadState(ply,"PP_Aug_EyeCooldown","Bool",false) then return 0 end
    return A.ReadState(ply,"PP_Aug_EyeMode","Int",0)
end

local function enabled(ply)
    ply=ply or LocalPlayer()
    if PP and PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(ply) then return 0 end
    return readMode(ply)
end

A.GetActiveEyeMode=enabled

local oldCleanup=hook.GetTable().ShutDown and hook.GetTable().ShutDown["PP.Augmentations.LampCleanup"]
if isfunction(oldCleanup) then oldCleanup() end
hook.Remove("ShutDown","PP.Augmentations.LampCleanup")
local function modeSend(mode)
    net.Start("PP_Aug_Eye") net.WriteUInt(mode,3) net.SendToServer()
end
local function eyeControl(ply,pressed)
    if not A.OwnsZoom(ply) then return end

    local explicit=PPChar and PPChar.IsEyeControlBind and not PPChar.IsEyeControlBind("+zoom")
    if not pressed or not explicit and A.WeaponOwnsZoom(ply) then return end
    if not A.Powered(ply) or gui.IsGameUIVisible() or vgui.CursorVisible() then return true end
    if (A.NextEyePress or 0)>RealTime() then return true end
    if PPChar and PPChar.AdmitEyeControl and not PPChar.AdmitEyeControl(ply,true) then return true end
    A.NextEyePress=RealTime()+0.25
    local def=A.Items[6][A.EyeID(ply)]
    local current=A.ReadState(ply,"PP_Aug_EyeMode","Int",0)
    for offset=1,#A.EyeModes+1 do
        local nextMode=(current+offset)%(#A.EyeModes+1)
        if nextMode==0 or def.Parameters[A.EyeModes[nextMode][1]] then modeSend(nextMode) break end
    end
    return true
end
hook.Add("PP.Eyes.Control","PP.Augmentations.Zoom",eyeControl)
hook.Add("PlayerBindPress","PP.Augmentations.Zoom",function(ply,bind,pressed)
    if PPChar and PPChar.IsEyeControlBind then
        if not PPChar.IsEyeControlBind(bind) then return end
    elseif not bind or not bind:lower():find("+zoom",1,true) then return end
    return eyeControl(ply,pressed)
end)
hook.Add("Think","PP.Augmentations.Eyes",function()
    local ply=LocalPlayer()
    local mode=readMode(ply)
    if mode==lastMode then return end
    if lastMode~=nil and V.IsPrimaryView(ply)
        and (not PP.HUD or not PP.HUD.IsGameplayHUDVisible or PP.HUD.IsGameplayHUDVisible(ply)) then
        surface.PlaySound(mode==0 and "buttons/button19.wav" or "buttons/button14.wav")
    end
    lastMode=mode
end)
hook.Add("PP_Critical_ActorChanged","PP.Augmentations.Eyes",function(ply)
    if ply==LocalPlayer() then lastMode=nil end
end)
local unitsPerMeter=tonumber(PP_Core and PP_Core.Config and PP_Core.Config.UnitsPerMeter) or 52.4934
local visionRange=100*unitsPerMeter
local visionRangeSquared=visionRange*visionRange
hook.Add("RenderScreenspaceEffects","PP.Augmentations.Eyes",function()
    local ply=LocalPlayer()
    local mode=enabled(ply)
    if mode==2 then
        local pf = PPPathfinder
        local range = pf and pf.Config and pf.Config.MaxDistanceHUD or visionRange
        V.ThermalView(ply,A.ReadState(ply,"PP_Aug_EyeBattery","Float",100),range)
    elseif mode==3 and V.CanApplyOperatorVision(ply) then
        V.ImplantVision(mode)
    end
end)
local targets,nextScan,scanMode={},0
hook.Add("PreDrawHalos","PP.Augmentations.Eyes",function()
    local ply=LocalPlayer()
    local mode=enabled(ply)
    if mode~=3 then
        scanMode=nil
        return
    end
    if not V.CanApplyOperatorVision(ply) then return end
    local origin=ply:GetPos()
    local now=RealTime()
    if scanMode~=mode or now>=nextScan then
        nextScan,scanMode,targets=now+0.15,mode,{}
        for _,ent in ipairs(ents.FindInSphere(origin,visionRange)) do
            if ent==ply or not (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) then continue end
            if ent:GetNoDraw() or ent:GetColor().a<50 or ent:GetNWBool("CloakActive") or ent:GetNW2Bool("PP_Aug_Cloak") then continue end
            if PPPathfinder and PPPathfinder.IsInvisible(ent) then continue end
            if ent:IsPlayer() and not ent:Alive() then continue end
            if ent:GetVelocity():Length2D()<3 and not (ent:IsPlayer() and ent:IsSpeaking()) then continue end
            targets[#targets+1]=ent
        end
    end
    local valid={}
    for _,ent in ipairs(targets) do
        if IsValid(ent) and origin:DistToSqr(ent:GetPos())<=visionRangeSquared
            and not (PPSensors and PPSensors.Hidden(ent)) then valid[#valid+1]=ent end
    end
    V.ImplantTargets(valid,mode)
end)
hook.Remove("HUDPaint","PP.Augmentations.StatusHUD")
hook.Add("PreCleanupMap","PP.Augmentations.LampCleanup",function() targets={} scanMode=nil end)

