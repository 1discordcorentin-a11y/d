-- oink.industries
-- lua source: lua/mkeyboard/sh_network.lua













MKeyboard.TRANSMIT_BUFFER_INTERVAL=0.3



MKeyboard.MAX_NOTE_EVENTS=60



local NOTE_COUNT_BITS=6
local Clamp=math.Clamp

do
 local WriteUInt=net.WriteUInt
 local WriteBool=net.WriteBool
 local WriteFloat=net.WriteFloat

 local MAX_ADDITIONAL_RELEASE_TIME=MKeyboard.MAX_ADDITIONAL_RELEASE_TIME

 function MKeyboard.WriteEvents(events)
local eventCount=Clamp(#events,0,MKeyboard.MAX_NOTE_EVENTS)
local event,isNoteOn

 WriteUInt(eventCount,NOTE_COUNT_BITS)

for i=1,eventCount do
 event=events[i]
isNoteOn=event.instrumentIndex~=nil

 WriteFloat(event.time)
WriteUInt(event.note,7)
WriteUInt(event.channelIndex,4)
WriteBool(isNoteOn)

if isNoteOn then
 WriteUInt(event.instrumentIndex,7)
WriteUInt(event.velocity,7)
WriteBool(event.isAutomated)
else
 WriteFloat(Clamp(event.additionalReleaseTime||0,0,MAX_ADDITIONAL_RELEASE_TIME))
end
 end
 end
end

do
 local CurTime=CurTime
 local ReadUInt=net.ReadUInt
 local ReadBool=net.ReadBool
 local ReadFloat=net.ReadFloat

 local MIDI_CHANNEL_ID_MIN=MKeyboard.MIDI_CHANNEL_ID_MIN
 local MIDI_CHANNEL_ID_MAX=MKeyboard.MIDI_CHANNEL_ID_MAX

 function MKeyboard.ReadEvents()
local eventCount=ReadUInt(NOTE_COUNT_BITS)
eventCount=Clamp(eventCount,0,MKeyboard.MAX_NOTE_EVENTS)

local t=CurTime()
local maxDeviation=MKeyboard.TRANSMIT_BUFFER_INTERVAL*10

 local events={}
local event,isNoteOn

 for i=1,eventCount do
 event={
time=Clamp(ReadFloat(),t - maxDeviation,t+maxDeviation),
note=ReadUInt(7),
channelIndex=Clamp(ReadUInt(4),MIDI_CHANNEL_ID_MIN,MIDI_CHANNEL_ID_MAX),
}

isNoteOn=ReadBool()

if isNoteOn then
 event.instrumentIndex=ReadUInt(7)
event.velocity=ReadUInt(7)
event.isAutomated=ReadBool()
else
 event.additionalReleaseTime=ReadFloat()
end

 events[i]=event
 end

 return events
 end
end


if!game.SinglePlayer()then return end



















 do
 net.Receive("mkeyboard.button_event",function()
local button=net.ReadUInt(8)
local pressed=net.ReadBool()

if IsValid(MKeyboard.entity)then
 if pressed then
 MKeyboard:OnButtonPress(button)
else
 MKeyboard:OnButtonRelease(button)
end
 end
 end)
end
