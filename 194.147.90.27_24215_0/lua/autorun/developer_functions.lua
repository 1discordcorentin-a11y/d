-- oink.industries
-- lua source: lua/autorun/developer_functions.lua


local offColor=Color(220,220,220)

local function FindInTable(tab,find,parents,depth)

depth=depth||0
 parents=parents||""

if!istable(tab)then return end
 if depth>3 then return end
 depth=depth+1

 for k,v in pairs(tab)do

 if isstring(k)then

 if k&&k:lower():find(find:lower())then

 local info=isfunction(v)&&debug.getinfo(v)||{source=""}
if info.source:len()!=0 then info.source=" ".. info.source end

 Msg("   ",parents,k,string.rep(" ",math.Clamp(32 -(parents:len()+k:len()),1,32)))
MsgC(offColor,"(",type(v)," - ",v,info.source,")\n")

end


 if istable(v)&&
k!="_R"&&
k!="_E"&&
k!="_G"&&
k!="_M"&&
k!="_LOADED"&&
k!="__index"then

 local NewParents=parents .. k .. "."
FindInTable(v,find,NewParents,depth)

end

 end

 end

end

local function FindInHooks(base,name)

for b,t in pairs(hook.GetTable())do

 local head=true

 if istable(t)&&b:lower():find(base:lower())then

 for n,f in pairs(t)do

 local nameStr=tostring(n)
if!name||nameStr:lower():find(tostring(name):lower())then

 if head then Msg("\n   ",b," hooks:\n")head=false end

 local info=isfunction(f)&&debug.getinfo(f,"S")||{source=""}
if info.source:len()!=0 then info.source=" ".. info.source end

 Msg("\t",nameStr,string.rep(" ",math.Clamp(32 - nameStr:len(),1,32)))
MsgC(offColor,"(",tostring(f),info.source,")\n")

end

 end

 end

 end

end

local function UTIL_IsCommandIssuedByServerAdmin(ply)
if game.SinglePlayer()then return true end
 if!IsValid(ply)then return SERVER end

 return ply:IsListenServerHost()
end




local function Find(ply,command,arguments)

if!UTIL_IsCommandIssuedByServerAdmin(ply)then return end

 if!arguments[1]then

 if command:StartsWith("lua_findhooks")then
 MsgN("Usage: lua_findhooks <event name> [hook identifier]")
return
 end

 MsgN("Usage: lua_find <text>")
return
 end

 if command:StartsWith("lua_findhooks")then

 Msg("Finding '",arguments[1],"' hooks ",
(arguments[2]&&"with name '".. arguments[2].. "' "||""),
(SERVER&&"SERVERSIDE"||"CLIENTSIDE"),":\n"
)
FindInHooks(arguments[1],arguments[2])

else

 Msg("Finding '",arguments[1],"' ",(SERVER&&"SERVERSIDE"||"CLIENTSIDE"),":\n")
FindInTable(_G,arguments[1])


end

 Msg("\n")





end




do
 concommand.Add("lua_find_cl",Find,nil,"Find any variable by name on the client.",FCVAR_DONTRECORD)
concommand.Add("lua_findhooks_cl",Find,nil,"Find hooks by event name and hook identifier on the client.",FCVAR_DONTRECORD)
end
