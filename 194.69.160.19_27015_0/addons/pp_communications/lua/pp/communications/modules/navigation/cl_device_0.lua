-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/navigation/cl_device.lua
return function(context)
local PF, SafeCall, StartsWith = context.PF, context.SafeCall, context.StartsWith
local GetCharacterInfo, SafeTrim, SanitizeWaypointName = context.GetCharacterInfo, context.SafeTrim, context.SanitizeWaypointName
if not PP or not PP.UI or not PP.UI.Loaded then include("darkrp/gamemode/core/ui/bootstrap.lua") end
local U=PP.UI

PF.Config.Colors=U.OpticsPalette()
local function Theme() return U.HUDTheme end

local function PlayUISound(key, volume, pitch)
    local T = Theme()
    if T and T.PlaySound then T.PlaySound(key, volume, pitch) return end
    local snd = {
        Open = "buttons/lightswitch2.wav",
        Close = "buttons/button16.wav",
        Tick = "buttons/blip1.wav",
        Alert = "buttons/button10.wav"
    }
    PP_PlayInteractionSound(snd[key] or snd.Tick, volume, pitch)
end

hook.Remove("Initialize","PPPathfinder_CreateFonts")
hook.Remove("OnScreenSizeChanged","PPPathfinder_RecreateFonts")

local PF_State = {
    Active = false,
    Battery = 100,
    Cooldown = false,
    LastZoomPress = 0,
    LastPressStarted = 0,
    SonarPulse = 0,
    ThermalActive = false,
    TurningOff = false,
    TurningOn = false,
    TurnAnimStart = 0,
    PulsedEntities = {},
    WaypointCache = {},
    NextWaypointCache = 0
}
local PF_Menu

local function LocalAuthorized()
    local ply = LocalPlayer()
    return IsValid(ply) and PF.IsAuthorized(ply)
end

local function LocalIncapacitated()
    local ply = LocalPlayer()
    return not IsValid(ply) or not ply:Alive()
        or (PPGM and PPGM.EMP and PPGM.EMP.LocalActive())
        or (PP_Augmentations and not PP_Augmentations.CanOperate(ply))
end

local function LocalBeaconEquipped()
    local ply = LocalPlayer()
    local wep = IsValid(ply) and ply:GetActiveWeapon()
    return IsValid(wep) and wep:GetClass() == "weapon_pp_gps_beacon"
end

local function DisableDevice(silent, keepBeaconMenu)
    if IsValid(PF_Menu) and not (keepBeaconMenu and PF_Menu.PPBeaconMenu) then PF_Menu:Close() end
    if not PF_State.Active and not PF_State.TurningOn and not PF_State.TurningOff then return end
    PF_State.Active = false
    PF_State.ThermalActive = false
    PF_State.TurningOn = false
    PF_State.TurningOff = true
    PF_State.TurnAnimStart = CurTime()
    if not silent then PlayUISound("Close", 0.45, 92) end
end

local function EnableDevice()
    if LocalIncapacitated() or PF_State.Active or PF_State.Cooldown then return end
    PF_State.Active = true
    PF_State.TurningOn = true
    PF_State.TurningOff = false
    PF_State.TurnAnimStart = CurTime()
    PlayUISound("Open", 0.45, 106)
end

local function IsUseDown(ply)
    if IsValid(ply) and ply.KeyDown and ply:KeyDown(IN_USE) then return true end
    local binding = input.LookupBinding("+use")
    if binding then
        local code = input.GetKeyCode(binding)
        if code and code > 0 and input.IsButtonDown(code) then return true end
    end
    return input.IsButtonDown(KEY_E)
end

local function IsArc9UseZoomBlocked(ply)
    if PPChar and PPChar.IsEyeControlBind and not PPChar.IsEyeControlBind("+zoom") then return false end
    ply = ply or LocalPlayer()
    if not IsValid(ply) then return false end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return false end
    if not wep.ARC9 and not StartsWith(string.lower(tostring(wep:GetClass() or "")), "arc9_") then return false end
    return IsUseDown(ply) or input.IsKeyDown(KEY_LALT) or input.IsKeyDown(KEY_RALT)
end

local function CancelPendingToggle()
    if timer.Exists("PPPathfinder_ToggleCheck") then timer.Remove("PPPathfinder_ToggleCheck") end
end

local function IsZoomDown()
    if IsArc9UseZoomBlocked(LocalPlayer()) then return false end
    if PPChar and PPChar.IsEyeControlDown then return PPChar.IsEyeControlDown() end
    local binding = input.LookupBinding("+zoom")
    if binding then
        local code = input.GetKeyCode(binding)
        if code and code > 0 then return input.IsButtonDown(code) end
    end
    return input.IsButtonDown(KEY_B)
end

local function IsDrawableTarget(ent, includeRagdolls)
    if not IsValid(ent) then return false end
    if ent == LocalPlayer() then return false end
    if ent:IsPlayer() and not ent:Alive() then return false end
    if PF.IsInvisible(ent) then return false end
    if ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() then return true end
    if includeRagdolls and ent:GetClass() == "prop_ragdoll" then return true end
    return false
end

local function RebuildWaypointCache()
    PF_State.WaypointCache = {}
    for class in pairs(PF.Config.WaypointClasses) do
        for _, ent in ipairs(ents.FindByClass(class)) do
            if IsValid(ent) then PF_State.WaypointCache[#PF_State.WaypointCache + 1] = ent end
        end
    end
end

local function GetCachedEntities()
    return U.Vision.OpticCandidates(LocalPlayer(), PF.Config.MaxDistanceHUD)
end

local function GetCachedWaypoints()
    if CurTime() >= PF_State.NextWaypointCache then
        PF_State.NextWaypointCache = CurTime() + 0.50
        RebuildWaypointCache()
    end
    return PF_State.WaypointCache
end

local function FindLookedWaypoint()
    local ply = LocalPlayer()
    if not IsValid(ply) then return nil end
    return PF.FindLookedMarker(ply)
end

local function OpenPathfinderMenu(beacon)
    if not (PP and PP.UI and PP.UI.Loaded) then include("darkrp/gamemode/core/ui/bootstrap.lua") end
    beacon = beacon == true and LocalBeaconEquipped()
    if LocalIncapacitated() or not (beacon or LocalAuthorized()) then return end

    if IsValid(PF_Menu) then PF_Menu:Close() end
    local targetWaypoint = FindLookedWaypoint()
    local frame = PP.UI.BeaconEditor({
        title = beacon and "Balise GPS" or "Pathfinder",
        editing = targetWaypoint and true or false,
        name = targetWaypoint and PF.GetMarkerName(targetWaypoint) or (beacon and "Balise GPS" or "Balise de reconnaissance")
    }, function(action, value)
        if action == "remove" then
            net.Start("PF_RemoveWaypoint")
        else
            net.Start(action == "rename" and "PF_RenameWaypoint" or "PF_ToggleWaypoint")
            net.WriteString(SanitizeWaypointName(value))
        end
        net.SendToServer()
    end)
    PF_Menu = frame
    frame.PPBeaconMenu = beacon
    frame.OnClose = function(panel)
        if PF_Menu == panel then PF_Menu = nil end
    end
end

function PF.OpenBeaconMenu()
    if LocalBeaconEquipped() then OpenPathfinderMenu(true) end
end

net.Receive("PPPF_Sound", function()
    local kind = net.ReadString()
    if kind == "add" then PlayUISound("Open", 0.45, 112)
    elseif kind == "remove" then PlayUISound("Close", 0.45, 94)
    elseif kind == "fail" then PlayUISound("Alert", 0.45, 82)
    else PlayUISound("Tick", 0.35, 120) end
end)

local function eyeControl(ply,pressed)
    if not IsValid(ply) then return end

    if PP_Augmentations and (PP_Augmentations.OwnsZoom(ply) or PP_Augmentations.EyeID(ply)==6) then return end
    if not pressed then
        if PPChar and PPChar.AdmitEyeControl then PPChar.AdmitEyeControl(ply,false) end
        return
    end

    if IsArc9UseZoomBlocked(ply) then
        PF_State.LastZoomPress = 0
        PF_State.LastPressStarted = 0
        PF_State.ThermalActive = false
        CancelPendingToggle()
        return nil
    end

    if not LocalAuthorized() then

        local weapon=ply:GetActiveWeapon()
        if IsValid(weapon) and weapon.ARC9 then return end
        local model = string.lower(tostring(ply:GetModel() or ""))
        if PF.Config.ZoomPassThroughModels[model] then return false end
        return PF.Config.Input.BlockUnauthorizedZoom == true
    end

    if LocalIncapacitated() then
        DisableDevice(true)
        CancelPendingToggle()
        return true
    end

    if PF_State.TurningOff or PF_State.TurningOn or (PF_State.Cooldown and PF_State.Battery < PF.Config.Battery.CooldownResumeAt) then
        if PF_State.Cooldown then PlayUISound("Alert", 0.35, 85) end
        return true
    end

    if PPChar and PPChar.AdmitEyeControl and not PPChar.AdmitEyeControl(ply,true) then return true end
    local now = CurTime()
    local isDoubleTap = (now - PF_State.LastZoomPress) < PF.Config.Input.DoubleTapWindow
    PF_State.LastPressStarted = now

    if isDoubleTap then
        PF_State.LastZoomPress = 0
        CancelPendingToggle()
        if PF_State.Active then
            OpenPathfinderMenu()
        else
            EnableDevice()
            timer.Simple(0.40, function()
                if LocalAuthorized() and PF_State.Active then OpenPathfinderMenu() end
            end)
        end
    else
        PF_State.LastZoomPress = now
        if not PF_State.Active and not PF_State.Cooldown then
            EnableDevice()
        elseif PF_State.Active then
            timer.Create("PPPathfinder_ToggleCheck", math.max(PF.Config.Input.HoldThermalDelay, PF.Config.Input.DoubleTapWindow + 0.03), 1, function()
                if not IsZoomDown() and PF_State.Active then DisableDevice(false) end
            end)
        end
    end

    return true
end
hook.Add("PP.Eyes.Control","PPPathfinder_Input",eyeControl)
hook.Add("PP.Eyes.ControlCancelled","PPPathfinder_Input",function()
    PF_State.LastZoomPress=0 PF_State.LastPressStarted=0 PF_State.ThermalActive=false
    CancelPendingToggle()
end)
hook.Add("PlayerBindPress","PPPathfinder_Input",function(ply,bind,pressed)
    if PPChar and PPChar.IsEyeControlBind then
        if not PPChar.IsEyeControlBind(bind) then return end
    elseif not bind or not string.find(bind,"+zoom",1,true) then return end
    return eyeControl(ply,pressed)
end)

local function deviceIdle()
	return not PF_State.Active and not PF_State.TurningOn and not PF_State.TurningOff
		and not PF_State.Cooldown and PF_State.Battery == 100 and not IsValid(PF_Menu)
		and (PF_State.LastZoomPress == 0 or CurTime() - PF_State.LastZoomPress >= PF.Config.Input.DoubleTapWindow)
end

hook.Add("Think", "PPPathfinder_Logic", function()
	if deviceIdle() then
		PF.SetStatusNeeded("appareil", false)
		return
	end
    if LocalIncapacitated() then
        PF.SetStatusNeeded("appareil", false)
        DisableDevice(true)
        CancelPendingToggle()
        PF_State.LastZoomPress = 0
        PF_State.LastPressStarted = 0
        return
    end

    if not LocalAuthorized() then
        PF.SetStatusNeeded("appareil", false)
        DisableDevice(true, LocalBeaconEquipped())
        return
    end

    if IsArc9UseZoomBlocked(LocalPlayer()) then
        PF_State.ThermalActive = false
        CancelPendingToggle()
        PF_State.LastZoomPress = 0
    end

    local now = CurTime()
    if PF_State.TurningOn and now > PF_State.TurnAnimStart + 0.5 then PF_State.TurningOn = false end
    if PF_State.TurningOff and now > PF_State.TurnAnimStart + 0.5 then PF_State.TurningOff = false end

    if PF_State.Active and IsZoomDown() and (now - PF_State.LastPressStarted) > PF.Config.Input.HoldThermalDelay then
        PF_State.ThermalActive = true
        if timer.Exists("PPPathfinder_ToggleCheck") then timer.Remove("PPPathfinder_ToggleCheck") end
    else
        PF_State.ThermalActive = false
    end

    local depleted,recovered
    PF_State.Battery,PF_State.Cooldown,depleted,recovered =
        PF.StepBattery(PF_State.Battery,PF_State.Cooldown,PF_State.Active,FrameTime())
    if depleted then
        DisableDevice(true)
        PP_PlayInteractionSound("ambient/energy/spark1.wav", 0.24)
    elseif recovered then
        PlayUISound("Open", 0.35, 122)
    end

	local needed = PF.DeviceStatusNeeded(PF_State, now)
	if needed then
		local eyes = PP_Augmentations and PP_Augmentations.OwnsZoom and PP_Augmentations.OwnsZoom(LocalPlayer())
		needed = not eyes and not gui.IsGameUIVisible()
			and (not PP.HUD or not PP.HUD.IsGameplayHUDVisible or PP.HUD.IsGameplayHUDVisible(LocalPlayer()))
	end
	PF.SetStatusNeeded("appareil", needed)

    if PF_State.Active and now > PF_State.SonarPulse then
        PF_State.SonarPulse = now + PF.Config.Sonar.Interval
        local ply = LocalPlayer()
        if IsValid(ply) then
            for _, ent in ipairs(ents.FindInSphere(ply:GetPos(), PF.Config.Sonar.Range)) do
                if IsDrawableTarget(ent, false) then
                    PF_State.PulsedEntities[ent] = now + PF.Config.Sonar.PulseDuration
                end
            end
            ply:EmitSound("buttons/blip1.wav", 40, 150, 0.2)
        end
    end
end)
return {U=U,PF_State=PF_State,LocalAuthorized=LocalAuthorized,LocalIncapacitated=LocalIncapacitated,GetCachedEntities=GetCachedEntities,GetCachedWaypoints=GetCachedWaypoints,IsDrawableTarget=IsDrawableTarget}
end

