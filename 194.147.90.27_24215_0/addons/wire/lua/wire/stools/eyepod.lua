-- oink.industries
-- lua source: addons/wire/lua/wire/stools/eyepod.lua
WireToolSetup.setCategory("Vehicle Control")
WireToolSetup.open("eyepod","Eye Pod","gmod_wire_eyepod",nil,"Eye Pods")

do

 language.Add("Tool.wire_eyepod.name","Eye Pod Tool (Wire)")
language.Add("Tool.wire_eyepod.desc","Spawns an Eye Pod Mouse Controller.")


language.Add("WireEyePod_DefaultToZero","Default Outputs To Zero When Inactive")
language.Add("WireEyePod_CumulativeOutput","Output Cumulative Mouse Position")

WireToolSetup.setToolMenuIcon("icon16/eye.png")
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(15)

TOOL.ClientConVar[ "model"]="models/jaanus/wiretool/wiretool_siren.mdl"
TOOL.ClientConVar[ "DefaultToZero"]="1"
TOOL.ClientConVar[ "CumulativeOutput"]="0"
TOOL.ClientConVar[ "XMin"]="0"
TOOL.ClientConVar[ "XMax"]="0"
TOOL.ClientConVar[ "YMin"]="0"
TOOL.ClientConVar[ "YMax"]="0"








































WireToolSetup.SetupLinking(true,"eyepod")




do

 local function Wire_EyePod_Menu(panel)
panel:ClearControls()

panel:AddControl("Header",{
Text="#Tool.wire_eyepod.name",
Description="#Tool.wire_eyepod.desc"
})


panel:AddControl("ComboBox",{
Label="#Presets",
MenuButton="1",
Folder="wire_eyepod",

Options={
Default={
wire_eyepod_DefaultToZero="1",
wire_eyepod_CumulativeOutput="0",
wire_eyepod_XMin="0",
wire_eyepod_XMax="0",
wire_eyepod_YMin="0",
wire_eyepod_YMax="0"
}
},

CVars={
[0]="wire_eyepod_DefaultToZero",
[1]="wire_eyepod_CumulativeOutput",
[2]="wire_eyepod_XMin",
[3]="wire_eyepod_XMax",
[4]="wire_eyepod_YMin",
[5]="wire_eyepod_YMax"
}
})

WireDermaExts.ModelSelect(panel,"wire_eyepod_model",list.Get("Wire_Misc_Tools_Models"),1)

panel:AddControl("CheckBox",{
Label="#WireEyePod_CumulativeOutput",
Command="wire_eyepod_CumulativeOutput"
})

panel:AddControl("CheckBox",{
Label="#WireEyePod_DefaultToZero",
Command="wire_eyepod_DefaultToZero"
})


panel:AddControl("Label",{
Text="\nClamp the output of the EyePod. \nSet both sliders to 0 to remove the clamp in that axis.",
Description="Clamps the outputs of the EyePod. Set to 0 not to clamp in that axis"})

panel:AddControl("Slider",{
Label="X Min",
Type="Float",
Min=-2000,
Max=2000,
Command="wire_eyepod_XMin",
Description="Clamps the output of the EyePod's X to this minimum"})

panel:AddControl("Slider",{
Label="X Max",
Type="Float",
Min=-2000,
Max=2000,
Command="wire_eyepod_XMax",
Description="Clamps the output of the EyePod's X to this maximum"})
panel:AddControl("Slider",{
Label="Y Min",
Type="Float",
Min=-2000,
Max=2000,
Command="wire_eyepod_YMin",
Description="Clamps the output of the EyePod's Y to this minimum"})

panel:AddControl("Slider",{
Label="Y Max",
Type="Float",
Min=-2000,
Max=2000,
Command="wire_eyepod_YMax",
Description="Clamps the output of the EyePod's Y to this maximum"})
end

 function TOOL.BuildCPanel(panel)
Wire_EyePod_Menu(panel)
end

end
