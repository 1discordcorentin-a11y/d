-- oink.industries
-- lua source: addons/wire/lua/wire/stools/wheel.lua
WireToolSetup.setCategory("Physics/Force")
WireToolSetup.open("wheel","Wheel","gmod_wire_wheel",nil,"Wheels")

do
 language.Add("tool.wire_wheel.name","Wheel Tool (wire)")
language.Add("tool.wire_wheel.desc","Attaches a wheel to something.")
TOOL.Information={{name="left",text="Attach a wheel"}}

language.Add("tool.wire_wheel.group","Input value to go forward:")
language.Add("tool.wire_wheel.group_reverse","Input value to go in reverse:")
language.Add("tool.wire_wheel.group_stop","Input value for no acceleration:")
language.Add("tool.wire_wheel.group_desc","All these values need to be different.")
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(30)

TOOL.ClientConVar={
torque=3000,
friction=1,
nocollide=1,
forcelimit=0,
fwd=1,
bck=-1,
stop=0,
}























































function TOOL:GetAngle(trace)
return trace.HitNormal:Angle()+Angle(self:GetOwner():GetInfoNum("wheel_rx",0),self:GetOwner():GetInfoNum("wheel_ry",0),self:GetOwner():GetInfoNum("wheel_rz",0))
end
function TOOL:SetPos(ent,trace)
local wheelOffset=ent:GetPos()- ent:NearestPoint(ent:GetPos()-(trace.HitNormal*512))
ent:SetPos(trace.HitPos+wheelOffset+trace.HitNormal)
end

function TOOL:GetModel()
local ply=self:GetOwner()
if self:CheckValidModel(ply:GetInfo("wheel_model"))then
 return ply:GetInfo("wheel_model")
else
 return "models/props_c17/oildrum001.mdl"
end
end

function TOOL.BuildCPanel(panel)
WireToolHelpers.MakePresetControl(panel,"wire_wheel")
panel:NumSlider("#tool.wire_wheel.group","wire_wheel_fwd",-10,10,0)
panel:NumSlider("#tool.wire_wheel.group_stop","wire_wheel_stop",-10,10,0)
panel:NumSlider("#tool.wire_wheel.group_reverse","wire_wheel_bck",-10,10,0)

panel:AddControl("PropSelect",{Label="#tool.wheel.model",
ConVar="wheel_model",
Category="Wheels",
height=5,
Models=list.Get("WheelModels")})
panel:NumSlider("#tool.wheel.torque","wire_wheel_torque",10,10000,0)
panel:NumSlider("#tool.wheel.forcelimit","wire_wheel_forcelimit",0,50000,0)
local frictionPanel=panel:NumSlider("#tool.wheel.friction","wire_wheel_friction",0,50,2)
frictionPanel:SetTooltip("How quickly the wheel comes to a stop. Note: An existing wheel's friction cannot be updated")
panel:CheckBox("#tool.wheel.nocollide","wire_wheel_nocollide")
end


list.Set("WheelModels","models/props_wasteland/wheel01a.mdl",{wheel_rx=90,wheel_ry=0,wheel_rz=90})
list.Set("WheelModels","models/props_wasteland/wheel02a.mdl",{wheel_rx=90,wheel_ry=0,wheel_rz=90})
list.Set("WheelModels","models/props_wasteland/wheel03a.mdl",{wheel_rx=90,wheel_ry=0,wheel_rz=90})
list.Set("WheelModels","models/props_wasteland/wheel03b.mdl",{wheel_rx=90,wheel_ry=0,wheel_rz=90})
