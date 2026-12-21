-- oink.industries
-- lua source: addons/wire/lua/wire/stools/interactiveprop.lua


WireToolSetup.setCategory("Input, Output")
WireToolSetup.open("interactiveprop","Interactive Prop","gmod_wire_interactiveprop",nil,"Interactive Props")
do
 language.Add("tool.wire_interactiveprop.name","Wire Interactive Prop")
language.Add("tool.wire_interactiveprop.desc","Opens a UI panel which controls outputs for use with wire system.")
TOOL.Information={{name="left",text="Create/Update ".. TOOL.Name}}

WireToolSetup.setToolMenuIcon("icon16/plugin.png")
end



TOOL.ClientConVar={
model="models/props_lab/receiver01a.mdl"
}







WireToolSetup.BaseLang()
WireToolSetup.SetupMax(20)


function TOOL.BuildCPanel(panel)
panel:AddControl("Header",{Description="Opens a UI panel which controls outputs for use with the wire system."})
ModelPlug_AddToCPanel(panel,"InteractiveProp","wire_interactiveprop",true)
end
