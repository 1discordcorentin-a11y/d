-- oink.industries
-- lua source: addons/ulib/lua/ulib/shared/messages.lua























function ULib.tsay(ply,msg,wait,wasValid)
ULib.checkArg(1,"ULib.tsay",{"nil","Player","Entity"},ply)
ULib.checkArg(2,"ULib.tsay","string",msg)
ULib.checkArg(3,"ULib.tsay",{"nil","boolean"},wait)

if wait then ULib.namedQueueFunctionCall("ULibChats",ULib.tsay,ply,msg,false,ply&&ply:IsValid())return end









 do
 LocalPlayer():ChatPrint(msg)
return
 end









end

local serverConsole={}

local function tsayColorCallback(ply,...)
do
 chat.AddText(...)
return
 end
































































end

 do

 local accumulator={}

net.Receive("tsayc",function(len)

local last=net.ReadBool()
local argn=net.ReadInt(8)
for i=1,argn do
 if net.ReadBool()then
 table.insert(accumulator,net.ReadString())
else
 table.insert(accumulator,net.ReadColor())
end
 end

 if last then
 chat.AddText(unpack(accumulator))
accumulator={}
end

 end)

end

















function ULib.tsayColor(ply,wait,...)


if wait then ULib.namedQueueFunctionCall("ULibChats",tsayColorCallback,ply,...)return end
 tsayColorCallback(ply,...)
end

















function ULib.tsayError(ply,msg,wait)
return ULib.tsayColor(ply,wait,Color(255,140,39),msg)
end




















function ULib.csay(ply,msg,color,duration,fade)
do
 ULib.csayDraw(msg,color,duration,fade)
Msg(msg .. "\n")
return
 end



end












function ULib.console(ply,msg)
do
 Msg(msg .. "\n")
return
 end









end











function ULib.error(s)
do
 Msg("[LC ULIB ERROR] ".. s .. "\n")


end
end

















function ULib.debugFunctionCall(name,...)
local args={...}

print("Function '".. name .. "' called. Parameters:")
for i=1,#args do
 local value=ULib.serialize(args[ i])
print("[PARAMETER ".. i .. "]: Type=".. type(args[ i]).. "\tValue=(".. value .. ")")
end
end
