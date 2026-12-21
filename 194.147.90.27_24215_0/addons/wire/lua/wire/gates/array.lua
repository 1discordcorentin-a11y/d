-- oink.industries
-- lua source: addons/wire/lua/wire/gates/array.lua




GateActions("Array")


local types_defaults={
NUMBER=0,
ANGLE=Angle(0,0,0),
VECTOR=Vector(0,0,0),
STRING="",
ENTITY=NULL,
}

local types_formats={
NUMBER=function(x)return tostring(x)end,
ANGLE=function(x)return string.format("(%d,%d,%d)",x.p,x.r,x.y)end,
VECTOR=function(x)return string.format("(%d,%d,%d)",x.x,x.y,x.z)end,
STRING=function(x)return x end,
ENTITY=function(x)return tostring(x)end,
}

local types_compare={
ANGLE=function(a,b)return a.p==b.p&&
a.y==b.y&&
a.r==b.r end,
VECTOR=function(a,b)return a.x==b.x&&
a.y==b.y&&
a.z==b.z end,
}
local normal_compare=function(a,b)return a==b end

for type_name,default in pairs(types_defaults)do
 local type_name2=type_name
 if type_name2=="NUMBER"then type_name2="NORMAL"end
 local compare=types_compare[type_name]||normal_compare

 GateActions["array_read_".. type_name]={
name="Array Read (".. type_name .. ")",
description="Attempts to get a ".. type_name:lower().. " from the array at the index.",
inputs={"R","Index"},
inputtypes={"ARRAY","NORMAL"},
outputtypes={type_name2},
output=function(gate,r,index)
local var=r[math.floor(index)]
local tp=type(var)

if!var then return default end

 if tp=="Player"&&type_name=="ENTITY"then return var end
 if tp=="NPC"&&type_name=="ENTITY"then return var end
 if string.upper(tp)~=type_name then return default end

 return var
 end,
label=function(Out,r,index)
return string.format("%s[%s] = %s",r,index,types_formats[type_name](Out))
end,
}

GateActions["array_find_".. type_name]={
name="Array Find (".. type_name .. ")",
description="Outputs the index of the specified ".. type_name:lower().. " if it exists in the array.",
inputs={"R","Value"},
inputtypes={"ARRAY",type_name2},
outputtypes={"NORMAL"},
output=function(gate,r,value)
for i=1,#r do
 if i>10000 then return 0 end

 local var=r[i]

if compare(var,value)then return i end
 end

 return 0
 end,
label=function(Out,r,index)
return string.format("find(%s,%s) = %d",r,index,Out)
end,
}






















end















GateActions["array_gettype"]={
name="Array Get Type",
description="Gets the type of the element at the index as a string.",
inputs={"R","Index"},
inputtypes={"ARRAY","NORMAL"},
outputtypes={"STRING"},
output=function(gate,r,index)
local tp=type(r[math.floor(index)])

if tp=="nil"then return "NIL"end
 if tp=="Player"then return "ENTITY"end
 if tp=="NPC"then return "ENTITY"end
 if!types_defaults[string.upper(tp)]then return "TYPE NOT SUPPORTED"end

 return tp
 end,
label=function(Out,r,index)
return string.format("type(%s[%s]) = %s",r,index,Out)
end,
}

GateActions["array_count"]={
name="Array Count",
inputs={"R"},
inputtypes={"ARRAY"},
outputtypes={"NORMAL"},
output=function(gate,r)
return#r
 end,
label=function(Out,r,index)
return string.format("#%s = %s",r,Out)
end,
}
