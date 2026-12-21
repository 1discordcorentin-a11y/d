-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/von.lua
































































local _deserialize,_serialize,_d_meta,_s_meta,d_findVariable,s_anyVariable
local sub,gsub,find,insert,concat,error,tonumber,tostring,type,next=string.sub,string.gsub,string.find,table.insert,table.concat,error,tonumber,tostring,type,next
local g_instance






function d_findVariable(s,i,len,lastType,jobstate)
local i,c,typeRead,val=i||1


 while true do

 if i>len then
 SF.Throw("vON: Reached end of string, cannot form proper variable.",3)
end


 c=sub(s,i,i)


if typeRead then

 val,i=_deserialize[lastType](s,i,len,false,jobstate)

return val,i,lastType


 elseif c=="@"then
 return nil,i,lastType


 elseif c=="$"then
 lastType="table_reference"
typeRead=true


 elseif c=="n"then
 lastType="number"
typeRead=true


 elseif c=="b"then
 lastType="boolean"
typeRead=true


 elseif c=="'"then
 lastType="string"
typeRead=true


 elseif c=="\""then
 lastType="oldstring"
typeRead=true


 elseif c=="{"then
 lastType="table"
typeRead=true





 elseif c=="e"then
 lastType="Entity"
typeRead=true


















 elseif c=="p"then
 lastType="Entity"
typeRead=true


 elseif c=="v"then
 lastType="Vector"
typeRead=true


 elseif c=="a"then
 lastType="Angle"
typeRead=true





 elseif lastType then
 val,i=_deserialize[lastType](s,i,len,false,jobstate)
return val,i,lastType


 else
 SF.Throw("vON: Malformed data... Can't find a proper type definition. Char#".. i .. ":".. c,3)
end


 i=i+1
 end
end



function s_anyVariable(data,lastType,isNumeric,isKey,isLast,jobstate)

local unwrap=g_instance.UnwrapObject(data)
if unwrap then data=unwrap end

 local tp=type(data)

if jobstate[1]&&jobstate[2][data]then
 tp="table_reference"
end


 if lastType~=tp then

 lastType=tp

 if _serialize[lastType]then


 return _serialize[lastType](data,true,isNumeric,isKey,isLast,false,jobstate),lastType
 else
 SF.Throw("vON: No serializer defined for type \"".. lastType .. "\"!",3)
end
 end


 return _serialize[lastType](data,false,isNumeric,isKey,isLast,false,jobstate),lastType
end








_deserialize={


["table"]=function(s,i,len,unnecessaryEnd,jobstate)
local ret,numeric,i,c,lastType,val,ind,expectValue,key={},true,i||1,nil,nil,nil,1


 if sub(s,i,i)=="#"then
 local e=find(s,"#",i+2,true)

if e then
 local id=tonumber(sub(s,i+1,e - 1))

if id then
 if jobstate[1][id]&&!jobstate[2]then
 SF.Throw("vON: There already is a table of reference #".. id .. "! Missing an option maybe?",3)
end

 jobstate[1][id]=ret

 i=e+1
 else
 SF.Throw("vON: Malformed table! Reference ID starting at char #".. i .. " doesn't contain a number!",3)
end
 else
 SF.Throw("vON: Malformed table! Cannot find end of reference ID start at char #".. i .. "!",3)
end
 end


 while true do

 if i>len then

 if unnecessaryEnd then
 return ret,i


 else
 SF.Throw("vON: Reached end of string, incomplete table definition.",2)
end
 end


 c=sub(s,i,i)



if c=="}"then
 return ret,i


 elseif c=="~"then
 numeric=false

 elseif c==";"then




 elseif numeric then

 val,i,lastType=d_findVariable(s,i,len,lastType,jobstate)

ret[ind]=val

 ind=ind+1


 else

 if expectValue then

 val,i,lastType=d_findVariable(s,i,len,lastType,jobstate)

ret[key]=val

 expectValue,key=false,nil


 elseif c==":"then

 expectValue=true


 elseif key then

 SF.Throw("vON: Malformed table... Two keys declared successively? Char#".. i .. ":".. c,2)


else

 key,i,lastType=d_findVariable(s,i,len,lastType,jobstate)
end
 end

 i=i+1
 end

 return nil,i
 end,


["table_reference"]=function(s,i,len,unnecessaryEnd,jobstate)
local i,a=i||1


 a=find(s,"[;:}~]",i)

if a then
 local n=tonumber(sub(s,i,a - 1))

if n then
 return jobstate[1][n]||SF.Throw("vON: Table reference does not point to a (yet) known table!",3),a - 1
 else
 SF.Throw("vON: Table reference definition does not contain a valid number!",3)
end
 end



 SF.Throw("vON: Number definition started... Found no end.",3)
end,





["number"]=function(s,i,len,unnecessaryEnd,jobstate)
local i,a=i||1


 a=find(s,"[;:}~]",i)

if a then
 return tonumber(sub(s,i,a - 1))||SF.Throw("vON: Number definition does not contain a valid number!",3),a - 1
 end

 SF.Throw("vON: Number definition started... Found no end.",3)
end,




["boolean"]=function(s,i,len,unnecessaryEnd,jobstate)
local c=sub(s,i,i)



if c=="1"then
 return true,i


 elseif c=="0"then
 return false,i
 end


 SF.Throw("vON: Invalid value on boolean type... Char#".. i .. ": ".. c,3)
end,



["oldstring"]=function(s,i,len,unnecessaryEnd,jobstate)
local res,i,a="",i||1


 while true do
 a=find(s,"\"",i,true)

if a then
 if sub(s,a - 1,a - 1)=="\\"then
 res=res .. sub(s,i,a - 2).. "\""
i=a+1
 else
 return res .. sub(s,i,a - 2),a
 end
 else
 SF.Throw("vON: Old string definition started... Found no end.",3)
end
 end
 end,


["string"]=function(s,i,len,unnecessaryEnd,jobstate)
local res,i,a="",i||1


 while true do
 a=find(s,"\"",i,true)

if a then
 if sub(s,a - 1,a - 1)=="\\"then
 res=res .. sub(s,i,a - 2).. "\""
i=a+1
 else
 return res .. sub(s,i,a - 1),a
 end
 else
 SF.Throw("vON: String definition started... Found no end.",3)
end
 end
 end,
}



_serialize={




["table"]=function(data,mustInitiate,isNumeric,isKey,isLast,first,jobstate)


local result,keyvals,len,keyvalsLen,keyvalsProgress,val,lastType,newIndent,indentString={},{},#data,0,0




 for k,v in next,data do

 if type(k)~="number"||k<1||k>len||(k%1~=0)then
 keyvals[#keyvals+1]=k
 end
 end

 keyvalsLen=#keyvals


 if!first then
 result[#result+1]="{"
end

 if jobstate[1]&&jobstate[1][data]then
 if jobstate[2][data]then
 SF.Throw("vON: Table #".. jobstate[1][data].. " written twice..?",2)
end

 result[#result+1]="#"
result[#result+1]=jobstate[1][data]
result[#result+1]="#"

jobstate[2][data]=true
 end


 if len>0 then
 for i=1,len do
 val,lastType=s_anyVariable(data[i],lastType,true,false,i==len&&!first,jobstate)
result[#result+1]=val
 end
 end


 if keyvalsLen>0 then

 result[#result+1]="~"


for _i=1,keyvalsLen do
 keyvalsProgress=keyvalsProgress+1

 val,lastType=s_anyVariable(keyvals[_i],lastType,false,true,false,jobstate)

result[#result+1]=val..":"

val,lastType=s_anyVariable(data[keyvals[_i]],lastType,false,false,keyvalsProgress==keyvalsLen&&!first,jobstate)

result[#result+1]=val
 end
 end


 if!first then
 result[#result+1]="}"
end

 return concat(result)
end,


["table_reference"]=function(data,mustInitiate,isNumeric,isKey,isLast,first,jobstate)
data=jobstate[1][data]


if mustInitiate then
 if isKey||isLast then
 return "$"..data
 else
 return "$"..data..";"
end
 end

 if isKey||isLast then
 return data
 else
 return data..";"
end
 end,




["number"]=function(data,mustInitiate,isNumeric,isKey,isLast,first,jobstate)

if mustInitiate then
 if isKey||isLast then
 return "n"..data
 else
 return "n"..data..";"
end
 end

 if isKey||isLast then
 return data
 else
 return data..";"
end
 end,



["string"]=function(data,mustInitiate,isNumeric,isKey,isLast,first,jobstate)
if sub(data,#data,#data)=="\\"then
 return "\"".. gsub(data,"\"","\\\"").. "v\""
end

 return "'".. gsub(data,"\"","\\\"").. "\""
end,



["boolean"]=function(data,mustInitiate,isNumeric,isKey,isLast,first,jobstate)

if mustInitiate then
 if data then
 return "b1"
else
 return "b0"
end
 end

 if data then
 return "1"
else
 return "0"
end
 end,



["nil"]=function(data,mustInitiate,isNumeric,isKey,isLast,first,jobstate)
return "@"
end,
}







if gmod then
 local Entity=Entity



 local extra_deserialize={


["Entity"]=function(s,i,len,unnecessaryEnd,jobstate)
local i,a=i||1


 a=find(s,"[;:}~]",i)

if a then
 return g_instance.WrapObject(Entity(tonumber(sub(s,i,a - 1)))),a - 1
 end

 SF.Throw("vON: Entity ID definition started... Found no end.",3)
end,



["Vector"]=function(s,i,len,unnecessaryEnd,jobstate)
local i,a,x,y,z=i||1


 a=find(s,",",i)

if a then
 x=tonumber(sub(s,i,a - 1))
i=a+1
 end

 a=find(s,",",i)

if a then
 y=tonumber(sub(s,i,a - 1))
i=a+1
 end

 a=find(s,"[;:}~]",i)

if a then
 z=tonumber(sub(s,i,a - 1))
end

 if x&&y&&z then
 return g_instance.Types.Vector.Wrap(Vector(x,y,z)),a - 1
 end

 SF.Throw("vON: Vector definition started... Found no end.",3)
end,



["Angle"]=function(s,i,len,unnecessaryEnd,jobstate)
local i,a,p,y,r=i||1


 a=find(s,",",i)

if a then
 p=tonumber(sub(s,i,a - 1))
i=a+1
 end

 a=find(s,",",i)

if a then
 y=tonumber(sub(s,i,a - 1))
i=a+1
 end

 a=find(s,"[;:}~]",i)

if a then
 r=tonumber(sub(s,i,a - 1))
end

 if p&&y&&r then
 return g_instance.Types.Angle.Wrap(Angle(p,y,r)),a - 1
 end

 SF.Throw("vON: Angle definition started... Found no end.",3)
end,
}

local extra_serialize={

["Entity"]=function(data,mustInitiate,isNumeric,isKey,isLast,first,jobstate)
data=data:EntIndex()

if mustInitiate then
 if isKey||isLast then
 return "e"..data
 else
 return "e"..data..";"
end
 end

 if isKey||isLast then
 return data
 else
 return data..";"
end
 end,



["Vector"]=function(data,mustInitiate,isNumeric,isKey,isLast,first,jobstate)
if mustInitiate then
 if isKey||isLast then
 return "v"..data.x..","..data.y..","..data.z
 else
 return "v"..data.x..","..data.y..","..data.z..";"
end
 end

 if isKey||isLast then
 return data.x..","..data.y..","..data.z
 else
 return data.x..","..data.y..","..data.z..";"
end
 end,



["Angle"]=function(data,mustInitiate,isNumeric,isKey,isLast,first,jobstate)
if mustInitiate then
 if isKey||isLast then
 return "a"..data.p..","..data.y..","..data.r
 else
 return "a"..data.p..","..data.y..","..data.r..";"
end
 end

 if isKey||isLast then
 return data.p..","..data.y..","..data.r
 else
 return data.p..","..data.y..","..data.r..";"
end
 end,
}

for k,v in pairs(extra_serialize)do
 _serialize[k]=v
 end

 for k,v in pairs(extra_deserialize)do
 _deserialize[k]=v
 end

 local extraEntityTypes={"Vehicle","Weapon","NPC","Player","NextBot"}

for i=1,#extraEntityTypes do
 _serialize[extraEntityTypes[i]]=_serialize.Entity
 end
end







local function checkTableForRecursion(tab,checked,assoc)
local id=checked.ID

 if!checked[tab]&&!assoc[tab]then
 assoc[tab]=id
 checked.ID=id+1
 else
 checked[tab]=true
 end

 for k,v in pairs(tab)do
 if type(k)=="table"&&!checked[k]then
 checkTableForRecursion(k,checked,assoc)
end

 if type(v)=="table"&&!checked[v]then
 checkTableForRecursion(v,checked,assoc)
end
 end
end



local _s_table=_serialize.table
local _d_table=_deserialize.table

local function deserialize(str,allowIdRewriting)
return _d_table(str,nil,#str,true,{{},allowIdRewriting})
end

local function serialize(data,checkRecursion)
if checkRecursion then
 local assoc,checked={},{ID=1}

checkTableForRecursion(data,checked,assoc)

return _s_table(data,nil,nil,nil,nil,true,{assoc,{}})
end

 return _s_table(data,nil,nil,nil,nil,true,{false})
end

local checkluatype=SF.CheckLuaType






SF.RegisterLibrary("von")


return function(instance)

local von_library=instance.Libraries.von




function von_library.deserialize(str)
checkluatype(str,TYPE_STRING)
g_instance=instance
 return deserialize(str)
end





function von_library.serialize(tbl,checkRecursive)
checkluatype(tbl,TYPE_TABLE)
if checkRecursive~=nil then checkluatype(checkRecursive,TYPE_BOOL)end
 g_instance=instance
 return serialize(tbl,checkRecursive)
end

end
