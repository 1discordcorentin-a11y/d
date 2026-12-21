-- oink.industries
-- lua source: lua/mkeyboard/client/entity_audio.lua
local MAX_PROCESSING_DISTANCE=MKeyboard.MAX_PROCESSING_DISTANCE
local Config=MKeyboard.Config








local RangedEmitter=MKeyboard.RangedEmitter||{}

RangedEmitter.__index=RangedEmitter
MKeyboard.RangedEmitter=RangedEmitter

function MKeyboard.CreateRangedEmitter(ent)
return setmetatable({
ent=ent,
isActive=false
},RangedEmitter)
end

function RangedEmitter:Destroy()
self:Deactivate()
setmetatable(self,nil)
end

function RangedEmitter:Activate()
self.isActive=true
 self.channels={}
self.activeNotes={}


self.reproduceNoteOnEvents={}
self.reproduceNoteOffEvents={}

if!self.emitter then
 self.emitter=MKeyboard.WebAudio.CreateEmitter()
self.emitter._rangedEmitter=self
 self:UpdateMaxDistance()
end

 local ent=self.ent


 local ir=MKeyboard.impulseResponses[ent:GetImpulseResponseIndex()]
self.emitter:SetImpulseResponseAudioFile(ir~=nil&&ir.fileName)
self.emitter:SetHRTFEnabled(ent:GetHRTFEnabled())
end

function RangedEmitter:UpdateMaxDistance()
if self.emitter then
 self.emitter:SetMaxDistance(MAX_PROCESSING_DISTANCE*(Config.earmuffMode&&0.2||0.75))
end
end

function RangedEmitter:Deactivate()
self.isActive=false

 if self.emitter&&self.emitter.id then
 self.emitter:Destroy()
end

 self.emitter=nil
 self.channels=nil
 self.activeNotes=nil
 self.reproduceNoteOnEvents=nil
 self.reproduceNoteOffEvents=nil
end

do
 local activateDist=MAX_PROCESSING_DISTANCE
 local deactivateDist=MAX_PROCESSING_DISTANCE*1.2

 activateDist=activateDist*activateDist
 deactivateDist=deactivateDist*deactivateDist

 local MainEyePos=MainEyePos

 function RangedEmitter:Think()
local ent=self.ent
 local entPos=ent:GetPos()
local dist=entPos:DistToSqr(MainEyePos())
local isDormant=ent:IsDormant()

if self.isActive then
 local emitter=self.emitter

 if emitter&&emitter.id then
 emitter:SetPosition(entPos)
end

 if dist>deactivateDist||isDormant then
 self:Deactivate()
end

 elseif dist<activateDist&&!isDormant then
 self:Activate()
end
 end
end












local INSTRUMENT_TIMEOUT=15


local SAMPLE_ID_FORMAT="mkeyboard.instrument_%d.%s"

local RealTime=RealTime
local allInstruments=MKeyboard.instruments
local loadedInstruments=MKeyboard.loadedInstruments||{}

MKeyboard.loadedInstruments=loadedInstruments






local function UseInstrument(instrumentIndex)
local instrument=allInstruments[instrumentIndex]
if!instrument then return end

 local loadedInstrument=loadedInstruments[instrumentIndex]

if!loadedInstrument then
 MKeyboard.Print("Loading instrument #%d (%s)",instrumentIndex,instrument.name)

loadedInstrument={
timeout=0,
sampleIds={}
}

loadedInstruments[instrumentIndex]=loadedInstrument


 for _,sample in ipairs(instrument.samples)do
 local sampleId=SAMPLE_ID_FORMAT:format(instrumentIndex,sample.fileName)


loadedInstrument.sampleIds[#loadedInstrument.sampleIds+1]=sampleId

 MKeyboard.WebAudio.LoadSample(sampleId,instrument.basePath .. "/".. sample.fileName)
end
 end


 loadedInstrument.timeout=RealTime()+INSTRUMENT_TIMEOUT

 return instrument
end




local function GetSampleFromNote(instrument,note)
local samples=instrument.samples
 local index=1

 for i=#samples,1,-1 do
 if note>=samples[i].note then
 index=i
 break
 end
 end

 local sample=samples[index]
local semitoneDiff=note - sample.note
 local pitch=2^(semitoneDiff/ 12)

return sample,pitch
end

local IsValid=IsValid

function MKeyboard.EntityPlayNote(ent,channelIndex,note,velocity,instrumentIndex,isAutomated)
if!IsValid(ent)then return end
 if!ent.rangedEmitter then return end

 local emitter=ent.rangedEmitter.emitter
 if!emitter then return end

 local instrument=UseInstrument(instrumentIndex)
if!instrument then return end

 if emitter.sourceCount>=MKeyboard.MAX_EMITTER_SOURCES then
 MKeyboard.Print("Ignoring EntityPlayNote since '%s' has reached the MAX_EMITTER_SOURCES limit!",emitter.id)
return
 end

 local sample,pitch=GetSampleFromNote(instrument,note)
local sampleId=SAMPLE_ID_FORMAT:format(instrumentIndex,sample.fileName)
local volume=velocity/ 127

 if instrument.params&&instrument.params.volume then
 volume=volume*instrument.params.volume
 end




 local sourceId=channelIndex .. "_".. note
 emitter:CreateSource(sourceId,sampleId,volume,pitch,sample.loopStart,sample.loopEnd)

local channels=ent.rangedEmitter.channels
 local channelNotes=channels[channelIndex]||{}


channelNotes[note]={
sourceId=sourceId,
instrumentIndex=instrumentIndex
}

channels[channelIndex]=channelNotes
 ent.rangedEmitter.activeNotes[note]=isAutomated&&"automated"||"manual"
end

function MKeyboard.EntityStopNote(ent,channelIndex,note,additionalReleaseTime)
if!IsValid(ent)then return end
 if!ent.rangedEmitter then return end

 local emitter=ent.rangedEmitter.emitter
 if!emitter then return end

 local channelNotes=ent.rangedEmitter.channels[channelIndex]
if!channelNotes then return end

 local playingNote=channelNotes[note]
if!playingNote then return end

 local releaseTime=0.3
 local instrument=allInstruments[playingNote.instrumentIndex]

if instrument&&instrument.params&&instrument.params.releaseTime then
 releaseTime=instrument.params.releaseTime
 end

 additionalReleaseTime=additionalReleaseTime||0.0

 emitter:DestroySource(playingNote.sourceId,releaseTime+additionalReleaseTime)

ent.rangedEmitter.activeNotes[note]=nil
end

function MKeyboard.EntityReleaseAllNotes(ent)
if!IsValid(ent)then return end

 local rangedEmitter=ent.rangedEmitter
 if!rangedEmitter then return end

 local emitter=rangedEmitter.emitter
 if!emitter then return end

 for channelIndex,channelNotes in pairs(rangedEmitter.channels)do
 for note,_ in pairs(channelNotes)do
 MKeyboard.EntityStopNote(ent,channelIndex,note)
end
 end
end

function MKeyboard.EntityDestroyAllNotes(ent)
if!IsValid(ent)then return end

 local rangedEmitter=ent.rangedEmitter
 if!rangedEmitter then return end

 local emitter=rangedEmitter.emitter
 if!emitter then return end

 for _,channelNotes in pairs(rangedEmitter.channels)do
 for note,playingNote in pairs(channelNotes)do
 emitter:DestroySource(playingNote.sourceId)
rangedEmitter.activeNotes[note]=nil
 end
 end
end

timer.Create("MKeyboard.AutoUnloadInstruments",5,0,function()

local t=RealTime()

for instrumentIndex,loadedInstrument in pairs(loadedInstruments)do
 if t>loadedInstrument.timeout then
 loadedInstruments[instrumentIndex]=nil

 MKeyboard.Print("Unloading instrument #%d",instrumentIndex)

for _,sampleId in ipairs(loadedInstrument.sampleIds)do
 MKeyboard.WebAudio.UnloadSample(sampleId)
end
 end
 end
end)
