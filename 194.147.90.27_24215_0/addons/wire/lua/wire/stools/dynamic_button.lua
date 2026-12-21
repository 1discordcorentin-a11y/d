-- oink.industries
-- lua source: addons/wire/lua/wire/stools/dynamic_button.lua
WireToolSetup.setCategory("Input, Output")
WireToolSetup.open("dynamic_button","Dynamic Button","gmod_wire_dynamic_button",nil,"Dynamic Buttons")

do
 language.Add("tool.wire_dynamic_button.name","Dynamic Button Tool (Wire)")
language.Add("tool.wire_dynamic_button.desc","Spawns a dynamic button for use with the wire system.")
TOOL.Information={{name="left",text="Create/Update ".. TOOL.Name}}
language.Add("WireDynamicButtonTool_toggle","Toggle")
language.Add("WireDynamicButtonTool_entityout","Output Entity")
language.Add("WireDynamicButtonTool_value_on","Value On:")
language.Add("WireDynamicButtonTool_value_off","Value Off:")
language.Add("WireDynamicButtonTool_materials_on","Material On:")
language.Add("WireDynamicButtonTool_materials_off","Material Off:")
language.Add("WireDynamicButtonTool_colour_on","Color On:")
language.Add("WireDynamicButtonTool_colour_off","Color Off:")

WireToolSetup.setToolMenuIcon("icon16/add.png")
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(20)












TOOL.ClientConVar={
model="models/bull/ranger.mdl",
model_category="dynamic_button",
toggle="0",
value_off="0",
value_on="1",
description="",
entityout="0",
material_on="bull/dynamic_button_1",
material_off="bull/dynamic_button_0",
on_r=0,
on_g=255,
on_b=0,
off_r=255,
off_g=0,
off_b=0
}

function TOOL.BuildCPanel(panel)
WireToolHelpers.MakePresetControl(panel,"wire_dynamic_button")

ModelPlug_AddToCPanel_Multi(
panel,
{dynamic_button="Normal",
dynamic_button_small="Small"
},
"wire_dynamic_button","#Dynamic_Button_Model",1.3
)

panel:NumSlider("#WireDynamicButtonTool_value_on","wire_dynamic_button_value_on",-10,10,1)
panel:AddControl("ListBox",{
Label="#WireDynamicButtonTool_materials_on",
Options=list.Get("WireDynamicButtonMaterialsOn")
})

panel:AddControl("Color",{
Label="#WireDynamicButtonTool_colour_on",
Red="wire_dynamic_button_on_r",
Green="wire_dynamic_button_on_g",
Blue="wire_dynamic_button_on_b",
})

panel:NumSlider("#WireDynamicButtonTool_value_off","wire_dynamic_button_value_off",-10,10,1)
panel:AddControl("ListBox",{
Label="#WireDynamicButtonTool_materials_off",
Options=list.Get("WireDynamicButtonMaterialsOff")
})

panel:AddControl("Color",{
Label="#WireDynamicButtonTool_colour_off",
Red="wire_dynamic_button_off_r",
Green="wire_dynamic_button_off_g",
Blue="wire_dynamic_button_off_b",
})

panel:CheckBox("#WireDynamicButtonTool_toggle","wire_dynamic_button_toggle")
panel:CheckBox("#WireDynamicButtonTool_entityout","wire_dynamic_button_entityout")
end
