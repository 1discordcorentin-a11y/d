-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_spu/cl_spuvm.lua



local VM={}

function ENT:OverrideVM()

self.VM.BaseReset=self.VM.Reset


 for k,v in pairs(VM)do
 if k=="OpcodeTable"then
 for k2,v2 in pairs(v)do
 self.VM.OpcodeTable[k2]=v2
 end
 else
 self.VM[k]=v
 end
 end

 self.VM.Env["WireSPU_GetSound"]=WireSPU_GetSound
 self.VM.Env["WireSPU_SoundCache"]=WireSPU_SoundCache
 self.VM.Env["WireSPU_MaxChannels"]=WireSPU_MaxChannels
 self.VM.Env["CreateSound"]=CreateSound

 self.VM.Entity=self

 self.VM.Interrupt=function(self,interruptNo,interruptParameter,isExternal,cascadeInterrupt)
self.IP=self.EntryPoint1
 self.LADD=interruptParameter
 self.LINT=interruptNo
 end


 self.VM.WritePort=function(VM,Port,Value)
VM:WriteCell(63488+Port,Value)
end
 self.VM.ReadPort=function(VM,Port)
return VM:ReadCell(63488+Port)
end


 self.VM.BaseWriteCell=self.VM.WriteCell
 self.VM.WriteCell=function(VM,Address,Value)
VM:BaseWriteCell(Address,Value)
if Address==65534 then
 VM:Reset()
elseif Address==65530 then
 VM.ROM={}
end
 end


 self.VM.InternalRegister[128]="EntryPoint0"
self.VM.InternalRegister[129]="EntryPoint1"


self.VM.InternalRegister[24]=nil
 self.VM.InternalRegister[32]=nil
 self.VM.InternalRegister[33]=nil
 self.VM.InternalRegister[34]=nil
 self.VM.InternalRegister[45]=nil
 self.VM.InternalRegister[46]=nil
 self.VM.InternalRegister[47]=nil
 self.VM.InternalRegister[52]=nil


 self.VM.OperandCount[16]=nil
 self.VM.OperandCount[17]=nil
 self.VM.OperandCount[28]=nil
 self.VM.OperandCount[29]=nil
 self.VM.OperandCount[37]=nil
 self.VM.OperandCount[41]=nil
 self.VM.OperandCount[42]=nil
 self.VM.OperandCount[43]=nil
 self.VM.OperandCount[44]=nil
 self.VM.OperandCount[45]=nil
 self.VM.OperandCount[46]=nil
 self.VM.OperandCount[48]=nil
 self.VM.OperandCount[49]=nil
 self.VM.OperandCount[70]=nil
 self.VM.OperandCount[95]=nil
 self.VM.OperandCount[96]=nil
 self.VM.OperandCount[97]=nil
 self.VM.OperandCount[99]=nil
 self.VM.OperandCount[100]=nil
 self.VM.OperandCount[109]=nil
 self.VM.OperandCount[110]=nil
 self.VM.OperandCount[113]=nil
 self.VM.OperandCount[116]=nil
 self.VM.OperandCount[118]=nil
 self.VM.OperandCount[119]=nil
 self.VM.OperandCount[122]=nil
 self.VM.OperandCount[123]=nil
 self.VM.OperandCount[124]=nil
 self.VM.OperandCount[125]=nil
 self.VM.OperandCount[131]=nil
 self.VM.OperandCount[132]=nil
end




function VM:Reset()

self.IP=0

 self.EAX=0
 self.EBX=0
 self.ECX=0
 self.EDX=0
 self.ESI=0
 self.EDI=0
 self.ESP=32767
 self.EBP=0

 self.CS=0
 self.SS=0
 self.DS=0
 self.ES=0
 self.GS=0
 self.FS=0
 self.KS=0
 self.LS=0


 for reg=0,31 do self["R"..reg]=0 end

 self.ESZ=32768
 self.CMPR=0
 self.XEIP=0
 self.LADD=0
 self.LINT=0
 self.BPREC=48
 self.IPREC=48
 self.VMODE=2
 self.INTR=0
 self.BlockStart=0
 self.BlockSize=0
 self.QUOTIMER=0
 self.QUOCMP=0
 self.PreqOperand1=0
 self.PreqOperand2=0
 self.PreqHandled=0
 self.PreqReturn=0

 self.EntryPoint0=0
 self.EntryPoint1=0







 if self.Channel then
 for k,v in pairs(self.Channel)do
 v.Sound:Stop()
end
 end

 self.Waveform={}
self.Channel={}

self.Waveform[0]=WireSPU_GetSound("synth/square.wav")
self.Waveform[1]=WireSPU_GetSound("synth/saw.wav")
self.Waveform[2]=WireSPU_GetSound("synth/tri.wav")
self.Waveform[3]=WireSPU_GetSound("synth/sine.wav")

for chan=0,3 do
 self.Channel[chan]={
Sound=CreateSound(self.Entity.SoundSources[chan],self.Waveform[chan]),
Volume=1.0,
Pitch=100,
ADSR={x=0,y=0,z=1,w=0},
ADSRStage=0,
ADSRTime=0,
ADSRMode=1,
ADSRVolume=0,
}
end
end

WireSPU_SoundCache={}
function WireSPU_GetSound(name)
if!WireSPU_SoundCache[name]then
 WireSPU_SoundCache[name]=Sound(name)
end
 return WireSPU_SoundCache[name]
end






function VM:ReadString(address)
local charString=""
local charCount=0
 local currentChar=255

 while currentChar~=0 do
 currentChar=self:ReadCell(address+charCount)

if(currentChar>0)&&(currentChar<255)then
 charString=charString .. string.char(currentChar)
else
 if currentChar~=0 then
 self:Interrupt(23,currentChar)
return ""
end
 end

 charCount=charCount+1
 if charCount>8192 then
 self:Interrupt(23,0)
return ""
end
 end
 return charString
end





function VM:CalculateADSR(deltaTime)
for _,chan in pairs(self.Channel)do
 if chan.ADSRStage~=0 then

 local curTime=deltaTime+chan.ADSRTime
 chan.ADSRTime=curTime
 local attackTime=chan.ADSR.x/ 1000
 local decayTime=chan.ADSR.y/ 1000
 local sustainVol=chan.ADSR.z
 local releaseTime=chan.ADSR.w/ 1000
 local relVolume=chan.ADSRVolume
 local maxVolume=chan.Volume
 local curVolume=chan.Sound:GetVolume()









if chan.ADSRStage==1 then
 if curTime>=attackTime then
 chan.ADSRStage=2
 curTime=curTime - attackTime
 chan.ADSRTime=curTime
 else
 local mag=curTime/attackTime
 local vol=maxVolume*mag
 chan.Sound:ChangeVolume(vol)
chan.ADSRVolume=vol
 end
 end

 if chan.ADSRStage==2 then
 if curTime>=decayTime then
 if chan.ADSRMode==0 then
 chan.ADSRStage=4
 else
 chan.ADSRStage=3
 end
 curTime=curTime - decayTime
 chan.ADSRTime=curTime
 else
 local mag=curTime/ decayTime
 local vol=(maxVolume -(maxVolume*mag))+((maxVolume*sustainVol)*mag)
chan.Sound:ChangeVolume(vol)
chan.ADSRVolume=vol
 end
 end

 if chan.ADSRStage==3 then
 if curVolume~=(maxVolume*sustainVol)then
 chan.Sound:ChangeVolume(maxVolume*sustainVol)
chan.ADSRVolume=maxVolume*sustainVol
 end
 end

 if chan.ADSRStage==4 then
 if(releaseTime~=0)&&(curTime<releaseTime)then
 local mag=curTime/ releaseTime
 local vol=(maxVolume*relVolume)-((maxVolume*relVolume)*mag)
chan.Sound:ChangeVolume(vol)

elseif curVolume~=0 then
 chan.ADSRStage=0
 chan.Sound:ChangeVolume(0)
end
 end
 end
 end
end




VM.OpcodeTable={}
VM.OpcodeTable[111]=function(self)

self:Dyn_EmitBreak()
self.PrecompileBreak=true
end

VM.OpcodeTable[320]=function(self)
self:Dyn_Emit("$L CHAN = math.floor($1)")

self:Dyn_Emit("if CHAN == -1 then")
self:Dyn_Emit("for channel=0,WireSPU_MaxChannels-1 do")
self:Dyn_Emit("if VM.Channel[channel] then")
self:Dyn_Emit("VM.Channel[channel].Sound:Stop()")
self:Dyn_Emit("VM.Channel[channel].Pitch = 100")
self:Dyn_Emit("VM.Channel[channel].Volume = 1.0")
self:Dyn_Emit("VM.Channel[channel].ADSR = {x=0, y=0, z=1, w=0}")
self:Dyn_Emit("VM.Channel[channel].ADSRStage = 0")
self:Dyn_Emit("VM.Channel[channel].ADSRTime = 0")
self:Dyn_Emit("VM.Channel[channel].ADSRMode = 1")
self:Dyn_Emit("VM.Channel[channel].ADSRVolume = 0")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
self:Dyn_Emit("else")
self:Dyn_Emit("if VM.Channel[CHAN] then")
self:Dyn_Emit("VM.Channel[CHAN].Sound:Stop()")
self:Dyn_Emit("VM.Channel[CHAN].Pitch = 100")
self:Dyn_Emit("VM.Channel[CHAN].Volume = 1.0")
self:Dyn_Emit("VM.Channel[CHAN].ADSR = {x=0, y=0, z=1, w=0}")
self:Dyn_Emit("VM.Channel[CHAN].ADSRStage = 0")
self:Dyn_Emit("VM.Channel[CHAN].ADSRTime = 0")
self:Dyn_Emit("VM.Channel[CHAN].ADSRMode = 1")
self:Dyn_Emit("VM.Channel[CHAN].ADSRVolume = 0")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
end
VM.OpcodeTable[321]=function(self)
self:Dyn_Emit("$L CHAN = math.floor($1)")

self:Dyn_Emit("if (CHAN >= 0) and (CHAN < WireSPU_MaxChannels) then")
self:Dyn_Emit("if VM.Channel[CHAN] then")
self:Dyn_Emit("VM.Channel[CHAN].Sound:PlayEx(VM.Channel[CHAN].Volume,VM.Channel[CHAN].Pitch)")
self:Dyn_Emit("VM.Channel[CHAN].ADSRStage = 1")
self:Dyn_Emit("VM.Channel[CHAN].ADSRTime = 0")
self:Dyn_Emit("VM.Channel[CHAN].ADSRVolume = 0")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
end
VM.OpcodeTable[322]=function(self)
self:Dyn_Emit("$L CHAN = math.floor($1)")

self:Dyn_Emit("if (CHAN >= 0) and (CHAN < WireSPU_MaxChannels) then")
self:Dyn_Emit("if VM.Channel[CHAN] then")
self:Dyn_Emit("VM.Channel[CHAN].Sound:Stop()")
self:Dyn_Emit("VM.Channel[CHAN].ADSRStage = 0")
self:Dyn_Emit("VM.Channel[CHAN].ADSRTime = 0")
self:Dyn_Emit("VM.Channel[CHAN].ADSRVolume = 0")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
end
VM.OpcodeTable[323]=function(self)
self:Dyn_Emit("$L CHAN = math.floor($1)")

self:Dyn_Emit("if (CHAN >= 0) and (CHAN < WireSPU_MaxChannels) then")
self:Dyn_Emit("if VM.Channel[CHAN] then")
self:Dyn_Emit("VM.Channel[CHAN].ADSRStage = 1")
self:Dyn_Emit("VM.Channel[CHAN].ADSRTime = 0")
self:Dyn_Emit("VM.Channel[CHAN].ADSRVolume = 0")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
end
VM.OpcodeTable[324]=function(self)
self:Dyn_Emit("$L CHAN = math.floor($1)")

self:Dyn_Emit("if (CHAN >= 0) and (CHAN < WireSPU_MaxChannels) then")
self:Dyn_Emit("if VM.Channel[CHAN] then")
self:Dyn_Emit("VM.Channel[CHAN].ADSRStage = 4")
self:Dyn_Emit("VM.Channel[CHAN].ADSRTime = 0")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
end


VM.OpcodeTable[330]=function(self)
self:Dyn_Emit("$L WAVE = math.floor($1)")
self:Dyn_Emit("$L NAME = VM:ReadString($2)")
self:Dyn_EmitInterruptCheck()

self:Dyn_Emit("if (WAVE >= 0) and (WAVE < 8192) then")
self:Dyn_Emit("VM.Waveform[WAVE] = WireSPU_GetSound(NAME)")
self:Dyn_Emit("end")
end
VM.OpcodeTable[331]=function(self)
self:Dyn_Emit("$L CHAN = math.floor($1)")
self:Dyn_Emit("$L WAVE = math.floor($2)")

self:Dyn_Emit("if (WAVE >= 0) and (WAVE < 8192) and (CHAN >= 0) and (CHAN < WireSPU_MaxChannels) then")
self:Dyn_Emit("if VM.Waveform[WAVE] then")
self:Dyn_Emit("if VM.Channel[CHAN] then")
self:Dyn_Emit("if VM.Channel[CHAN].Sound:IsPlaying() then")
self:Dyn_Emit("VM.Channel[CHAN].Sound:Stop()")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
self:Dyn_Emit("VM.Channel[CHAN] = { Sound = CreateSound(VM.Entity.SoundSources[CHAN],VM.Waveform[WAVE]), Pitch = 100, Volume = 1.0 }")
self:Dyn_Emit("VM.Channel[CHAN].ADSR = {x=0, y=0, z=1, w=0}")
self:Dyn_Emit("VM.Channel[CHAN].ADSRStage = 0")
self:Dyn_Emit("VM.Channel[CHAN].ADSRTime = 0")
self:Dyn_Emit("VM.Channel[CHAN].ADSRMode = 1")
self:Dyn_Emit("VM.Channel[CHAN].ADSRVolume = 0")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
end
VM.OpcodeTable[332]=function(self)
self:Dyn_Emit("$L CHAN = math.floor($1)")
self:Dyn_Emit("$L X = $2")

self:Dyn_Emit("if (CHAN >= 0) and (CHAN < WireSPU_MaxChannels) then")
self:Dyn_Emit("if VM.Channel[CHAN] then")
self:Dyn_Emit("VM.Channel[CHAN].ADSRMode = X")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
end
VM.OpcodeTable[333]=function(self)
self:Dyn_Emit("$L CHAN = math.floor($1)")
self:Dyn_Emit("$L X = $2")

self:Dyn_Emit("if (CHAN >= 0) and (CHAN < WireSPU_MaxChannels) then")
self:Dyn_Emit("if VM.Channel[CHAN] then")
self:Dyn_Emit("VM.Channel[CHAN].Sound:ChangeVolume(math.Clamp(X,0,1),0)")
self:Dyn_Emit("VM.Channel[CHAN].Volume = math.Clamp(X,0,1)")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
end
VM.OpcodeTable[334]=function(self)
self:Dyn_Emit("$L CHAN = math.floor($1)")
self:Dyn_Emit("$L X = $2")

self:Dyn_Emit("if (CHAN >= 0) and (CHAN < WireSPU_MaxChannels) then")
self:Dyn_Emit("if VM.Channel[CHAN] then")
self:Dyn_Emit("VM.Channel[CHAN].Sound:ChangePitch(math.Clamp(X*100,0,255),0)")
self:Dyn_Emit("VM.Channel[CHAN].Pitch = math.Clamp(X*100,0,255)")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
end
VM.OpcodeTable[335]=function(self)
end
VM.OpcodeTable[336]=function(self)
end
VM.OpcodeTable[337]=function(self)
end
VM.OpcodeTable[338]=function(self)
self:Dyn_Emit("$L CHAN = math.floor($1)")
self:Dyn_Emit("$L VEC = VM:ReadVector4f($2 + VM."..(self.EmitOperandSegment[2]||"DS")..")")
self:Dyn_EmitInterruptCheck()

self:Dyn_Emit("if (CHAN >= 0) and (CHAN < WireSPU_MaxChannels) then")
self:Dyn_Emit("if VM.Channel[CHAN] then")
self:Dyn_Emit("VM.Channel[CHAN].ADSR = VEC")
self:Dyn_Emit("VM.Channel[CHAN].ADSRStage = 0")
self:Dyn_Emit("VM.Channel[CHAN].ADSRTime = 0")
self:Dyn_Emit("end")
self:Dyn_Emit("end")
end
