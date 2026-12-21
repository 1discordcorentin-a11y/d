-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_expression2/base/tokenizer.lua














AddCSLuaFile()

local Trace,Warning,Error=E2Lib.Debug.Trace,E2Lib.Debug.Warning,E2Lib.Debug.Error

local tonumber=tonumber
local string_find,string_gsub,string_sub=string.find,string.gsub,string.sub







local Tokenizer={}
Tokenizer.__index=Tokenizer

function Tokenizer.new()
return setmetatable({},Tokenizer)
end

E2Lib.Tokenizer=Tokenizer


local TokenVariant={
Whitespace=1,

Hexadecimal=2,
Binary=3,
Decimal=4,
Quat=5,
Complex=6,

String=7,

Boolean=8,

Grammar=9,
Operator=10,

Keyword=11,
LowerIdent=12,

Ident=13,
Discard=14,

Constant=15,
}

Tokenizer.Variant=TokenVariant

local VariantLookup={}

for k,v in pairs(TokenVariant)do
 VariantLookup[v]=k
end

Tokenizer.VariantLookup=VariantLookup






local Token={}
Token.__index=Token

Tokenizer.Token=Token







function Token.new(variant,value)
return setmetatable({variant=variant,value=value},Token)
end



function Token:debug()
if self.variant==TokenVariant.Operator then
 return string.format("Token { variant = %s, value = %s, trace = %s }",VariantLookup[self.variant],E2Lib.OperatorNames[self.value],self.trace)
elseif self.variant==TokenVariant.Keyword then
 return string.format("Token { variant = %s, value = %s, trace = %s }",VariantLookup[self.variant],E2Lib.KeywordNames[self.value],self.trace)
elseif self.variant==TokenVariant.Grammar then
 return string.format("Token { variant = %s, value = %s, trace = %s }",VariantLookup[self.variant],E2Lib.GrammarNames[self.value],self.trace)
else
 return string.format("Token { variant = %s, value = %s, trace = %s }",VariantLookup[self.variant],self.value,self.trace)
end
end
Token.__tostring=Token.debug



function Token:display()
if self.variant==TokenVariant.Operator then
 return E2Lib.OperatorNames[self.value]||"unknown?!"
elseif self.variant==TokenVariant.Keyword then
 return E2Lib.KeywordNames[self.value]||"unknown?!"
elseif self.variant==TokenVariant.Grammar then
 return E2Lib.GrammarNames[self.value]||"unknown?!"
else
 return VariantLookup[self.variant]
end
end




function Tokenizer.Execute(code)
local instance=Tokenizer.new()
local tokens=instance:Process(code)

local ok=#instance.errors==0
 return ok,ok&&tokens||instance.errors,instance
end




function Tokenizer:Error(message,trace,quick_fix)
self.errors[#self.errors+1]=Error.new(message,trace||self:GetTrace(),nil,quick_fix)
return false
end




function Tokenizer:Warning(message,trace,quick_fix)
self.warnings[#self.warnings+1]=Warning.new(message,trace||self:GetTrace(),quick_fix)
end

local escapes={
["\\"]="\\",
["\""]="\"",
["a"]="\a",
["b"]="\b",
["f"]="\f",
["n"]="\n",
["r"]="\r",
["t"]="\t",
["v"]="\v",
["0"]="\0"
}

local bit_band=bit.band
local bit_bor=bit.bor
local bit_rshift=bit.rshift
local string_char=string.char
local function toUnicodeChar(v)
if v<0x80 then
 return string_char(v)
elseif v<0x800 then
 return string_char(
bit_bor(0xC0,bit_band(bit_rshift(v,6),0x3F)),
bit_bor(0x80,bit_band(v,0x3F))
)
elseif v<0x10000 then
 return string_char(
bit_bor(0xE0,bit_band(bit_rshift(v,12),0x3F)),
bit_bor(0x80,bit_band(bit_rshift(v,6),0x3F)),
bit_bor(0x80,bit_band(v,0x3F))
)
else
 return string_char(
bit_bor(0xF0,bit_band(bit_rshift(v,18),0x07)),
bit_bor(0x80,bit_band(bit_rshift(v,12),0x3F)),
bit_bor(0x80,bit_band(bit_rshift(v,6),0x3F)),
bit_bor(0x80,bit_band(v,0x3F))
)
end
end


function Tokenizer:Next()
local match=self:ConsumePatternMulti("^%s+")
if match then
 return Token.new(TokenVariant.Whitespace,match)
end

 match=self:ConsumePattern("^0x")
if match then
 local nums=self:ConsumePattern("^%x+")
if nums then
 local val=tonumber(nums,16)
if val then
 return Token.new(TokenVariant.Hexadecimal,val)
end
 end

 return self:Error("Malformed hexadecimal number")
end

 match=self:ConsumePattern("^0b")
if match then
 local nums=self:ConsumePattern("^[0-1]+")
if nums then
 return Token.new(TokenVariant.Binary,tonumber(nums,2))
elseif self:ConsumePattern("^%w+")then
 return self:Error("Malformed binary number")
else
 return self:Error("No valid digits found for number")
end
 end

 match=self:ConsumePattern("^[0-9]+%.?[0-9]*[eE][+-]?[0-9]+")
if match then

 local val=tonumber(match)
if val then
 return Token.new(TokenVariant.Decimal,val)
end

 return self:Error("Malformed decimal number")
end

 match=self:ConsumePattern("^[0-9]+%.?[0-9]*[jk]")
if match then

 if self:ConsumePattern("^[a-zA-Z_]")then
 self:Error("Malformed quaternion literal")
end

 return Token.new(TokenVariant.Quat,match)
end

 match=self:ConsumePattern("^[0-9]+%.?[0-9]*i")
if match then

 if self:ConsumePattern("^[a-zA-Z_]")then
 self:Error("Malformed complex number literal")
end
 return Token.new(TokenVariant.Complex,match)
end

 match=self:ConsumePattern("^[0-9]+%.?[0-9]*")
if match then

 local val=tonumber(match)
if val then
 return Token.new(TokenVariant.Decimal,val)
end

 self:Error("Malformed decimal number")
end

 match=self:ConsumePattern("^[a-z#][a-zA-Z0-9_]*")
if match then

 if E2Lib.KeywordLookup[match]then
 return Token.new(TokenVariant.Keyword,E2Lib.KeywordLookup[match])
elseif match=="true"then
 return Token.new(TokenVariant.Boolean,true)
elseif match=="false"then
 return Token.new(TokenVariant.Boolean,false)
elseif string_sub(match,1,1)~="#"then
 return Token.new(TokenVariant.LowerIdent,match)
end
 end

 match=self:ConsumePattern("^[A-Z][a-zA-Z0-9_]*")
if match then
 return Token.new(TokenVariant.Ident,match)
end

 match=self:ConsumePattern("^_[A-Z0-9_]+")
if match then
 return Token.new(TokenVariant.Constant,match)
end

 if self:At()=="_"then



 self:SkipChar()
return Token.new(TokenVariant.Ident,"_")
end

 if self:At()=="\""then
 self:SkipChar()
local buffer,nbuffer={},0
 while true do
 local m=self:ConsumePatternMulti("^[^\"\\]*[\"\\]")
local line,col=self.line,self.col

 if m then
 nbuffer=nbuffer+1
 buffer[nbuffer]=string_sub(m,1,-2)


if string_sub(m,-1,-1)=="\""then
 break
 else
 local char=self:At()
local esc,err=""


if escapes[char]then
 self:SkipChar()
esc=escapes[char]
elseif char=="u"then
 self:SkipChar()
if self:At()~="{"then err="Unicode escape must begin with {"goto _err end

 esc=self:ConsumePatternMulti("^%b{}")

if!esc then err="Unicode escape must end with }"
elseif#esc==2 then err="Unicode escape cannot be empty"
elseif#esc>8 then err="Unicode escape can only contain up to 6 characters"
else
 esc=string_sub(esc,2,-2)
local illegal=string_find(esc,"%X")
if illegal then
 err="Unicode escape must contain hexadecimal digits"
col=col+illegal+1
 goto _err
 end
 local num=tonumber(esc,16)
if!num then
 err="Unicode escape is invalid"
elseif num<0 then
 err="Unicode escape cannot be negative"
elseif num>=0x10ffff then
 err="Unicode escape cannot be greater than 10ffff"
else
 esc=toUnicodeChar(num)
end
 end
 elseif char=="x"then
 self:SkipChar()
esc=self:ConsumePattern("^%x%x")
if!esc then
 err="Hexadecimal escape expects 2 hex digits"
else
 esc=string_char(tonumber(esc,16)||0)
end
 else
 esc="\\"
self:Warning("Invalid escape ".. "\\".. string_gsub(char,"%G"," "),Trace.new(line,col,self.line,self.col),{{at=Trace.new(self.line,self.col - 1,self.line,self.col),replace=""}})
end

::_err::
if err then
 local tr=Trace.new(line,col,self.line,self.col)
self:ConsumePatternMulti("^.*")
return self:Error(err,tr)
end
 nbuffer=nbuffer+1
 buffer[nbuffer]=esc
 end
 else
 self:ConsumePatternMulti("^.*")
return self:Error("Missing \" to end string")
end
 end

 return Token.new(TokenVariant.String,table.concat(buffer,"",1,nbuffer))
end

 if E2Lib.GrammarLookup[self:At()]then
 local c=self:At()
self:SkipChar()
return Token.new(TokenVariant.Grammar,E2Lib.GrammarLookup[c])
end


 local op=E2Lib.optable[self:At()]

while op do
 if op[2]&&op[2][self:PeekChar()]then
 op=op[2][self:NextChar()]
else
 break
 end
 end

 self:SkipChar()

if op then
 return Token.new(TokenVariant.Operator,E2Lib.OperatorLookup[E2Lib.optable_inv[op[1]]])
end
end


function Tokenizer:At()
return string_sub(self.code,self.pos,self.pos)
end


function Tokenizer:Prev()
return string_sub(self.code,self.pos - 1,self.pos - 1)
end


function Tokenizer:PeekChar()
return string_sub(self.code,self.pos+1,self.pos+1)
end


function Tokenizer:SkipChar()
self.pos=self.pos+1
 self.col=self.col+1
end


function Tokenizer:NextChar()
self.pos=self.pos+1
 self.col=self.col+1

 return string_sub(self.code,self.pos,self.pos)
end

function Tokenizer:ConsumePatternMulti(pattern)
local start,ed=string_find(self.code,pattern,self.pos)
if!start then return end

 local match=string_sub(self.code,start,ed)
local _,newlines=string_gsub(match,"\n","")

if newlines~=0 then
 local final_nl,final_char=string_find(match,"\n[^\n]*$")

self.pos=ed+1
 self.col=final_char - final_nl+1

 self.line=self.line+newlines

 return match
 end



 self.pos=ed+1
 self.col=self.col+(ed - start+1)

return match
end

function Tokenizer:ConsumePattern(pattern)
local start,ed=string_find(self.code,pattern,self.pos)
if!start then return end

 self.pos=ed+1
 self.col=self.col+(ed - start+1)

return string_sub(self.code,start,ed)
end


function Tokenizer:Process(code)
self.pos,self.col,self.line,self.code,self.warnings,self.errors=1,1,1,code,{},{}

local length=#code
 local tokens,ntok,error,nerror={},0,{},0

 local line,col,whitespaced=1,1,false

 function self:GetTrace()
return Trace.new(line,col,self.line,self.col)
end

 while self.pos<=length do
 local tok=self:Next()

if tok==nil then
 nerror=nerror+1
 error[nerror]=self:Prev()
elseif tok~=false then
 if nerror~=0 then
 self:Error("Unexpected symbol '".. table.concat(error,'',1,nerror).. "'",Trace.new(line,col,line,col+nerror))
nerror=0
 end

 if tok.variant==TokenVariant.Whitespace then
 line,col,whitespaced=self.line,self.col,true
 else
 tok.trace=Trace.new(line,col,self.line,self.col)
tok.whitespaced=whitespaced

 line,col=self.line,self.col

 ntok=ntok+1
 tokens[ntok]=tok

 whitespaced=false
 end
 end
 end

 if nerror~=0 then
 self:Error("Unexpected symbol '".. table.concat(error,'',1,nerror).. "'",Trace.new(line,col,line,col+nerror))
end

 return tokens
end
