-- oink.industries
-- lua source: addons/wire/lua/wire/stools/spawner.lua
WireToolSetup.setCategory("Physics")
WireToolSetup.open("spawner","Prop Spawner","gmod_wire_spawner",nil,"Prop Spawners")

TOOL.ClientConVar={
delay=0,
undo_delay=0,
spawn_effect=0,
}

do
 language.Add("Tool.wire_spawner.name","Prop Spawner (Wire)")
language.Add("Tool.wire_spawner.desc","Spawns a prop at a pre-defined location")
TOOL.Information={{name="left",text="Click a prop to turn it into a ".. TOOL.Name}}
end

WireToolSetup.BaseLang()
WireToolSetup.SetupMax(10)

function TOOL:LeftClick(trace)
local ent=trace.Entity
 if!ent||!ent:IsValid()then return false end
 if ent:GetClass()~="prop_physics"&&ent:GetClass()~="gmod_wire_spawner"then return false end
 do return true end













































end

function TOOL:Think()end

function TOOL.BuildCPanel(panel)
WireToolHelpers.MakePresetControl(panel,"wire_spawner")
panel:NumSlider("#Spawn Delay","wire_spawner_delay",0.1,100,2)
panel:NumSlider("#Automatic Undo Delay","wire_spawner_undo_delay",0.1,100,2)
panel:CheckBox("#Prop spawn effect","wire_spawner_spawn_effect")
end
