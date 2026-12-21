-- oink.industries
-- lua source: lua/wire/stools/ci_wirehydraulic.lua
WireToolSetup.setCategory("Physics/Constraints")
WireToolSetup.open("hydraulicsuspension","HydraulicSuspension","gmod_wire_hydraulic",nil,"Hydraulics")

TOOL.ClientConVar={
material="cable/rope",
width="3",
speed="16",
model="models/beer/wiremod/hydraulic.mdl",
modelsize="",
fixed="0",
stretchonly="0",

xoffset="0",
yoffset="0",
zoffset="0",
}

do
 language.Add("tool.wire_hydraulicsuspension.name","Hydraulic Suspension Tool (Wire)")
language.Add("tool.wire_hydraulicsuspension.desc","Makes a controllable hydraulic")
language.Add("tool.wire_hydraulicsuspension.hydraulictitle","Hydraulic Controls")
language.Add("tool.wire_hydraulicsuspension.stretchonly","Winch Mode (Stretch Only)")
language.Add("tool.wire_hydraulicsuspension.stretchonly.help","If this isn't enabled then it acts like a spring, pushing away the objects as they move closer.")
language.Add("tool.wire_hydraulicsuspension.width","Width:")
language.Add("tool.wire_hydraulicsuspension.material","Material:")
language.Add("tool.wire_hydraulicsuspension.fixed","Fixed")
language.Add("tool.wire_hydraulicsuspension.speed","In/Out Speed Mul")
language.Add("tool.wire_hydraulicsuspension.offsettitle","Secondary Point Offset:")
language.Add("tool.wire_hydraulicsuspension.xoffset","X Offset:")
language.Add("tool.wire_hydraulicsuspension.yoffset","Y Offset:")
language.Add("tool.wire_hydraulicsuspension.zoffset","Z Offset:")
language.Add("tool.wire_hydraulicsuspension.credit","Made by AquaRex")
TOOL.Information={
{name="left_0",stage=0,text="Left Click: Click the prop you want to apply the hydraulic to ( wheel )"},
{name="left_1",stage=1,text="Left Click: Click the second prop to attach the hydraulic to ( base )"},
{name="left_2",stage=2,text="Left Click: Click to place the controller"},
{name="reload",text="Reload: Removes all the suspension for the object ( Wire Hydraulic )"},
}
end

WireToolSetup.BaseLang()
WireToolSetup.SetupMax(16)

iNum=iNum









function TOOL:LeftClick(trace)
if!trace.Hit||(trace.Entity:IsValid()&&trace.Entity:IsPlayer())then return end


 local iNum=self:NumObjects()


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

WireToolHelpers.MakeModelSizer(panel,"wire_hydraulicsuspension_modelsize")
WireDermaExts.ModelSelect(panel,"wire_hydraulicsuspension_model",list.Get("Wire_Hydraulic_Models"),1,true)
panel:CheckBox("#Tool.wire_hydraulicsuspension.stretchonly","wire_hydraulicsuspension_stretchonly")
panel:ControlHelp("#Tool.wire_hydraulicsuspension.stretchonly.help")
panel:CheckBox("#Tool.wire_hydraulicsuspension.fixed","wire_hydraulicsuspension_fixed")
panel:NumSlider("#Tool.wire_hydraulicsuspension.speed","wire_hydraulicsuspension_speed",4,120,0)
panel:NumSlider("#Tool.wire_hydraulicsuspension.width","wire_hydraulicsuspension_width",1,20,2)
panel:AddControl("RopeMaterial",{Label="#Tool.wire_hydraulicsuspension.material",convar="wire_hydraulicsuspension_material"})

panel:NumSlider("#Tool.wire_hydraulicsuspension.xoffset","wire_hydraulicsuspension_xoffset",0,100,0)
panel:NumSlider("#Tool.wire_hydraulicsuspension.yoffset","wire_hydraulicsuspension_yoffset",0,100,0)
panel:NumSlider("#Tool.wire_hydraulicsuspension.zoffset","wire_hydraulicsuspension_zoffset",0,100,0)
panel:ControlHelp("#Tool.wire_hydraulicsuspension.credit")


end
