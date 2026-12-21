-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_spu/cl_init.lua
include("cl_spuvm.lua")
include("shared.lua")

DEFINE_BASECLASS("base_wire_entity")


WireSPU_MaxChannels=32

local SoundEmitters={}
local SoundEmitterLookup={}
local HUDLookup={}







local function recalculateSoundEmitterLookup()
SoundEmitterLookup={}
HUDLookup={}
for gpuIdx,linkedSPUs in pairs(SoundEmitters)do
 for _,linkedSPUIdx in pairs(linkedSPUs)do
 local linkedEnt=ents.GetByIndex(linkedSPUIdx)
if linkedEnt&&linkedEnt:IsValid()then
 if linkedEnt:IsPlayer()then
 HUDLookup[linkedSPUIdx]=gpuIdx
 else
 SoundEmitterLookup[linkedSPUIdx]=gpuIdx
 end
 end
 end
 end
end

local function SPU_SoundEmitterState(um)

local gpuIdx=um:ReadLong()
SoundEmitters[gpuIdx]={}


local count=um:ReadShort()
for i=1,count do
 SoundEmitters[gpuIdx][i]=um:ReadLong()
end


 recalculateSoundEmitterLookup()
end
usermessage.Hook("wire_spu_soundstate",SPU_SoundEmitterState)

local function SPU_SoundSources(um)
local SPU=ents.GetByIndex(um:ReadLong())
if!SPU then return end
 if!SPU:IsValid()then return end

 for i=0,WireSPU_MaxChannels-1 do
 local soundsource=ents.GetByIndex(um:ReadLong())

if soundsource:IsValid()then
 SPU.SoundSources[i]=soundsource
 SPU.SoundSources[i]:SetNoDraw(true)
SPU.SoundSources[i]:SetModelScale(0,0)
end
 end


 SPU.VM:Reset()
SPU.VM.Memory[65535]=1
 SPU.VM.Memory[65527]=300000
end
usermessage.Hook("wire_spu_soundsources",SPU_SoundSources)







local function SPU_MemoryModel(um)
local SPU=ents.GetByIndex(um:ReadLong())
if!SPU then return end
 if!SPU:IsValid()then return end

 if SPU.VM then
 SPU.VM.ROMSize=um:ReadLong()
SPU.VM.SerialNo=um:ReadFloat()
SPU.VM.RAMSize=SPU.VM.ROMSize
 else
 SPU.ROMSize=um:ReadLong()
SPU.SerialNo=um:ReadFloat()
end
 SPU.ChipType=um:ReadShort()
end
usermessage.Hook("wire_spu_memorymodel",SPU_MemoryModel)

local function SPU_SetExtensions(um)
local SPU=ents.GetByIndex(um:ReadLong())
if!SPU then return end
 if!SPU:IsValid()then return end
 local extstr=um:ReadString()
local extensions=CPULib:FromExtensionString(extstr,"SPU")
if SPU.VM then
 SPU.VM.Extensions=extensions
 CPULib:LoadExtensions(SPU.VM,"SPU")
end
 SPU.ZVMExtensions=extstr
end
usermessage.Hook("wire_spu_extensions",SPU_SetExtensions)




function ENT:Initialize()

self.VM=CPULib.VirtualMachine()
self.VM.SerialNo=CPULib.GenerateSN("SPU")
self.VM.RAMSize=65536
 self.VM.ROMSize=65536
 self.VM.PCAP=0
 self.VM.RQCAP=0
 self.VM.CPUVER=1.0
 self.VM.CPUTYPE=2
 self.ChipType=0
 self.VM.Extensions=CPULib:FromExtensionString(self.ZVMExtensions,"SPU")


self.SoundSources={}


self:OverrideVM()
self.VMReset=0


 GPULib.ClientCacheCallback(self,function(Address,Value)
self.VM:WriteCell(Address,Value)
self.VM.ROM[Address]=Value
 end)
end






function ENT:OnRemove()
GPULib.ClientCacheCallback(self,nil)
if self.VM.Channel then
 for k,v in pairs(self.VM.Channel)do
 v.Sound:Stop()
end
 end
 BaseClass.OnRemove(self)
end






function ENT:Run()

self.VM.Memory[65527]=math.Clamp(self.VM.Memory[65527],1,1200000)


local Cycles=math.max(1,math.floor(self.VM.Memory[65527]*self.DeltaTime*0.5))
self.VM.TimerDT=self.DeltaTime/Cycles
 self.VM.TIMER=self.CurrentTime


 while(Cycles>0)&&(self.VM.INTR==0)do
 local previousTMR=self.VM.TMR
 self.VM.QuotaSupported=1
 self.VM.Quota=self.VM.TMR+Cycles
 if self.VM.QuotaOverrunFunc then
 self.VM:QuotaOverrunFunc()
else
 self.VM:Step()
end
 self.QuotaSupported=0
 Cycles=Cycles -(self.VM.TMR - previousTMR)
end


 self.VM.INTR=0
end



function ENT:Think()

self.CurrentTime=CurTime()
self.DeltaTime=math.min(1/30,self.CurrentTime -(self.PreviousTime||0))
self.PreviousTime=self.CurrentTime


 if#self.SoundSources==0 then return end


 if self.VM.Memory[65535]==1 then
 self:Run()

self.VM:CalculateADSR(self.DeltaTime)
end
end
