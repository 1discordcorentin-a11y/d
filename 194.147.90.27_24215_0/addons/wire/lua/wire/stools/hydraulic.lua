-- oink.industries
-- lua source: addons/wire/lua/wire/stools/hydraulic.lua
WireToolSetup.setCategory("Physics/Constraints")
WireToolSetup.open("hydraulic","Hydraulic","gmod_wire_hydraulic",nil,"Hydraulics")

TOOL.ClientConVar={
material="cable/rope",
width="3",
speed="16",
model="models/beer/wiremod/hydraulic.mdl",
modelsize="",
fixed="0",
stretchonly="0",
}

do
 language.Add("Tool.wire_hydraulic.name","Hydraulic Tool (Wire)")
language.Add("Tool.wire_hydraulic.desc","Makes a controllable hydraulic")
language.Add("Tool.wire_hydraulic.stretchonly","Winch Mode (Stretch Only)")
language.Add("Tool.wire_hydraulic.stretchonly.help","If this isn't enabled then it acts like a spring, pushing away the objects as they move closer.")
language.Add("Tool.wire_hydraulic.width","Width:")
language.Add("Tool.wire_hydraulic.material","Material:")
language.Add("Tool.wire_hydraulic.fixed","Fixed")
language.Add("Tool.wire_hydraulic.speed","In/Out Speed Mul")
TOOL.Information={
{name="left_0",stage=0,text="Place hydraulic"},
{name="right_0",stage=0,text="Place hydraulic along the hit normal"},
{name="left_1",stage=1,text="Choose the second point"},
{name="left_2",stage=2,text="Place the controller"},
}
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(16)







function TOOL:GetConVars()
return self:GetClientInfo("material")||"cable/rope",
self:GetClientNumber("width",3),
self:GetClientNumber("speed",16),
self:GetClientNumber("fixed",0),
self:GetClientNumber("stretchonly",0)~=0
end

function TOOL:LeftClick_Update(trace)
local const=trace.Entity.constraint
 if IsValid(const)then

 const:DontDeleteOnRemove(trace.Entity)
if IsValid(trace.Entity.rope)then trace.Entity.rope:DontDeleteOnRemove(trace.Entity)end

 local tbl=const:GetTable()

const:Remove()


local material,width,speed,fixed,stretchonly=self:GetConVars()


local const,rope=MakeWireHydraulic(self:GetOwner(),
tbl.Ent1,tbl.Ent2,
tbl.Bone1,tbl.Bone2,
tbl.LPos1,tbl.LPos2,
width,material,speed,fixed,stretchonly)


const.MyCrtl=trace.Entity:EntIndex()
trace.Entity:SetConstraint(const,rope)
trace.Entity:DeleteOnRemove(const)
if rope then
 trace.Entity:DeleteOnRemove(rope)
end
 end
end

function TOOL:LeftClick(trace)
if!trace.Hit||(trace.Entity:IsValid()&&trace.Entity:IsPlayer())then return end


 local iNum=self:NumObjects()


if self:CheckHitOwnClass(trace)&&iNum==0 then



 return true
 end

 local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

if iNum>1 then

 do
 self:ClearObjects()
return true
 end























 elseif iNum==1 then

 do return true end




























 else
 self:SetStage(iNum+1)
end

 return true
end

function TOOL:RightClick(trace)
if self:NumObjects()>1 then
 if!IsValid(self.constraint)then
 self:ClearObjects()
self:SetStage(0)
else
 return false
 end
 end

 local tr={}
tr.start=trace.HitPos
 tr.endpos=tr.start+(trace.HitNormal*32768)
tr.filter={self:GetOwner()}
if IsValid(trace.Entity)then
 tr.filter[2]=trace.Entity
 end
 local trace2=util.TraceLine(tr)

do return false end


end

function TOOL:Reload(trace)
if!IsValid(trace.Entity)||trace.Entity:IsPlayer()then return false end
 do return true end


end

function TOOL:Think()

if self:GetStage()==2 then
 WireToolObj.Think(self)
end
end

function TOOL.BuildCPanel(panel)
WireToolHelpers.MakeModelSizer(panel,"wire_hydraulic_modelsize")
WireDermaExts.ModelSelect(panel,"wire_hydraulic_model",list.Get("Wire_Hydraulic_Models"),1,true)
panel:CheckBox("#Tool.wire_hydraulic.stretchonly","wire_hydraulic_stretchonly")
panel:ControlHelp("#Tool.wire_hydraulic.stretchonly.help")
panel:CheckBox("#Tool.wire_hydraulic.fixed","wire_hydraulic_fixed")
panel:NumSlider("#Tool.wire_hydraulic.speed","wire_hydraulic_speed",4,120,0)
panel:NumSlider("#Tool.wire_hydraulic.width","wire_hydraulic_width",1,20,2)
panel:AddControl("RopeMaterial",{Label="#Tool.wire_hydraulic.material",convar="wire_hydraulic_material"})
end
