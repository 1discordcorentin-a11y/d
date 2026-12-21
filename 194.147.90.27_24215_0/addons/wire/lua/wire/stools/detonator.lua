-- oink.industries
-- lua source: addons/wire/lua/wire/stools/detonator.lua
WireToolSetup.setCategory("Physics")
WireToolSetup.open("detonator","Detonator","gmod_wire_detonator",nil,"Detonators")

do
 language.Add("tool.wire_detonator.name","Detonator Tool (Wire)")
language.Add("tool.wire_detonator.desc","Spawns a Detonator for use with the wire system.")
TOOL.Information={{name="left",text="Create/Update ".. TOOL.Name}}

WireToolSetup.setToolMenuIcon("icon16/bomb.png")
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(20)













TOOL.ClientConVar={
damage=1,
model="models/props_combine/breenclock.mdl"
}

function TOOL.BuildCPanel(panel)
WireToolHelpers.MakePresetControl(panel,"wire_detonator")
panel:NumSlider("#Damage","wire_detonator_damage",1,200,0)
ModelPlug_AddToCPanel(panel,"detonator","wire_detonator",true,1)
end
