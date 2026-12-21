-- oink.industries
-- lua source: addons/wire/lua/wire/stools/pixel.lua
WireToolSetup.setCategory("Visuals/Indicators")
WireToolSetup.open("pixel","Pixel","gmod_wire_pixel",nil,"Pixels")

do
 language.Add("tool.wire_pixel.name","Pixel Tool (Wire)")
language.Add("tool.wire_pixel.desc","Spawns a Pixel for use with the wire system.")
TOOL.Information={{name="left",text="Create/Update ".. TOOL.Name}}

WireToolSetup.setToolMenuIcon("icon16/lightbulb_add.png")
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(20)

TOOL.NoLeftOnClass=true
TOOL.ClientConVar={
model="models/jaanus/wiretool/wiretool_siren.mdl",
}

function TOOL.BuildCPanel(panel)
WireDermaExts.ModelSelect(panel,"wire_pixel_model",list.Get("Wire_pixel_Models"),3,true)
end
