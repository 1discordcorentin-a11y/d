-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/example.lua


TOOL.AddToMenu=false


TOOL.Category="My Category"
TOOL.Name="#tool.example.name"

if true then return end

 do
 language.Add("tool.example.name","My example tool")
end


TOOL.ClientConVar[ "CLIENTSIDE"]="default"


TOOL.ServerConVar[ "SERVERSIDE"]="default"


function TOOL:LeftClick(trace)
Msg("PRIMARY FIRE\n")
end


function TOOL:RightClick(trace)
Msg("ALT FIRE\n")
end


function TOOL:Reload(trace)

Msg("RELOAD\n")
end


function TOOL:Think()
end
