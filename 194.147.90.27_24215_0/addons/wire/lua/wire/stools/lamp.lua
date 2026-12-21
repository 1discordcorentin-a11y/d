-- oink.industries
-- lua source: addons/wire/lua/wire/stools/lamp.lua
WireToolSetup.setCategory("Visuals/Lights")
WireToolSetup.open("lamp","Lamp","gmod_wire_lamp",nil,"Lamps")

do
 language.Add("tool.wire_lamp.name","Lamp Tool (Wire)")
language.Add("tool.wire_lamp.desc","Spawns a lamp for use with the wire system.")

TOOL.Information={
{name="left",text="Create hanging lamp"},
{name="right",text="Create unattached lamp"},
}

WireToolSetup.setToolMenuIcon("icon16/lightbulb.png")
end

WireToolSetup.BaseLang()
WireToolSetup.SetupMax(10)










































































function TOOL:GetAngle(trace)
return trace.HitNormal:Angle()
end

function TOOL:SetPos(ent,trace)
ent:SetPos(trace.HitPos+trace.HitNormal*10)
end

TOOL.ClientConVar["ropelength"]=64
TOOL.ClientConVar["ropematerial"]="cable/rope"
TOOL.ClientConVar["r"]=255
TOOL.ClientConVar["g"]=255
TOOL.ClientConVar["b"]=255
TOOL.ClientConVar["const"]="none"
TOOL.ClientConVar["texture"]="effects/flashlight001"
TOOL.ClientConVar["fov"]=90
TOOL.ClientConVar["distance"]=1024
TOOL.ClientConVar["brightness"]=4
TOOL.ClientConVar["model"]="models/lamps/torch.mdl"
TOOL.ClientConVar["on"]=1

function TOOL:RightClick(trace)
do return true end















end

function TOOL.BuildCPanel(panel)
WireToolHelpers.MakePresetControl(panel,"wire_lamp")

WireDermaExts.ModelSelect(panel,"wire_lamp_model",list.Get("LampModels"),1,true)
panel:CheckBox("Start On","wire_lamp_on")
panel:NumSlider("Rope Length:","wire_lamp_ropelength",4,400,0)
panel:NumSlider("FOV:","wire_lamp_fov",10,170,2)
panel:NumSlider("Distance:","wire_lamp_distance",64,2048,0)
panel:NumSlider("Brightness:","wire_lamp_brightness",0,8,2)

local combobox=panel:ComboBox("Constraint:","wire_lamp_const")
combobox:AddChoice("Rope","rope")
combobox:AddChoice("Weld","weld")
combobox:AddChoice("None","none")
panel:ColorPicker("Color","wire_lamp_r","wire_lamp_g","wire_lamp_b")

local matselect=panel:MatSelect("wire_lamp_texture",nil,true,0.33,0.33)

for k,v in pairs(list.Get("LampTextures"))do
 matselect:AddMaterial(v.Name||k,k)
end
end
