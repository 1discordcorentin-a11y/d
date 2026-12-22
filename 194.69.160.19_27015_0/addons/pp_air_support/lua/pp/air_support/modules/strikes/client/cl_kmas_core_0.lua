-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/client/cl_kmas_core.lua
local function load()
if SERVER then
    AddCSLuaFile("pp/air_support/modules/strikes/client/cl_kmas_core.lua")
    return
end

if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local U=PP.UI

KMAS = KMAS or {}

local function shake(amplitude, frequency, duration, radius)
    if PPLimbo and PPLimbo.InDimension(LocalPlayer()) then return end
    util.ScreenShake(EyePos(), amplitude, frequency, duration, radius)
end

local shellShockEnd = 0
local shellShockBase
function KMAS.shellShockEffect(t)
    local ply = LocalPlayer()
    if not IsValid(ply) or PPLimbo and PPLimbo.InDimension(ply) then return end
    t = math.Clamp(tonumber(t or 0) or 0, 0.1, 30)
    ply:SetDSP(24)
    if not shellShockBase then
        shellShockBase = {
            walk = ply:GetWalkSpeed(),
            run = ply:GetRunSpeed()
        }
    end

    shellShockEnd = math.max(shellShockEnd, CurTime() + t)
    ply:SetWalkSpeed(80)
    ply:SetRunSpeed(90)
    surface.PlaySound("effects/shellshock_mortar/mortar_shell_shock.mp3")
    hook.Add("RenderScreenspaceEffects", "KMAS_Shellshock", function()
        U.Vision.Shellshock()
    end)

    timer.Create("KMAS_Shellshock_Reset", math.max(0.1, shellShockEnd - CurTime()), 1, function()
        hook.Remove("RenderScreenspaceEffects", "KMAS_Shellshock")
        local currentPlayer = LocalPlayer()
        if IsValid(currentPlayer) then
            currentPlayer:SetDSP(1)
            currentPlayer:SetWalkSpeed(shellShockBase and shellShockBase.walk or 160)
            currentPlayer:SetRunSpeed(shellShockBase and shellShockBase.run or 240)
        end

        shellShockBase = nil
        shellShockEnd = 0
    end)
end

net.Receive("kmas.net.fromServer.toClient.newArtilleryHeImpactSound", function()
    local pos = net.ReadVector()
    local ply = LocalPlayer()
    if not IsValid(ply) or PPLimbo and PPLimbo.InDimension(ply) then return end
    local dist = ply:GetPos():Distance(pos)
    local distM = KMAS.convert.hammerunitToMeter(dist)

    local sounds = {
        close = {"kaito_nxt/kmas/artillery/knxt_artillery_0-100m_01.mp3", "kaito_nxt/kmas/artillery/knxt_artillery_0-100m_02.mp3", "kaito_nxt/kmas/artillery/knxt_artillery_0-100m_03.mp3", "kaito_nxt/kmas/artillery/knxt_artillery_0-100m_04.mp3"},
        mid = {"kaito_nxt/kmas/artillery/knxt_artillery_100-300m_01.mp3", "kaito_nxt/kmas/artillery/knxt_artillery_100-300m_02.mp3", "kaito_nxt/kmas/artillery/knxt_artillery_100-300m_03.mp3", "kaito_nxt/kmas/artillery/knxt_artillery_100-300m_04.mp3"},
        far = {"kaito_nxt/kmas/artillery/knxt_artillery_300-750m_01.mp3", "kaito_nxt/kmas/artillery/knxt_artillery_300-750m_02.mp3", "kaito_nxt/kmas/artillery/knxt_artillery_300-750m_03.mp3", "kaito_nxt/kmas/artillery/knxt_artillery_300-750m_04.mp3"}
    }

    local chosenSound = ""
    if distM < 150 then
        chosenSound = table.Random(sounds.close)
        timer.Simple(1.5, function()
            shake(9, 5, 2, 9500)
            if distM <= 50 then KMAS.shellShockEffect(6) end
        end)
    elseif distM < 350 then
        chosenSound = table.Random(sounds.mid)
        timer.Simple(1.5, function() shake(6, 4, 2, 5500) end)
    else
        chosenSound = table.Random(sounds.far)
    end

    if chosenSound then surface.PlaySound(chosenSound) end
end)

net.Receive("kmas.net.fromServer.toClient.newArtillerySmokeImpactSound", function()
    local pos = net.ReadVector()
    local ply = LocalPlayer()
    if not IsValid(ply) or PPLimbo and PPLimbo.InDimension(ply) then return end
    local dist = ply:GetPos():Distance(pos)
    local distM = KMAS.convert.hammerunitToMeter(dist)

    local sounds = {
        close = {"kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_0-100m_01.mp3", "kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_0-100m_02.mp3", "kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_0-100m_03.mp3", "kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_0-100m_04.mp3"},
        mid = {"kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_100-300m_01.mp3", "kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_100-300m_02.mp3", "kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_100-300m_03.mp3", "kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_100-300m_04.mp3"},
        far = {"kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_300-750m_01.mp3", "kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_300-750m_02.mp3", "kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_300-750m_03.mp3", "kaito_nxt/kmas/mortar/mortarimpactsmoke/knxt_mortar_i_smoke_300-750m_04.mp3"}
    }

    local chosenSound = ""
    local shakeDelay = 1.95
    if distM <= 100 then
        chosenSound = table.Random(sounds.close)
        timer.Simple(shakeDelay, function() shake(9, 5, 2, 9500) end)
    elseif distM <= 300 then
        chosenSound = table.Random(sounds.mid)
        timer.Simple(shakeDelay, function() shake(6, 4, 2, 4400) end)
    else
        chosenSound = table.Random(sounds.far)
    end

    if chosenSound then surface.PlaySound(chosenSound) end
end)

net.Receive("kmas.net.fromServer.toClient.newMortarHighExplosiveImpactSound", function()
    local shouldShellshock = true
    local entPos = net.ReadVector()
    local ply = LocalPlayer()
    if not IsValid(ply) or PPLimbo and PPLimbo.InDimension(ply) then return end
    local distance = ply:GetPos():Distance(entPos)
    local distanceInMeters = KMAS.convert.hammerunitToMeter(distance)
    local soundTableClose = {"kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_0-100m_01.mp3", "kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_0-100m_02.mp3", "kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_0-100m_03.mp3", "kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_0-100m_04.mp3"}
    local soundTableMid = {"kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_100-300m_01.mp3", "kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_100-300m_02.mp3", "kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_100-300m_03.mp3", "kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_100-300m_04.mp3"}
    local soundTableFar = {"kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_400-750m_01.mp3", "kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_400-750m_02.mp3", "kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_400-750m_03.mp3", "kaito_nxt/kmas/mortar/mortarimpact/knxt_mortar_impact_400-750m_04.mp3"}
    local chosenSound = ""
    local shakeDelay = 1.95
    if distanceInMeters <= 100 then
        chosenSound = table.Random(soundTableClose)
        timer.Simple(shakeDelay, function()
            shake(9, 5, 2, 9500)
            if shouldShellshock and distanceInMeters < 30 then KMAS.shellShockEffect(4) end
        end)
    elseif distanceInMeters <= 300 then
        chosenSound = table.Random(soundTableMid)
        timer.Simple(shakeDelay, function() shake(6, 4, 2, 5500) end)
    elseif distanceInMeters > 300 then
        chosenSound = table.Random(soundTableFar)
    end

    if chosenSound then surface.PlaySound(chosenSound) end
end)

net.Receive("kmas.net.fromServer.toClient.newMortarIncendiaryImpactSound", function()
    local shouldShellshock = true
    local entPos = net.ReadVector()
    local ply = LocalPlayer()
    if not IsValid(ply) or PPLimbo and PPLimbo.InDimension(ply) then return end
    local distance = ply:GetPos():Distance(entPos)
    local distanceInMeters = KMAS.convert.hammerunitToMeter(distance)
    local soundTableClose = "kaito_nxt/kmas/mortar/mortarimpactsflame/knxt_mortar_i_flame_0-100m.mp3"
    local soundTableMid = "kaito_nxt/kmas/mortar/mortarimpactsflame/knxt_mortar_i_flame_100-300m.mp3"
    local soundTableFar = "kaito_nxt/kmas/mortar/mortarimpactsflame/knxt_mortar_i_flame_300-750m.mp3"
    local shakeDelay = 1.95
    if distanceInMeters < 100 then
        surface.PlaySound(soundTableClose)
        timer.Simple(shakeDelay, function()
            if shouldShellshock and distanceInMeters < 25 then KMAS.shellShockEffect(4) end
            shake(9, 5, 2, 9500)
        end)
    elseif distanceInMeters >= 100 and distanceInMeters < 350 then
        surface.PlaySound(soundTableMid)
        timer.Simple(shakeDelay, function() shake(6, 4, 2, 5500) end)
    else
        surface.PlaySound(soundTableFar)
    end
end)

local function releaseShock()
    timer.Remove("KMAS_Shellshock_Reset")
    hook.Remove("RenderScreenspaceEffects", "KMAS_Shellshock")
    local ply = LocalPlayer()
    if IsValid(ply) and shellShockBase then
        ply:SetDSP(1)
        ply:SetWalkSpeed(shellShockBase.walk)
        ply:SetRunSpeed(shellShockBase.run)
    end
    shellShockBase, shellShockEnd = nil, 0
end
hook.Add("ShutDown", "KMAS.ReleaseShellshock", releaseShock)
hook.Add("PPLimbo.PlaneChanged", "KMAS.ReleaseShellshock", function(ply, plane)
    if plane == 1 and ply == LocalPlayer() and shellShockBase then releaseShock() end
end)

end
load()
return true

