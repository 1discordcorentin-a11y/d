-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_expression2/base/preprocessor.lua





AddCSLuaFile()

local Warning,Error,Trace=E2Lib.Debug.Warning,E2Lib.Debug.Error,E2Lib.Debug.Trace







local PreProcessor={}
PreProcessor.__index=PreProcessor

E2Lib.PreProcessor=PreProcessor



function PreProcessor.Execute(buffer,directives,ent)

local instance=setmetatable({},PreProcessor)


local directives,newcode=instance:Process(buffer,directives,ent)
local ok=#instance.errors==0
 return ok,ok&&directives||instance.errors,newcode,instance
end




function PreProcessor:Error(message,trace,quick_fix)
self.errors[#self.errors+1]=Error.new(
message,
trace||Trace.new(self.readline,1,self.readline,1),
nil,
quick_fix
)
end




function PreProcessor:Warning(message,trace,quick_fix)
self.warnings[#self.warnings+1]=Warning.new(
message,
trace||Trace.new(self.readline,1,self.readline,1),
quick_fix
)
end

local type_map={
v4="xv4",
v2="xv2",
m4="xm4",
m2="xm2",
rd="xrd",
wl="xwl",
number="n",
}

function PreProcessor:GetType(tp,trace)
tp=WireLib.Trim(tp):lower()
local up=tp:upper()

if tp=="normal"then
 self:Warning("Use of deprecated type [normal]",trace,{{at=trace,replace="number"}})
end

 return type_map[tp]||(wire_expression_types[up]&&wire_expression_types[up][1])||tp
end

function PreProcessor:HandlePPCommand(comment,col)
local command,args=comment:match("^([^ ]*) ?(.*)$")

local handler=self["PP_".. command]
if handler then
 return handler(self,args,Trace.new(self.readline,col,self.readline,col+1+#command))
end
end

function PreProcessor:FindComments(line)
local isinput=!self.blockcomment&&!self.multilinestring&&line:match("^@inputs")~=nil
 local isoutput=!self.blockcomment&&!self.multilinestring&&line:match("^@outputs")~=nil

 local ret,count={},0
 local len=#line
 local i=1

 while i<=len do
 local byte=string.byte(line,i)


if(isinput||isoutput)&&byte>=65&&byte<=90 then
 local start=i
 i=i+1

 while i<=len do
 local b=string.byte(line,i)

if(b>=65&&b<=90)||(b>=97&&b<=122)||(b>=48&&b<=57)||b==95 then
 i=i+1
 else
 break
 end
 end

 local varname=string.sub(line,start,i - 1)
count=count+1
 ret[count]={type=isinput&&"inputs"||"outputs",name=varname,pos=start,blockcomment={}}
elseif byte==92 then
 i=i+2
 elseif byte==34 then
 count=count+1
 ret[count]={type="string",pos=i}
i=i+1
 elseif byte==35 then
 local before=i>1&&string.byte(line,i - 1)

if before==93 then
 count=count+1
 ret[count]={type="end",pos=i - 1}
i=i+1
 else
 local after=i<len&&string.byte(line,i+1)

if after==91 then
 count=count+1
 ret[count]={type="start",pos=i}
i=i+2
 else
 count=count+1
 ret[count]={type="normal",pos=i}
i=i+1
 end
 end
 else
 i=i+1
 end
 end

 return ret,count
end

function PreProcessor:RemoveComments(line)

local comments,num=self:FindComments(line)

if num==0&&self.blockcomment then
 if self.description_cache then
 table.insert(self.description_cache.blockcomment,line)
end
 return ""
end

 if!self.blockcomment then
 self.description_cache=nil
 end

 local prev_disabled,ret,lastpos=self:Disabled(),"",1

 for i=1,num do
 local type=comments[i].type
 if type=="string"&&!self.blockcomment then
 self.multilinestring=!self.multilinestring
 elseif!self.multilinestring then
 if self.blockcomment then
 if type=="end"then
 local pos=comments[i].pos
 local comment_str=line:sub(lastpos,pos-1)
ret=ret ..(" "):rep(pos - lastpos+4)
lastpos=pos+2
 self.blockcomment=nil

 if self.description_cache then
 table.insert(self.description_cache.blockcomment,comment_str)
self.directives[self.description_cache.type][4][self.description_cache.name]=table.concat(self.description_cache.blockcomment,"\n")
self.description_cache=nil
 end
 end
 else
 if type=="inputs"||type=="outputs"then
 self.description_cache=comments[i]
else
 if type=="start"then
 local pos=comments[i].pos
 ret=ret .. line:sub(lastpos,pos - 1)
lastpos=pos+2
 self.blockcomment=true
 elseif type=="normal"then
 local pos=comments[i].pos
 if line:sub(pos+1,pos+7)=="include"then
 ret=ret .. line:sub(lastpos)
else
 ret=ret .. line:sub(lastpos,pos - 1)
self:HandlePPCommand(line:sub(pos+1),pos)
end

 if self.description_cache then
 self.directives[self.description_cache.type][4][self.description_cache.name]=line:sub(pos+1)
self.description_cache=nil
 end

 lastpos=-1
 break
 end
 end
 end
 end
 end

 if prev_disabled then
 return ""
elseif lastpos~=-1&&!self.blockcomment then
 return ret .. line:sub(lastpos,-1)
elseif lastpos~=-1&&self.blockcomment then
 if self.description_cache then
 table.insert(self.description_cache.blockcomment,line:sub(lastpos))
end
 return ret
 else
 return ret
 end
end


local function handleIO(name)
return function(self,value)
local ports=self.directives[name]
local retval,columns,lines=self:ParsePorts(value,#name+2)

for i,key in ipairs(retval[1])do
 local tr=Trace.new(lines[i],columns[i],lines[i],columns[i])

if ports[3][key]then
 if ports[3][key]~=retval[2][i]then
 self:Error("Directive (@".. name .. ") contains multiple definitions of the same variable with differing types",tr)
else
 self:Warning("Directive (@".. name .. ") contains multiple definitions of the same variable",tr)
end
 else
 local index=#ports[1]+1
 ports[1][index]=key
 ports[2][index]=retval[2][i]
ports[3][key]=retval[2][i]
ports[5][key]=tr
 end
 end
 end
end


local directive_handlers={
["name"]=function(self,value)
if!self.ignorestuff then
 if self.directives.name==nil then
 self.directives.name=value
 else
 self:Error("Directive (@name) must not be specified twice")
end
 end
 end,

["model"]=function(self,value,trace)
if!self.ignorestuff then
 if self.directives.model==nil then
 if!util.IsValidModel(value)then
 self:Warning("Directive (@model) has an invalid model: ".. value)
end

 self.directives.model=value
 else
 self:Error("Directive (@model) must not be specified twice")
end
 end
 end,

["inputs"]=handleIO("inputs"),
["outputs"]=handleIO("outputs"),
["persist"]=handleIO("persist"),

["trigger"]=function(self,value,trace)
local trimmed=WireLib.Trim(value)
if trimmed=="all"then
 if self.directives.trigger[1]~=nil then
 self:Error("Directive (@trigger) conflicts with previous directives",trace)
end
 self.directives.trigger[1]=true
 elseif trimmed=="none"then
 if self.directives.trigger[1]~=nil then
 self:Error("Directive (@trigger) conflicts with previous directives",trace)
end
 self.directives.trigger[1]=false
 elseif trimmed~=""then
 if self.directives.trigger[1]~=nil&&#self.directives.trigger[2]==0 then
 self:Error("Directive (@trigger) conflicts with previous directives",trace)
end

 self.directives.trigger[1]=false
 local retval,columns,lines=self:ParsePorts(value,9)

for i,key in ipairs(retval[1])do
 if self.directives.trigger[2][key]then
 self:Error("Directive (@trigger) contains multiple definitions of the same variable",Trace.new(lines[i],columns[i],lines[i],columns[i]))
else
 self.directives.trigger[2][key]=true
 end
 end
 end
 end,

["autoupdate"]=function(self,arg,trace)
if!self.directives.autoupdate then
 self.directives.autoupdate=true
 else
 if!self.ignorestuff then
 local quickfix
 do
 trace.end_line=trace.start_line+1
 trace.end_col=1
 quickfix={{at=trace,replace=""}}
end
 self:Error("Directive (@autoupdate) cannot be defined twice",trace,quickfix)
end
 return ""
end

 do
 if#WireLib.Trim(arg)>0 then
 trace.start_col=trace.end_col+1
 trace.end_line=trace.start_line+1
 trace.end_col=1
 self:Warning("Directive (@autoupdate) takes no arguments",trace,{{at=trace,replace="\n"}})
end
 return ""
end



 end,


["strict"]=function(self)
self.directives.strict=true
 end
}

function PreProcessor:HandleDirective(name,value,trace)
local handler=directive_handlers[name]
if handler then
 return handler(self,value,trace)
else
 self:Error("Unknown directive found (@".. E2Lib.limitString(name,10).. ")",trace)
end
end

function PreProcessor:ParseDirectives(line)
if self.multilinestring then return line end


 local directive,value=line:match("^@([^ ]*) ?(.*)$")


if!directive then

 if WireLib.Trim(line)~=""then
 self.incode=true
 end

 return line
 end

 if directive:lower()~=directive then
 local tr=Trace.new(self.readline,2,self.readline,2+#directive)
self:Error("Directive (@".. E2Lib.limitString(directive,10).. ") must be lowercase",tr,{{at=tr,replace=string.lower(directive)}})
end

 local tr=Trace.new(self.readline,1,self.readline,#directive+1)

if self.incode then
 self:Error("Directive (@".. E2Lib.limitString(directive,10).. ") must appear before code",tr)
end


 self:HandleDirective(directive,value,tr)


return ""
end









function PreProcessor:Process(buffer,directives,ent)

self.ent=ent
 self.ifdefStack={}
self.warnings,self.errors={},{}

if!directives then
 self.directives={
name=nil,
model=nil,
inputs={{},{},{},{},{}},
outputs={{},{},{},{},{}},
persist={{},{},{},nil,{}},
trigger={nil,{}},
}
else
 self.directives=directives
 self.ignorestuff=true
 end

 local lines

 if#buffer>5000000 then
 self:Error("Code is too big (5mb max)")
lines={}
else

 local timeout=SysTime()+0.5
 lines=string.Explode("\n",buffer)

for i,line in ipairs(lines)do
 self.readline=i

 line=WireLib.TrimRight(line)
line=self:RemoveComments(line)
line=self:ParseDirectives(line)
lines[i]=line

 if SysTime()>timeout then
 self:Error("Preprocessing took too long")
break
 end
 end
 end


 self:ConvertDescriptions(self.directives.inputs)
self:ConvertDescriptions(self.directives.outputs)

if self.directives.trigger[1]==nil then self.directives.trigger[1]=true end
 if!self.directives.name then self.directives.name=""end

 return self.directives,table.concat(lines,"\n")
end

function PreProcessor:ParsePorts(ports,startoffset)
local names,types,columns,lines={},{},{},{}


ports=ports:gsub("%[.-%]",function(s)
return string.Replace(s," ",",")
end)

for column,key in ports:gmatch("()(%S+)")do



 column=startoffset+column
 local tr=Trace.new(self.readline,column,self.readline,column+#key)




local _,i,namestring=key:find("^([A-Z][A-Za-z0-9_]*)")
if i then

 names[#names+1]=namestring
 else

 _,i,namestring=key:find("^%[([^]]+)%]")
if!i then

 self:Error("Variable name (".. E2Lib.limitString(key,10).. ") must start with an uppercase letter",tr,{{at=tr,replace=key:sub(1,1):upper().. key:sub(2)}})
goto cont
 else

 for column2,var in namestring:gmatch("()([^,]+)")do
 column2=column+column2
 local tr=Trace.new(self.readline,column2,self.readline,column2+#var)

var=WireLib.Trim(var)

if var~=""then

 if!var:match("^[A-Z]")then
 self:Error("Variable name (".. E2Lib.limitString(var,10).. ") must start with an uppercase letter",tr,{{at=tr,replace=var:sub(1,1):upper().. var:sub(2)}})
goto cont
 else
 local errcol=var:find("[^A-Za-z0-9_]")
if errcol then
 self:Error("Variable declaration (".. E2Lib.limitString(var,10).. ") contains invalid characters",Trace.new(self.readline,column2+errcol - 1,self.readline,column2+errcol - 1))
goto cont
 else

 names[#names+1]=var
 end
 end
 end
 end
 end
 end



 local vtype
 local character=key:sub(i+1,i+1)
if character==":"then

 vtype=key:sub(i+2)

local tr=Trace.new(self.readline,column+i+1,self.readline,column+i+1+#vtype)

if vtype~=vtype:lower()then
 self:Error("Variable type [".. E2Lib.limitString(vtype,10).. "] must be lowercase",tr,{{at=tr,replace=vtype:lower()}})
goto cont
 elseif vtype=="number"then
 vtype="normal"
elseif vtype=="normal"then
 self:Warning("Variable type [normal] is deprecated",tr,{{at=tr,replace="number"}})
end
 elseif character==""then

 vtype="normal"
else

 self:Error("Variable declaration (".. E2Lib.limitString(key,10).. ") contains invalid characters",tr)
goto cont
 end


 for i=#types+1,#names do
 local ty=wire_expression_types[vtype:upper()]
if ty then
 types[i]=ty[1]
columns[i]=column
 lines[i]=self.readline
 else
 self:Error("Unknown variable type [".. E2Lib.limitString(vtype,10).. "]",Trace.new(self.readline,column+i+1,self.readline,column+i+1+#vtype))
end
 end

::cont::
end

 return{names,types},columns,lines
end

function PreProcessor:ConvertDescriptions(portstbl)
local ports=portstbl[1]
local lookup=portstbl[4]

local new={}
for i=1,#ports do
 local port=ports[i]
if lookup[port]then
 new[i]=lookup[port]
end
 end

 portstbl[4]=new
end

function PreProcessor:Disabled()
return self.ifdefStack[#self.ifdefStack]==false
end

function PreProcessor:GetFunction(args,type,trace)
local thistype,colon,name,argtypes=args:match("([^:]-)(:?)([^:(]+)%(([^)]*)%)")

local col,line=trace.end_col+1,trace.end_line

 if thistype&&(thistype~="")==(colon~="")then
 local start=col
 col=col+#thistype

 thistype=self:GetType(thistype,Trace.new(line,start,line,col))
col=col+1
 else
 self:Error("Malformed ".. type .. " argument ".. args,trace)
return
 end

 col=col+#name

 local tps={thistype .. colon}

argtypes=string.Explode(",",argtypes)
local last=#argtypes

 for l,argtype in ipairs(argtypes)do
 local start=col
 col=col+#argtype+(l~=last&&1||0)

argtype=self:GetType(argtype,Trace.new(line,start,line,col))
table.insert(tps,argtype)
end

 local pars=table.concat(tps)
return wire_expression2_funcs[name .. "(".. pars .. ")"]
end

function PreProcessor:PP_ifdef(args,trace)
local func=self:GetFunction(args,"#ifdef",trace)

if self:Disabled()then
 table.insert(self.ifdefStack,false)
else
 table.insert(self.ifdefStack,func~=nil)
end
end

function PreProcessor:PP_ifndef(args,trace)
local func=self:GetFunction(args,"#ifndef",trace)

if self:Disabled()then
 table.insert(self.ifdefStack,false)
else
 table.insert(self.ifdefStack,func==nil)
end
end

function PreProcessor:PP_else(args,trace)
local state=table.remove(self.ifdefStack)
if state==nil then self:Error("Found #else outside #ifdef/#ifndef block",trace)end

 if WireLib.Trim(args)~=""then self:Error("Must not pass an argument to #else",trace)end

 if self:Disabled()then
 table.insert(self.ifdefStack,false)
else
 table.insert(self.ifdefStack,!state)
end
end

function PreProcessor:PP_endif(args,trace)
local state=table.remove(self.ifdefStack)
if state==nil then self:Error("Found #endif outside #ifdef/#ifndef block",trace)end

 if WireLib.Trim(args)~=""then self:Error("Must not pass an argument to #endif",trace)end
end

function PreProcessor:PP_error(args,trace)
if!self:Disabled()then
 self:Error(args,trace)
end
end

function PreProcessor:PP_warning(args,trace)
if!self:Disabled()then
 self:Warning(args,trace)
end
end
