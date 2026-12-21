-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/easy_precision.lua
TOOL.Category="Construction"
TOOL.Name="#tool.easy_precision.name"

TOOL.ClientConVar={
constraint_weld="0",
constraint_nocollide="1",

snap_divisions="1",
stick_cursor_to_grid="1",

grid_snap_x="10",
grid_snap_y="10",
grid_snap_z="10",

angle_snap_x="45",
angle_snap_y="45",
angle_snap_z="45",
}

do
 TOOL.Information={
{name="left",stage=0},
{name="left_1",stage=1},
{name="right",stage=1},
{name="reload"},
{name="reload_use",icon2="gui/e.png"}
}
end





local IsValid=IsValid

local function SnapToGrid(value,gridSpacing)
return math.Round(value/ gridSpacing)*gridSpacing
end

local function GetAABBSize(ent)
local phys=ent:GetPhysicsObject()
if!IsValid(phys)then return end

 local mins,maxs=phys:GetAABB()
if!mins||!maxs then return end

 return maxs - mins
end

local function IsValidEntity(ent)
if!IsValid(ent)then return false end
 if ent:IsPlayer()||ent:IsRagdoll()then return false end





 return true
end

local function GetTraceEntity(trace)
local ent=trace.Entity

 if IsValidEntity(ent)then
 return ent
 end
end

function TOOL:GetClientVector(name,default,min,max)
local x=math.Clamp(self:GetClientNumber(name .. "_x",default),min,max)
local y=math.Clamp(self:GetClientNumber(name .. "_y",default),min,max)
local z=math.Clamp(self:GetClientNumber(name .. "_z",default),min,max)

return x,y,z
end

local WorldToLocal=WorldToLocal
local LocalToWorld=LocalToWorld

function TOOL:GetNearestEdge(ent,aabbSize,worldPos)
local snapDivisions=math.Clamp(self:GetClientNumber("snap_divisions",2),1,10)



local boxCenter=ent:LocalToWorld(ent:OBBCenter())
local pos=WorldToLocal(worldPos,Angle(),boxCenter,ent:GetAngles())


local user=self:GetOwner()

if IsValid(user)&&user:KeyDown(IN_WALK)then
 return boxCenter
 end


 local snapSize=aabbSize*(0.5/ snapDivisions)

pos[1]=SnapToGrid(pos[1],snapSize[1])
pos[2]=SnapToGrid(pos[2],snapSize[2])
pos[3]=SnapToGrid(pos[3],snapSize[3])



pos,_=LocalToWorld(pos,Angle(),boxCenter,ent:GetAngles())

return pos
end

function TOOL:LeftClick(trace)
local stage=self:GetStage()
local ent=GetTraceEntity(trace)
local success=false

 if stage==0&&ent then
 success=true










 elseif stage==1 then

































 self:ClearObjects()
success=true
 end

 return success
end

function TOOL:RightClick()
if self:GetStage()>0 then
 self:ClearObjects()

return true
 end
end

function TOOL:Reload(trace)
local ent=GetTraceEntity(trace)






























return ent~=nil
end

function TOOL:Deploy()
self:ClearObjects()
self.syncState={}
end

function TOOL:Holster()
self:ClearObjects()
self.syncState=nil

 if CLIENT&&IsValid(self.ghostEnt)then
 self.ghostEnt:Remove()
self.ghostEnt=nil
 end
end
















































































































function TOOL.BuildCPanel(p)
p:AddControl("Header",{Description="#tool.easy_precision.desc"})

p:AddControl("CheckBox",{Label="#tool.weld.name",Command="easy_precision_constraint_weld"})
p:AddControl("CheckBox",{Label="#tool.nocollide",Command="easy_precision_constraint_nocollide"})

p:AddControl("Slider",{Label="#tool.easy_precision.snap_divisions",Command="easy_precision_snap_divisions",Min=1,Max=10})
p:AddControl("CheckBox",{Label="#tool.easy_precision.stick_cursor_to_grid",Command="easy_precision_stick_cursor_to_grid"})

p:AddControl("Slider",{Label="#tool.easy_precision.grid_snap_x",Command="easy_precision_grid_snap_x",Type="Float",Min=0.1,Max=1000})
p:AddControl("Slider",{Label="#tool.easy_precision.grid_snap_y",Command="easy_precision_grid_snap_y",Type="Float",Min=0.1,Max=1000})
p:AddControl("Slider",{Label="#tool.easy_precision.grid_snap_z",Command="easy_precision_grid_snap_z",Type="Float",Min=0.1,Max=1000})

p:AddControl("Slider",{Label="#tool.easy_precision.angle_snap_x",Command="easy_precision_angle_snap_x",Type="Float",Min=1,Max=180})
p:AddControl("Slider",{Label="#tool.easy_precision.angle_snap_y",Command="easy_precision_angle_snap_y",Type="Float",Min=1,Max=180})
p:AddControl("Slider",{Label="#tool.easy_precision.angle_snap_z",Command="easy_precision_angle_snap_z",Type="Float",Min=1,Max=180})
end

net.Receive("easy_precision.state",function()
local tool=LocalPlayer():GetTool("easy_precision")
if!tool then return end

 local state=tool.syncState

 if!state then



 state={}
tool.syncState=state
 end

 state.aimEnt=net.ReadEntity()
state.aimEntAABBSize=nil

 if IsValid(state.aimEnt)then
 state.aimEntAABBSize=Vector(
net.ReadFloat(),
net.ReadFloat(),
net.ReadFloat()
)
end

 state.selectedEnt=net.ReadEntity()

if IsValid(state.selectedEnt)then
 state.selectedEntFirstCursor=Vector(
net.ReadFloat(),
net.ReadFloat(),
net.ReadFloat()
)
end
end)

local colors={
pivot=Color(50,50,50),
aim=Color(0,150,255),
selected=Color(50,255,0),
forceCenter=Color(255,150,0),
}

local DrawLine=render.DrawLine

function TOOL:DrawHUD()
local state=self.syncState
 if!state then return end

 local user=LocalPlayer()
local trace=user:GetEyeTrace()

local stage=self:GetStage()
local cursorPos

 if IsValid(state.aimEnt)&&state.aimEnt==GetTraceEntity(trace)then
 cursorPos=self:GetNearestEdge(state.aimEnt,state.aimEntAABBSize,trace.HitPos)

elseif stage>0 then
 cursorPos=trace.HitPos

 if self:GetClientNumber("stick_cursor_to_grid",0)>0 then
 local x,y,z=self:GetClientVector("grid_snap",10,0.1,1000)
cursorPos[1]=SnapToGrid(cursorPos[1],x)
cursorPos[2]=SnapToGrid(cursorPos[2],y)
cursorPos[3]=SnapToGrid(cursorPos[3],z)
end
 end

 if cursorPos then
 local pulse=0.6+math.sin(RealTime()*8)*0.4
 local color=stage>0&&colors.selected||colors.aim

 if user:KeyDown(IN_WALK)then
 color=colors.forceCenter
 end

 cam.Start3D()
render.SetColorMaterialIgnoreZ()
render.SetColorModulation(0,pulse*0.3,pulse)
render.SuppressEngineLighting(true)

render.DrawSphere(cursorPos,1.5,6,6,colors.pivot)
render.DrawSphere(cursorPos,1,6,6,color)

local offset=Vector(15,0,0)
DrawLine(cursorPos - offset,cursorPos+offset,color,false)

offset[1]=0
 offset[2]=15
 DrawLine(cursorPos - offset,cursorPos+offset,color,false)

offset[2]=0
 offset[3]=15
 DrawLine(cursorPos - offset,cursorPos+offset,color,false)

render.SuppressEngineLighting(false)
render.SetColorModulation(1,1,1)
cam.End3D()
end

 local selectedEnt=state.selectedEnt

 if cursorPos&&IsValid(selectedEnt)then
 local localCursorPos=selectedEnt:WorldToLocal(cursorPos)

local pos=selectedEnt:LocalToWorld(localCursorPos - state.selectedEntFirstCursor)
local ang=selectedEnt:GetAngles()

if IsValid(self.ghostEnt)then
 self.ghostEnt:SetPos(pos)
self.ghostEnt:SetAngles(ang)
else
 self.ghostEnt=ClientsideModel(selectedEnt:GetModel())
self.ghostEnt:SetPos(pos)
self.ghostEnt:SetAngles(ang)
self.ghostEnt:Spawn()

self.ghostEnt:SetColor(colors.selected)
self.ghostEnt:SetRenderMode(RENDERMODE_NORMAL)
self.ghostEnt:SetMaterial("models/wireframe")
self.ghostEnt:DrawShadow(false)
end

 elseif IsValid(self.ghostEnt)then
 self.ghostEnt:Remove()
end
end
