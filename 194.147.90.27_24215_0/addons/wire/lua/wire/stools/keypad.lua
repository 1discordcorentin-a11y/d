-- oink.industries
-- lua source: addons/wire/lua/wire/stools/keypad.lua
WireToolSetup.setCategory("Input, Output")
WireToolSetup.open("keypad","Keypad","gmod_wire_keypad",nil,"Keypads")

do
 language.Add("tool."..TOOL.Mode..".name",TOOL.Name.." Tool (Wire)")
language.Add("tool."..TOOL.Mode..".desc","Spawns a "..TOOL.Name)
language.Add("tool."..TOOL.Mode..".password","Password: ")
language.Add("tool."..TOOL.Mode..".secure","Display Asterisks: ")
TOOL.Information={{name="left",text="Create/Update ".. TOOL.Name}}

WireToolSetup.setToolMenuIcon("icon16/key.png")
end
WireToolSetup.BaseLang()
WireToolSetup.SetupMax(10)



























TOOL.ClientConVar={
model="models/props_lab/keypad.mdl",
password="",
secure="0",
createflat="1",
}

function TOOL.BuildCPanel(panel)
WireToolHelpers.MakePresetControl(panel,"wire_keypad")
panel:TextEntry("#tool.wire_keypad.password","wire_keypad_password"):SetNumeric(true)
panel:CheckBox("#tool.wire_keypad.secure","wire_keypad_secure")
end
