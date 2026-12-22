-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/channels/cl_init.lua
local pendingVoiceState
local function applyVoiceState(snapshot)
    local ply=LocalPlayer()
    if not IsValid(ply) then return end
    local C=PP_Core and PP_Core.Critical
    if C and not C.OwnActor then
        if ply:UserID()==snapshot.actor.user_id and ply:SteamID64()==snapshot.actor.steam_id then pendingVoiceState=snapshot end
        return
    end
    if not aradio:IsCommandActor(ply,snapshot.actor) or snapshot.channel~=(ply.aradioChannelID or '') then return end
    aradio.stateMuted=snapshot.muted aradio.stateHear=snapshot.hear ply.aradioIsMuted=snapshot.muted
end

local function applyPendingVoiceState()
    local snapshot=pendingVoiceState
    pendingVoiceState=nil
    if snapshot then applyVoiceState(snapshot) end
end

hook.Add('PP_Critical_ActorChanged','PP.Radio.PendingVoiceState',function(ply)
    if ply==LocalPlayer() then applyPendingVoiceState() end
end)

hook.Add("PPChar_IdentityUpdated","PP.Radio.CoherentState",function(ply)
    local identity = PPChar.GetClientIdentity(ply)
    if not identity or not istable(identity.gameplay) then return end
    local channel = PPChar.ReadPlayerState(ply,"PP_RadioChannel","")
    if channel ~= "" then
        ply.aradioChannelID, ply.PPManagedRadio = channel, true
    elseif ply.PPManagedRadio then
        ply.aradioChannelID, ply.PPManagedRadio = nil, nil
    elseif ply.aradioChannelID then
        -- Les fréquences créées manuellement conservent leur propre liste.
        return
    end
    ply.aradioIsMuted = PPChar.ReadPlayerState(ply,"PP_RadioMicMuted",true)
    if ply == LocalPlayer() then
        aradio.stateMuted = ply.aradioIsMuted
        aradio.stateHear = PPChar.ReadPlayerState(ply,"PP_RadioAudioMuted",false)
        applyPendingVoiceState()
    end
end)

function aradio:ToggleVoiceState(isHear,actor)
    local ply=LocalPlayer()
    if not IsValid(ply) or not ply.aradioChannelID or (self.nextVoiceState or 0)>RealTime() then return end
    actor=actor or self:GetCommandActor(ply)
    if not self:BeginCommand('aradio:SetVoiceState',actor) then return end
    self.nextVoiceState=RealTime()+.2
    local key=isHear and "stateHear" or "stateMuted"
    local desired=not self[key]
    net.WriteString(ply.aradioChannelID) net.WriteBool(isHear) net.WriteBool(desired) net.SendToServer()

end
hook.Add("PlayerButtonDown","PP.Radio.Keybinds",function(ply,key)
    if ply~=LocalPlayer() or not IsFirstTimePredicted() or not PPChar or not PPChar.GetControlKey then return end
    if PPChar.CapturingRadialKey or gui.IsGameUIVisible() or vgui.CursorVisible()
        or (ply.IsTyping and ply:IsTyping()) or not PPGM.RadioPolicy:IsRadioPlayer(ply) then return end
    local mic,audio=PPChar.GetControlKey("radio_mic"),PPChar.GetControlKey("radio_audio")
    if mic~=0 and key==mic then aradio:ToggleVoiceState(false)
    elseif audio~=0 and key==audio then aradio:ToggleVoiceState(true)
    elseif PPChar.GetControlKey("radio_tx")~=0 and key==PPChar.GetControlKey("radio_tx")
        and SquadSystem and SquadSystem.ToggleRadioTransmit then SquadSystem:ToggleRadioTransmit() end
end)
net.Receive("aradio:VoiceState",function(bits)
    local actor=aradio:ReadActorMessage(bits,10,522)
    if not actor then return end
    local channel,muted,hear=net.ReadString(),net.ReadBool(),net.ReadBool()
    if #channel>64 or not aradio:CommandSize(bits,actor,(#channel+1)*8+2) then return end
    applyVoiceState({actor=actor,channel=channel,muted=muted,hear=hear})
end)
net.Receive("aradio:ChannelUpdate", function()
    local actionID = net.ReadUInt(4)
    local lp = LocalPlayer()

    if actionID == 0 then

        lp.aradioChannelID, lp.PPManagedRadio = nil, nil
        aradio:ResetDerma()
    elseif actionID == 1 then

        local name = net.ReadString()
        lp.aradioChannelID, lp.PPManagedRadio = name, nil

        aradio.Channels[name] = aradio.Channels[name] or {}
        aradio.Channels[name].members = {}

        local c = net.ReadUInt(7)

        for i=1, c do
            local e = net.ReadEntity()
            local muted = net.ReadBool()
            if IsValid(e) then
                table.insert(aradio.Channels[name].members, e)
                e.aradioChannelID, e.PPManagedRadio = name, nil
                e.aradioIsMuted = muted
            end
        end

        aradio.stateMuted = true
        aradio.stateHear = false

        aradio:ResetDerma()
    elseif actionID == 2 then

        local ent = net.ReadEntity()
        if not IsValid(ent) or not aradio.Channels[lp.aradioChannelID] then return end
        table.insert(aradio.Channels[lp.aradioChannelID].members, ent)
        ent.aradioChannelID, ent.PPManagedRadio = lp.aradioChannelID, nil
        ent.aradioIsMuted = true

        if ent != lp and IsValid(ent) and IsValid(aradio.playerscrolllist) then
            aradio.playerscrolllist:addPlayer(ent)
        end
    elseif actionID == 3 then

        local ply = net.ReadEntity()
        if not aradio.Channels[lp.aradioChannelID] then return end
        table.RemoveByValue(aradio.Channels[lp.aradioChannelID].members, ply)
        if IsValid(ply) and ply.aradioChannelID == lp.aradioChannelID then ply.aradioChannelID = nil end

        if IsValid(aradio.playerscrolllist) and IsValid(ply) then
            aradio.playerscrolllist:removePlayer(ply)
        end
    elseif actionID == 4 then

        local c = net.ReadString()
        aradio.Channels[c] = {
            members = {},
            password = net.ReadBool()
        }
    elseif actionID == 5 then

        local name = net.ReadString()

        if !aradio.Channels[name] then return end

        for k, v in ipairs(aradio.Channels[name].members) do
            if IsValid(v) then
                v.aradioChannelID = nil
            end
        end
        aradio.Channels[name] = nil
    elseif actionID == 6 then

        table.Merge(aradio.Channels, util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(32)))))
    elseif actionID == 7 then
        local e = net.ReadEntity()

        if IsValid(e) then
            e.aradioIsMuted = net.ReadBool()
        end
    elseif actionID == 8 then
        local id = lp.aradioChannelID
        local uid = net.ReadUInt(16)

        local channel = id and aradio.Channels[id]
        if not channel or not channel.members then return end
        for i = #channel.members, 1, -1 do
            local member = channel.members[i]
            if not IsValid(member) or member:UserID() == uid then
                table.remove(channel.members, i)
            end
        end
    end
end)

hook.Add("PlayerStartVoice", "aradio:SpeakEffect", function(ply)
    ply.aradioStartSpeak = CurTime() + (aradio.Config.VoiceSoundCooldown or 2)
end)

hook.Add("PlayerEndVoice", "aradio:SpeakEffect", function(ply)
    local lp = LocalPlayer()

    ply.aradioStartSpeak = ply.aradioStartSpeak or CurTime() + (aradio.Config.VoiceSoundCooldown or 2)

    if aradio.Config.EndSound != 0 and ply.aradioStartSpeak < CurTime() and ply.aradioChannelID and ply.aradioChannelID == lp.aradioChannelID and !aradio.stateHear and !aradio.stateMuted then
        if PPGM.RadioPolicy:Online(lp) then
            lp:EmitSound("akulla/radio/soundend" .. aradio.Config.EndSound .. ".mp3", 50, 100, vol)
        end
    end
end)

net.Receive("aradio:Chat", function()
    local e = net.ReadEntity()

    if IsValid(e) then
        chat.AddText(aradio.Colors.Blue, aradio.Config.Prefix, " ", e:Nick(), ": ", color_white, net.ReadString())
    end
end)

