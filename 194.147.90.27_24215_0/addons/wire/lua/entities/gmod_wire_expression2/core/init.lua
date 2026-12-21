-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_expression2/core/init.lua
AddCSLuaFile()






function wire_expression2_reset_extensions()
wire_expression_callbacks={
construct={},
destruct={},
preexecute={},
postexecute={},
}

wire_expression_types={}
wire_expression_types2={[""]={}}
wire_expression2_funcs={}
wire_expression2_funclist={}

do wire_expression2_funclist_lowercase={}end
 wire_expression2_constants={}
end

local function isValidTypeId(id)
return#id==(string.sub(id,1,1)=="x"&&3||1)
end









function registerType(name,id,def,input_serialize,output_serialize,type_check,is_invalid,...)
if!isValidTypeId(id)then



 error(string.format("malformed type ID '%s' - type IDs must be one "..
 "character long, or three characters long starting with an x",id),2)
end

 wire_expression_types[string.upper(name)]={id,def,input_serialize,output_serialize,type_check,is_invalid,...}
wire_expression_types2[id]={string.upper(name),def,input_serialize,output_serialize,type_check,is_invalid,...}

if!WireLib.DT[string.upper(name)]then
 WireLib.DT[string.upper(name)]={
Zero=istable(def)&&function()

return table.Copy(def)
end||function()

return def
 end,

Validator=is_invalid&&function(v)
return!is_invalid(v)
end||function()
return true
 end
}
end
end

function wire_expression2_CallHook(hookname,...)
if!wire_expression_callbacks||!wire_expression_callbacks[hookname]then return end
 local ret_array={}
local errors={}
local ok,ret
 for i,callback in ipairs(wire_expression_callbacks[hookname])do
 ok,ret=pcall(callback,...)
if!ok then
 if ret=="cancelhook"then break end
 table.insert(errors,"\n".. ret)
ret_array=nil
 else
 if ret_array then table.insert(ret_array,ret||false)end
 end
 end
 if!ret_array then error("Error(s) occured while executing '".. hookname .. "' hook:".. table.concat(errors),0)end
 return ret_array
end

function E2Lib.registerCallback(event,callback)
assert(isfunction(callback),"registerCallback must be given a proper callback function!")

if!wire_expression_callbacks[event]then wire_expression_callbacks[event]={}end
 local currExt=E2Lib.currentextension
 table.insert(wire_expression_callbacks[event],function(a,b,c,d,e,f)E2Lib.currentextension=currExt return callback(a,b,c,d,e,f)end)
end

registerCallback=E2Lib.registerCallback

local tempcost

function __e2setcost(cost)
tempcost=cost
end

function __e2getcost()
return tempcost
end

local EnforcedTypings={
["is"]="n"
}








function registerOperator(name,pars,rets,func,cost,argnames,attributes)
if attributes&&attributes.legacy==nil then

 attributes.legacy=true
 elseif!attributes then
 attributes={legacy=true}
end

 local enforced=EnforcedTypings[name]
if enforced&&rets~=enforced then
 error("Registering invalid operator '".. name .. "' (must return type ".. enforced .. ")")
end

 local signature="op:".. name .. "(".. pars .. ")"

wire_expression2_funcs[signature]={signature,rets,func,cost||tempcost,argnames=argnames,attributes=attributes}
end

function registerFunction(name,pars,rets,func,cost,argnames,attributes)
if attributes&&attributes.legacy==nil then

 attributes.legacy=true
 elseif!attributes then
 attributes={legacy=true}
end

 local signature=name .. "(".. pars .. ")"

wire_expression2_funcs[signature]={signature,rets,func,(cost||tempcost||15)+(attributes.legacy&&10||0),argnames=argnames,extension=E2Lib.currentextension,attributes=attributes}

wire_expression2_funclist[name]=true
end



local TypeMap={
["number"]="n",["string"]="s",
["Vector"]="v",["Angle"]="a",
["table"]="r",["Entity"]="e"
}

local ValidArrayTypes={
["number"]=true,["string"]=true,
["Vector"]=true,["Angle"]=true
}



function E2Lib.registerConstant(name,value,description)
if name:sub(1,1)~="_"then name="_".. name end

 local ty=type(value)
local e2ty=TypeMap[ty]

if e2ty then
 if ty=="table"then
 local i=1
 for _,val in pairs(value)do
 assert(value[i]~=nil,"Invalid array passed to registerConstant (must be sequential)")
assert(ValidArrayTypes[type(val)],"Invalid array passed to registerConstant (must only contain numbers, strings, vector, entities or angles)")
i=i+1
 end
 end

 wire_expression2_constants[name]={
value=value,
type=e2ty,
description=description,
extension=E2Lib.currentextension
}
else
 local db=debug.getinfo(2,"l")
WireLib.Notify(nil,
string.format("[%s]:%d: Invalid value passed to registerConstant for \"%s\". Only numbers, strings, vectors, angles, entities and arrays can be constant values.\n",E2Lib.currentextension,db.currentline,name),
3)
end
end








function E2Lib.registerEvent(name,args,constructor,destructor,description)





local printed=false

 if args then
 for k,v in ipairs(args)do
 if type(v)=="string"then
 if!printed then
 ErrorNoHaltWithStack("Using E2Lib.registerEvent with string arguments is deprecated (event: ".. name .. ").")
printed=true
 end

 args[k]={
placeholder=v:upper().. k,
type=v
}
else
 args[k]={
placeholder=assert(v[1],"Expected name for event argument #".. k),
type=assert(v[2],"Expected type for event argument #".. k)
}
end
 end
 end

 E2Lib.Env.Events[name]={
name=name,
args=args||{},
extension=E2Lib.currentextension,
description=description,

constructor=constructor,
destructor=destructor,

listening={}
}
end



function E2Lib.triggerEvent(name,args)
if!E2Lib.Env.Events[name]then
 error("E2Lib.triggerEvent on nonexisting event: '".. name .. "'",2)
end

 local event_listeners=E2Lib.Env.Events[name].listening

 for i=#event_listeners,1,-1 do
 local ent=event_listeners[i]

if ent.ExecuteEvent then
 ent:ExecuteEvent(name,args)
else
 table.remove(event_listeners,i)
end
 end
end




function E2Lib.triggerEventOmit(name,args,ignore)
if!E2Lib.Env.Events[name]then
 error("E2Lib.triggerEventOmit on nonexisting event: '".. name .. "'",2)
end

 local event_listeners=E2Lib.Env.Events[name].listening

 for i=#event_listeners,1,-1 do
 local ent=event_listeners[i]

if!ignore[ent]then
 if ent.ExecuteEvent then
 ent:ExecuteEvent(name,args)
else
 table.remove(event_listeners,i)
end
 end
 end
end





do
 local function loadFiles(extra,list)
for _,filename in pairs(list)do

 do include("entities/gmod_wire_expression2/core/".. extra .. filename)end
 end
 end

 loadFiles("custom/",file.Find("entities/gmod_wire_expression2/core/custom/cl_*.lua","LUA"))
loadFiles("",file.Find("entities/gmod_wire_expression2/core/cl_*.lua","LUA"))
end








































































 do

 e2_function_data_received=nil


 wire_expression2_reset_extensions()

local function insertData(signature,ret,cost,argnames,extension,attributes)
local fname=signature:match("^([^(:]+)%(")
if fname then
 wire_expression2_funclist[fname]=true
 wire_expression2_funclist_lowercase[fname:lower()]=fname
 end
 if table.IsEmpty(argnames)then argnames=nil end
 wire_expression2_funcs[signature]={signature,ret,false,cost,argnames=argnames,extension=extension,attributes=attributes}
end

 local function doneInsertingData()
e2_function_data_received=true

 if wire_expression2_editor then
 wire_expression2_editor:Validate(false)


for i=1,wire_expression2_editor:GetNumTabs()do
 wire_expression2_editor:GetEditor(i).PaintRows={}
end
 end
 end


 local function insertMiscData(types,constants,events)
wire_expression2_reset_extensions()


for typename,typeid in pairs(types)do
 wire_expression_types[typename]={typeid}
wire_expression_types2[typeid]={typename}
end


 wire_expression2_constants=constants
 E2Lib.Env.Events=events
 end

 net.Receive("e2_functiondata",function()
net.ReadStream(nil,function(data)
local deserialized=WireLib.von.deserialize(data)
if!deserialized then
 error("Failed to deserialize E2 function data from server!\n")
end

 wire_expression2_reset_extensions()

insertMiscData(deserialized.miscdata[1],deserialized.miscdata[2],deserialized.miscdata[3])

for signature,tab in pairs(deserialized.functiondata)do
 insertData(signature,tab[1],tab[2]||0,tab[3]||{},tab[4]||"unknown",tab[5]||{})
end

 doneInsertingData()
end)
end)
end
