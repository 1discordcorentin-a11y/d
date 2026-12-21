-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_expression2/base/debug.lua





AddCSLuaFile()






local Trace={}
Trace.__index=Trace






function Trace.new(start_line,start_col,end_line,end_col)

return setmetatable({start_col=start_col,end_col=end_col,start_line=start_line,end_line=end_line},Trace)
end

function Trace:debug()
return string.format("Trace { start_col: %u, end_col: %u, start_line: %u, end_line: %u }",self.start_col,self.end_col,self.start_line,self.end_line)
end
Trace.__tostring=Trace.debug




function Trace:stitch(other)
return setmetatable({start_col=self.start_col,end_col=other.end_col,start_line=self.start_line,end_line=other.end_line},Trace)
end





local Warning={}
Warning.__index=Warning




function Warning.new(message,trace,quick_fix)
return setmetatable({message=message,trace=trace,quick_fix=quick_fix},Warning)
end

function Warning:debug()
return string.format("Warning { message = %q, trace = %s }",self.message,self.trace)
end

function Warning:display()
return string.format("Warning at line %u, char %u: %q",self.trace.start_line,self.trace.start_col,self.message)
end

Warning.__tostring=Warning.debug








local Error={}
Error.__index=Error





function Error.new(message,trace,userdata,quick_fix)
return setmetatable({message=message,trace=trace,userdata=userdata,quick_fix=quick_fix},Error)
end

function Error:debug()
return string.format("Error { message = %q, trace = %s }",self.message,self.trace)
end

function Error:display()
if self.trace then
 local first
 if self.trace.start_line~=self.trace.end_line then
 first="Error from lines ".. self.trace.start_line .. " to ".. self.trace.end_line
 else
 first="Error at line ".. self.trace.start_line
 end

 return string.format("%s, chars %u to %u: %q",first,self.trace.start_col,self.trace.end_col,self.message)
else
 return self.message
 end
end

Error.__tostring=Error.debug


E2Lib.Debug={
Warning=Warning,
Error=Error,
Trace=Trace
}
