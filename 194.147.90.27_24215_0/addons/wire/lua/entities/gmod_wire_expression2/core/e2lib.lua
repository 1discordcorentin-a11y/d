-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_expression2/core/e2lib.lua
AddCSLuaFile()
































E2Lib=table.Merge(E2Lib||{},{
Env={

Events={}
}
})

local type=type
local function checkargtype(argn,value,argtype)
if type(value)~=argtype then error(string.format("bad argument #%d to 'E2Lib.%s' (%s expected, got %s)",argn,debug.getinfo(2,"n").name,argtype,type(value)),2)end
end





local e2TypeNameToLuaTypeIDTable={
["none"]=TYPE_NONE,
["void"]=TYPE_NONE,
[""]=TYPE_NONE,
["number"]=TYPE_NUMBER,
["n"]=TYPE_NUMBER,
["string"]=TYPE_STRING,
["s"]=TYPE_STRING,
["entity"]=TYPE_ENTITY,
["e"]=TYPE_ENTITY,
["vector"]=TYPE_VECTOR,
["v"]=TYPE_VECTOR,
["angle"]=TYPE_ANGLE,
["a"]=TYPE_ANGLE,
["effect"]=TYPE_EFFECTDATA,
["xef"]=TYPE_EFFECTDATA,
}


local function e2TypeNameToLuaTypeID(TypeName)
return e2TypeNameToLuaTypeIDTable[string.lower(TypeName)]||TYPE_TABLE
end



local castE2ValueToLuaValueTable={}

function E2Lib.castE2ValueToLuaValue(targetTypeID,e2Value)
if castE2ValueToLuaValueTable[targetTypeID]then
 return castE2ValueToLuaValueTable[targetTypeID](e2Value)
end

 return nil
end


castE2ValueToLuaValueTable={
[TYPE_BOOL]=function(e2Value)
if TypeID(e2Value)==TYPE_NUMBER then
 return e2Value>0
 end

 return nil
 end,
[TYPE_NUMBER]=function(e2Value)
local e2TypeID=TypeID(e2Value)
if e2TypeID==TYPE_NUMBER then return e2Value end
 if e2TypeID==TYPE_STRING then return tonumber(e2Value)end

 return nil
 end,
[TYPE_STRING]=function(e2Value)
local e2TypeID=TypeID(e2Value)
if e2TypeID==TYPE_STRING then return e2Value end
 if e2TypeID==TYPE_NUMBER then return tostring(e2Value)end

 return nil
 end,
[TYPE_TABLE]=function(e2Value)
local e2TypeID=TypeID(e2Value)
if e2TypeID==TYPE_TABLE then
 if e2Value.ntypes||e2Value.stypes then
 local res={}


for i,value in pairs(e2Value["n"])do
 res[i]=E2Lib.castE2ValueToLuaValue(e2TypeNameToLuaTypeID(e2Value["ntypes"][i]),value)
end


 for key,value in pairs(e2Value["s"])do
 res[key]=E2Lib.castE2ValueToLuaValue(e2TypeNameToLuaTypeID(e2Value["stypes"][key]),value)
end

 return res
 end

 return e2Value
 end

 if e2TypeID==TYPE_ANGLE||e2TypeID==TYPE_COLOR||e2TypeID==TYPE_VECTOR||e2TypeID==TYPE_MATRIX then return e2Value:ToTable()end

 return nil
 end,
[TYPE_ENTITY]=function(e2Value)
if TypeID(e2Value)==TYPE_ENTITY then return e2Value end

 return nil
 end,
[TYPE_VECTOR]=function(e2Value)
local e2TypeID=TypeID(e2Value)
if e2TypeID==TYPE_VECTOR then return e2Value end
 if e2TypeID==TYPE_TABLE&&isnumber(e2Value[1])&&isnumber(e2Value[2])&&isnumber(e2Value[3])then return Vector(e2Value[1],e2Value[2],e2Value[3])end

 return nil
 end,
[TYPE_ANGLE]=function(e2Value)
local e2TypeID=TypeID(e2Value)
if e2TypeID==TYPE_ANGLE then return e2Value
 elseif e2TypeID==TYPE_TABLE&&isnumber(e2Value[1])&&isnumber(e2Value[2])&&isnumber(e2Value[3])then return Angle(e2Value[1],e2Value[2],e2Value[3])end

 return nil
 end,
[TYPE_DAMAGEINFO]=function(e2Value)
if TypeID(e2Value)==TYPE_DAMAGEINFO then return e2Value end
 end,
[TYPE_EFFECTDATA]=function(e2Value)
if TypeID(e2Value)==TYPE_EFFECTDATA then return e2Value end
 end,
[TYPE_MATERIAL]=function(e2Value)
local e2TypeID=TypeID(e2Value)
if e2TypeID==TYPE_STRING then return Material(e2Value)end
 if e2TypeID==TYPE_TABLE then
 if#e2Value~=2 then return nil end

 if TypeID(e2Value[1])~=TYPE_STRING then return nil end
 if TypeID(e2Value[2])~=TYPE_STRING then return nil end

 return Material(e2Value[1],e2Value[2])
end

 return nil
 end,
[TYPE_MATRIX]=function(e2Value)
if TypeID(e2Value)~=TYPE_TABLE then return nil end

 if#e2Value==16 then
 for i=1,16 do
 if!isnumber(e2Value[i])then return nil end
 end

 return Matrix({e2Value[1],e2Value[2],e2Value[3],e2Value[4]},{e2Value[5],e2Value[6],e2Value[7],e2Value[8]},{e2Value[9],e2Value[10],e2Value[11],e2Value[12]},{e2Value[13],e2Value[14],e2Value[15],e2Value[16]})
end

 return nil
 end,
[TYPE_COLOR]=function(e2Value)
local e2TypeID=TypeID(e2Value)
if e2TypeID==TYPE_VECTOR then
 return Color(e2Value[1],e2Value[2],e2Value[3])
elseif e2TypeID==TYPE_TABLE then
 if isnumber(e2Value[1])&&isnumber(e2Value[2])&&isnumber(e2Value[3])&&isnumber(e2Value[4])then
 return Color(e2Value[1],e2Value[2],e2Value[3],e2Value[4])
elseif e2Value.r&&e2Value.g&&e2Value.b then
 if e2Value.a then return Color(e2Value.r,e2Value.g,e2Value.b,e2Value.a)end
 return Color(e2Value.r,e2Value.g,e2Value.b)
end
 end

 return nil
 end,
}

local IsValid=IsValid


E2Lib.isnan=WireLib.isnan
E2Lib.clampPos=WireLib.clampPos
E2Lib.setPos=WireLib.setPos
E2Lib.setAng=WireLib.setAng

function E2Lib.setMaterial(ent,material)
material=WireLib.IsValidMaterial(material)
ent:SetMaterial(material)
duplicator.StoreEntityModifier(ent,"material",{MaterialOverride=material})
end

function E2Lib.setSubMaterial(ent,index,material)
index=math.Clamp(index,0,255)
material=WireLib.IsValidMaterial(material)
ent:SetSubMaterial(index,material)
duplicator.StoreEntityModifier(ent,"submaterial",{["SubMaterialOverride_"..index]=material})
end





local Function={}
Function.__index=Function

function Function:__tostring()
return "function(".. self.arg_sig .. ")"..((self.ret&&(": ".. self.ret))||"")
end

function Function.new(args,ret,fn)
return setmetatable({arg_sig=args,ret=ret,fn=fn},Function)
end

E2Lib.Lambda=Function



function Function:UnsafeCall(args)
return self.fn(args)
end

function Function:Call(args,types)
if self.arg_sig==types then
 return self.fn(args)
else
 error("Incorrect arguments passed to lambda")
end
end


function Function:UnsafeExtCall(args,ctx)
local success,ret=pcall(self.fn,args)
if success then
 return ret
 else
 local _,msg,trace=E2Lib.unpackException(ret)
ctx.entity:Error("Expression 2 (".. ctx.entity.name .. "): Runtime Lambda error '".. msg .. "' at line ".. trace.start_line .. ", char ".. trace.start_col,"error in script")
end
end

function Function:ExtCall(args,types,ctx)
if self.arg_sig==types then
 local success,ret=pcall(self.fn,args)
if success then
 return ret
 else
 local _,msg,trace=E2Lib.unpackException(ret)
ctx.entity:Error("Expression 2 (".. ctx.entity.name .. "): Runtime Lambda error '".. msg .. "' at line ".. trace.start_line .. ", char ".. trace.start_col,"error in script")
end
 else
 ctx.entity:Error("Expression 2 (".. ctx.entity.name .. "): Internal Lambda error, incorrect arguments passed.")
end
end


function Function:Args()
return self.arg_sig
end

function Function:Ret()
return self.ret
end





function Function:Unwrap(arg_sig,ctx)
if self.arg_sig==arg_sig then
 return self.fn
 else
 ctx:forceThrow("Incorrect function signature passed, expected (".. arg_sig .. ") got (".. self.arg_sig .. ")")
end
end

local newE2Table=WireLib.E2Table.New




local function newE2Table_compat()
return newE2Table()
end

E2Lib.newE2Table=newE2Table_compat




local istable=istable
local table_Copy=table.Copy
function E2Lib.fixDefault(var)
local t=type(var)
return t=="table"&&table_Copy(var)
||t=="Vector"&&Vector(var)
||t=="Angle"&&Angle(var)
||var
end






local util_CRC=util.CRC
local tonumber=tonumber
function E2Lib.getHash(self,data)














if self then self.prf=self.prf+#data/ 10 end
 return tonumber(util_CRC(data))||-1
end



function E2Lib.typeName(typeid)
if typeid==""then return "void"end
 if typeid=="n"then return "number"end

 local tp=wire_expression_types2[typeid]
if!tp then error("Type ID '".. typeid .. "' not found",2)end

 local typename=tp[1]:lower()
return typename||"unknown"
end

function E2Lib.splitType(args)
local ret={}
local thistype
 local i=1
 while i<=#args do
 local letter=args:sub(i,i)
if letter==":"then
 if#ret~=1 then error("Misplaced ':' in args",2)end
 thistype=ret[1]
ret={}
elseif letter=="."then
 local slice=args:sub(i)
if slice~="..."&&slice~="..r"&&slice~="..t"then error("Misplaced '.' in args",2)end
 table.insert(ret,slice)
i=i+2
 elseif letter=="="then
 if#ret~=1 then error("Misplaced '=' in args",2)end
 ret={}
else
 local typeid=letter
 if letter=="x"then
 typeid=args:sub(i,i+2)
i=i+2
 end
 table.insert(ret,E2Lib.typeName(typeid))
end
 i=i+1
 end

 return thistype,ret
end


function E2Lib.generate_signature(signature,rets,argnames)
local funcname,args=string.match(signature,"([^(]+)%(([^)]*)%)")
if!funcname then error("malformed signature")end

 local thistype,args=E2Lib.splitType(args)

if argnames then
 for i=1,#args do
 if argnames[i]then args[i]=args[i].. " ".. argnames[i]end
 end
 end
 local new_signature=string.format("%s(%s)",funcname,table.concat(args,","))
if thistype then new_signature=thistype .. ":".. new_signature end

 return(!rets||rets=="")&&new_signature||(E2Lib.typeName(rets).. "=".. new_signature)
end




function E2Lib.replace_function(funcname,func)
checkargtype(1,funcname,"string")
checkargtype(2,func,"function")

local oldfunc=E2Lib[funcname]
if!isfunction(oldfunc)then error("No E2Lib function by the name ".. funcname .. " found.",2)end
 E2Lib[funcname]=func
 wire_expression2_CallHook("e2lib_replace_function",funcname,func,oldfunc)
end

function E2Lib.validPhysics(entity)
if IsValid(entity)then
 if entity:IsWorld()then return false end
 if entity:GetMoveType()~=MOVETYPE_VPHYSICS then return false end
 return entity:GetPhysicsObject():IsValid()
end
 return false
end


local getOwnerEnabled=CreateConVar("wire_expression2_getowner","1",FCVAR_ARCHIVE,"Whether or not to use :GetOwner() get the owner of an entity."):GetBool()
cvars.AddChangeCallback("wire_expression2_getowner",function(_,_,new)getOwnerEnabled=tobool(new)end)

function E2Lib.getOwner(self,entity)
if entity==nil then return end
 if entity==self.entity||entity==self.player then return self.player end
 if entity.GetPlayer then
 local ply=entity:GetPlayer()
if IsValid(ply)then return ply end
 end

 local OnDieFunctions=entity.OnDieFunctions
 if OnDieFunctions then
 if OnDieFunctions.GetCountUpdate then
 if OnDieFunctions.GetCountUpdate.Args then
 if OnDieFunctions.GetCountUpdate.Args[1]then return OnDieFunctions.GetCountUpdate.Args[1]end
 end
 end
 if OnDieFunctions.undo1 then
 if OnDieFunctions.undo1.Args then
 if OnDieFunctions.undo1.Args[2]then return OnDieFunctions.undo1.Args[2]end
 end
 end
 end

 if getOwnerEnabled&&entity.GetOwner then
 local ply=entity:GetOwner()
if IsValid(ply)then return ply end
 end

 return nil
end


function E2Lib.isFriend(owner,player)
return owner==player
end

if game.SinglePlayer()then
 function E2Lib.isOwner(self,entity)
return true
 end
else
 function E2Lib.isOwner(self,entity)
local owner=E2Lib.getOwner(self,entity)
if!IsValid(owner)then return false end

 return E2Lib.isFriend(owner,self.player)
end
end

local isOwner=E2Lib.isOwner


function E2Lib.canModifyPlayer(self,ply)
if ply==self.player then return true end

 if!IsValid(ply)then return false end
 if!ply:IsPlayer()then return false end

 local vehicle=ply:GetVehicle()
if!IsValid(vehicle)then return false end
 return isOwner(self,vehicle)
end



function E2Lib.filterList(list,criterion)
local index=1


 while index<=#list do
 if!criterion(list[index])then

 list[index]=list[#list]
table.remove(list)
else

 index=index+1
 end
 end


 return list
end







function E2Lib.errorHandler(message)
if getmetatable(message)==E2Lib.Debug.Error then
 return message
 end

 print("Internal error - please report to https://github.com/wiremod/wire/issues")
print(message)
debug.Trace()

return E2Lib.Debug.Error.new("Internal error, see console for more details")
end

E2Lib.optable_inv={
add="+",
sub="-",
mul="*",
div="/",
mod="%",
exp="^",
ass="=",
aadd="+=",
asub="-=",
amul="*=",
adiv="/=",
inc="++",
dec="--",
eq="==",
neq="!=",
lth="<",
geq=">=",
leq="<=",
gth=">",
band="&&",
bor="||",
bxor="^^",
bshr=">>",
bshl="<<",
["not"]="!",
["and"]="&",
["or"]="|",
qsm="?",
col=":",
def="?:",
dlt="$",
trg="~",
imp="->",
spread="..."
}

E2Lib.optable={}
for token,op in pairs(E2Lib.optable_inv)do
 local current=E2Lib.optable
 for i=1,#op do
 local c=op:sub(i,i)
local nxt=current[c]
if!nxt then
 nxt={}
current[c]=nxt
 end

 if i==#op then
 nxt[1]=token
 else
 if!nxt[2]then
 nxt[2]={}
end

 current=nxt[2]
end
 end
end

function E2Lib.printops()
local op_order={["+"]=1,["-"]=2,["*"]=3,["/"]=4,["%"]=5,["^"]=6,["="]=7,["!"]=8,[">"]=9,["<"]=10,["&"]=11,["|"]=12,["?"]=13,[":"]=14,["$"]=15,["~"]=16}
print("E2Lib.optable = {")
for k,v in pairs_sortkeys(E2Lib.optable,function(a,b)return(op_order[a]||math.huge)<(op_order[b]||math.huge)end)do
 local tblstring=table.ToString(v)
tblstring=tblstring:gsub(",}","}")
tblstring=tblstring:gsub("{(.)="," {[\"%1\"] = ")
tblstring=tblstring:gsub(",(.)=",", [\"%1\"] = ")
print(string.format("\t[%q] = %s,",k,tblstring))
end
 print("}")
end


local Keyword={

If=1,

Elseif=2,

Else=3,

Local=4,

Let=5,

Const=6,

While=7,

For=8,

Break=9,

Continue=10,

Switch=11,

Case=12,

Default=13,

Foreach=14,

Function=15,

Return=16,

["#Include"]=17,

Try=18,

Catch=19,

Do=20,

Event=21
}

E2Lib.Keyword=Keyword


E2Lib.KeywordLookup={}

for kw,v in pairs(Keyword)do
 E2Lib.KeywordLookup[kw:lower()]=v
end

local KeywordNames={}
for name,val in pairs(Keyword)do
 KeywordNames[val]=name
end
E2Lib.KeywordNames=KeywordNames


local Grammar={

LCurly=1,

RCurly=2,

LParen=3,

RParen=4,

LSquare=5,

RSquare=6,

Comma=7
}

E2Lib.Grammar=Grammar
E2Lib.GrammarLookup={
['{']=Grammar.LCurly,
['}']=Grammar.RCurly,
['(']=Grammar.LParen,
[')']=Grammar.RParen,
['[']=Grammar.LSquare,
[']']=Grammar.RSquare,
[',']=Grammar.Comma
}

local GrammarNames={}
for name,val in pairs(Grammar)do
 GrammarNames[val]=name
end
E2Lib.GrammarNames=GrammarNames


local Operator={

Add=1,

Sub=2,

Mul=3,

Div=4,

Mod=5,

Exp=6,

Ass=7,

Aadd=8,

Asub=9,

Amul=10,

Adiv=11,

Inc=12,

Dec=13,

Eq=14,

Neq=15,

Lth=16,

Geq=17,

Leq=18,

Gth=19,

Band=20,

Bor=21,

Bxor=22,

Bshr=23,

Bshl=24,

Not=25,

And=26,

Or=27,

Qsm=28,

Col=29,

Def=30,

Dlt=31,

Trg=32,

Imp=33,

Spread=34
}

E2Lib.Operator=Operator


local OperatorNames={}
for name,val in pairs(Operator)do
 OperatorNames[val]=name
end
E2Lib.OperatorNames=OperatorNames

local OperatorLookup={
["+"]=Operator.Add,["-"]=Operator.Sub,["*"]=Operator.Mul,["/"]=Operator.Div,
["%"]=Operator.Mod,["^"]=Operator.Exp,["="]=Operator.Ass,["+="]=Operator.Aadd,
["-="]=Operator.Asub,["*="]=Operator.Amul,["/="]=Operator.Adiv,["++"]=Operator.Inc,
["--"]=Operator.Dec,["=="]=Operator.Eq,["!="]=Operator.Neq,["<"]=Operator.Lth,
[">="]=Operator.Geq,["<="]=Operator.Leq,[">"]=Operator.Gth,["&&"]=Operator.Band,
["||"]=Operator.Bor,["^^"]=Operator.Bxor,[">>"]=Operator.Bshr,["<<"]=Operator.Bshl,
["!"]=Operator.Not,["&"]=Operator.And,["|"]=Operator.Or,["?"]=Operator.Qsm,
[":"]=Operator.Col,["?:"]=Operator.Def,["$"]=Operator.Dlt,["~"]=Operator.Trg,
["->"]=Operator.Imp,["..."]=Operator.Spread
}

E2Lib.OperatorLookup=OperatorLookup

local OperatorChars={}
for op in pairs(OperatorLookup)do
 for i=1,#op do
 local c=op:sub(i,i)
OperatorChars[c]=true
 end
end

E2Lib.OperatorChars=OperatorChars

E2Lib.blocked_array_types={
["t"]=true,
["r"]=true,
["xgt"]=true
}


E2Lib.IOTableTypes={
ARRAY=true,["r"]=true,
TABLE=true,["t"]=true,
VECTOR=true,["v"]=true,
VECTOR2=true,["xv2"]=true,
VECTOR4=true,["xv4"]=true,
ANGLE=true,["a"]=true,
QUATERNION=true,["q"]=true
}




function E2Lib.limitString(text,length)
checkargtype(1,text,"string")
checkargtype(2,length,"number")

if#text<=length then
 return text
 else
 return string.sub(text,1,length).. "..."
end
end



do


 local extensions,printExtensions,conCommandSetExtensionStatus

 function E2Lib.GetExtensions()
return extensions.list
 end

 function E2Lib.GetExtensionStatus(name)
name=WireLib.Trim(name):lower()
return extensions.status[name]
end

 function E2Lib.GetExtensionDocumentation(name)
return extensions.documentation[name]||{}
end


























































































































































 do

 extensions={status={},list={}}

function printExtensions()
net.Start("wire_expression2_client_request_print_extensions")
net.SendToServer()
end

 function conCommandSetExtensionStatus(_,cmd,args)
net.Start("wire_expression2_client_request_set_extension_status")
net.WriteString(cmd)
net.WriteTable(args)
net.SendToServer()
end

 net.Receive("wire_expression2_server_send_extensions_list",function()
extensions=net.ReadTable()
end)

end



 local function makeAutoCompleteList(cmd,args)
args=WireLib.Trim(args):lower()
local status,list,tbl,j=tobool(cmd:find("enable")),extensions.list,{},1
 for i=1,#list do
 local name=list[ i]
if extensions.status[ name]~=status&&name:find(args)then
 tbl[ j]=cmd .. " ".. name
 j=j+1
 end
 end
 return tbl
 end

 concommand.Add("wire_expression2_extension_enable",conCommandSetExtensionStatus,makeAutoCompleteList)
concommand.Add("wire_expression2_extension_disable",conCommandSetExtensionStatus,makeAutoCompleteList)
concommand.Add("wire_expression2_extensions",function(ply)printExtensions(ply)end)

end



do









 do

 local function wire_expression2_reload()
net.Start("wire_expression2_client_request_reload")
net.SendToServer()
end

 concommand.Add("wire_expression2_reload",wire_expression2_reload)

end

end




local makeglobal={
["validPhysics"]=true,
["getOwner"]=true,
["isOwner"]=true,
}


for funcname,_ in pairs(makeglobal)do
 _G[funcname]=E2Lib[funcname]
end

local function e2libDelayedSetup()

registerCallback("e2lib_replace_function",function(funcname,func,oldfunc)
if makeglobal[funcname]then
 _G[funcname]=func
 end
 if funcname=="IsValid"then IsValid=func
 elseif funcname=="isOwner"then isOwner=func
 end
 end)



































end

hook.Add("Expression2Reloaded","wire_expression2_e2lib",e2libDelayedSetup)
hook.Add("InitPostEntity","wire_expression2_e2lib",e2libDelayedSetup)



local file_extensions={
["txt"]=true,
["dat"]=true,
["json"]=true,
["xml"]=true,
["csv"]=true,
["dem"]=true,
["vcd"]=true,
["gma"]=true,
["mdl"]=true,
["phy"]=true,
["vvd"]=true,
["vtx"]=true,
["ani"]=true,
["vtf"]=true,
["vmt"]=true,
["png"]=true,
["jpg"]=true,
["jpeg"]=true,
["mp3"]=true,
["wav"]=true,
["ogg"]=true
}


function E2Lib.isValidFileWritePath(path)
local ext=string.GetExtensionFromFilename(path)
if ext then return file_extensions[string.lower(ext)]end
end








function E2Lib.raiseException(message,level,trace,can_catch)
error(E2Lib.Debug.Error.new(
message,
trace,
{catchable=(can_catch==nil)&&true||can_catch}
),level)
end






function E2Lib.unpackException(struct)
if type(struct)=="string"then
 return false,struct,{start_line=-1,start_col=-1}
end
 return struct.userdata&&struct.userdata.catchable||false,struct.message,struct.trace
end




































local RuntimeContext={}
RuntimeContext.__index=RuntimeContext

function RuntimeContext:__tostring()
return "RuntimeContext"
end

E2Lib.RuntimeContext=RuntimeContext


local RuntimeContextBuilder={}
RuntimeContextBuilder.__index=RuntimeContextBuilder


function RuntimeContext.builder()
local global={vclk={},lookup={},parent=nil}
return setmetatable({
GlobalScope=global,
Scopes={[0]=global},
ScopeID=0,
Scope=global,

prf=0,prfcount=0,prfbench=0,
time=0,timebench=0,stackdepth=0,

entity=game.GetWorld(),player=game.GetWorld(),uid="World",

trace=nil,
__break__=false,__continue__=false,__return__=false,

funcs={},funcs_ret={},includes={},data={}
},RuntimeContextBuilder)
end


function RuntimeContextBuilder:withOwner(ply)
self.player=assert(ply)
self.uid=(ply:IsValid()&&ply.UniqueID&&ply:UniqueID())||"World"
return self
end


function RuntimeContextBuilder:withChip(chip)
self.entity=assert(chip)
return self
end




function RuntimeContextBuilder:withPrf(prf,prfcount,prfbench)
self.prf,self.prfcount,self.prfbench=assert(prf),assert(prfcount),assert(prfbench)
return self
end



function RuntimeContextBuilder:withTime(time,timebench)
self.time,self.timebench=assert(time),assert(timebench)
return self
end



function RuntimeContextBuilder:withUserFunctions(functions,rets)
self.funcs=assert(functions)
self.funcs_ret=rets||self.funcs_ret
 return self
end


function RuntimeContextBuilder:withIncludes(includes)
self.includes=assert(includes)
return self
end


function RuntimeContextBuilder:withStrict(strict)
self.strict=strict==true
 return self
end


function RuntimeContextBuilder:withInputs(inputs)
for k,v in pairs(inputs)do
 self.GlobalScope[k]=E2Lib.fixDefault(wire_expression_types2[v][2])
end
 return self
end


function RuntimeContextBuilder:withOutputs(outputs)
for k,v in pairs(outputs)do
 self.GlobalScope[k]=E2Lib.fixDefault(wire_expression_types2[v][2])
self.GlobalScope.vclk[k]=true
 end
 return self
end


function RuntimeContextBuilder:withPersists(persists)
for k,v in pairs(persists)do
 self.GlobalScope[k]=E2Lib.fixDefault(wire_expression_types2[v][2])
end
 return self
end




function RuntimeContextBuilder:withDeltaVars(vars)
for k,_ in pairs(vars)do
 self.GlobalScope["$".. k]=self.GlobalScope[k]
end
 return self
end


function RuntimeContextBuilder:build()
if!self.strict then
 function self:throw(_msg,variable)
return variable
 end
 end

 return setmetatable(self,RuntimeContext)
end

local DEF_USERDATA={catchable=true}







function RuntimeContext:throw(message,_default)
local err=E2Lib.Debug.Error.new(message,self.trace,DEF_USERDATA)
error(err,2)
end


RuntimeContext.forceThrow=RuntimeContext.throw

function RuntimeContext:PushScope()
local scope={vclk={}}
self.Scope,self.ScopeID=scope,self.ScopeID+1
 self.Scopes[self.ScopeID]=scope
end

function RuntimeContext:PopScope()
self.Scopes[self.ScopeID]=nil
 self.ScopeID=self.ScopeID - 1
 self.Scope=self.Scopes[self.ScopeID]
end







function E2Lib.compileScript(code,owner)
local status,directives,code=E2Lib.PreProcessor.Execute(code)
if!status then return false,directives end

 local status,tokens=E2Lib.Tokenizer.Execute(code)
if!status then return false,tokens end

 local status,tree,dvars=E2Lib.Parser.Execute(tokens)
if!status then return false,tree end

 local status,script=E2Lib.Compiler.Execute(tree,directives,dvars,{})
if!status then return false,script end

 local ctx=RuntimeContext.builder()
:withOwner(owner||game.GetWorld())
:withStrict(directives.strict)
:withInputs(directives.inputs[3])
:withOutputs(directives.outputs[3])
:withPersists(directives.persist[3])
:withDeltaVars(dvars)
:build()

return true,function(ctx2)
ctx=ctx2||ctx

 do



 ctx.entity.context=ctx
 ctx.entity.outports,ctx.entity.inports={{},{},{}},{{},{},{}}
ctx.entity.GlobalScope,ctx.entity._vars=ctx.GlobalScope,ctx.GlobalScope
 end

 local success,why=pcall(wire_expression2_CallHook,"construct",ctx)
if success then
 success,why=pcall(script,ctx)
end


 pcall(wire_expression2_CallHook,"destruct",ctx)

do

 ctx.entity.context=nil
 ctx.entity.outports,ctx.entity.inports=nil,nil
 ctx.entity.GlobalScope,ctx.entity._vars=nil,nil
 end

 if success then
 return true
 else
 local _,why,trace=E2Lib.unpackException(why)

if why=="exit"then
 return true
 elseif why=="perf"then
 return false,"tick quota exceeded (at line ".. trace.start_line .. ", char ".. trace.start_col .. ")"
elseif trace then
 return false,"Runtime error: '".. why .. "' at line ".. trace.start_line .. ", col ".. trace.start_col
 else
 return false,why
 end
 end
 end
end
