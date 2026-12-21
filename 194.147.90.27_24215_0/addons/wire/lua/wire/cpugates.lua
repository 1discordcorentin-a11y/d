-- oink.industries
-- lua source: addons/wire/lua/wire/cpugates.lua
local gates={}

local gamt
gamt={
curcat="DEFAULT",
__newindex=function(t,k,v)
if!v.group then
 v.group=gamt.curcat
 end
 rawset(gates,k,v)
end,
__index=function(t,k)
return rawget(gates,k)
end,
__call=function(t,s)
gamt.curcat=s||"DEFAULT"
end
}

function LoadCPUGates()
CPUGateActions={}
setmetatable(CPUGateActions,gamt)
local entries=file.Find("wire/cpu_gates/*.lua","LUA")
for _,v in pairs(entries)do
 include("cpu_gates/"..v)

end
 CPUGateActions=gates

 CPUGatesSorted={}
for name,gate in pairs(CPUGateActions)do
 if!CPUGatesSorted[gate.group]then
 CPUGatesSorted[gate.group]={}
end
 CPUGatesSorted[gate.group][name]=gate
 end
end
LoadCPUGates()
