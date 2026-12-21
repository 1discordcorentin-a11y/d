-- oink.industries
-- lua source: addons/buildmode/lua/wire/gates/buildmode.lua
GateActions("Entity")

GateActions["entity_build"]={
name="Is Build (ClassicBox)",
inputs={"Ent"},
inputtypes={"ENTITY"},
timed=true,
output=function(gate,ent)
if!ent:IsValid()||!ent:IsPlayer()then return 0 else return ent:HasBuildMode()&&1||0 end
 end,
label=function(out,ent)
return string.format("isBuild(%s) = %s",ent,out)
end
}

GateActions["entity_pvp"]={
name="Is Pvp (ClassicBox)",
inputs={"Ent"},
inputtypes={"ENTITY"},
timed=true,
output=function(gate,ent)
if!ent:IsValid()||!ent:IsPlayer()then return 0 else return ent:HasBuildMode()&&0||1 end
 end,
label=function(out,ent)
return string.format("isPvp(%s) = %s",ent,out)
end
}
