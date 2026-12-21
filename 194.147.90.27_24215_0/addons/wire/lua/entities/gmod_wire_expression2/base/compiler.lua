-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_expression2/base/compiler.lua





AddCSLuaFile()

local Warning,Error=E2Lib.Debug.Warning,E2Lib.Debug.Error
local Token,TokenVariant=E2Lib.Tokenizer.Token,E2Lib.Tokenizer.Variant
local Node,NodeVariant=E2Lib.Parser.Node,E2Lib.Parser.Variant
local Operator=E2Lib.Operator
local newE2Table=E2Lib.newE2Table
local pairs,ipairs=pairs,ipairs














local Scope={}
Scope.__index=Scope


function Scope.new(parent)
return setmetatable({data={ops=0},vars={},parent=parent},Scope)
end

function Scope:Depth()
return self.parent&&(1+self.parent:Depth())||0
end



function Scope:DeclVar(name,data)
if name~="_"then
 data.depth=self:Depth()
self.vars[name]=data
 end
end

function Scope:IsGlobalScope()
return self.parent==nil
end



function Scope:LookupVar(name)
return self.vars[name]||(self.parent&&self.parent:LookupVar(name))
end


function Scope:ResolveData(field)
return self.data[field]||(self.parent&&self.parent:ResolveData(field))
end


















local Compiler={}
Compiler.__index=Compiler

E2Lib.Compiler=Compiler

function Compiler.new()
local global_scope=Scope.new()
return setmetatable({
global_scope=global_scope,scope=global_scope,warnings={},registered_events={},
user_functions={},user_methods={},delta_vars={}
},Compiler)
end




function Compiler.from(directives,dvars,includes)
local global_scope=Scope.new()
return setmetatable({
persist=directives.persist,inputs=directives.inputs,outputs=directives.outputs,strict=directives.strict,
global_scope=global_scope,scope=global_scope,warnings={},registered_events={},user_functions={},user_methods={},
delta_vars=dvars||{},includes=includes||{}
},Compiler)
end

local BLOCKED_ARRAY_TYPES=E2Lib.blocked_array_types






function Compiler.Execute(ast,directives,dvars,includes)
local instance=Compiler.from(directives,dvars,includes)
local ok,script=xpcall(Compiler.Process,E2Lib.errorHandler,instance,ast)
return ok,script,instance
end




function Compiler:Error(message,trace,quick_fix)
error(Error.new(message,trace,nil,quick_fix),0)
end






function Compiler:Assert(v,message,trace)
if!v then self:Error(message,trace)end
 return v
end






function Compiler:AssertW(v,message,trace)
if!v then self:Warning(message,trace)end
 return v
end





function Compiler:Warning(message,trace,quick_fix)
if self.include then
 local tbl=self.warnings[self.include]
tbl[#tbl+1]=Warning.new(message,trace,quick_fix)
else
 self.warnings[#self.warnings+1]=Warning.new(message,trace,quick_fix)
end
end






function Compiler:Scope(fn)
self.scope=Scope.new(self.scope)
local ret,ret2,ret3=fn(self.scope)
self.scope=self.scope.parent
 return ret,ret2,ret3
end






function Compiler:IsolatedScope(fn)
local old=self.scope
 self.scope=Scope.new(self.global_scope)
local ret,ret2,ret3=fn(self.scope)
self.scope=old
 return ret,ret2,ret3
end




function Compiler:CheckType(ty)
if ty.value=="number"then return "n"end
 if ty.value=="void"then return end
 return self:Assert(wire_expression_types[ty.value:upper()],"Invalid type (".. ty.value .. ")",ty.trace)[1]
end




local function handleInfixOperation(self,trace,data)
local lhs,lhs_ty=self:CompileExpr(data[1])
local rhs,rhs_ty=self:CompileExpr(data[3])

local op,op_ret,legacy=self:GetOperator(E2Lib.OperatorNames[data[2]]:lower(),{lhs_ty,rhs_ty},trace)

if legacy then
 local largs={[1]={},[2]={lhs},[3]={rhs},[4]={lhs_ty,rhs_ty}}
return function(state)
return op(state,largs)
end,op_ret
 else
 return function(state)
return op(state,lhs(state),rhs(state))
end,op_ret
 end
end






local function check_dyn_call_return(state,ret,ret_type)
if ret_type~=nil then
 if ret==""then
 ret=nil
 end

 if ret~=ret_type then
 state:forceThrow("Mismatching return types. Got "..(ret||"void").. ", expected ".. ret_type)
end
 end
end

local function table_perf_inc(state)
local prf=state.prf+1
 if prf>e2_tickquota then
 state:forceThrow("perf")
end
 state.prf=prf
end

local function empty_array()
return{}
end


local CompileVisitors={

[NodeVariant.Block]=function(self,trace,data)
local stmts,traces={},{}
for _,node in ipairs(data)do
 if!self.scope.data.dead then
 local trace,stmt=node.trace,self:CompileStmt(node)
if stmt then
 local i=#stmts+1
 stmts[i],traces[i]=stmt,trace

 if node:isExpr()&&node.variant~=NodeVariant.ExprDynCall&&node.variant~=NodeVariant.ExprCall&&node.variant~=NodeVariant.ExprMethodCall then
 self:Warning("This expression has no effect",node.trace,{{replace="",at=node.trace}})
end
 end
 else
 self:Warning("Unreachable code detected",node.trace,{{replace="",at=node.trace}})
break
 end
 end

 for name,var in pairs(self.scope.vars)do
 if name~="_"&&var.trace_if_unused then
 self:Warning("Unused variable: ".. name,var.trace_if_unused)
end
 end

 local cost,nstmts=self.scope.data.ops,#stmts
 self.scope.data.ops=0

 if self.scope:ResolveData("loop")||self.scope:ResolveData("switch_case")then
 return function(state)
state.prf=state.prf+cost
 if state.prf>e2_tickquota then error("perf",0)end

 for i=1,nstmts do
 state.trace=traces[i]
stmts[i](state)
if state.__break__||state.__return__||state.__continue__ then break end
 end
 end
 elseif self.scope:ResolveData("function")then
 return function(state)
state.prf=state.prf+cost
 if state.prf>e2_tickquota then error("perf",0)end

 for i=1,nstmts do
 state.trace=traces[i]
stmts[i](state)
if state.__return__ then break end
 end
 end
 else
 return function(state)
state.prf=state.prf+cost
 if state.prf>e2_tickquota then error("perf",0)end

 for i=1,nstmts do
 state.trace=traces[i]
stmts[i](state)
end
 end
 end
 end,


[NodeVariant.If]=function(self,trace,data)
local chain={}
local dead,els=true,false

 for i,ifeif in ipairs(data)do
 self:Scope(function(scope)
if ifeif[1]then
 local expr,expr_ty=self:CompileExpr(ifeif[1])

if expr_ty=="n"then
 chain[i]={
expr,
self:CompileStmt(ifeif[2])
}
else
 local op=self:GetOperator("is",{expr_ty},trace)

chain[i]={
function(state)
return op(state,expr(state))
end,
self:CompileStmt(ifeif[2])
}
end

 dead=dead&&scope.data.dead
 else
 chain[i]={nil,self:CompileStmt(ifeif[2])}
dead,els=dead&&scope.data.dead,true
 end
 end)
end

 if els&&dead then
 self.scope.data.dead="ret"
end

 return function(state)
for _,data in ipairs(chain)do
 local cond,block=data[1],data[2]
if cond then
 if cond(state)~=0 then
 state:PushScope()
block(state)
state:PopScope()
break
 end
 else

 state:PushScope()
block(state)
state:PopScope()
break
 end
 end
 end
 end,


[NodeVariant.While]=function(self,trace,data)
local expr,block=self:Scope(function(scope)
scope.data.loop=true
 return self:CompileExpr(data[1]),self:CompileStmt(data[2])
end)

if data[3]then

 return function(state)
state:PushScope()
repeat
 state.prf=state.prf+1/ 20

 block(state)

if state.__break__ then
 state.__break__=false
 break
 elseif state.__return__ then
 break
 elseif state.__continue__ then
 state.__continue__=false
 end
 until expr(state)==0
 state:PopScope()
end
 else
 return function(state)
state:PushScope()
while expr(state)~=0 do
 state.prf=state.prf+1/ 20

 block(state)

if state.__break__ then
 state.__break__=false
 break
 elseif state.__return__ then
 break
 elseif state.__continue__ then
 state.__continue__=false
 end
 end
 state:PopScope()
end
 end
 end,


[NodeVariant.For]=function(self,trace,data)
local var,start,stop,step=data[1],self:CompileExpr(data[2]),self:CompileExpr(data[3]),data[4]&&self:CompileExpr(data[4])||data[4]

local block=self:Scope(function(scope)
scope.data.loop=true
 scope:DeclVar(var.value,{initialized=true,type="n",trace_if_unused=var.trace})

return self:CompileStmt(data[5])
end)

local var=var.value
 if var=="_"then
 return function(state)
state:PushScope()
local step=step&&step(state)||1
 for _=start(state),stop(state),step do
 state.prf=state.prf+1/ 20

 block(state)

if state.__break__ then
 state.__break__=false
 break
 elseif state.__return__ then
 break
 elseif state.__continue__ then
 state.__continue__=false
 end
 end
 state:PopScope()
end
 else
 return function(state)
state:PushScope()
local step,scope=step&&step(state)||1,state.Scope
 for i=start(state),stop(state),step do
 state.prf=state.prf+1/ 20
 scope[var]=i

 block(state)

if state.__break__ then
 state.__break__=false
 break
 elseif state.__return__ then
 break
 elseif state.__continue__ then
 state.__continue__=false
 end
 end
 state:PopScope()
end
 end
 end,


[NodeVariant.Foreach]=function(self,trace,data)
local key,key_type,value,value_type=data[1],data[2]&&self:CheckType(data[2]),data[3],self:CheckType(data[4])

local item,item_ty=self:CompileExpr(data[5])

if!key_type then
 if item_ty=="t"then
 self:Warning("This key will default to type (string). Annotate it with :string or :number",key.trace)
key_type="s"
else
 self:Warning("This key will default to type (number). Annotate it with :number / :type",key.trace)
key_type="n"
end
 end

 local block,cost=self:Scope(function(scope)
scope.data.loop=true

 scope:DeclVar(key.value,{initialized=true,trace_if_unused=key.trace,type=key_type})
scope:DeclVar(value.value,{initialized=true,trace_if_unused=value.trace,type=value_type})

return self:CompileStmt(data[6]),1/ 15
 end)

local into_iter=self:GetOperator("iter",{key_type,value_type,"=",item_ty},trace)
local key,value=key.value,value.value

 if key=="_"then
 return function(state)
local iter=into_iter(state,item(state))

state:PushScope()
local scope=state.Scope
 for _,v in iter()do
 state.prf=state.prf+cost
 scope[value]=v

 block(state)

if state.__break__ then
 state.__break__=false
 break
 elseif state.__return__ then
 break
 elseif state.__continue__ then
 state.__continue__=false
 end
 end
 state:PopScope()
end
 else
 return function(state)
local iter=into_iter(state,item(state))

state:PushScope()
local scope=state.Scope
 for k,v in iter()do
 state.prf=state.prf+cost
 scope[key],scope[value]=k,v

 block(state)

if state.__break__ then
 state.__break__=false
 break
 elseif state.__return__ then
 break
 elseif state.__continue__ then
 state.__continue__=false
 end
 end
 state:PopScope()
end
 end
 end,


[NodeVariant.Switch]=function(self,trace,data)
local expr,expr_ty=self:CompileExpr(data[1])
local dead=true

 local cases={}
for i,case in ipairs(data[2])do
 local cond,cond_ty=self:CompileExpr(case[1])
local block=self:Scope(function(scope)
scope.data.switch_case=true
 local b=self:CompileStmt(case[2])
dead=dead&&scope.data.dead=="ret"
return b
 end)

local eq=self:GetOperator("eq",{expr_ty,cond_ty},case[1].trace)
cases[i]={
function(state,expr)
return eq(state,cond(state),expr)
end,
block
}
end

 local default=data[3]&&self:Scope(function(scope)
scope.data.switch_case=true
 local b=self:CompileStmt(data[3])
dead=dead&&scope.data.dead=="ret"
return b
 end)

if dead&&default then
 self.scope.data.dead=true
 end

 local ncases=#cases

 return function(state)
local expr=expr(state)
state:PushScope()

for i=1,ncases do
 local case=cases[i]
if case[1](state,expr)~=0 then
 case[2](state)

if state.__break__ then
 state.__break__=false
 goto exit
 elseif state.__return__ then
 goto exit
 else
 for j=i+1,ncases do
 cases[j][2](state)
if state.__break__ then
 state.__break__=false
 goto exit
 elseif state.__return__ then
 goto exit
 end
 end
 end
 end
 end

 if default then
 default(state)
state.__break__=false
 end

::exit::
state:PopScope()
end
 end,


[NodeVariant.Try]=function(self,trace,data)
local try_block,catch_block,err_var,err_ty=nil,nil,data[2],data[3]
self:Scope(function(scope)
try_block=self:CompileStmt(data[1])
end)

if err_ty then
 self:Assert(err_ty.value=="string","Error type can only be string, for now",err_ty.trace)
else
 self:Warning("You should explicitly annotate the error type as :string",err_var.trace,{{replace=err_var.value .. ":string",at=err_var.trace}})
end

 self:Scope(function(scope)
scope:DeclVar(err_var.value,{initialized=true,trace_if_unused=err_var.trace,type="s"})
catch_block=self:CompileStmt(data[4])
end)

self.scope.data.ops=self.scope.data.ops+5

 return function(state)
local scope,scope_id=state.Scope,state.ScopeID
 state:PushScope()
local ok,err=pcall(try_block,state)
if ok then
 state:PopScope()
else
 state.Scope,state.ScopeID=scope,scope_id
 local catchable,msg=E2Lib.unpackException(err)
if catchable then
 state:PushScope()
state.Scope[err_var.value]=(type(msg)=="string")&&msg||""
catch_block(state)
state:PopScope()
else
 error(err,0)
end
 end
 end
 end,


[NodeVariant.Function]=function(self,trace,data)
local name=data[3]

local return_type
 if data[1]then
 return_type=self:CheckType(data[1])
end

 local meta_type
 if data[2]then
 meta_type=self:Assert(self:CheckType(data[2]),"Cannot use void as meta type",trace)
end

 local param_types,param_names,variadic_ind,variadic_ty={},{},nil,nil
 if data[4]then
 local existing={}
for i,param in ipairs(data[4])do
 if param.type then
 local t=self:Assert(self:CheckType(param.type),"Cannot use void as parameter type",param.name.trace)
if param.variadic then
 self:Assert(t=="r"||t=="t","Variadic parameter must be of type array or table",param.type.trace)
variadic_ind,variadic_ty=i,t
 end
 param_types[i]=t
 elseif param.variadic then
 self:Error("Variadic parameter requires explicit type",param.name.trace)
else
 param_types[i]="n"
self:Warning("Use of implicit parameter type is deprecated (add :number)",param.name.trace,{{replace=param.name.value .. ":number",at=param.name.trace}})
end

 if param.name.value~="_"&&existing[param.name.value]then
 self:Error("Variable '".. param.name.value .. "' is already used as a parameter",param.name.trace)
else
 param_names[i]=param.name.value
 existing[param.name.value]=true
 end
 end
 end

 if self.strict&&!(self.scope:IsGlobalScope()||(self.include&&self.scope:Depth()==1))then
 self:Warning("Functions should be in the top scope, nesting them does nothing",trace)
end

 local fn_data,lookup_variadic,userfunction=self:GetFunction(name.value,param_types,meta_type)
if fn_data then
 if!userfunction then
 if!lookup_variadic||variadic_ind==1 then
 self:Error("Cannot overwrite existing function: "..(meta_type&&(meta_type .. ":")||"").. name.value .. "(".. table.concat(fn_data.args,", ").. ")",name.trace)
end
 else
 if return_type then
 self:Assert(fn_data.ret==return_type,"Cannot override with differing return type",trace)
else
 self:Assert(fn_data.ret==nil,"Cannot override function returning void with differing return type",trace)
end

 if!self.strict then
 self:Warning("Do not override functions. This is a hard error with @strict.",trace)
else
 self:Error("Cannot override existing function '".. name.value .. "'",trace)
end
 end
 end

 local fn={args=param_types,ret=return_type,meta=meta_type,cost=variadic_ty&&10||5+(self.strict&&0||3),attrs={}}
local sig=table.concat(param_types,"",1,#param_types - 1)..((variadic_ty&&".."||"")..(param_types[#param_types]||""))

if meta_type then
 self.user_methods[meta_type]=self.user_methods[meta_type]||{}

self.user_methods[meta_type][name.value]=self.user_methods[meta_type][name.value]||{}

if variadic_ty then
 local opposite=variadic_ty=="r"&&"t"||"r"
if self.user_methods[meta_type][name.value][sig:gsub("..".. variadic_ty,"..".. opposite)]then
 self:Error("Cannot override variadic ".. opposite .. " function with variadic ".. variadic_ty .. " function to avoid ambiguity.",trace)
end
 end

 self.user_methods[meta_type][name.value][sig]=fn


 table.insert(param_names,1,"This")
table.insert(param_types,1,meta_type)
else
 self.user_functions[name.value]=self.user_functions[name.value]||{}
if variadic_ty then
 local opposite=variadic_ty=="r"&&"t"||"r"
if self.user_functions[name.value][sig:gsub("..".. variadic_ty,"..".. opposite)]then
 self:Error("Cannot override variadic ".. opposite .. " function with variadic ".. variadic_ty .. " function to avoid ambiguity.",trace)
end
 end
 self.user_functions[name.value][sig]=fn
 end


 local block
 if variadic_ty then
 local last,non_variadic=#param_types,#param_types - 1
 if variadic_ty=="r"then
 function fn.op(state,args)
local s_scopes,s_scopeid,s_scope=state.Scopes,state.ScopeID,state.Scope

 local scope={vclk={}}
state.Scopes={[0]=state.GlobalScope,[1]=scope}
state.Scope=scope
 state.ScopeID=1

 for i=1,non_variadic do
 scope[param_names[i]]=args[i]
end

 local a,n={},1
 for i=last,#args do
 a[n]=args[i]
n=n+1
 end

 scope[param_names[last]]=a
 block(state)

state.Scopes,state.ScopeID,state.Scope=s_scopes,s_scopeid,s_scope

 state.__return__=false
 local retval=state.__returnval__
 state.__returnval__=nil
 return retval
 end
 else
 function fn.op(state,args,arg_types)
local s_scopes,s_scopeid,s_scope=state.Scopes,state.ScopeID,state.Scope

 local scope={vclk={}}
state.Scopes={[0]=state.GlobalScope,[1]=scope}
state.Scope=scope
 state.ScopeID=1

 for i=1,non_variadic do
 scope[param_names[i]]=args[i]
end

 local n,ntypes={},{}
for i=last,#args do
 n[i - last+1],ntypes[i - last+1]=args[i],arg_types[i -(meta_type&&1||0)]
end

 scope[param_names[last]]={s={},stypes={},n=n,ntypes=ntypes,size=last}

block(state)

state.Scopes,state.ScopeID,state.Scope=s_scopes,s_scopeid,s_scope

 state.__return__=false
 local retval=state.__returnval__
 state.__returnval__=nil
 return retval
 end
 end
 else
 local nargs=#param_types
 function fn.op(state,args)
local s_scopes,s_scopeid,s_scope=state.Scopes,state.ScopeID,state.Scope

 local scope={vclk={}}
state.Scopes={[0]=state.GlobalScope,[1]=scope}
state.Scope=scope
 state.ScopeID=1

 for i=1,nargs do
 scope[param_names[i]]=args[i]
end

 block(state)

state.Scopes,state.ScopeID,state.Scope=s_scopes,s_scopeid,s_scope

 state.__return__=false
 local retval=state.__returnval__
 state.__returnval__=nil
 return retval
 end
 end

 self:IsolatedScope(function(scope)
for i,type in ipairs(param_types)do
 scope:DeclVar(param_names[i],{type=type,trace_if_unused=data[4][i]&&data[4][i].name.trace||trace,initialized=true})
end

 scope.data["function"]={name.value,fn}

block=self:CompileStmt(data[5])

if fn.ret then
 self:Assert(scope.data.dead,"This function must return a value of type '".. E2Lib.typeName(fn.ret).. "' on all code paths",data[1]&&data[1].trace||trace)
end
 end)

if fn_data&&userfunction then
 self:Assert(fn.ret==fn_data.ret,"Cannot override with differing return type",trace)
end

 if return_type then
 self:Assert(fn.ret==return_type,"Function ".. name.value .. " expects to return type (".. return_type .. ") but got type ("..(fn.ret||"void").. ")",trace)
else
 return_type=fn.ret
 end

 local sig=name.value .. "("..(meta_type&&(meta_type .. ":")||"").. sig .. ")"
local fn=fn.op

 if!self.strict then
 return function(state)
state.funcs[sig]=fn
 state.funcs_ret[sig]=return_type
 end
 end
 end,


[NodeVariant.Include]=function(self,trace,data)
local include=self.includes[data]
self:Assert(include&&include[1],"Problem including file '".. data .. "'",trace)

if!include[2]then
 include[2]=true

 for var in pairs(include[3])do
 self.delta_vars[var]=true
 end

 local last_file=self.include
 self.include=data
 self.warnings[data]=self.warnings[data]||{}

local status,script=self:IsolatedScope(function(_)
return pcall(self.CompileStmt,self,include[1])
end)

if!status then
 local reason=script.message
 if reason:find("C stack overflow")then reason="Include depth too deep"end

 if!self.IncludeError then

 self.IncludeError=true
 self:Error("include '".. data .. "' -> ".. reason,trace)
else
 error(script,0)
end
 else
 self.include=last_file

 local nwarnings=#self.warnings[data]
if nwarnings~=0 then
 self:Warning("include '".. data .. "' has ".. nwarnings .. " warning(s).",trace)
end
 end

 include[2]=script
 end

 return function(state)
local s_scopes,s_scopeid,s_scope=state.Scopes,state.ScopeID,state.Scope

 local scope={vclk={}}
state.Scope=scope
 state.ScopeID=1
 state.Scopes={[0]=state.GlobalScope,[1]=scope}

include[2](state)

state.Scopes,state.ScopeID,state.Scope=s_scopes,s_scopeid,s_scope
 end
 end,


[NodeVariant.Continue]=function(self,trace,data)
self.scope.data.dead=true
 return function(state)
state.__continue__=true
 end
 end,


[NodeVariant.Break]=function(self,trace,data)
self.scope.data.dead=true
 return function(state)
state.__break__=true
 end
 end,


[NodeVariant.Return]=function(self,trace,data)
local fn=self.scope:ResolveData("function")
self:Assert(fn,"Cannot use `return` outside of a function",trace)

self.scope.data.dead="ret"

local retval,ret_ty
 if data then
 retval,ret_ty=self:CompileExpr(data)
end

 local name,fn=fn[1],fn[2]

if fn.ret then
 self:Assert(fn.ret==ret_ty,"Function ".. name .. " expects return type ("..(fn.ret||"void").. ") but was given ("..(ret_ty||"void").. ")",trace)
else
 fn.ret=ret_ty
 end

 if ret_ty then
 return function(state)
state.__returnval__,state.__return__=retval(state),true
 end
 else
 return function(state)
state.__returnval__,state.__return__=nil,true
 end
 end
 end,


[NodeVariant.Assignment]=function(self,trace,data)
local value,value_ty=self:CompileExpr(data[3])

if data[1]then

 local var_name=data[2][1][1].value
 self:AssertW(!self.scope.vars[var_name],"Do not redeclare existing variable ".. var_name,trace)
self:Assert(!self.scope.vars[var_name]||!self.scope.vars[var_name].const,"Cannot redeclare constant variable",trace)

self.scope:DeclVar(var_name,{initialized=true,trace_if_unused=data[2][1][1].trace,type=value_ty})
return function(state)
state.Scope[var_name]=value(state)
end
 end

 local stmts={}
for i,v in ipairs(data[2])do
 local var,indices,trace=v[1].value,v[2],v[3]

local existing=self.scope:LookupVar(var)
if existing then
 local expr_ty=existing.type


 if#indices>0 then
 existing.trace_if_unused=nil

 local setter,id=table.remove(indices),existing.depth
 stmts[i]=function(state)
return state.Scopes[id][var]
end

 for _,index in ipairs(indices)do
 local key,key_ty=self:CompileExpr(index[1])

local op
 if index[2]then
 local ty=self:CheckType(index[2])
op,expr_ty=self:GetOperator("indexget",{expr_ty,key_ty,ty},index[3])
else
 op,expr_ty=self:GetOperator("indexget",{expr_ty,key_ty},index[3])
end

 local handle=stmts[i]
stmts[i]=function(state)
return op(state,handle(state),key(state))
end
 end

 local key,key_ty=self:CompileExpr(setter[1])

local op
 if setter[2]then
 local ty=self:CheckType(setter[2])
self:Assert(ty==value_ty,"Cannot assign type ".. value_ty .. " to object expecting ".. ty,trace)
op,expr_ty=self:GetOperator("indexset",{expr_ty,key_ty,ty},setter[3])
else
 op,expr_ty=self:GetOperator("indexset",{expr_ty,key_ty,value_ty},setter[3])
end

 local handle=stmts[i]
stmts[i]=function(state,val)
op(state,handle(state),key(state),val)
end
 else
 self:Assert(existing.type==value_ty,"Cannot assign type (".. value_ty .. ") to variable of type (".. existing.type .. ")",trace)
self:Assert(!existing.const,"Cannot assign to constant variable ".. var,trace)
existing.initialized=true

 local id=existing.depth
 if id==0 then
 if self.delta_vars[var]then
 if E2Lib.IOTableTypes[value_ty]then
 stmts[i]=function(state,val)
state.GlobalScope["$".. var]=state.GlobalScope[var]
state.GlobalScope[var],state.GlobalScope.vclk[var]=val,true

 if state.GlobalScope.lookup[val]then
 state.GlobalScope.lookup[val][var]=true
 else
 state.GlobalScope.lookup[val]={[var]=true}
end
 end
 else
 stmts[i]=function(state,val)
state.GlobalScope["$".. var]=state.GlobalScope[var]
state.GlobalScope[var],state.GlobalScope.vclk[var]=val,true
 end
 end
 elseif E2Lib.IOTableTypes[value_ty]then
 stmts[i]=function(state,val)
state.GlobalScope[var],state.GlobalScope.vclk[var]=val,true

 if state.GlobalScope.lookup[val]then
 state.GlobalScope.lookup[val][var]=true
 else
 state.GlobalScope.lookup[val]={[var]=true}
end
 end
 else
 stmts[i]=function(state,val)
state.GlobalScope[var],state.GlobalScope.vclk[var]=val,true
 end
 end
 else
 stmts[i]=function(state,val)
state.Scopes[id][var]=val
 end
 end
 end
 else

 self:Assert(#indices==0,"Variable (".. var .. ") does not exist",trace)
self.global_scope:DeclVar(var,{type=value_ty,initialized=true,trace_if_unused=trace})

if self.delta_vars[var]then
 if E2Lib.IOTableTypes[value_ty]then
 stmts[i]=function(state,val)
state.GlobalScope["$".. var]=state.GlobalScope[var]
state.GlobalScope[var],state.GlobalScope.vclk[var]=val,true

 if state.GlobalScope.lookup[val]then
 state.GlobalScope.lookup[val][var]=true
 else
 state.GlobalScope.lookup[val]={[var]=true}
end
 end
 else
 stmts[i]=function(state,val)
state.GlobalScope["$".. var]=state.GlobalScope[var]
state.GlobalScope[var],state.GlobalScope.vclk[var]=val,true
 end
 end
 elseif E2Lib.IOTableTypes[value_ty]then
 stmts[i]=function(state,val)
state.GlobalScope[var],state.GlobalScope.vclk[var]=val,true

 if state.GlobalScope.lookup[val]then
 state.GlobalScope.lookup[val][var]=true
 else
 state.GlobalScope.lookup[val]={[var]=true}
end
 end
 else
 stmts[i]=function(state,val)
state.GlobalScope[var],state.GlobalScope.vclk[var]=val,true
 end
 end
 end
 end

 return function(state)
local val=value(state)
for _,stmt in ipairs(stmts)do
 stmt(state,val)
end
 end
 end,


[NodeVariant.Const]=function(self,trace,data)
local name,expr,expr_ty=data[1].value,self:CompileExpr(data[2])
self:Assert(!self.scope.vars[name],"Cannot redeclare existing variable ".. name,trace)
self.scope:DeclVar(name,{type=expr_ty,initialized=true,const=true,trace_if_unused=data[1].trace})

return function(state)
state.Scope[name]=expr(state)
end
 end,


[NodeVariant.Increment]=function(self,trace,data)

local one=Node.new(NodeVariant.ExprLiteral,{"n",1},trace)
local var=Node.new(NodeVariant.ExprIdent,data,data.trace)

local result=Node.new(
NodeVariant.ExprArithmetic,
{var,Operator.Add,one},
trace
)

return self:CompileStmt(Node.new(
NodeVariant.Assignment,
{false,{{data,{},trace}},result},
trace
))
end,


[NodeVariant.Decrement]=function(self,trace,data)

local one=Node.new(NodeVariant.ExprLiteral,{"n",1},trace)
local var=Node.new(NodeVariant.ExprIdent,data,data.trace)

local result=Node.new(
NodeVariant.ExprArithmetic,
{var,Operator.Sub,one},
trace
)

return self:CompileStmt(Node.new(
NodeVariant.Assignment,
{false,{{data,{},trace}},result},
trace
))
end,


[NodeVariant.CompoundArithmetic]=function(self,trace,data)

local result=Node.new(
NodeVariant.ExprArithmetic,
{Node.new(NodeVariant.ExprIdent,data[1],data[1].trace),data[2],data[3]},
trace
)

return self:CompileStmt(Node.new(
NodeVariant.Assignment,
{false,{{data[1],{},trace}},result},
trace
))
end,


[NodeVariant.ExprDefault]=function(self,trace,data)
local cond,cond_ty=self:CompileExpr(data[1])
local expr,expr_ty=self:CompileExpr(data[2])

self:Assert(cond_ty==expr_ty,"Cannot use default (?:) operator with differing types",trace)

local op=self:GetOperator("is",{cond_ty},trace)
return function(state)
local iff=cond(state)
return op(state,iff)~=0&&iff||expr(state)
end,cond_ty
 end,


[NodeVariant.ExprTernary]=function(self,trace,data)
local cond,cond_ty=self:CompileExpr(data[1])
local iff,iff_ty=self:CompileExpr(data[2])
local els,els_ty=self:CompileExpr(data[3])

self:Assert(iff_ty==els_ty,"Cannot use ternary (A ? B : C) operator with differing types",trace)

local op=self:GetOperator("is",{cond_ty},trace)
return function(state)
return op(state,cond(state))~=0&&iff(state)||els(state)
end,iff_ty
 end,


[NodeVariant.ExprLiteral]=function(self,trace,data)
local val=data[2]
self.scope.data.ops=self.scope.data.ops+0.125
 return function()
return val
 end,data[1]
end,


[NodeVariant.ExprIdent]=function(self,trace,data)
local var,name=self:Assert(self.scope:LookupVar(data.value),"Undefined variable (".. data.value .. ")",trace),data.value
 var.trace_if_unused=nil

 self:AssertW(var.initialized,"Use of variable [".. name .. "] before initialization",trace)
self.scope.data.ops=self.scope.data.ops+0.25

 local id=var.depth
 return function(state)
return state.Scopes[id][name]
end,var.type
 end,


[NodeVariant.ExprConstant]=function(self,trace,data,used_as_stmt)
local value=self:Assert(wire_expression2_constants[data.value],"Invalid constant: ".. data.value,trace).value

 local ty=type(value)
if ty=="number"then
 return self:CompileExpr(Node.new(NodeVariant.ExprLiteral,{"n",value},trace))
elseif ty=="string"then
 return self:CompileExpr(Node.new(NodeVariant.ExprLiteral,{"s",value},trace))
elseif ty=="Vector"&&wire_expression2_funcs["vec(nnn)"]then
 return self:CompileExpr(Node.new(NodeVariant.ExprCall,{
Token.new(TokenVariant.String,"vec"),
{
Node.new(NodeVariant.ExprLiteral,{"n",value[1]},trace),
Node.new(NodeVariant.ExprLiteral,{"n",value[2]},trace),
Node.new(NodeVariant.ExprLiteral,{"n",value[3]},trace)
}
},trace))
elseif ty=="Angle"&&wire_expression2_funcs["ang(nnn)"]then
 return self:CompileExpr(Node.new(NodeVariant.ExprCall,{
Token.new(TokenVariant.String,"ang"),
{
Node.new(NodeVariant.ExprLiteral,{"n",value[1]},trace),
Node.new(NodeVariant.ExprLiteral,{"n",value[2]},trace),
Node.new(NodeVariant.ExprLiteral,{"n",value[3]},trace)
}
},trace))
elseif ty=="Entity"then
 return self:CompileExpr(Node.new(NodeVariant.ExprLiteral,{"e",value},trace))
elseif ty=="table"then
 local out={}
for i,val in ipairs(value)do
 local ty=type(val)
if ty=="number"then
 out[i]=Node.new(NodeVariant.ExprLiteral,{"n",val},trace)
elseif ty=="string"then
 out[i]=Node.new(NodeVariant.ExprLiteral,{"s",val},trace)
elseif ty=="Vector"then
 out[i]=Node.new(NodeVariant.ExprCall,{
Token.new(TokenVariant.String,"vec"),
{
Node.new(NodeVariant.ExprLiteral,{"n",val[1]},trace),
Node.new(NodeVariant.ExprLiteral,{"n",val[2]},trace),
Node.new(NodeVariant.ExprLiteral,{"n",val[3]},trace)
}
},trace)
elseif ty=="Angle"then
 out[i]=Node.new(NodeVariant.ExprCall,{
Token.new(TokenVariant.String,"ang"),
{
Node.new(NodeVariant.ExprLiteral,{"n",val[1]},trace),
Node.new(NodeVariant.ExprLiteral,{"n",val[2]},trace),
Node.new(NodeVariant.ExprLiteral,{"n",val[3]},trace)
}
},trace)
elseif ty=="Entity"then
 out[i]=Node.new(NodeVariant.ExprLiteral,{"e",val},trace)
else
 self:Error("Constant ".. data.value .. " has invalid data type",trace)
end
 end

 return self:CompileExpr(Node.new(NodeVariant.ExprArray,out,trace))
else
 self:Error("Constant ".. data.value .. " has invalid data type",trace)
end
 end,


[NodeVariant.ExprArray]=function(self,trace,data)
if#data==0 then
 return empty_array,"r"
elseif data[1][2]then


 local numbers={}
for _,kvpair in ipairs(data)do
 local key,key_ty=self:CompileExpr(kvpair[1])

if key_ty=="n"then
 local value,ty=self:CompileExpr(kvpair[2])
self:Assert(!BLOCKED_ARRAY_TYPES[ty],"Cannot use type ".. ty .. " as array value",kvpair[2].trace)
numbers[key]=value
 else
 self:Error("Cannot use type ".. key_ty .. " as array key",kvpair[1].trace)
end
 end

 return function(state)
local array={}

for key,value in pairs(numbers)do
 table_perf_inc(state)

array[key(state)]=value(state)
end

 return array
 end,"r"
else
 local args={}
for k,arg in ipairs(data)do
 local value,ty=self:CompileExpr(arg)
self:Assert(!BLOCKED_ARRAY_TYPES[ty],"Cannot use type ".. ty .. " as array value",trace)
args[k]=value
 end

 return function(state)
local array={}
for i,val in ipairs(args)do
 table_perf_inc(state)

array[i]=val(state)
end
 return array
 end,"r"
end
 end,

[NodeVariant.ExprTable]=function(self,trace,data)
if#data==0 then
 return newE2Table,"t"
elseif data[1][2]then


 local strings,numbers,nstrings,nnumbers,size={},{},0,0,#data
 for _,kvpair in ipairs(data)do
 local key,key_ty=self:CompileExpr(kvpair[1])
local value,value_ty=self:CompileExpr(kvpair[2])

if key_ty=="s"then
 nstrings=nstrings+1
 strings[nstrings]={key,value,value_ty}
elseif key_ty=="n"then
 nnumbers=nnumbers+1
 numbers[nnumbers]={key,value,value_ty}
else
 self:Error("Cannot use type ".. key_ty .. " as table key",kvpair[1].trace)
end
 end

 return function(state)
local s,stypes,n,ntypes={},{},{},{}

for i=1,nstrings do
 table_perf_inc(state)

local data=strings[i]
local key,value,valuetype=data[1](state),data[2],data[3]
s[key],stypes[key]=value(state),valuetype
 end

 for i=1,nnumbers do
 table_perf_inc(state)

local data=numbers[i]
local key,value,valuetype=data[1](state),data[2],data[3]
n[key],ntypes[key]=value(state),valuetype
 end

 local ret=newE2Table()
ret.s=s
 ret.stypes=stypes
 ret.n=n
 ret.ntypes=ntypes
 ret.size=size
 return ret
 end,"t"
else

 local args,argtypes,len={},{},#data
 for k,arg in ipairs(data)do
 args[k],argtypes[k]=self:CompileExpr(arg)
end

 return function(state)
local array,arraytypes={},{}

for i=1,len do
 table_perf_inc(state)
array[i]=args[i](state)
arraytypes[i]=argtypes[i]
end

 local ret=newE2Table()
ret.n=array
 ret.ntypes=arraytypes
 ret.size=len
 return ret
 end,"t"
end
 end,


[NodeVariant.ExprFunction]=function(self,trace,data)

local fn,param_names,param_types,nargs={attrs={}},{},{},#data[1]

local block=self:Scope(function(scope)
scope.data["function"]={"<anonymous>",fn}

for i,param in ipairs(data[1])do
 self:Assert(param.type,"Cannot omit parameter type for lambda, annotate with :<type>",param.name.trace)
param_names[i],param_types[i]=param.name.value,self:Assert(self:CheckType(param.type),"Cannot use void as parameter",param.name.trace)
self:Assert(!param.variadic,"Variadic lambdas are not supported, use an array instead",param.name.trace)
scope:DeclVar(param.name.value,{type=param_types[i],initialized=true,trace_if_unused=param.name.trace})
end

 local block=self:CompileStmt(data[2])

if fn.ret then
 self:Assert(scope.data.dead,"Not all codepaths return a value of type '".. fn.ret .. "'",trace)
end

 return block
 end)

local ret=fn.ret
 local expected_sig=table.concat(param_types)

self.scope.data.ops=self.scope.data.ops+25

 return function(state)
local inherited_scopes,after={},state.ScopeID+1
 for i=0,state.ScopeID do
 inherited_scopes[i]=state.Scopes[i]
end

 return E2Lib.Lambda.new(
expected_sig,
ret,
function(args)
local s_scopes,s_scope,s_scopeid=state.Scopes,state.Scope,state.ScopeID

 state.prf=state.prf+10

 local scope={vclk={}}
state.Scopes=inherited_scopes
 state.ScopeID=after
 state.Scopes[after]=scope
 state.Scope=scope

 for i=1,nargs do
 scope[param_names[i]]=args[i]
end

 block(state)

state.ScopeID,state.Scope,state.Scopes=s_scopeid,s_scope,s_scopes

 state.__return__=false
 local retval=state.__returnval__
 state.__returnval__=nil
 return retval
 end
)
end,"f"
end,

[NodeVariant.ExprArithmetic]=handleInfixOperation,


[NodeVariant.ExprLogicalOp]=function(self,trace,data)
local lhs,lhs_ty=self:CompileExpr(data[1])
local rhs,rhs_ty=self:CompileExpr(data[3])



local op_lhs,op_lhs_ret=self:GetOperator("is",{lhs_ty},trace)
local op_rhs,op_rhs_ret=self:GetOperator("is",{rhs_ty},trace)

self:Assert(op_lhs_ret=="n","Cannot perform logical operation on type ".. op_lhs_ret,trace)
self:Assert(op_rhs_ret=="n","Cannot perform logical operation on type ".. op_rhs_ret,trace)

if data[2]==Operator.Or then
 return function(state)
return((op_lhs(state,lhs(state))~=0)||(op_rhs(state,rhs(state))~=0))&&1||0
 end,"n"
else
 return function(state)
return(op_lhs(state,lhs(state))~=0&&op_rhs(state,rhs(state))~=0)&&1||0
 end,"n"
end
 end,

[NodeVariant.ExprBinaryOp]=handleInfixOperation,
[NodeVariant.ExprComparison]=handleInfixOperation,

[NodeVariant.ExprEquals]=function(self,trace,data)
local lhs,lhs_ty=self:CompileExpr(data[1])
local rhs,rhs_ty=self:CompileExpr(data[3])

self:Assert(lhs_ty==rhs_ty,"Cannot perform equality operation on differing types",trace)

local op,op_ret,legacy=self:GetOperator("eq",{lhs_ty,rhs_ty},trace)
self:Assert(op_ret=="n","Cannot use perform equality operation on type ".. lhs_ty,trace)

if data[2]==Operator.Eq then
 if legacy then
 local largs={[1]={},[2]={lhs},[3]={rhs},[4]={lhs_ty,rhs_ty}}
return function(state)
return op(state,largs)
end,"n"
else
 return function(state)
return op(state,lhs(state),rhs(state))
end,"n"
end
 elseif data[2]==Operator.Neq then
 if legacy then
 local largs={[1]={},[2]={lhs},[3]={rhs},[4]={lhs_ty,rhs_ty}}
return function(state)
return op(state,largs)==0&&1||0
 end,"n"
else
 return function(state)
return op(state,lhs(state),rhs(state))==0&&1||0
 end,"n"
end
 end
 end,

[NodeVariant.ExprBitShift]=handleInfixOperation,


[NodeVariant.ExprUnaryOp]=function(self,trace,data)
local exp,ty=self:CompileExpr(data[2])

if data[1]==Operator.Not then
 local op=self:GetOperator("is",{ty},trace)
return function(state)
return op(state,exp(state))==0&&1||0
 end,"n"
elseif data[1]==Operator.Sub then
 local op,op_ret,legacy=self:GetOperator("neg",{ty},trace)
if legacy then
 local largs={[1]={},[2]={exp},[3]={ty}}
return function(state)
return op(state,largs)
end,op_ret
 else
 return function(state)
return op(state,exp(state))
end,op_ret
 end
 end
 end,


[NodeVariant.ExprUnaryWire]=function(self,trace,data)
local var_name=data[2].value
 local var=self:Assert(self.scope:LookupVar(var_name),"Undefined variable (".. var_name .. ")",trace)
var.trace_if_unused=nil
 self:AssertW(var.initialized,"Use of variable [".. var_name .. "] before initialization",trace)

if data[1]==Operator.Dlt then
 self:Warning("Delta operator ($) is deprecated. Recommended to handle variable differences yourself.",trace)
self:Assert(var.depth==0,"Delta operator ($) can not be used on temporary variables",trace)

local sub_op,sub_ty=self:GetOperator("sub",{var.type,var.type},trace)
return function(state)
return sub_op(state,state.GlobalScope[var_name],state.GlobalScope["$".. var_name])
end,sub_ty
 elseif data[1]==Operator.Trg then
 return function(state)
return state.triggerinput==var_name&&1||0
 end,"n"
elseif data[1]==Operator.Imp then
 if self.inputs[3][var_name]then
 return function(state)
return IsValid(state.entity.Inputs[var_name].Src)&&1||0
 end,"n"
elseif self.outputs[3][var_name]then
 return function(state)
local tbl=state.entity.Outputs[var_name].Connected
 local ret=#tbl
 for i=1,ret do
 if!IsValid(tbl[i].Entity)then
 ret=ret - 1
 end
 end
 return ret
 end,"n"
else
 self:Error("Can only use connected (->) operator on inputs or outputs",trace)
end
 end
 end,


[NodeVariant.ExprIndex]=function(self,trace,data)
local expr,expr_ty=self:CompileExpr(data[1])
for i,index in ipairs(data[2])do
 local key,key_ty=self:CompileExpr(index[1])

local op
 if index[2]then
 local ty=self:CheckType(index[2])
op,expr_ty=self:GetOperator("indexget",{expr_ty,key_ty,ty},index[3])
else
 op,expr_ty=self:GetOperator("indexget",{expr_ty,key_ty},index[3])
end

 local handle=expr
 expr=function(state)
return op(state,handle(state),key(state))
end
 end

 return expr,expr_ty
 end,


[NodeVariant.ExprCall]=function(self,trace,data,used_as_stmt)
local name,args,types=data[1],{},{}

if name.value=="changed"&&data[2][1].variant==NodeVariant.ExprIdent&&self.inputs[3][data[2][1].data.value]then
 self:Warning("Use ~ instead of changed() for inputs",trace,{{replace="~".. data[2][1].data.value,at=trace}})
end

 for k,arg in ipairs(data[2])do
 args[k],types[k]=self:CompileExpr(arg)
end

 local arg_sig=table.concat(types)
local fn_data=self:Assert(self:GetFunction(data[1].value,types),"No such function: ".. name.value .. "(".. table.concat(types,", ").. ")",name.trace)
self.scope.data.ops=self.scope.data.ops+fn_data.cost

 self:AssertW(!(used_as_stmt&&fn_data.attrs.nodiscard),"The return value of this function cannot be discarded",trace)

if fn_data.attrs["deprecated"]then
 local value=fn_data.attrs["deprecated"]
self:Warning("Use of deprecated function (".. name.value .. ") "..(type(value)=="string"&&value||""),trace)
end

 if fn_data.attrs["noreturn"]then
 self.scope.data.dead=true
 end

 local nargs=#args
 local user_function=self.user_functions[name.value]&&self.user_functions[name.value][arg_sig]
if user_function then
 if self.strict then
 local fn=user_function.op
 return function(state)
local rargs={}
for k=1,nargs do
 rargs[k]=args[k](state)
end
 return fn(state,rargs,types)
end,fn_data.ret&&(fn_data.ret~=""&&fn_data.ret||nil)
else
 local full_sig=name.value .. "(".. arg_sig .. ")"
return function(state)
local rargs={}
for k=1,nargs do
 rargs[k]=args[k](state)
end

 local fn=state.funcs[full_sig]
if fn then
 return state.funcs[full_sig](state,rargs,types)
else
 state:forceThrow("No such function defined at runtime: ".. full_sig)
end
 end,fn_data.ret&&(fn_data.ret~=""&&fn_data.ret||nil)
end
 elseif fn_data.attrs["legacy"]then
 local fn,largs=fn_data.op,{[1]={},[nargs+2]=types}
for i=1,nargs do
 largs[i+1]={[1]=args[i]}
end
 return function(state)
return fn(state,largs)
end,fn_data.ret&&(fn_data.ret~=""&&fn_data.ret||nil)
else
 local fn=fn_data.op
 return function(state)
local rargs={}
for k=1,nargs do
 rargs[k]=args[k](state)
end

 return fn(state,rargs,types)
end,fn_data.ret&&(fn_data.ret~=""&&fn_data.ret||nil)
end
 end,


[NodeVariant.ExprMethodCall]=function(self,trace,data,used_as_stmt)
local name,args,types=data[2],{},{}
for k,arg in ipairs(data[3])do
 args[k],types[k]=self:CompileExpr(arg)
end

 local arg_sig=table.concat(types)
local meta,meta_type=self:CompileExpr(data[1])

local fn_data=self:Assert(self:GetFunction(name.value,types,meta_type),"No such method: "..(meta_type||"void").. ":".. name.value .. "(".. table.concat(types,", ").. ")",name.trace)
self.scope.data.ops=self.scope.data.ops+fn_data.cost

 self:AssertW(!(used_as_stmt&&fn_data.attrs.nodiscard),"The return value of this function cannot be discarded",trace)

if fn_data.attrs["deprecated"]then
 local value=fn_data.attrs["deprecated"]
self:Warning("Use of deprecated function (".. name.value .. ") "..(type(value)=="string"&&value||""),trace)
end

 local nargs=#args
 local user_method=self.user_methods[meta_type]&&self.user_methods[meta_type][name.value]&&self.user_methods[meta_type][name.value][arg_sig]
if user_method then
 if self.strict then
 local fn=user_method.op
 return function(state)
local rargs={meta(state)}
for k=1,nargs do
 rargs[k+1]=args[k](state)
end
 return fn(state,rargs,types)
end,fn_data.ret&&(fn_data.ret~=""&&fn_data.ret||nil)
else
 local full_sig=name.value .. "(".. meta_type .. ":".. arg_sig .. ")"
return function(state)
local rargs={meta(state)}
for k=1,nargs do
 rargs[k+1]=args[k](state)
end

 local fn=state.funcs[full_sig]
if fn then
 return state.funcs[full_sig](state,rargs,types)
else
 state:forceThrow("No such method defined at runtime: ".. full_sig)
end
 end,fn_data.ret&&(fn_data.ret~=""&&fn_data.ret||nil)
end
 elseif fn_data.attrs["legacy"]then
 local fn,largs=fn_data.op,{[nargs+3]=types,[2]={[1]=meta}}
for k=1,nargs do
 largs[k+2]={[1]=args[k]}
end

 return function(state)
return fn(state,largs)
end,fn_data.ret
 else
 local fn=fn_data.op
 return function(state)
local rargs={meta(state)}
for k=1,nargs do
 rargs[k+1]=args[k](state)
end

 return fn(state,rargs,types)
end,fn_data.ret
 end
 end,


[NodeVariant.ExprDynCall]=function(self,trace,data)
local expr,expr_ty=self:CompileExpr(data[1])

local args,arg_types={},{}
for i,arg in ipairs(data[2])do
 args[i],arg_types[i]=self:CompileExpr(arg)
end

 local ret_type=data[3]&&self:CheckType(data[3])

if expr_ty=="s"then
 self:Warning("String calls are deprecated. Use lambdas instead. This will be an error on @strict in the future.",trace)
self.scope.data.ops=self.scope.data.ops+25

 local type_sig=table.concat(arg_types)
local arg_sig="(".. type_sig .. ")"
local meta_arg_sig=#arg_types>=1&&("(".. arg_types[1].. ":".. table.concat(arg_types,"",2).. ")")||"()"

local nargs=#args
 return function(state)
local rargs={}
for k=1,nargs do
 rargs[k]=args[k](state)
end

 local fn_name=expr(state)
local sig,meta_sig=fn_name .. arg_sig,fn_name .. meta_arg_sig

 local fn=state.funcs[sig]||state.funcs[meta_sig]
if fn then
 check_dyn_call_return(state,state.funcs_ret[sig]||state.funcs_ret[meta_sig],ret_type)

return fn(state,rargs,arg_types)
else
 fn=wire_expression2_funcs[sig]||wire_expression2_funcs[meta_sig]
if fn then
 check_dyn_call_return(state,fn[2],ret_type)

if fn.attributes.legacy then
 local largs={[1]={},[nargs+2]=arg_types}
for i=1,nargs do
 largs[i+1]={[1]=function()return rargs[i]end}
end
 return fn[3](state,largs,arg_types)
else
 return fn[3](state,rargs,arg_types)
end
 else
 for i=nargs,0,-1 do
 local varsig=fn_name .. "(".. type_sig:sub(1,i).. "...)"
local fn=wire_expression2_funcs[varsig]
if fn then
 local r=fn[2]
if r~=ret_type&&!(ret_type==nil&&r=="")then
 state:forceThrow("Mismatching return types. Got "..(r||"void").. ", expected "..(ret_type||"void"))
end

 if fn.attributes.legacy then
 local largs={[1]={},[nargs+2]=arg_types}
for i=1,nargs do
 largs[i+1]={[1]=function()return rargs[i]end}
end
 return fn[3](state,largs,arg_types)
elseif varsig=="array(...)"then
 local i=1
 while i<=#arg_types do
 local ty=arg_types[i]
if BLOCKED_ARRAY_TYPES[ty]then
 table.remove(rargs,i)
table.remove(arg_types,i)
state:forceThrow("Cannot use type ".. ty .. " for argument #".. i .. " in stringcall array creation")
else
 i=i+1
 end
 end
 end

 return fn[3](state,rargs,arg_types)
else
 local varsig=fn_name .. "(".. type_sig:sub(1,i).. "..r)"
local fn=state.funcs[varsig]

if fn then
 for _,ty in ipairs(arg_types)do
 if BLOCKED_ARRAY_TYPES[ty]then
 state:forceThrow("Cannot pass array into variadic array function")
end
 end

 check_dyn_call_return(state,state.funcs_ret[varsig],ret_type)
return fn(state,rargs,arg_types)
else
 local varsig=fn_name .. "(".. type_sig:sub(1,i).. "..t)"
local fn=state.funcs[varsig]
if fn then
 check_dyn_call_return(state,state.funcs_ret[varsig],ret_type)
return fn(state,rargs,arg_types)
end
 end
 end
 end

 state:forceThrow("No such function: ".. fn_name .. arg_sig)
end
 end
 end,ret_type
 elseif expr_ty=="f"then
 local nargs=#args
 local sig=table.concat(arg_types)

return function(state)

local f=expr(state)

if f==nil then
 state:forceThrow("An uninitialized lambda ("..(data[1].data.value||"unknown").. ") was called")
end

 if f.arg_sig~=sig then
 state:forceThrow("Incorrect arguments passed to lambda, expected (".. f.arg_sig .. ") got (".. sig .. ")")
elseif f.ret~=ret_type then
 state:forceThrow("Expected type "..(ret_type||"void").. " from lambda, got "..(f.ret||"void"))
else
 local rargs={}
for k=1,nargs do
 rargs[k]=args[k](state)
end
 return f.fn(rargs)
end
 end,ret_type
 else
 self:Error("Cannot call type of ".. expr_ty,trace)
end
 end,


[NodeVariant.Event]=function(self,trace,data)
self:AssertW(self.scope:IsGlobalScope()||(self.include&&self.scope:Depth()==1),"Events cannot be nested inside of statements, they are compile time constructs. This will become a hard error in the future!",trace)


local name,params=data[1].value,{}
for i,param in ipairs(data[2])do
 local type=param.type&&self:CheckType(param.type)
if!type then
 self:Warning("Use of implicit parameter type is deprecated",param.name.trace,{{replace=param.name.value .. ":number",at=param.name.trace}})
type="n"
end
 params[i]={param.name.value,type}
end

 local event=self:Assert(E2Lib.Env.Events[name],"No such event exists: '".. name .. "'",trace)
if#params>#event.args then
 local extra_arg_types={}
for i=#event.args+1,#params do

 extra_arg_types[#extra_arg_types+1]=params[i][2]
end

 self:Error("Event '".. name .. "' does not take arguments (".. table.concat(extra_arg_types,", ").. ")",trace)
end

 for k,arg in ipairs(event.args)do
 if!params[k]then

 self:Error("Event '".. name .. "' missing argument #".. k .. " of type ".. tostring(arg),trace)
end

 if arg.type~=params[k][2]then
 self:Error("Mismatched event argument: ".. arg.type .. " vs ".. tostring(params[k][2]),trace)
end
 end

 if self.registered_events[name]&&self.registered_events[name][self.include||"__main__"]then
 self:Error("You can only register one event callback per file",trace)
end

 self.registered_events[name]=self.registered_events[name]||{}

local block=self:IsolatedScope(function(scope)
for k,arg in ipairs(event.args)do
 scope:DeclVar(params[k][1],{type=arg.type,initialized=true,trace_if_unused=params[k][3]})
end

 return self:CompileStmt(data[3])
end)

self.registered_events[name][self.include||"__main__"]=function(state,args)
local s_scopes,s_scopeid,s_scope=state.Scopes,state.ScopeID,state.Scope

 local scope={vclk={}}
state.Scopes={[0]=state.GlobalScope,[1]=scope}
state.Scope=scope
 state.ScopeID=1

 for i,param in ipairs(params)do
 scope[param[1]]=args[i]
end

 block(state)

state.Scopes,state.ScopeID,state.Scope=s_scopes,s_scopeid,s_scope
 end

 return nil
 end
}



local function DEFAULT_EQUALS(self,lhs,rhs)
return lhs==rhs&&1||0
end








function Compiler:GetOperator(variant,types,trace)
local fn=wire_expression2_funcs["op:".. variant .. "(".. table.concat(types).. ")"]
if fn then
 self.scope.data.ops=self.scope.data.ops+(fn[4]||2)+(fn.attributes.legacy&&1||0)
return fn[3],fn[2],fn.attributes.legacy,false
 elseif variant=="eq"&&#types==2&&types[1]==types[2]then

 self.scope.data.ops=self.scope.data.ops+1
 return DEFAULT_EQUALS,"n",false,true
 end

 self:Error("No such operator: ".. variant .. " (".. table.concat(types,", ").. ")",trace)
end






function Compiler:GetUserFunction(name,types,method)

local overloads
 if method then
 overloads=self.user_methods[method]
if!overloads then return end
 overloads=overloads[name]
else
 overloads=self.user_functions[name]
end
 if!overloads then return end

 local param_sig=table.concat(types)
if overloads[param_sig]then return overloads[param_sig],false end

 for i=#types,0,-1 do
 local sig=table.concat(types,"",1,i)

local fn=overloads[sig .. "..r"]
if fn then
 for j=i,#types do
 if BLOCKED_ARRAY_TYPES[types[j]]then
 self:Error("Cannot call variadic array function (".. name .. ") with a ".. tostring(types[j]).. " value.",trace)
end
 end
 return fn,true
 end

 fn=overloads[sig .. "..t"]
if fn then return fn,true end
 end
end







function Compiler:GetFunction(name,types,method)
local sig,method_prefix=table.concat(types),method&&(method .. ":")||""

local fn=wire_expression2_funcs[name .. "(".. method_prefix .. sig .. ")"]
if fn then return{op=fn[3],ret=fn[2],args=types,cost=fn[4],attrs=fn.attributes},false,false end

 local fn,variadic=self:GetUserFunction(name,types,method)
if fn then return fn,variadic,true end

 for i=#sig,0,-1 do
 fn=wire_expression2_funcs[name .. "(".. method_prefix .. sig:sub(1,i).. "...)"]
if fn then return{op=fn[3],ret=fn[2],args=types,cost=fn[4],attrs=fn.attributes},true,false end
 end
end

function Compiler:CompileExpr(node)
local op,ty=CompileVisitors[node.variant](self,node.trace,node.data,false)

if ty==nil then
 if node.variant==NodeVariant.ExprDynCall then
 self:Error("Cannot use void in expression position ( Did you mean Call()[type] ? )",node.trace)
else
 self:Error("Cannot use void in expression position",node.trace)
end
 end

 return op,ty
end

function Compiler:CompileStmt(node)
return CompileVisitors[node.variant](self,node.trace,node.data,true)
end



function Compiler:Process(ast)
for var,type in pairs(self.persist[3])do
 self.global_scope:DeclVar(var,{initialized=false,trace_if_unused=self.persist[5][var],type=type})
end

 for var,type in pairs(self.inputs[3])do
 self.global_scope:DeclVar(var,{initialized=true,trace_if_unused=self.inputs[5][var],type=type})
end

 for var,type in pairs(self.outputs[3])do
 self.global_scope:DeclVar(var,{initialized=false,type=type})
end

 return self:CompileStmt(ast)
end
