-- oink.industries
-- lua source: addons/wire/lua/wire/stools/hologrid.lua
WireToolSetup.setCategory("Visuals/Holographic")
WireToolSetup.open("hologrid","HoloGrid","gmod_wire_hologrid",nil,"HoloGrids")

do
 language.Add("tool.wire_hologrid.name","Holographic Grid Tool (Wire)")
language.Add("tool.wire_hologrid.desc","The grid to aid in holographic projections")
language.Add("Tool_wire_hologrid_usegps","Use GPS coordinates")

TOOL.Information={
{name="left_0",stage=0,text="Create grid"},
{name="right_0",stage=0,text="Link HoloGrid with HoloEmitter or reference entity"},
{name="reload_0",stage=0,text="Unlink HoloEmitter or HoloGrid"},
{name="right_1",stage=1,text="Select the HoloGrid to link to"},
}

WireToolSetup.setToolMenuIcon("icon16/wand.png")
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(20)









TOOL.ClientConVar={
model="models/jaanus/wiretool/wiretool_siren.mdl",
usegps=0,
}

function TOOL:RightClick(trace)
do return true end























end

function TOOL.Reload(trace)
self.Linked=nil
 self:SetStage(0)

if IsValid(trace.Entity)&&trace.Entity:GetClass()=="gmod_wire_hologrid"then
 self.Linked:TriggerInput("Reference",nil)
return true
 end
end

function TOOL.BuildCPanel(panel)
WireDermaExts.ModelSelect(panel,"wire_hologrid_model",list.Get("Wire_Misc_Tools_Models"),1)
panel:CheckBox("#Tool_wire_hologrid_usegps","wire_hologrid_usegps")
end
