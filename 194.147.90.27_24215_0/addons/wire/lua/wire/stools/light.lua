-- oink.industries
-- lua source: addons/wire/lua/wire/stools/light.lua
WireToolSetup.setCategory("Visuals/Lights")
WireToolSetup.open("light","Light","gmod_wire_light",nil,"Lights")

do
 language.Add("tool.wire_light.name","Light Tool (Wire)")
language.Add("tool.wire_light.desc","Spawns a Light for use with the wire system.")
language.Add("WireLightTool_RopeLength","Rope Length:")
language.Add("WireLightTool_bright","Glow brightness:")
language.Add("WireLightTool_size","Glow size:")
language.Add("WireLightTool_spritesize","Sprite size:")
language.Add("WireLightTool_directional","Directional Component")
language.Add("WireLightTool_radiant","Radiant Component")
language.Add("WireLightTool_glow","Glow Component")
language.Add("WireLightTool_const","Constraint:")
language.Add("WireLightTool_color","Initial Color:")
language.Add("WireLightTool_starton","Start on")
TOOL.Information={{name="left",text="Create/Update ".. TOOL.Name}}

WireToolSetup.setToolMenuIcon("icon16/lightbulb.png")
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(8)








































































TOOL.ClientConVar={
model="models/jaanus/wiretool/wiretool_siren.mdl",
directional=0,
radiant=0,
glow=0,
ropelength=64,
brightness=2,
size=256,
const="weld",
r=0,
g=0,
b=0,
spritesize=128,
starton=0
}

function TOOL.BuildCPanel(panel)
local Models=list.Get("Wire_Light_Models")

WireDermaExts.ModelSelect(panel,"wire_light_model",Models,1)
panel:CheckBox("#WireLightTool_directional","wire_light_directional")
panel:CheckBox("#WireLightTool_radiant","wire_light_radiant")
panel:CheckBox("#WireLightTool_glow","wire_light_glow")
panel:CheckBox("#WireLightTool_starton","wire_light_starton")
panel:NumSlider("#WireLightTool_bright","wire_light_brightness",0,10,0)
panel:NumSlider("#WireLightTool_size","wire_light_size",0,1024,0)
panel:NumSlider("#WireLightTool_spritesize","wire_light_spritesize",0,256,0)
panel:AddControl("ComboBox",{
Label="#WireLightTool_Const",
Options={
["Weld"]={wire_light_const="weld"},
["None"]={wire_light_const="none"},
["Rope"]={wire_light_const="rope"}
}
})
panel:NumSlider("#WireLightTool_RopeLength","wire_light_ropelength",4,1024,0)
panel:AddControl("Color",{
Label="#WireLightTool_color",
Red="wire_light_r",
Green="wire_light_g",
Blue="wire_light_b",
ShowAlpha="0",
ShowHSV="1",
ShowRGB="1",
Multiplier="255"
})

end
