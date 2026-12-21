-- oink.industries
-- lua source: addons/wire/lua/wire/gpulib.lua




















GPULib={}

local GPU={}
GPU.__index=GPU
GPULib.GPU=GPU

function GPULib.WireGPU(ent,...)
local self={
entindex=ent&&ent:EntIndex()||0,
Entity=ent||NULL,
}
setmetatable(self,GPU)
self:Initialize(...)
return self
end
WireGPU=GPULib.WireGPU

function GPU:SetTranslucentOverride(bool)
self.translucent=bool
end

function GPU:GetInfo()
local ent=self.Entity
 if!ent:IsValid()then ent=self.actualEntity end
 if!ent then return end

 local model=ent:GetModel()
local monitor=WireGPU_Monitors[model]

local pos=ent:LocalToWorld(monitor.offset)
local ang=ent:LocalToWorldAngles(monitor.rot)

return monitor,pos,ang
end

 do
 local materialCache={}
function GPULib.Material(name)
if!materialCache[name]then
 local protoMaterial=Material(name)
local textureName=protoMaterial:GetString("$basetexture")
local imageName=protoMaterial:GetName()
local materialParameters={
["$basetexture"]=textureName,
["$vertexcolor"]=1,
["$vertexalpha"]=1,
}
materialCache[name]=CreateMaterial(imageName.."_DImage","UnlitGeneric",materialParameters)
end
 return materialCache[name]
end


 local RT_CACHE_SIZE=64
 local RenderTargetCache={}


for i=1,RT_CACHE_SIZE do
 local Target={
false,
nil
}
table.insert(RenderTargetCache,Target)
end


 local function GetRT()
for i,RT in ipairs(RenderTargetCache)do
 if!RT[1]then
 local rendertarget=RT[2]
if rendertarget then
 RT[1]=true
 return rendertarget
 else
 local rendertarget=GetRenderTargetEx("WireGPU_RT_".. i,1024,1024,RT_SIZE_NO_CHANGE,MATERIAL_RT_DEPTH_SEPARATE,256,0,12)
if rendertarget then
 RT[1]=true
 RT[2]=rendertarget
 return rendertarget
 else
 RT[1]=true
 ErrorNoHalt("Wiremod: Render target WireGPU_RT_".. i .. " could not be created!\n")
end
 end
 end
 end

 ErrorNoHalt("All render targets are in use, some wire screens may not draw!\n")
return nil

 end


 local function FreeRT(rt)

for i,RT in pairs(RenderTargetCache)do
 if RT[2]==rt then

 RT[1]=false
 return
 end
 end

 ErrorNoHalt("RT Screen ",rt," could not be freed (not found)\n")

end




 local fontData=
{
font="lucida console",
size=40,
weight=800,
antialias=true,
additive=false,
}
surface.CreateFont("WireGPU_ConsoleFont",fontData)
surface.CreateFont("LCDFontBlur",{
font="Alphanumeric LCD",
size=26,
antialias=false,
blursize=1
})
surface.CreateFont("LCDFont",{
font="Alphanumeric LCD",
size=26,
antialias=false
})



WireGPU_matScreen=CreateMaterial("sprites/GPURT","UnlitGeneric",{
["$vertexcolor"]=1,
["$vertexalpha"]=1,
["$translucent"]=1,
["$ignorez"]=1,
["$nolod"]=1,
})
WireGPU_matBuffer=CreateMaterial("sprites/GPUBUF","UnlitGeneric",{
["$vertexcolor"]=1,
["$vertexalpha"]=1,
["$translucent"]=1,
["$ignorez"]=1,
["$nolod"]=1,
})


function GPU:Initialize(no_rendertarget)
if no_rendertarget then return nil end



 if self.RT then
 ErrorNoHalt("Warning: GPU:Initialize called, but an RT still existed. Maybe you are not killing it properly?")
FreeRT(self.RT)
end


 self.RT=GetRT()
if!self.RT then
 return nil
 end


 self.ForceClear=true
 return self.RT
 end

 function GPULib.WireGPU(ent,...)
local self={
entindex=ent&&ent:EntIndex()||0,
Entity=ent||NULL,
}
setmetatable(self,GPU)
self:Initialize(...)
return self
 end

 function GPU:Finalize()
if!self.RT then return end
 timer.Simple(0.2,function()
if IsValid(self.Entity)then

 return
 end
 self:FreeRT()
end)
end

 function GPU:FreeRT()
FreeRT(self.RT)
self.RT=nil
 end

 function GPU:Clear(color)
if!self.RT then return end
 render.ClearRenderTarget(self.RT,color||Color(0,0,0,0))
end

 local texcoords={
[0]={
{u=0,v=0},
{u=1,v=0},
{u=1,v=1},
{u=0,v=1},
},
{
{u=0,v=1},
{u=0,v=0},
{u=1,v=0},
{u=1,v=1},
},
{
{u=1,v=1},
{u=0,v=1},
{u=0,v=0},
{u=1,v=0},
},
{
{u=1,v=0},
{u=1,v=1},
{u=0,v=1},
{u=0,v=0},
},
}

function GPU.DrawScreen(x,y,w,h,rotation,scale,uvclipx,uvclipy)

local vertices={






{x=x,y=y},
{x=x+w,y=y},
{x=x+w,y=y+h},
{x=x,y=y+h},
}


local rotated_texcoords=texcoords[rotation]||texcoords[0]
for index,vertex in ipairs(vertices)do
 local tex=rotated_texcoords[index]
if tex.u==0 then
 vertex.u=tex.u-scale
 else
 vertex.u=tex.u+scale+uvclipx
 end
 if tex.v==0 then
 vertex.v=tex.v-scale
 else
 vertex.v=tex.v+scale+uvclipy
 end
 end

 surface.DrawPoly(vertices)

end

 function GPU:RenderToGPU(renderfunction)
if!self.RT then return end

 if self.ForceClear then
 self:Clear()
self.ForceClear=nil
 end

 local oldw=ScrW()
local oldh=ScrH()

local NewRT=self.RT
 local OldRT=render.GetRenderTarget()

render.SetRenderTarget(NewRT)
render.SetViewPort(0,0,1024,1024)
cam.Start2D()
local ok,err=xpcall(renderfunction,debug.traceback)
if!ok then ErrorNoHalt(err)end
 cam.End2D()
render.SetViewPort(0,0,oldw,oldh)
render.SetRenderTarget(OldRT)
end


 function GPU:RenderToWorld(width,height,renderfunction,zoffset,emulateRT)
local monitor,pos,ang=self:GetInfo()

if zoffset then
 pos=pos+ang:Up()*zoffset
 end

 if emulateRT then
 pos=pos - ang:Right()*(monitor.y2-monitor.y1)/2
 pos=pos - ang:Forward()*(monitor.x2-monitor.x1)/2
 end

 local h=width&&width*monitor.RatioX||height||1024
 local w=width||h/monitor.RatioX
 local x=-w/2
 local y=-h/2

 local res=monitor.RS*1024/h
 cam.Start3D2D(pos,ang,res)
local ok,err=xpcall(renderfunction,debug.traceback,x,y,w,h,monitor,pos,ang,res)
if!ok then ErrorNoHalt(err)end
 cam.End3D2D()
end

 function GPU:Render(rotation,scale,width,height,postrenderfunction,uvclipx,uvclipy)
if!self.RT then return end

 local monitor,pos,ang=self:GetInfo()

local OldTex=WireGPU_matScreen:GetTexture("$basetexture")
WireGPU_matScreen:SetTexture("$basetexture",self.RT)

local res=monitor.RS
 cam.Start3D2D(pos,ang,res)
local ok,err=xpcall(function()
local aspect=1/monitor.RatioX
 local w=(width||1024)*aspect
 local h=(height||1024)
local x=-w/2
 local y=-h/2

 local translucent=self.translucent

 if translucent==nil then
 translucent=monitor.translucent
 end

 if!translucent then
 surface.SetDrawColor(0,0,0,255)
surface.DrawRect(-512*aspect,-512,1024*aspect,1024)
end

 surface.SetDrawColor(255,255,255,255)
surface.SetMaterial(WireGPU_matScreen)

render.PushFilterMag(self.texture_filtering||TEXFILTER.POINT)
render.PushFilterMin(self.texture_filtering||TEXFILTER.POINT)

self.DrawScreen(x,y,w,h,rotation||0,scale||0,uvclipx||0,uvclipy||0)

render.PopFilterMin()
render.PopFilterMag()

if postrenderfunction then postrenderfunction(pos,ang,res,aspect,monitor)end
 end,debug.traceback)
if!ok then ErrorNoHalt(err)end
 cam.End3D2D()

WireGPU_matScreen:SetTexture("$basetexture",OldTex)
end



 local GPUs={}

function WireGPU_NeedRenderTarget(entindex)
if!GPUs[entindex]then GPUs[entindex]=GPULib.WireGPU(Entity(entindex))end
 return GPUs[entindex].RT
 end

 function WireGPU_GetMyRenderTarget(entindex)
local self=GPUs[entindex]
if self.RT then return self.RT end

 return self:Initialize()
end

 function WireGPU_ReturnRenderTarget(entindex)
return GPUs[entindex]:Finalize()
end

 function WireGPU_DrawScreen(x,y,w,h,rotation,scale)
return GPU.DrawScreen(x,y,w,h,rotation,scale)
end

end


 do

 usermessage.Hook("wire_gpulib_setent",function(um)
local screen=Entity(um:ReadShort())
if!screen:IsValid()then return end
 if!screen.GPU then return end

 local ent=Entity(um:ReadShort())
if!ent:IsValid()then return end

 screen.GPU.Entity=ent
 screen.GPU.entindex=ent:EntIndex()

if screen==ent then return end

 screen.GPU.actualEntity=screen

 local model=ent:GetModel()
local monitor=WireGPU_Monitors[model]

local h=1024*monitor.RS
 local w=h/monitor.RatioX
 local x=-w/2
 local y=-h/2

 local corners={
{x,y},
{x,y+h},
{x+w,y},
{x+w,y+h},
}

local mins,maxs=screen:OBBMins(),screen:OBBMaxs()

local timerid="wire_gpulib_updatebounds"..screen:EntIndex()
local function setbounds()
if!screen:IsValid()then
 timer.Remove(timerid)
return
 end
 if!ent:IsValid()then
 timer.Remove(timerid)

screen.ExtraRBoxPoints[1001]=nil
 screen.ExtraRBoxPoints[1002]=nil
 screen.ExtraRBoxPoints[1003]=nil
 screen.ExtraRBoxPoints[1004]=nil
 Wire_UpdateRenderBounds(screen)

screen.GPU.Entity=screen.GPU.actualEntity
 screen.GPU.entindex=screen.GPU.actualEntity:EntIndex()
screen.GPU.actualEntity=nil

 return
 end

 local ang=ent:LocalToWorldAngles(monitor.rot)
local pos=ent:LocalToWorld(monitor.offset)

screen.ExtraRBoxPoints=screen.ExtraRBoxPoints||{}
for i,x,y in ipairs_map(corners,unpack)do
 local p=Vector(x,y,0)
p:Rotate(ang)
p=screen:WorldToLocal(p+pos)

screen.ExtraRBoxPoints[i+1000]=p
 end

 Wire_UpdateRenderBounds(screen)
end

 timer.Create(timerid,5,0,setbounds)

setbounds()
end)











end





 do



 local writeHandler={}
function GPULib.ClientCacheCallback(ent,writeFunction)
writeHandler[ent&&ent:EntIndex()||0]=writeFunction
 end











 local function GPULib_MemorySync(um)

local GPUIdx=um:ReadLong()
local GPU=ents.GetByIndex(GPUIdx)
if!GPU then return end
 if!GPU:IsValid()then return end
 if!writeHandler[GPUIdx]then return end


 local blockCount=0
 local currentOffset=0
 while true do

 blockCount=blockCount+1
 if blockCount>256 then error("GPULib usermessage read error")return end


 local dataFlags=um:ReadChar()+128
 if dataFlags==240 then return end

 local offsetSize=dataFlags%4
 local repeatCount=math.floor(dataFlags/4)%4
 local dataCount=math.floor(dataFlags/16)%4
 local valueSize=math.floor(dataFlags/64)%4

 local Repeat=0
 local Count=0

 if offsetSize>0 then
 local deltaOffset=0
 if offsetSize==1 then deltaOffset=um:ReadChar()end
 if offsetSize==2 then deltaOffset=um:ReadShort()end
 if offsetSize==3 then deltaOffset=um:ReadFloat()end
 currentOffset=currentOffset+deltaOffset

 end

 if dataCount==0 then Count=1 end
 if dataCount==1 then Count=um:ReadChar()+130 end
 if dataCount==2 then Count=2 end
 if dataCount==3 then Count=3 end

 if repeatCount==0 then Repeat=1 end
 if repeatCount==1 then Repeat=um:ReadChar()+130 end
 if repeatCount==2 then Repeat=2 end
 if repeatCount==3 then Repeat=4 end







 for i=1,Count do
 local Value=0
 if valueSize==0 then Value=um:ReadChar()end
 if valueSize==1 then Value=um:ReadShort()end
 if valueSize==2 then Value=um:ReadLong()end
 if valueSize==3 then Value=um:ReadFloat()end

 for j=1,Repeat do

 writeHandler[GPUIdx](currentOffset,Value)
currentOffset=currentOffset+1
 end
 end
 end
 end
 usermessage.Hook("wire_memsync",GPULib_MemorySync)


























































































































































































































































































end
