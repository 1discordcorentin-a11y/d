-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_gpu/cl_init.lua
include("cl_gpuvm.lua")
include("shared.lua")

DEFINE_BASECLASS("base_wire_entity")
local Monitors={}
local MonitorLookup={}
local HUDLookup={}




local function recalculateMonitorLookup()
MonitorLookup={}
HUDLookup={}
for gpuIdx,linkedGPUs in pairs(Monitors)do
 for _,linkedGPUIdx in pairs(linkedGPUs)do
 local linkedEnt=ents.GetByIndex(linkedGPUIdx)
if linkedEnt&&linkedEnt:IsValid()then
 if linkedEnt:IsPlayer()then
 HUDLookup[linkedGPUIdx]=gpuIdx
 else
 MonitorLookup[linkedGPUIdx]=gpuIdx
 end
 end
 end
 end
end

local function GPU_MonitorState(um)

local gpuIdx=um:ReadLong()
Monitors[gpuIdx]={}


local count=um:ReadShort()
for i=1,count do
 Monitors[gpuIdx][i]=um:ReadLong()
end


 recalculateMonitorLookup()
end
usermessage.Hook("wire_gpu_monitorstate",GPU_MonitorState)





local function GPU_MemoryModel(um)
local GPU=ents.GetByIndex(um:ReadLong())
if!GPU then return end
 if!GPU:IsValid()then return end

 if GPU.VM then
 GPU.VM.ROMSize=um:ReadLong()
GPU.VM.SerialNo=um:ReadFloat()
GPU.VM.RAMSize=GPU.VM.ROMSize
 else
 GPU.ROMSize=um:ReadLong()
GPU.SerialNo=um:ReadFloat()
end
 GPU.ChipType=um:ReadShort()
end
usermessage.Hook("wire_gpu_memorymodel",GPU_MemoryModel)

local function GPU_SetExtensions(um)
local GPU=ents.GetByIndex(um:ReadLong())
if!GPU then return end
 if!GPU:IsValid()then return end
 local extstr=um:ReadString()
local extensions=CPULib:FromExtensionString(extstr,"GPU")
if GPU.VM then
 GPU.VM.Extensions=extensions
 CPULib:LoadExtensions(GPU.VM,"GPU")
end
 GPU.ZVMExtensions=extstr
end
usermessage.Hook("wire_gpu_extensions",GPU_SetExtensions)

local wire_gpu_frameratio=CreateClientConVar("wire_gpu_frameratio",4)

function ENT:Initialize()

self.VM=CPULib.VirtualMachine()
self.VM.SerialNo=CPULib.GenerateSN("GPU")
self.VM.RAMSize=65536
 self.VM.ROMSize=65536
 self.VM.PCAP=0
 self.VM.RQCAP=0
 self.VM.CPUVER=1.0
 self.VM.CPUTYPE=1
 self.ChipType=0
 self.VM.Extensions=CPULib:FromExtensionString(self.ZVMExtensions,"GPU")


self:OverrideVM()
self.VM:HardReset()


self.VM.CurrentBuffer=2
 self.VM.LastBuffer=2
 self.VM.RenderEnable=0
 self.VM.VertexMode=0
 self.VM.MemBusBuffer={}
self.VM.MemBusCount=0
 self.VM.LateFrames=0


 self.GPU=WireGPU(self)
self.In3D2D=false
 self.In2D=false


 GPULib.ClientCacheCallback(self,function(Address,Value)
self.VM:WriteCell(Address,Value)
self.VM.ROM[Address]=Value
 end)


local tempDrawOutline=self.DrawEntityOutline
 self.DrawEntityOutline=function(self)if self.ChipType~=0 then tempDrawOutline(self)end end
end


function ENT:AssertSpriteBufferExists()
if!self.SpriteGPU then self.SpriteGPU=WireGPU(self)end
end






function ENT:OnRemove()
GPULib.ClientCacheCallback(self,nil)
self.GPU:Finalize()
if self.SpriteGPU then self.SpriteGPU:Finalize()end
 BaseClass.OnRemove(self)
end






function ENT:Run(isAsync)

local Cycles
 if isAsync then

 self.VM.Memory[65527]=math.Clamp(self.VM.Memory[65527],1,1200000)


Cycles=math.max(1,math.floor(self.VM.Memory[65527]*self.DeltaTime*0.5))
self.VM.TimerDT=self.DeltaTime/Cycles
 self.VM.TIMER=self.CurrentTime
 self.VM.QuotaOverrunFunc=self.VM.AsyncQuotaOverrun
 self.VM.ASYNC=1
 else
 Cycles=50000
 self.VM:Reset()
self.VM.TimerDT=self.DeltaTime
 self.VM.TIMER=self.CurrentTime
 if self.VM.INIT==0 then
 self.VM.IP=self.VM.EntryPoint1
 self.VM.INIT=1
 else
 if self.VM.SyncQuotaIP then
 self.VM.IP=self.VM.SyncQuotaIP
 else
 self.VM.IP=self.VM.EntryPoint0
 end
 end
 self.VM.QuotaOverrunFunc=self.VM.SyncQuotaOverrun
 self.VM.ASYNC=0
 end
 local function getCode(self)
local mem={}
for i=0,16 do
 mem[i]=self.VM:ReadCell(i)
end
 return mem
 end

 while(Cycles>0)&&(self.VM.INTR==0)do
 self.VM.QuotaSupported=1
 self.VM.Quota=self.VM.TMR+Cycles
 local previousTMR=self.VM.TMR
 if self.VM.QuotaOverrunFunc then
 self.VM:QuotaOverrunFunc()
else
 self.VM:Step()
end
 Cycles=Cycles -(self.VM.TMR - previousTMR)

if(self.VM.ASYNC==0)&&(Cycles<0)&&!self.VM.QuotaOverrunFunc then self.VM:Interrupt(17,0)end
 if(self.VM.ASYNC==0)&&(self.VM.LateFrames>1)then self.VM:Interrupt(18,0)end
 self.VM.QuotaSupported=0
 end


 if isAsync then
 self.VM.AsyncQuotaOverrun=self.VM.QuotaOverrunFunc
 else
 self.VM.SyncQuotaOverrun=self.VM.QuotaOverrunFunc
 if self.VM.SyncQuotaOverrun then
 self.VM.SyncQuotaIP=self.VM.IP
 self.VM.LateFrames=self.VM.LateFrames+1
 else
 self.VM.SyncQuotaIP=nil
 self.VM.LateFrames=0
 end
 end


 if self.VM.ASYNC==1 then self.VM.INTR=0 end
end






function ENT:SetRendertarget(ID)
if ID==1 then self:AssertSpriteBufferExists()end

 if!ID then
 if self.In2D==true then self.In2D=false cam.End2D()end
 if self.ScreenRTSet then
 render.SetViewPort(0,0,self.ScreenRTWidth,self.ScreenRTHeight)
render.SetRenderTarget(self.ScreenRT)

self.ScreenRTSet=nil
 self.ScreenRT=nil

 self.VM.ScreenWidth=self.VM.VertexScreenWidth||512
 self.VM.ScreenHeight=self.VM.VertexScreenHeight||512
 end
 if self.VertexCamSettings&&(!self.In3D2D)then
 cam.Start3D2D(self.VertexCamSettings[1],self.VertexCamSettings[2],self.VertexCamSettings[3])
self.In3D2D=true
 end
 self.VM.CurrentBuffer=2
 if self.VM.VertexMode==0 then self.VM.RenderEnable=0 end
 else

 local noRT=true
 if!self.ScreenRTSet then
 self.ScreenRT=render.GetRenderTarget()
self.ScreenRTWidth=ScrW()
self.ScreenRTHeight=ScrH()
self.ScreenRTSet=true
 noRT=false
 end


 local newRT
 if ID==0
 then newRT=self.GPU.RT
 else newRT=self.SpriteGPU.RT
 end

 if!newRT then return end


 if self.In2D==true then self.In2D=false cam.End2D()end

 if self.In3D2D==true then self.In3D2D=false cam.End3D2D()end

 render.SetRenderTarget(newRT)
render.SetViewPort(0,0,512,512)
cam.Start2D()
self.In2D=true


 self.VM.ScreenWidth=512
 self.VM.ScreenHeight=512
 self.VM.CurrentBuffer=ID

 if self.VM.VertexMode==0 then self.VM.RenderEnable=1 end
 end
end






function ENT:RenderGPU()
self.VM.VertexMode=0
 self:SetRendertarget(0)

if self.VM:ReadCell(65531)==0 then
 if self.VM:ReadCell(65533)==1 then
 surface.SetDrawColor(0,0,0,255)
surface.DrawRect(0,0,self.VM.ScreenWidth,self.VM.ScreenHeight)
end
 if self.VM:ReadCell(65535)==1 then
 self:Run(false)
end
 end


 self:SetRendertarget()
end


function ENT:RenderVertex(width,height)
self.VM.VertexMode=1
 self.VM.RenderEnable=1
 self:SetRendertarget()

self.VM.ScreenWidth=width||512
 self.VM.ScreenHeight=height||512
 self.VM.VertexScreenWidth=self.VM.ScreenWidth
 self.VM.VertexScreenHeight=self.VM.ScreenHeight

 if self.VM:ReadCell(65531)==0 then
 if self.VM:ReadCell(65533)==1 then
 surface.SetDrawColor(0,0,0,255)
surface.DrawRect(0,0,self.VM.ScreenWidth,self.VM.ScreenHeight)
end
 if self.VM:ReadCell(65535)==1 then
 self:Run(false)
end
 end

 self.VM.VertexScreenWidth=nil
 self.VM.VertexScreenHeight=nil
 self.VM.VertexMode=0
 self:SetRendertarget()
end


function ENT:RenderMisc(pos,ang,resolution,aspect,monitor)
self.VM:WriteCell(65513,aspect)
local ply=LocalPlayer()
local trace=ply:GetEyeTraceNoCursor()
if trace.Entity&&trace.Entity:IsValid()&&trace.Entity==self then
 local dist=trace.Normal:Dot(trace.HitNormal)*trace.Fraction*(-32768)
dist=math.max(dist,trace.Fraction*32768-self:BoundingRadius())

if dist<256 then
 local pos=WorldToLocal(trace.HitPos,Angle(),pos,ang)
local x=0.5+pos.x/(monitor.RS*(1024/monitor.RatioX))
local y=0.5-pos.y/(monitor.RS*1024)

local cursorOffset=0
 if self.VM:ReadCell(65532)==1 then
 cursorOffset=0.5
 end

 self.VM:WriteCell(65505,x - cursorOffset)
self.VM:WriteCell(65504,y - cursorOffset)

if self.VM:ReadCell(65503)==1 then
 surface.SetDrawColor(255,255,255,255)
surface.SetTexture(surface.GetTextureID("gui/arrow"))
x=math.Clamp(x,0+cursorOffset,1+cursorOffset)
y=math.Clamp(y,0+cursorOffset,1+cursorOffset)
surface.DrawTexturedRectRotated(-512*aspect+x*1024*aspect+10,-512+y*1024+12,32,32,45)
end
 end
 end
end


local VECTOR_1_1_1=Vector(1,1,1)


function ENT:Draw(flags)

self.CurrentTime=CurTime()
self.DeltaTime=math.min(1/30,self.CurrentTime -(self.PreviousTime||0))
self.PreviousTime=self.CurrentTime


 self:DrawModel(flags)

local tone=render.GetToneMappingScaleLinear()
render.SetToneMappingScaleLinear(VECTOR_1_1_1)


local videoSource=MonitorLookup[self:EntIndex()]
if videoSource then
 local videoGPU=ents.GetByIndex(videoSource)
if videoGPU&&videoGPU:IsValid()&&videoGPU.GPU then
 videoGPU.GPU.Entity=self
 videoGPU.GPU:Render(
videoGPU.VM:ReadCell(65522),videoGPU.VM:ReadCell(65523)-videoGPU.VM:ReadCell(65518)/512,
512*math.Clamp(videoGPU.VM:ReadCell(65525),0,1),512*math.Clamp(videoGPU.VM:ReadCell(65524),0,1)
)
videoGPU.GPU.Entity=videoGPU
 end
 else
 if self.DeltaTime>0 then

 if self.VM.Memory[65532]==0 then
 local FrameRate=wire_gpu_frameratio:GetFloat()||4
 self.FramesSinceRedraw=(self.FramesSinceRedraw||0)+1
 self.FrameInstructions=0
 if self.FramesSinceRedraw>=FrameRate then
 self.FramesSinceRedraw=0
 self:RenderGPU()
end
 end


 if self.VM.Memory[65528]==1 then
 self.VM.VertexMode=0
 if self.VM.LastBuffer<2
 then self:SetRendertarget(self.VM.LastBuffer)
else self:SetRendertarget()end

 self.VM:RestoreAsyncThread()
self:Run(true)
self.VM:SaveAsyncThread()

self:SetRendertarget()
end
 end


 if self.ChipType==0 then
 if self.VM.Memory[65532]==0 then
 self.GPU:Render(
self.VM:ReadCell(65522),self.VM:ReadCell(65523)-self.VM:ReadCell(65518)/512,
1024*math.Clamp(self.VM:ReadCell(65525),0,1),1024*math.Clamp(self.VM:ReadCell(65524),0,1),
function(pos,ang,resolution,aspect,monitor)
self:RenderMisc(pos,ang,resolution,aspect,monitor)
end,-0.5,-0.5
)
else

 local monitor,pos,ang=self.GPU:GetInfo()


pos=pos - ang:Right()*(monitor.y2-monitor.y1)/2
 pos=pos - ang:Forward()*(monitor.x2-monitor.x1)/2

 local width,height=1024*math.Clamp(self.VM.Memory[65525],0,1),
1024*math.Clamp(self.VM.Memory[65524],0,1)

local h=width&&width*monitor.RatioX||height||1024
 local w=width||h/monitor.RatioX
 local x=-w/2
 local y=-h/2

 local res=monitor.RS*1024/h
 self.VertexCamSettings={pos,ang,res}
cam.Start3D2D(pos,ang,res)
self.In3D2D=true
 local ok,err=xpcall(function()
self:RenderVertex(1024,1024*monitor.RatioX)
self:RenderMisc(pos,ang,res,1/monitor.RatioX,monitor)
end,debug.traceback)
if!ok then ErrorNoHalt(err)end
 if self.In3D2D then self.In3D2D=false cam.End3D2D()end
 self.VertexCamSettings=nil
 end
 end
 end

 render.SetToneMappingScaleLinear(tone)
Wire_Render(self)
end





function ENT:Think()
for k,v in pairs(self.VM.MemBusBuffer)do
 RunConsoleCommand("wgm",self:EntIndex(),k,v)
end
 self.VM.MemBusBuffer={}
self.VM.MemBusCount=0
end






local function GPU_DrawHUD()
local videoSource=HUDLookup[LocalPlayer():EntIndex()]
if videoSource then
 local videoGPU=ents.GetByIndex(videoSource)
if videoGPU&&videoGPU:IsValid()&&videoGPU.RenderVertex then
 local screenWidth=ScrW()
local screenHeight=ScrH()

videoGPU:Draw()
videoGPU:RenderVertex(screenWidth,screenHeight)
end
 end
end
hook.Add("HUDPaint","wire_gpu_drawhud",GPU_DrawHUD)
