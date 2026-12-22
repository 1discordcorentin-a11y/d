-- oink.industries
-- lua source: addons/pp_arsenal/lua/autorun/client/zz_pp_suppression_packet.lua
local readyMessage="PP.Suppression.ReadyV1"
local batchMessage="PP.Suppression.BatchV1"
local readyTimer="PP.Suppression.AnnounceV1"

local function canPlay(ply)
    return IsValid(ply) and isfunction(ply.CLViewPunch)
        and isangle(ply.ViewPunchVelocity) and isangle(ply.ViewPunchAngle)
end

local function settings()
    return GetConVar("suppression_viewpunch_intensity"),GetConVar("suppression_sound_volume")
end

local function announce()
    local intensity,volume=settings()
    if not canPlay(LocalPlayer()) or not intensity or not volume
        or util.NetworkStringToID(readyMessage)==0 then return false end
    net.Start(readyMessage)
    net.SendToServer()
    return true
end

local function waitForProvider()
    if announce() then return end
    timer.Create(readyTimer,.1,20,function()
        if announce() then timer.Remove(readyTimer) end
    end)
end

net.Receive(batchMessage,function()
    local count=net.ReadUInt(4)+1
    local ply=LocalPlayer()
    local intensity,volume=settings()
    if not canPlay(ply) or not intensity or not volume then return end
    for _=1,count do
        local origin=net.ReadVector()
        local near=net.ReadBool()
        local effect=ply:GetNWInt("EffectAMT")
        local strength=intensity:GetFloat()
        ply:CLViewPunch(Angle(math.Rand(-100,100)*effect*strength,math.Rand(-100,100)*effect*strength,
            math.Rand(-100,100)*effect*strength))
        if near then
            sound.Play("bul_snap/supersonic_snap_"..math.random(1,18)..".wav",origin,75,100,volume:GetFloat())
        end
        sound.Play("bul_flyby/subsonic_"..math.random(1,27)..".wav",origin,75,100,volume:GetFloat())
    end
end)

hook.Add("InitPostEntity",readyTimer,waitForProvider)
hook.Add("OnReloaded",readyTimer,waitForProvider)

