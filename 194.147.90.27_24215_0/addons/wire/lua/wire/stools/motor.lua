-- oink.industries
-- lua source: addons/wire/lua/wire/stools/motor.lua
WireToolSetup.setCategory("Physics/Force")
WireToolSetup.open("motor","Motor","gmod_wire_motor",nil,"Motors")

do
 language.Add("Tool.wire_motor.name","Motor Tool (Wire)")
language.Add("Tool.wire_motor.desc","Makes a controllable motor")
language.Add("WireMotorTool_torque","Torque:")
language.Add("WireMotorTool_friction","Hinge Friction:")
language.Add("WireMotorTool_nocollide","No Collide")
language.Add("WireMotorTool_forcelimit","Force Limit:")
language.Add("WireMotorTool_offset","Position Offset:")
TOOL.Information={
{name="left_0",stage=0,text="Choose the wheel's axis"},
{name="reload_0",stage=0,text="Remove wire motor constraint"},
{name="left_1",stage=1,text="Choose the base's axis"},
{name="reload_1",stage=1,text="Cancel wire motor"},
{name="left_2",stage=2,text="Place the controller"},
{name="reload_2",stage=2,text="Cancel wire motor"},
}
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(10)







function TOOL:GetConVars()
return self:GetClientNumber("torque"),
self:GetClientNumber("friction"),
self:GetClientNumber("nocollide"),
self:GetClientNumber("forcelimit"),
self:GetClientNumber("offset")
end

function TOOL:LeftClick_Update(trace)
local const=trace.Entity.constraint
 if IsValid(const)then

 const:DontDeleteOnRemove(trace.Entity)
if IsValid(trace.Entity.axis)then trace.Entity.axis:DontDeleteOnRemove(trace.Entity)end

 local tbl=const:GetTable()

const:Remove()


local torque,friction,nocollide,forcelimit=self:GetConVars()


local const,axis=MakeWireMotor(self:GetOwner(),
tbl.Ent1,tbl.Ent2,
tbl.Bone1,tbl.Bone2,
tbl.LPos1,tbl.LPos2,
friction,torque,nocollide,forcelimit)


const.MyCrtl=trace.Entity:EntIndex()
trace.Entity:SetConstraint(const)
trace.Entity:DeleteOnRemove(const)

if axis then
 trace.Entity:SetAxis(axis)
trace.Entity:DeleteOnRemove(axis)
end
 end
end

function TOOL:LeftClick(trace)
if IsValid(trace.Entity)&&trace.Entity:IsPlayer()then return end




 local iNum=self:NumObjects()
local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)


if self:CheckHitOwnClass(trace)&&iNum==0 then



 return true
 end


 if iNum==0&&!IsValid(trace.Entity)then return end


 if iNum==1&&trace.Entity==self:GetEnt(1)then return end



 local torque,friction,nocollide,forcelimit,offset=self:GetConVars()

if iNum>1 then
 do
 self:ClearObjects()
return true
 end























 elseif iNum==1 then
 self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)
do
 self:ClearObjects()
self:ReleaseGhostEntity()
return true
 end








































 else
 offset=math.Clamp(offset,0,1024)
self:SetObject(iNum+1,trace.Entity,trace.HitPos+trace.HitNormal*offset,Phys,trace.PhysicsBone,trace.HitNormal)
self:StartGhostEntity(trace.Entity)
self:SetStage(iNum+1)
end

 return true
end

function TOOL:RightClick(trace)
return false
end

function TOOL:Reload(trace)
if self:GetStage()>0 then
 self:ClearObjects()
self:SetStage(0)
self:ReleaseGhostEntity()
else
 if!IsValid(trace.Entity)||trace.Entity:IsPlayer()then return false end
 do return true end


 end
end

function TOOL:Think()
if self:NumObjects()==1 then self:UpdateGhostEntity()end
end

TOOL.ClientConVar={
torque=500,
friction=1,
nocollide=1,
forcelimit=0,
offset=2,
model="models/jaanus/wiretool/wiretool_siren.mdl"
}

function TOOL.BuildCPanel(panel)
local models={
["models/jaanus/wiretool/wiretool_siren.mdl"]=true,
["models/jaanus/wiretool/wiretool_controlchip.mdl"]=true,
["models/fasteroid/inductor.mdl"]=true
}

WireDermaExts.ModelSelect(panel,"wire_motor_model",models,1)
panel:NumSlider("#WireMotorTool_torque","wire_motor_torque",0,10000,5)
panel:NumSlider("#WireMotorTool_forcelimit","wire_motor_forcelimit",0,50000,10)
panel:NumSlider("#WireMotorTool_friction","wire_motor_friction",0,100,1)
panel:NumSlider("#WireMotorTool_offset","wire_motor_offset",0,512,2)
panel:CheckBox("#WireMotorTool_nocollide","wire_motor_nocollide")
end
