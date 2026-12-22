-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/arrival/cl_audio.lua
local I=PPCharacterIntro
if I.StopIntroSounds then I.StopIntroSounds(true) end
local playing,owner,nextPlay={},nil,{}
local kinds={write="WriteSound",fade="FadeSound"}
local function stop(kind,discard)
    local row=playing[kind]
    if not row then return end
    local ok=true
    if row.deadline or discard then ok=pcall(function() row.patch:Stop() end) end
    row.deadline=nil
    if discard or not ok then playing[kind]=nil end
end
function I.StopIntroSounds(discard)
    discard=discard==true
    for kind in pairs(playing) do stop(kind,discard) end
    if discard then owner=nil end
    nextPlay={}
end
function I.UpdateIntroSounds()
    local ply=LocalPlayer()
    local enabled=GetConVar("pp_intro_sounds")
    if not IsValid(ply) or ply~=owner then I.StopIntroSounds(true) return end
    if not enabled or not enabled:GetBool() then I.StopIntroSounds() return end
    local now=RealTime()
    for kind,row in pairs(playing) do
        if row.deadline and now>=row.deadline then stop(kind) end
    end
end
function I.PlayIntroSound(kind)
    local key=kinds[kind]
    local path=key and I.Config[key]
    local enabled=GetConVar("pp_intro_sounds")
    local ply=LocalPlayer()
    if not IsValid(ply) then I.StopIntroSounds(true) return end
    if not enabled or not enabled:GetBool() then I.StopIntroSounds() return end
    if not isstring(path) or path=="" or not file.Exists("sound/"..path,"GAME") then return end
    if owner~=ply then I.StopIntroSounds(true) owner=ply end
    local now=RealTime()
    local gap=kind=="write" and I.Config.WriteSoundInterval or I.Config.FadeSoundInterval
    gap=math.Clamp(tonumber(gap) or .15,.1,2)
    if now<(nextPlay[kind] or 0) then return end
    if kind=="fade" then stop("write") end
    if playing[kind] and playing[kind].path~=path then stop(kind,true) end
    stop(kind)
    nextPlay[kind]=now+gap
    local duration=kind=="write" and I.Config.WriteSoundMaxDuration or I.Config.FadeSoundMaxDuration
    duration=math.Clamp(tonumber(duration) or .6,.05,2)
    local row=playing[kind]
    local ok=pcall(function()
        if not row then
            local patch=CreateSound(ply,path)
            if not patch then return end
            row={patch=patch,path=path}
            patch:SetSoundLevel(0)
        end
        row.patch:Stop()
        row.deadline=now+duration
        row.patch:PlayEx(1,100)
    end)
    if ok and row then playing[kind]=row
    elseif row then
        pcall(function() row.patch:Stop() end)
        playing[kind]=nil
    end
end
hook.Add("PreCleanupMap","PPCharacterIntro.AudioCleanup",I.StopIntroSounds)
hook.Add("ShutDown","PPCharacterIntro.AudioCleanup",I.StopIntroSounds)

