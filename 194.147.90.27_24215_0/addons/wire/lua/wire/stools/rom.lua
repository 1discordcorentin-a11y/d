-- oink.industries
-- lua source: addons/wire/lua/wire/stools/rom.lua
WireToolSetup.setCategory("Advanced")
WireToolSetup.open("rom","Memory - ROM","gmod_wire_dhdd",nil,"Memory ROMs")

do
 language.Add("Tool.wire_rom.name","ROM Tool (Wire)")
language.Add("Tool.wire_rom.desc","Spawns a ROM chip")

language.Add("Tool.wire_rom.note","ROM size will depend on written data.\nThe maximum size is 256 KB.")

TOOL.Information={{name="left",text="Create/Update ".. TOOL.Name}}

TOOL.ClientConVar["model"]="models/jaanus/wiretool/wiretool_gate.mdl"

function TOOL.BuildCPanel(panel)
ModelPlug_AddToCPanel(panel,"gate","wire_rom",nil,4)

panel:Help("#Tool.wire_rom.note")
end

 WireToolSetup.setToolMenuIcon("icon16/database.png")
end
TOOL.MaxLimitName="wire_dhdds"
