-- oink.industries
-- lua source: lua/wire/stools/motorcentre.lua
WireToolSetup.setCategory("Physics/Force")
WireToolSetup.open("motor_centre","Motor Centre","gmod_wire_motor",nil,"Motors")

do
 language.Add("Tool.wire_motor_centre.name","Motor Tool (Wire) Centre")
language.Add("Tool.wire_motor_centre.desc","Makes a controllable motor")
language.Add("WireMotorToolCentre_torque","Torque:")
language.Add("WireMotorToolCentre_friction","Hinge Friction:")
language.Add("WireMotorToolCentre_nocollide","No Collide")
language.Add("WireMotorToolCentre_rot2nd","Rotation direction by second prop")
language.Add("WireMotorToolCentre_moveprop","Move first prop (remember to nocollide!)")
language.Add("WireMotorToolCentre_forcelimit","Force Limit:")
language.Add("WireMotorToolCentre_offset","Position Offset:")
TOOL.Information={
{name="left_0",stage=0,text="Choose the object to attach a centered axis"},
{name="left_1",stage=1,text="Choose the base's axis"},
{name="left_2",stage=2,text="Place the controller"},
}
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(10)







function TOOL:GetConVars()
return self:GetClientNumber("torque"),
self:GetClientNumber("friction"),
self:GetClientNumber("nocollide"),
self:GetClientNumber("forcelimit"),
self:GetClientNumber("offset"),
self:GetClientNumber("rot2nd"),
self:GetClientNumber("moveprop")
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


 local torque,friction,nocollide,forcelimit,offset,rot2nd,moveprop=self:GetConVars()

if iNum>1 then
 do
 self:ClearObjects()
return true
 end























 elseif iNum==1 then
 self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)
do
 self:ClearObjects()
return true
 end





























































 else
 offset=math.Clamp(offset,0,1024)
self:SetObject(iNum+1,trace.Entity,trace.HitPos+trace.HitNormal*offset,Phys,trace.PhysicsBone,trace.HitNormal)
self:SetStage(iNum+1)
end

 return true
end

function TOOL:RightClick(trace)
return false
end

function TOOL:Reload(trace)
if!IsValid(trace.Entity)||trace.Entity:IsPlayer()then return false end
 do return true end


end

TOOL.ClientConVar={
torque=500,
friction=1,
nocollide=1,
forcelimit=0,
offset=2,
rot2nd=0,
moveprop=0,
model="models/jaanus/wiretool/wiretool_controlchip.mdl"
}

function TOOL.BuildCPanel(panel)
local models={
["models/jaanus/wiretool/wiretool_siren.mdl"]=true,
["models/jaanus/wiretool/wiretool_controlchip.mdl"]=true,
["models/xqm/hydcontrolbox.mdl"]=true
}

WireDermaExts.ModelSelect(panel,"wire_motor_centre_model",models,1)
panel:NumSlider("#WireMotorToolCentre_torque","wire_motor_centre_torque",0,10000,5)
panel:NumSlider("#WireMotorToolCentre_forcelimit","wire_motor_centre_forcelimit",0,50000,10)
panel:NumSlider("#WireMotorToolCentre_friction","wire_motor_centre_friction",0,100,1)
panel:NumSlider("#WireMotorToolCentre_offset","wire_motor_centre_offset",0,512,2)
panel:CheckBox("#WireMotorToolCentre_nocollide","wire_motor_centre_nocollide")
panel:CheckBox("#WireMotorToolCentre_moveprop","wire_motor_centre_moveprop")
panel:CheckBox("#WireMotorToolCentre_rot2nd","wire_motor_centre_rot2nd")
end
