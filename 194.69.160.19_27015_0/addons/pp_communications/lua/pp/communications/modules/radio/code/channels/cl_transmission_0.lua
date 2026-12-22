-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/channels/cl_transmission.lua
local R=aradio
local speaking=setmetatable({}, {__mode="k"})
local receiving=setmetatable({}, {__mode="k"})
local transmitting=false
local static
local effectsVolume=CreateClientConVar("pp_radio_effects_volume","1",true,false,"Volume des effets sonores de la radio",0,1)
R.RadioCueState={}
local cueEpoch,cueRevision=0,0
hook.Remove("PlayerStartVoice","aradio:SpeakEffect")
hook.Remove("PlayerEndVoice","aradio:SpeakEffect")
local function hasRadio(ply)
    if not IsValid(ply) or not ply:Alive() or ply:GetNW2Bool("CH_AdvMedic_IsUnconscious",false) then return false end
    return PPGM.RadioPolicy:Online(ply)
end
function R.CanHearTransmission(speaker)
    local listener=LocalPlayer()
    if not IsValid(speaker) or not IsValid(listener) then return false end
    if speaker==listener then return not R.stateHear and not R.noSignal and hasRadio(listener) and R.stateMuted==false end
    if not R.RadioCueRemoteEars and (R.stateHear or R.noSignal) then return false end
    return R.RadioCueState[speaker:EntIndex()]==speaker:UserID()
end
local function cue(started,localTransmission)
    local modern=tonumber(R.Config.EndSound)==2
    local path=started and "akulla/radio/soundend2.mp3" or "akulla/radio/soundend1.mp3"
    if modern and not started then path="akulla/radio/soundend2.mp3" end
    local ply=LocalPlayer()
    local volume=effectsVolume:GetFloat()*(localTransmission and .28 or .22)
    if volume>0 and IsValid(ply) then ply:EmitSound(path,0,started and 110 or 95,volume,CHAN_AUTO) end
end
local function stopStatic()
    if static then static:Stop() static=nil end
end
local function reconcile()
    local localPlayer=LocalPlayer()
    if not IsValid(localPlayer) then stopStatic() transmitting=false receiving={} return end
	if not transmitting and not next(receiving) and not next(speaking) then return end
	local nextTransmit = false
	local started, stopped
	for speaker in pairs(speaking) do
		if not IsValid(speaker) then
			speaking[speaker] = nil
		elseif R.CanHearTransmission(speaker) then
			if speaker == localPlayer then
				nextTransmit = true
			elseif not receiving[speaker] then
				receiving[speaker], started = true, true
			end
		elseif receiving[speaker] then
			receiving[speaker], stopped = nil, true
		end
	end
	for speaker in pairs(receiving) do
		if not speaking[speaker] then receiving[speaker], stopped = nil, true end
	end
	if transmitting ~= nextTransmit then cue(nextTransmit, true) transmitting = nextTransmit end
	-- Superposer les bips d'une même trame ne donne aucune information utile.
	if started then cue(true, false) elseif stopped then cue(false, false) end
    local volume=effectsVolume:GetFloat()*.045
    if next(receiving) and volume>0 then
        if not static then
            static=CreateSound(localPlayer,"pp_radio/transmission_static.wav")
            if static then static:SetSoundLevel(0) static:PlayEx(volume,100) end
        end
    else stopStatic() end
end
cvars.AddChangeCallback(effectsVolume:GetName(),function()
    local volume=effectsVolume:GetFloat()*.045
    if static and volume>0 then static:ChangeVolume(volume,.1) end
    reconcile()
end,"PP.Radio.EffectsVolume")

function R.OpenEffectsVolume(parent)
    local UI=PP.UI
    local embedded=IsValid(parent)
    if embedded then UI=UI.Modern or UI end
    local frame=embedded and UI.Canvas(parent) or UI.Graphite.Frame("Effets sonores de la radio",480,226,{icon="radio"})
    if embedded then frame:Dock(FILL) end
    UI.Label(frame,"Bips et grésillement pendant les transmissions.","caption")
    UI.VolumeControl(frame,"Volume personnel",effectsVolume)
    return frame
end
net.Receive("PP_Core.RadioCueStateV1",function()
    local version,epoch,revision=net.ReadUInt(8),net.ReadUInt(32),net.ReadUInt(32)
    local remote=net.ReadBool()
    local count=net.ReadUInt(9)
    local values={}
    for _=1,count do local index,user=net.ReadUInt(16),net.ReadUInt(16) values[index]=user end
    if version~=1 or epoch<cueEpoch or epoch==cueEpoch and revision<=cueRevision then return end
    cueEpoch,cueRevision=epoch,revision
    R.RadioCueState,R.RadioCueRemoteEars=values,remote
    reconcile()
end)
local pending
local function flush()
	if not pending then return end
	pending = false
	reconcile()
end
local function queue(ply, active)
	if speaking[ply] == active then return end
	speaking[ply] = active
	if not pending then
		pending = true
		timer.Simple(0, flush)
	end
end
hook.Add("PlayerStartVoice", "PP.Radio.Transmission", function(ply) queue(ply, true) end)
hook.Add("PlayerEndVoice", "PP.Radio.Transmission", function(ply) queue(ply, nil) end)
timer.Create("PP.Radio.TransmissionState", .1, 0, function()
	local source = PP_Core and PP_Core.VoiceOcclusion and PP_Core.VoiceOcclusion.Speakers
	if source then
		for ply in pairs(speaking) do if not source[ply] then speaking[ply] = nil end end
		for ply in pairs(source) do speaking[ply] = true end
	else
		for _, ply in player.Iterator() do speaking[ply] = ply:IsSpeaking() or nil end
	end
	pending = false
	reconcile()
end)
hook.Add("ShutDown","PP.Radio.TransmissionCleanup",function() stopStatic() speaking={} receiving={} transmitting=false end)

