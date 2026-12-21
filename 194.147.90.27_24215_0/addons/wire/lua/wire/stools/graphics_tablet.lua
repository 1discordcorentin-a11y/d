-- oink.industries
-- lua source: addons/wire/lua/wire/stools/graphics_tablet.lua






WireToolSetup.setCategory("Input, Output/Mouse Interaction")
WireToolSetup.open("graphics_tablet","Graphics Tablet","gmod_wire_graphics_tablet",nil,"Graphics Tablet")

do
 language.Add("Tool.wire_graphics_tablet.name","Graphics Tablet Tool (Wire)")
language.Add("Tool.wire_graphics_tablet.desc","Spawns a graphics tablet, which outputs cursor coordinates")
language.Add("Tool_wire_graphics_tablet_mode","Output mode: -1 to 1 (ticked), 0 to 1 (unticked)")
language.Add("Tool_wire_graphics_tablet_draw_background","Draw background")
language.Add("Tool_wire_graphics_tablet_createflat","Create flat to surface")
TOOL.Information={{name="left",text="Create/Update ".. TOOL.Name}}

WireToolSetup.setToolMenuIcon("icon16/television.png")
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(20)












TOOL.ClientConVar={
model="models/kobilica/wiremonitorbig.mdl",
outmode=0,
createflat=1,
draw_background=1,
}

function TOOL.BuildCPanel(panel)
panel:AddControl("Header",{Text="#Tool.wire_graphics_tablet.name",Description="#Tool.wire_graphics_tablet.desc"})

WireDermaExts.ModelSelect(panel,"wire_graphics_tablet_model",list.Get("WireScreenModels"),5)
panel:CheckBox("#Tool_wire_graphics_tablet_mode","wire_graphics_tablet_outmode")
panel:CheckBox("#Tool_wire_graphics_tablet_draw_background","wire_graphics_tablet_draw_background")
panel:CheckBox("#Tool_wire_graphics_tablet_createflat","wire_graphics_tablet_createflat")
end
