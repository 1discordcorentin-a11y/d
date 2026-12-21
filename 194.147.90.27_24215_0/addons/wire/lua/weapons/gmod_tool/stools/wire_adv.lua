-- oink.industries
-- lua source: addons/wire/lua/weapons/gmod_tool/stools/wire_adv.lua



local OLD_TOOL=TOOL
TOOL=nil
include("wire/tool_loader.lua")
TOOL=OLD_TOOL

TOOL.Category="Tools"
TOOL.Name="Wire"
TOOL.Tab="Wire"

do
 language.Add("Tool.wire_adv.name","Wiring Tool")
language.Add("Tool.wire_adv.desc","Connect things with wires. (Press Shift+F to switch to the debugger tool)")
language.Add("Tool.wire_adv.desc2","Used to connect wirable props.")
language.Add("WireTool_width","Width:")
language.Add("WireTool_material","Material:")
language.Add("WireTool_colour","Colour:")
language.Add("WireTool_stick","Stick to surfaces")
TOOL.Information={
{name="left_0",stage=0,text="Select input (Shift: Select multiple; Alt: Select all)"},
{name="right_0",stage=0,text="Next"},
{name="reload_0",stage=0,text="Unlink (Alt: Unlink all)"},
{name="mwheel_0",stage=0,text="Mouse wheel: Next"},
{name="left_1",stage=1,text="Select entity"},
{name="right_1",stage=1,text="Add wirepoint"},
{name="f_0",stage=1,text="F: Undo wirepoint"},
{name="reload_1",stage=1,text="Cancel"},
{name="left_2",stage=2,text="Select output (Alt: Auto-connect matching input/outputs)"},
{name="right_2",stage=2,text="Next"},
{name="mwheel_2",stage=2,text="Mouse wheel: Next"},
{name="shift_reload",stage=0,text="Shift + Reload: Remove wirelink and entity outputs"}
}
for _,info in pairs(TOOL.Information)do
 language.Add("Tool.wire_adv.".. info.name,info.text)
end

 TOOL.Wire_ToolMenuIcon="icon16/connect.png"
end

TOOL.ClientConVar={
width=2,
material="cable/cable2",
r=255,
g=255,
b=255,
stick=1
}

util.PrecacheSound("weapons/pistol/pistol_empty.wav")
util.PrecacheSound("buttons/lightswitch2.wav")
util.PrecacheSound("buttons/button16.wav")


local function isTableEmpty(t)return t~=nil&&next(t)~=nil end










































































































































































 do




 TOOL._stage=0
 function TOOL:SetStage(stage)
self._stage=stage
 end
 function TOOL:GetStage()
return self._stage
 end
 function TOOL:SanitizeUpload()
for i=#self.Wiring,1,-1 do
 local wiring=self.Wiring[i]
local inputentity=wiring[3]
local outputentity=wiring[5]
local outputname=wiring[7]

if!IsValid(inputentity)||
!IsValid(outputentity)||
!outputname then

 table.remove(self.Wiring,i)
end
 end
 end
 function TOOL:Upload()
self:SanitizeUpload()

net.Start("wire_adv_upload")
net.WriteUInt(1,8)
net.WriteTable(self.Wiring)
net.SendToServer()

self:Holster()
end
 function TOOL:Unwire(ent,names)
net.Start("wire_adv_upload")
net.WriteUInt(2,8)
net.WriteEntity(ent)
net.WriteTable(names)
net.SendToServer()
end





 TOOL.AimingEnt2=nil
 TOOL.CurrentInputs=nil
 TOOL.CurrentOutputs=nil
 function TOOL:CachePorts(ent)
local inputs,outputs=WireLib.GetPorts(ent)

local copied=false

 if self.ShowWirelink then
 if outputs then
 local found=false
 for i=1,#outputs do
 if outputs[i]&&outputs[i][2]=="WIRELINK"then found=true break end
 end
 if!found then
 outputs=table.Copy(outputs)
copied=true
 outputs[#outputs+1]={"Create Wirelink","WIRELINK"}
end
 else
 outputs={{"Create Wirelink","WIRELINK"}}
end
 end

 if self.ShowEntity then
 if outputs then
 local found=false
 for i=1,#outputs do
 if(outputs[i][1]=="entity"&&outputs[i][2]=="ENTITY")||
(outputs[i][1]=="Create Entity"&&outputs[i][2]=="ENTITY")then found=true break end
 end
 if!found then
 if!copied then
 outputs=table.Copy(outputs)
end
 outputs[#outputs+1]={"Create Entity","ENTITY"}
end
 else
 outputs={{"Create Entity","ENTITY"}}
end
 end
 self.CurrentInputs=inputs
 self.CurrentOutputs=outputs
 end

 local next_recache=0
 function TOOL:GetPorts(ent)
if IsValid(ent)then
 if ent~=self.AimingEnt2||next_recache<CurTime()then
 next_recache=CurTime()+1
 self.AimingEnt2=ent
 self:CachePorts(ent)
end
 return self.CurrentInputs,self.CurrentOutputs
 else
 self.CurrentInputs=nil
 self.CurrentOutputs=nil
 self.AimingEnt2=nil
 end
 end

 TOOL.CurrentWireIndex=1
 TOOL.CurrentEntity=nil
 TOOL.Wiring={}
TOOL.WiringRender={}
TOOL.NeedsUpload=false
 TOOL.ShowWirelink=false
 TOOL.ShowEntity=false

 function TOOL:Holster()
if IsValid(self.CurrentEntity)then self.CurrentEntity.WireBlinkWire=nil end
 if IsValid(self.AimingEnt)then self.AimingEnt.WireBlinkWire=nil end
 self.CurrentEntity=nil
 self.Wiring={}
self.WiringRender={}
self.ShowWirelink=false
 self.ShowEntity=false
 self:SetStage(0)
WireLib.WiringToolRenderAvoid=nil
 end






























 function TOOL:FindWiring(entity,inputname,inputtype)
for i=1,#self.Wiring do
 local wiring=self.Wiring[i]
if wiring[1]==inputname&&wiring[3]==entity&&wiring[8]==inputtype then return wiring,i end
 end
 end

 function TOOL:WireStart(entity,pos,inputname,inputtype)
local wiring,id=self:FindWiring(entity,inputname,inputtype)
if wiring then
 table.remove(self.Wiring,id)
self:WiringRenderRemove(inputname,inputtype)
return
 end

 local t={inputname,entity:WorldToLocal(pos),entity,{}}
t[8]=inputtype
 self.Wiring[#self.Wiring+1]=t

 if inputtype=="WIRELINK"then
 self.ShowWirelink=true
 elseif inputtype=="ENTITY"then
 self.ShowEntity=true
 end


 self:WiringRenderAdd(inputname,inputtype)

return t
 end
 function TOOL:WireNode(wiring,entity,pos)
wiring[4][#wiring[4]+1]={entity,entity:WorldToLocal(pos)}
end
 function TOOL:WireEndEntityPos(wiring,entity,pos)
wiring[5]=entity
 wiring[6]=entity:WorldToLocal(pos)
end
 function TOOL:WireEndOutputName(wiring,outputname)
wiring[7]=outputname
 wiring[8]=nil
 self.NeedsUpload=true
 end





 TOOL.AutoWiringTypeLookup_t={}
function TOOL:AutoWiringTypeLookup(ent)
if!IsValid(ent)then
 self.AutoWiringTypeLookup_t={}
else
 self.AutoWiringTypeLookup_t={}
local _,outputs=self:GetPorts(ent)
for i=1,#outputs do
 local outputtype=outputs[i][2]
if self.AutoWiringTypeLookup_t[outputtype]==nil then
 self.AutoWiringTypeLookup_t[outputtype]=i
 elseif self.AutoWiringTypeLookup_t[outputtype]~=nil then
 self.AutoWiringTypeLookup_t[outputtype]=false
 end
 end
 end
 end
 function TOOL:AutoWiringTypeLookup_Check(inputtype)
return self.AutoWiringTypeLookup_t[inputtype]
end




 function TOOL:UpdateTraceForSurface(trace,parent)
if self:GetClientNumber("stick")==0 then return end
 if!WireLib.HasPorts(trace.Entity)then return end

 local hitParentPos
 local hitParentNormal
 local foundParent
 local closestDistanceSquared

 local entityUp=trace.Entity:GetUp()*1000
 local entityForward=trace.Entity:GetForward()*1000
 local entityRight=trace.Entity:GetRight()*1000
 local traceVectors=
{
entityUp,
entityForward,
entityRight,
-entityUp,
-entityForward,
-entityRight
}


local function findParent()
foundParent=false
 closestDistanceSquared=math.huge

 for i=1,6 do
 local traceVector=traceVectors[i]

local traceData=util.GetPlayerTrace(LocalPlayer())
traceData.start=trace.HitPos

 traceData.endpos=trace.HitPos+traceVector
 traceData.filter={LocalPlayer(),trace.Entity}
traceData.collisiongroup=LAST_SHARED_COLLISION_GROUP
 local newTrace=util.TraceLine(traceData)

if newTrace.Hit&&newTrace.Entity==parent then
 local distanceSquared=newTrace.HitPos:DistToSqr(trace.HitPos)
if distanceSquared<=75*75&&distanceSquared<closestDistanceSquared then
 closestDistanceSquared=distanceSquared
 hitParentPos=newTrace.HitPos
 hitParentNormal=newTrace.HitNormal
 foundParent=true
 end
 end
 end
 end

 if IsValid(parent)then
 findParent()
end

 if!foundParent then


 local traceData=util.GetPlayerTrace(LocalPlayer())
traceData.filter={LocalPlayer(),trace.Entity}
traceData.collisiongroup=LAST_SHARED_COLLISION_GROUP
 local newTrace=util.TraceLine(traceData)
parent=newTrace.Entity
 if!IsValid(parent)||parent==game.GetWorld()then

 return
 end

 findParent()
end

 if foundParent then
 trace.HitPos=hitParentPos
 trace.HitNormal=hitParentNormal
 end
 end





 function TOOL:LeftClick(trace)
if!game.SinglePlayer()&&!IsFirstTimePredicted()then return end

 local shift=self:GetOwner():KeyDown(IN_SPEED)
local alt=self:GetOwner():KeyDown(IN_WALK)

if IsValid(trace.Entity)then
 if self:GetStage()==0 then
 self:UpdateTraceForSurface(trace,trace.Entity:GetParent())
self:BeginRenderingCurrentWire()

local inputs,_=self:GetPorts(trace.Entity)
if!isTableEmpty(inputs)then return end

 if alt then
 for i=1,#inputs do
 self:WireStart(trace.Entity,trace.HitPos,inputs[i][1],inputs[i][2])
end
 else

 if!inputs[self.CurrentWireIndex]then return end
 self:WireStart(trace.Entity,trace.HitPos,inputs[self.CurrentWireIndex][1],inputs[self.CurrentWireIndex][2])
end

 self:GetOwner():EmitSound("weapons/airboat/airboat_gun_lastshot".. math.random(1,2).. ".wav")

if!shift then
 self:SetStage(1)
end

 return
 elseif self:GetStage()==1 then
 self:UpdateTraceForSurface(trace,trace.Entity:GetParent())
local _,outputs=self:GetPorts(trace.Entity)
if!isTableEmpty(outputs)then return end

 self.CurrentEntity=trace.Entity
 self:AutoWiringTypeLookup(self.CurrentEntity)

self:SetStage(2)

for i=1,#self.Wiring do
 self:WireEndEntityPos(self.Wiring[i],self.CurrentEntity,trace.HitPos)
end

 if next(outputs,next(outputs))==nil then
 self:LeftClick(trace)
return
 end

 self:LoadMemorizedIndex(self.CurrentEntity,true)


local oldport=self.CurrentWireIndex
 local port=self.CurrentWireIndex
 local matchingByType
 local matchingByName
 repeat
 if outputs[port][1]==self.Wiring[1][1]&&outputs[port][2]==self.Wiring[1][8]&&!matchingByName then
 matchingByName=port
 end
 if outputs[port][2]==self.Wiring[1][8]&&!matchingByType then
 matchingByType=port
 end

 port=port+1
 if port>#outputs then
 port=1
 end
 until port==oldport||(matchingByName&&matchingByType)

if matchingByName then
 self.CurrentWireIndex=matchingByName
 elseif matchingByType then
 self.CurrentWireIndex=matchingByType
 end

 self:GetOwner():EmitSound("weapons/airboat/airboat_gun_lastshot".. math.random(1,2).. ".wav")
return
 end
 end

 if self:GetStage()==2 then
 if!IsValid(self.CurrentEntity)then
 self:SetStage(0)
return
 end

 local _,outputs=self:GetPorts(self.CurrentEntity)
if isTableEmpty(outputs)then
 self.CurrentWireIndex=math.Clamp(self.CurrentWireIndex,1,#outputs)
end

 if alt then
 local notwired=0
 local typematched=0
 for i=1,#self.Wiring do
 local wiring=self.Wiring[i]
local inputname=wiring[1]
local inputtype=wiring[8]
local found=false
 for j=1,#outputs do
 local outputname=outputs[j][1]
local outputtype=outputs[j][2]

if self:IsMatch(inputname,inputtype,outputname,outputtype,true)then
 self:WireEndOutputName(wiring,outputname)
found=true
 break
 end
 end

 if!found then
 local idx=self:AutoWiringTypeLookup_Check(inputtype)
if idx then
 self:WireEndOutputName(wiring,outputs[idx][1])
typematched=typematched+1
 else
 notwired=notwired+1
 end
 end
 end

 if notwired>0 then
 WireLib.AddNotify("Could not find a matching name/type for ".. notwired .. " inputs. They were not wired.",NOTIFY_HINT,10,NOTIFYSOUND_DRIP1)
end
 if typematched>0 then
 WireLib.AddNotify("Could not find a matching name/type for ".. typematched .. " inputs. However, a single output of that type was found, which was used instead.",NOTIFY_HINT,10,NOTIFYSOUND_DRIP1)
end
 else
 local notwired=0
 for i=1,#self.Wiring do
 if outputs[self.CurrentWireIndex][2]==self.Wiring[i][8]then
 self:WireEndOutputName(self.Wiring[i],outputs[self.CurrentWireIndex][1])
else
 notwired=notwired+1
 end
 end

 if notwired>0 then
 WireLib.AddNotify("The type did not match for ".. notwired .. " inputs. They were not wired.",NOTIFY_HINT,5,NOTIFYSOUND_DRIP1)
end
 end

 self:SetStage(0)
self.WiringRender={}
self:GetOwner():EmitSound("weapons/airboat/airboat_gun_lastshot".. math.random(1,2).. ".wav")
self:StopRenderingCurrentWire()
end
 end

 function TOOL:RightClick(trace)
if!game.SinglePlayer()&&!IsFirstTimePredicted()then return end

 self:UpdateTraceForSurface(trace,trace.Entity:GetParent())
if self:GetStage()==0||self:GetStage()==2 then
 self:ScrollDown(trace)
elseif IsValid(trace.Entity)&&self:GetStage()==1 then
 for i=1,#self.Wiring do
 self:WireNode(self.Wiring[i],trace.Entity,trace.HitPos+trace.HitNormal*(self:GetClientNumber("width")/2))
end
 self:GetOwner():EmitSound("buttons/lightswitch2.wav")
end
 end

 function TOOL:Reload(trace)
if!game.SinglePlayer()&&!IsFirstTimePredicted()then return end

 local ent=trace.Entity

 if self:GetStage()==0&&ent:IsValid()&&WireLib.HasPorts(ent)then
 if self:GetOwner():KeyDown(IN_SPEED)then
 net.Start("wire_adv_upload")
net.WriteUInt(3,8)
net.WriteEntity(ent)
net.SendToServer()
else
 local inputs=self:GetPorts(ent)
if!isTableEmpty(inputs)then return end
 if self:GetOwner():KeyDown(IN_WALK)then
 local t={}
for i=1,#inputs do
 t[i]=inputs[i][1]
end
 self:Unwire(ent,t)
else
 self:Unwire(ent,{inputs[self.CurrentWireIndex][1]})
end
 end
 else
 self:Holster()
end

 self:StopRenderingCurrentWire()
self:GetOwner():EmitSound("weapons/airboat/airboat_gun_lastshot".. math.random(1,2).. ".wav")
end

 function TOOL:Scroll(trace,dir)
local ent=self:GetStage()==0&&trace.Entity||self.CurrentEntity
 if IsValid(ent)then
 local inputs,outputs=self:GetPorts(ent)
if!isTableEmpty(inputs)&&!isTableEmpty(outputs)then return end
 local check=self:GetStage()==0&&inputs||outputs
 if#check==0 then return end

 local oldport=self.CurrentWireIndex

 if self:GetStage()==2 then
 repeat
 self.CurrentWireIndex=self.CurrentWireIndex+dir
 if self.CurrentWireIndex>#check then
 self.CurrentWireIndex=1
 elseif self.CurrentWireIndex<1 then
 self.CurrentWireIndex=#check
 end
 until!self:IsBlocked("Outputs",outputs,ent,self.CurrentWireIndex)||self.CurrentWireIndex==oldport
 else
 self.CurrentWireIndex=self.CurrentWireIndex+dir

 if self.CurrentWireIndex>#check then
 self.CurrentWireIndex=1
 elseif self.CurrentWireIndex<1 then
 self.CurrentWireIndex=#check
 end
 end

 if oldport~=self.CurrentWireIndex then
 ent.WireBlinkWire=check[self.CurrentWireIndex][1]
self:GetOwner():EmitSound("weapons/pistol/pistol_empty.wav")
end
 return true
 end
 end

 function TOOL:ScrollUp(trace)return self:Scroll(trace,-1)end
 function TOOL:ScrollDown(trace)return self:Scroll(trace,1)end

 local function hookfunc(ply,bind,pressed)
if!pressed then return end

 if bind=="invnext"then
 local self=WireToolHelpers.GetActiveTOOL("wire_adv",ply)
if!self then return end
 return self:ScrollDown(ply:GetEyeTraceNoCursor())
elseif bind=="invprev"then
 local self=WireToolHelpers.GetActiveTOOL("wire_adv",ply)
if!self then return end
 return self:ScrollUp(ply:GetEyeTraceNoCursor())
elseif bind=="impulse 100"then
 if ply:KeyDown(IN_SPEED)then
 local self=WireToolHelpers.GetActiveTOOL("wire_adv",ply)
if!self then
 self=WireToolHelpers.GetActiveTOOL("wire_debugger",ply)
if!self then return end

 spawnmenu.ActivateTool("wire_adv")
return true
 end

 spawnmenu.ActivateTool("wire_debugger")
return true
 else
 local self=WireToolHelpers.GetActiveTOOL("wire_adv",ply)
if self&&self:GetStage()==1 then
 local len=#self.Wiring
 if len>0 then
 local nodesCount=0
 for i=1,len do
 nodesCount=nodesCount+#self.Wiring[i][4]
if#self.Wiring[i][4]>0 then
 table.remove(self.Wiring[i][4])
end
 end

 if nodesCount>0 then
 self:GetOwner():EmitSound("buttons/button16.wav")
end
 end
 return true
 end
 end
 end
 end

 if game.SinglePlayer()then
 timer.Simple(5,function()hook.Add("PlayerBindPress","wire_adv_playerbindpress",hookfunc)end)
else
 hook.Add("PlayerBindPress","wire_adv_playerbindpress",hookfunc)
end






 TOOL.WireIndexMemory={}
TOOL.AimingEnt=nil
 TOOL.AimingStage=0
 function TOOL:LoadMemorizedIndex(ent,forceload)
if ent~=self.AimingEnt||self:GetStage()~=self.AimingStage||forceload then
 if self:GetStage()==2&&self.CurrentEntity~=ent then
 return
 end


 if IsValid(self.AimingEnt)&&!forceload then
 if!self.WireIndexMemory[self.AimingEnt]then
 self.WireIndexMemory[self.AimingEnt]={}
end
 if!self.WireIndexMemory[self.AimingEnt:GetClass()]then
 self.WireIndexMemory[self.AimingEnt:GetClass()]={}
end
 self.WireIndexMemory[self.AimingEnt][self.AimingStage]=self.CurrentWireIndex
 self.WireIndexMemory[self.AimingEnt:GetClass()][self.AimingStage]=self.CurrentWireIndex
 end


 if IsValid(self.AimingEnt)then
 self.AimingEnt.WireBlinkWire=nil
 end

 if IsValid(ent)then

 if self.WireIndexMemory[ent]&&self.WireIndexMemory[ent][self:GetStage()]then
 self.CurrentWireIndex=self.WireIndexMemory[ent][self:GetStage()]
elseif self.WireIndexMemory[ent:GetClass()]&&self.WireIndexMemory[ent:GetClass()][self:GetStage()]then
 self.CurrentWireIndex=self.WireIndexMemory[ent:GetClass()][self:GetStage()]
else
 self.CurrentWireIndex=1
 end


 local inputs,outputs=self:GetPorts(ent)
local check=self:GetStage()==0&&inputs||outputs
 if check&&#check>0 then
 self.CurrentWireIndex=math.Clamp(self.CurrentWireIndex,1,#check)


if check[self.CurrentWireIndex]then
 ent.WireBlinkWire=check[self.CurrentWireIndex][1]
end
 end
 end

 self.AimingEnt=ent
 self.AimingStage=self:GetStage()
end
 end




 function TOOL:Think()
local ent=self:GetOwner():GetEyeTrace().Entity
 self:LoadMemorizedIndex(ent)


local shift=self:GetOwner():KeyDown(IN_SPEED)

if#self.Wiring>0&&self:GetStage()==0&&!shift then
 self:SetStage(1)
elseif#self.Wiring>0&&self:GetStage()==1&&shift then
 self:SetStage(0)
end


 if self.NeedsUpload then
 self.NeedsUpload=false
 self:Upload()
end
 end




 function TOOL:IsHighlighted(name,tbl,ent,idx)
local alt=self:GetOwner():KeyDown(IN_WALK)
if name=="Outputs"&&self:GetStage()==2 then
 if alt then
 local outputname=tbl[idx][1]
local outputtype=tbl[idx][2]

for i=1,#self.WiringRender do
 local inputname=self.WiringRender[i][1]
local inputtype=self.WiringRender[i][2]

if self:IsMatch(inputname,inputtype,outputname,outputtype,true)then
 return true
 end

 local _idx=self:AutoWiringTypeLookup_Check(inputtype)
if _idx then
 local _outputtype=tbl[_idx][2]
if outputtype==_outputtype then
 return true
 end
 end
 end
 else
 return self.CurrentWireIndex==idx
 end
 elseif name=="Selected"&&self:GetStage()==2&&alt then
 local _,outputs=self:GetPorts(ent)

local inputname=tbl[idx][1]
local inputtype=tbl[idx][2]

for i=1,#outputs do
 local outputname=outputs[i][1]
local outputtype=outputs[i][2]
if self:IsMatch(inputname,inputtype,outputname,outputtype,true)then
 return true
 end
 end

 local _idx=self:AutoWiringTypeLookup_Check(inputtype)
if _idx then
 return true
 end
 elseif name=="Inputs"&&self:GetStage()==0 then
 local wiring,_=self:FindWiring(ent,tbl[idx][1],tbl[idx][2])
if wiring then return true,true end
 return self.CurrentWireIndex==idx||alt
 end
 return false
 end

 function TOOL:IsBlocked(name,tbl,ent,idx)
if name=="Outputs"&&self:GetStage()>0 then
 for i=1,#self.WiringRender do
 local inputtype=self.WiringRender[i][2]
if tbl[idx][2]==inputtype then
 return false
 end
 end
 return true
 elseif name=="Selected"&&self:GetStage()==2 then
 local _,outputs=self:GetPorts(ent)
if!isTableEmpty(outputs)then return false end
 if self:GetOwner():KeyDown(IN_WALK)then
 for i=1,#outputs do
 if tbl[idx][2]==outputs[i][2]then return false end
 end
 return true
 else
 return tbl[idx][2]~=outputs[self.CurrentWireIndex][2]
end
 end
 return false
 end

 local function getName(input)
local name=input[1]
local tp=input[8]||(type(input[2])=="string"&&input[2]||"")
local desc=(IsEntity(input[3])&&""||input[3])||""
return name ..(tp~="NORMAL"&&" [".. tp.. "]"||""),desc
 end

 local function getWidthHeight(inputs)
local width,height=0,0
 for i=1,#inputs do
 local input=inputs[i]
local name=getName(input)
local w,h=surface.GetTextSize(name)
if w>width then
 if input[9]&&input[9]>1 then w=w+14 end
 width=w
 end
 height=height+h
 end
 return width,height
 end

 local fontData={font="Trebuchet MS"}
for _,size in pairs({22,20,16,14})do
 fontData.size=size
 surface.CreateFont("Trebuchet"..size,fontData)
end

 local fontheights

 local function getFontSizes()
fontheights={}
for i=14,24,2 do
 local fontname="Trebuchet".. i
 local h=draw.GetFontHeight(fontname)
fontheights[fontname]=h
 end
 end

 TOOL.CurrentFont="Trebuchet24"



function TOOL:fitFont(lines,maxsize)
if!fontheights then
 getFontSizes()
end

 local minFontSize=14

 for i=24,minFontSize,-2 do
 local fontname="Trebuchet".. i
 local height=fontheights[fontname]
if height*lines<=maxsize||i==minFontSize then
 self.CurrentFont=fontname
 surface.SetFont(fontname)
local w,_=surface.GetTextSize("Selected:")
return w,height
 end
 end
 end

 function TOOL:DrawList(name,tbl,ent,x,y,w,h,fonth)
draw.RoundedBox(6,x,y,w+16,h+14,Color(50,50,75,192))

x=x+8
 y=y+2

 local temp,_=surface.GetTextSize(name .. ":")
surface.SetTextColor(255,255,255)
surface.SetTextPos(x-temp/2+w/2,y)
surface.DrawText(name .. ":")
surface.SetDrawColor(255,255,255)
surface.DrawLine(x,y+fonth+2,x+w,y+fonth+2)

y=y+6


 for i=1,#tbl do
 y=y+fonth

 local highlighted,diffcolor=self:IsHighlighted(name,tbl,ent,i)
if highlighted then
 local clr=Color(0,150,0,192)
if diffcolor&&(self.CurrentWireIndex==i||self:GetOwner():KeyDown(IN_WALK))then clr=Color(100,100,175,192)
elseif diffcolor then clr=Color(0,0,150,192)end
 draw.RoundedBox(4,x-4,y,w+8,fonth+2,clr)
end

 if tbl[i][4]==true then
 surface.SetTextColor(255,0,0,255)
elseif self:IsBlocked(name,tbl,ent,i)then
 surface.SetTextColor(255,255,255,32)
else
 surface.SetTextColor(255,255,255)
end

 if tbl[i][9]&&tbl[i][9]>1 then
 surface.SetFont("Trebuchet14")
local tempw,temph=surface.GetTextSize("x".. tbl[i][9])
surface.SetTextPos(x+w-tempw+2,y+fonth/2-temph/2)
surface.DrawText("x".. tbl[i][9])
surface.SetFont(self.CurrentFont)
end

 local name,desc=getName(tbl[i])
surface.SetTextPos(x,y)
surface.DrawText(name)




local isconstvalue=ent:GetClass()=="gmod_wire_value"


if desc~=""&&(self:GetStage()==0||self:GetStage()==2||isconstvalue)then
 if self.CurrentWireIndex==i&&!self:GetOwner():KeyDown(IN_WALK)||isconstvalue then
 local descx=x+w+16
 local descy=y

 local function getTextSize(lines)
local w=0
 local h=0
 for i=1,#lines do
 lines[i]=WireLib.Trim(lines[i])
local ww,hh=surface.GetTextSize(lines[i])
w=math.max(w,ww)
h=h+hh+2
 end

 return w,h
 end

 local lines=isconstvalue&&{desc}||string.Explode("\n",desc)
local descw,desch=getTextSize(lines)

local inf=0
 while!isconstvalue&&descx+descw+16>ScrW()&&inf<10 do
 inf=inf+1



 local new={}
local idx=1
 for i=1,#lines do
 local line=lines[i]
new[idx]=string.sub(line,1,#line/2)
new[idx+1]=string.sub(line,#line/2+1,#line)
idx=idx+2
 end
 lines=new

 descw,desch=getTextSize(lines)
end

 descy=descy -(desch-fonth)/ 2
 draw.RoundedBox(4,descx,descy+1,descw+12,desch-2,Color(50,50,75,192))

for i=1,#lines do
 surface.SetTextPos(descx+6,descy)
surface.DrawText(lines[i])
descy=descy+fonth+2
 end
 end
 end
 end
 end

 function TOOL:DrawHUD()
local centerx,centery=ScrW()/2,ScrH()/2

 local minx,miny,maxx,maxy=centerx,centery,centerx,centery

 local ent=self:GetStage()==2&&self.CurrentEntity||self:GetOwner():GetEyeTrace().Entity
 local maxwidth=0
 if IsValid(ent)then
 local inputs,outputs=self:GetPorts(ent)
if inputs&&#inputs>0&&self:GetStage()==0 then
 local w,h=self:fitFont(#inputs,ScrH()- 32)
local ww,hh=getWidthHeight(inputs)
ww=math.max(ww,w)
hh=math.max(hh,h)+h
 maxwidth=ww+22
 local x=centerx-ww-38
 local y=centery-hh/2-16
 self:DrawList("Inputs",inputs,ent,x,y,ww,hh,h)

minx=math.min(minx,x)
miny=math.min(miny,y)
maxx=math.max(maxx,x+ww)
maxy=math.max(maxy,y+hh+h)
end

 if outputs&&#outputs>0&&self:GetStage()>0 then
 local w,h=self:fitFont(#outputs,ScrH()- 32)
local ww,hh=getWidthHeight(outputs)
ww=math.max(ww,w)
hh=math.max(hh,h)+h
 local x=centerx+22
 local y=centery-hh/2-16
 self:DrawList("Outputs",outputs,ent,x,y,ww,hh,h)

minx=math.min(minx,x)
miny=math.min(miny,y)
maxx=math.max(maxx,x+ww)
maxy=math.max(maxy,y+hh+h)
end

 if#self.WiringRender>0 then
 local w,h=self:fitFont(#self.WiringRender,ScrH()- 32)
local ww,hh=getWidthHeight(self.WiringRender)
local ww=math.max(ww,w)
local hh=math.max(hh,h)+h
 local x=centerx-maxwidth-ww-38
 local y=centery-hh/2-16
 self:DrawList("Selected",self.WiringRender,ent,x,y,ww,hh,h)

minx=math.min(minx,x)
miny=math.min(miny,y)
maxx=math.max(maxx,x+ww)
maxy=math.max(maxy,y+hh+h)
end
 end

 if minx<centerx - 1 then
 WireLib.WiringToolRenderAvoid={minx,miny,maxx,maxy}
else
 WireLib.WiringToolRenderAvoid=nil
 end
 end

 function TOOL:StopRenderingCurrentWire()
hook.Remove("PostDrawOpaqueRenderables","Wire.ToolWireRenderHook")
self.IsRenderingCurrentWire=false
 WireLib.Wire_GrayOutWires=false
 end

 function TOOL:BeginRenderingCurrentWire()
if self.IsRenderingCurrentWire then return end
 self.IsRenderingCurrentWire=true
 WireLib.Wire_GrayOutWires=true
 hook.Add("PostDrawOpaqueRenderables","Wire.ToolWireRenderHook",function()

render.SetColorMaterial()
for i=1,#self.Wiring do
 local wiring=self.Wiring[i]
local nodes=wiring[4]
local outputEntity=wiring[5]

local color=Color(self:GetClientNumber("r"),self:GetClientNumber("g"),self:GetClientNumber("b"))
local matName=self:GetClientInfo("material")
local width=self:GetClientInfo("width")
local mat=Material(matName)
local theEnt=wiring[3]
if!theEnt:IsValid()then
 self:StopRenderingCurrentWire()
break
 end

 for j=#nodes,1,-1 do
 if!nodes[j][1]:IsValid()then
 table.remove(nodes,j)
end
 end

 local start=theEnt:LocalToWorld(wiring[2])

local scroll=0.5
 render.SetMaterial(mat)
render.StartBeam((#nodes*2)+1+1+1)
render.AddBeam(start,width,scroll,color)

for j=1,#nodes do
 local node=nodes[j]

local nodeEnt=node[1]
local nodeOffset=node[2]
local nodePosition=nodeEnt:LocalToWorld(nodeOffset)

scroll=scroll+(nodePosition-start):Length()/10
 render.AddBeam(nodePosition,width,scroll,color)
render.AddBeam(nodePosition,width,scroll,color)

start=nodePosition
 end

 render.AddBeam(start,width,scroll,Color(255,255,255,255))

if!IsValid(outputEntity)then
 local traceData=util.GetPlayerTrace(LocalPlayer())
traceData.filter={LocalPlayer()}

traceData.collisiongroup=LAST_SHARED_COLLISION_GROUP
 local traceResult=util.TraceLine(traceData)
if IsValid(traceResult.Entity)&&WireLib.HasPorts(traceResult.Entity)then
 self:UpdateTraceForSurface(traceResult,traceResult.Entity:GetParent())
end
 render.AddBeam(traceResult.HitPos,width,scroll+(traceResult.HitPos-start):Length()/10,Color(100,100,100,255))
else
 local outputPos=wiring[6]
outputPos=outputEntity:LocalToWorld(outputPos)
render.AddBeam(outputPos,width,scroll+(outputPos-start):Length()/10,Color(100,100,100,255))
end
 render.EndBeam()
end
 end)
end








 function TOOL:IsMatch(inputname,inputtype,outputname,outputtype,checkcreated)
if checkcreated then
 return(outputname==inputname&&outputtype==inputtype)||(inputtype=="WIRELINK"&&(outputname=="wirelink"||outputname=="Create Wirelink")&&outputtype=="WIRELINK")||
(inputtype=="ENTITY"&&(outputname=="entity"||outputname=="Create Entity")&&outputtype=="ENTITY")
else
 return outputname==inputname&&outputtype==inputtype
 end
 end

 function TOOL:WiringRenderFind(inputname,inputtype)
for i=1,#self.WiringRender do
 local wiringrender=self.WiringRender[i]
if self:IsMatch(wiringrender[1],wiringrender[2],inputname,inputtype)then
 return wiringrender,i
 end
 end
 end

 function TOOL:WiringRenderRemove(inputname,inputtype)
local wiringrender,idx=self:WiringRenderFind(inputname,inputtype)

if wiringrender then
 wiringrender[9]=wiringrender[9]- 1
 if wiringrender[9]==0 then
 table.remove(self.WiringRender,idx)
end
 end
 end

 function TOOL:WiringRenderAdd(inputname,inputtype)
local wiringrender=self:WiringRenderFind(inputname,inputtype)

if wiringrender then
 wiringrender[9]=wiringrender[9]+1
 else
 local wiringrender={inputname,inputtype}

wiringrender[9]=1
 self.WiringRender[#self.WiringRender+1]=wiringrender
 end
 end

 function TOOL.BuildCPanel(panel)
panel:AddControl("Header",{Text="#Tool.wire_adv.name",Description="#Tool.wire_adv.desc2"})
WireToolHelpers.MakePresetControl(panel,"wire_adv")

panel:NumSlider("#WireTool_width","wire_adv_width",0,5,2)
local matselect=panel:AddControl("RopeMaterial",{Label="#WireTool_material",convar="wire_adv_material"})
matselect:AddMaterial("Arrowire","arrowire/arrowire")
matselect:AddMaterial("Arrowire2","arrowire/arrowire2")

panel:AddControl("Color",{
Label="#WireTool_colour",
Red="wire_adv_r",
Green="wire_adv_g",
Blue="wire_adv_b"
})

panel:CheckBox("#WireTool_stick","wire_adv_stick")
end

end
