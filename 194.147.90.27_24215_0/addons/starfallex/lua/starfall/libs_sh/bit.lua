-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/bit.lua

local checkluatype=SF.CheckLuaType
local math_huge=math.huge
local math_frexp=math.frexp
local math_ldexp=math.ldexp
local math_floor=math.floor
local math_min=math.min
local math_max=math.max
local bit_rshift=bit.rshift






local ss_methods={}
local ss_meta={
__index=ss_methods,
__metatable="StringStream",
__tostring=function(self)
return string.format("Stringstream [%u,%u]",self:tell(),self:size())
end
}
local ss_methods_big=setmetatable({},{__index=ss_methods})
local ss_meta_big={
__index=ss_methods_big,
__metatable="StringStream",
__tostring=function(self)
return string.format("Stringstream [%u,%u]",self:tell(),self:size())
end
}

function SF.StringStream(stream,i,endian)
local ret=setmetatable({
index=1,
subindex=1
},ss_meta)

if stream~=nil then
 checkluatype(stream,TYPE_STRING)
ret:write(stream)
if i~=nil then checkluatype(i,TYPE_NUMBER)ret:seek(i)else ret:seek(1)end
 end
 if endian~=nil then
 checkluatype(endian,TYPE_STRING)
ret:setEndian(endian)
end

 return ret
end



local function PackIEEE754Float(number)
if number==0 then
 return 0x00,0x00,0x00,0x00
 elseif number==math_huge then
 return 0x00,0x00,0x80,0x7F
 elseif number==-math_huge then
 return 0x00,0x00,0x80,0xFF
 elseif number~=number then
 return 0x00,0x00,0xC0,0xFF
 else
 local sign=0x00
 if number<0 then
 sign=0x80
 number=-number
 end
 local mantissa,exponent=math_frexp(number)
exponent=exponent+0x7F
 if exponent<=0 then
 mantissa=math_ldexp(mantissa,exponent - 1)
exponent=0
 elseif exponent>0 then
 if exponent>=0xFF then
 return 0x00,0x00,0x80,sign+0x7F
 elseif exponent==1 then
 exponent=0
 else
 mantissa=mantissa*2 - 1
 exponent=exponent - 1
 end
 end
 mantissa=math_floor(math_ldexp(mantissa,23)+0.5)
return mantissa%0x100,
bit_rshift(mantissa,8)%0x100,
(exponent%2)*0x80+bit_rshift(mantissa,16),
sign+bit_rshift(exponent,1)
end
end
local function UnpackIEEE754Float(b4,b3,b2,b1)
local exponent=(b1%0x80)*0x02+bit_rshift(b2,7)
local mantissa=math_ldexp(((b2%0x80)*0x100+b3)*0x100+b4,-23)
if exponent==0xFF then
 if mantissa>0 then
 return 0/ 0
 else
 if b1>=0x80 then
 return -math_huge
 else
 return math_huge
 end
 end
 elseif exponent>0 then
 mantissa=mantissa+1
 else
 exponent=exponent+1
 end
 if b1>=0x80 then
 mantissa=-mantissa
 end
 return math_ldexp(mantissa,exponent - 0x7F)
end
local function PackIEEE754Double(number)
if number==0 then
 return 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
 elseif number==math_huge then
 return 0x00,0x00,0x00,0x00,0x00,0x00,0xF0,0x7F
 elseif number==-math_huge then
 return 0x00,0x00,0x00,0x00,0x00,0x00,0xF0,0xFF
 elseif number~=number then
 return 0x00,0x00,0x00,0x00,0x00,0x00,0xF8,0xFF
 else
 local sign=0x00
 if number<0 then
 sign=0x80
 number=-number
 end
 local mantissa,exponent=math_frexp(number)
exponent=exponent+0x3FF
 if exponent<=0 then
 mantissa=math_ldexp(mantissa,exponent - 1)
exponent=0
 elseif exponent>0 then
 if exponent>=0x7FF then
 return 0x00,0x00,0x00,0x00,0x00,0x00,0xF0,sign+0x7F
 elseif exponent==1 then
 exponent=0
 else
 mantissa=mantissa*2 - 1
 exponent=exponent - 1
 end
 end
 mantissa=math_floor(math_ldexp(mantissa,52)+0.5)
return mantissa%0x100,
math_floor(mantissa/ 0x100)%0x100,
math_floor(mantissa/ 0x10000)%0x100,
math_floor(mantissa/ 0x1000000)%0x100,
math_floor(mantissa/ 0x100000000)%0x100,
math_floor(mantissa/ 0x10000000000)%0x100,
(exponent%0x10)*0x10+math_floor(mantissa/ 0x1000000000000),
sign+bit_rshift(exponent,4)
end
end
local function UnpackIEEE754Double(b8,b7,b6,b5,b4,b3,b2,b1)
local exponent=(b1%0x80)*0x10+bit_rshift(b2,4)
local mantissa=math_ldexp(((((((b2%0x10)*0x100+b3)*0x100+b4)*0x100+b5)*0x100+b6)*0x100+b7)*0x100+b8,-52)
if exponent==0x7FF then
 if mantissa>0 then
 return 0/ 0
 else
 if b1>=0x80 then
 return -math_huge
 else
 return math_huge
 end
 end
 elseif exponent>0 then
 mantissa=mantissa+1
 else
 exponent=exponent+1
 end
 if b1>=0x80 then
 mantissa=-mantissa
 end
 return math_ldexp(mantissa,exponent - 0x3FF)
end



function ss_methods:setEndian(endian)
local meta=debug.getmetatable(self)
if meta~=ss_meta&&meta~=ss_meta_big then error("Invalid StringStream",2)end

 if endian=="little"then
 debug.setmetatable(self,ss_meta)
elseif endian=="big"then
 debug.setmetatable(self,ss_meta_big)
else
 error("Invalid endian specified",2)
end
end



function ss_methods:write(data)
if self.index>#self then
 self[self.index]=data
 self.index=self.index+1
 self.subindex=1
 else
 local i=1
 local length=#data
 while length>0 do
 if self.index>#self then
 self[self.index]=string.sub(data,i)
self.index=self.index+1
 self.subindex=1
 break
 else
 local cur=self[self.index]
local sublength=math_min(#cur - self.subindex+1,length)
self[self.index]=string.sub(cur,1,self.subindex-1).. string.sub(data,i,i+sublength-1).. string.sub(cur,self.subindex+sublength)
length=length - sublength
 i=i+sublength
 if length>0 then
 self.index=self.index+1
 self.subindex=1
 else
 self.subindex=self.subindex+sublength
 end
 end
 end
 end
end




function ss_methods:read(length)
local ret={}
while length>0 do
 local cur=self[self.index]
if cur then
 if self.subindex==1&&length>=#cur then
 ret[#ret+1]=cur
 self.index=self.index+1
 length=length -#cur
 else
 local sublength=math_min(#cur - self.subindex+1,length)
ret[#ret+1]=string.sub(cur,self.subindex,self.subindex+sublength - 1)
length=length - sublength
 if length>0 then
 self.index=self.index+1
 self.subindex=1
 else
 self.subindex=self.subindex+sublength
 end
 end
 else
 break
 end
 end
 return table.concat(ret)
end



function ss_methods:seek(pos)
if pos<1 then error("Index must be 1 or greater",2)end
 self.index=#self+1
 self.subindex=1

 local length=0
 for i,v in ipairs(self)do
 length=length+#v
 if length>=pos then
 self.index=i
 self.subindex=pos -(length -#v)
break
 end
 end
end



function ss_methods:skip(length)
while length>0 do
 local cur=self[self.index]
if cur then
 local sublength=math_min(#cur - self.subindex+1,length)
length=length - sublength
 self.subindex=self.subindex+sublength
 if self.subindex>#cur then
 self.index=self.index+1
 self.subindex=1
 end
 else
 self.index=#self+1
 self.subindex=1
 break
 end
 end
 while length<0 do
 local cur=self[self.index]
if cur then
 local sublength=math_max(-self.subindex,length)
length=length - sublength
 self.subindex=self.subindex+sublength
 if self.subindex<1 then
 self.index=self.index - 1
 self.subindex=self[self.index]&&#self[self.index]||1
 end
 else
 self.index=1
 self.subindex=1
 break
 end
 end
end



function ss_methods:tell()
local length=0
 for i=1,self.index-1 do
 length=length+#self[i]
end
 return length+self.subindex
end



function ss_methods:size()
local length=0
 for i,v in ipairs(self)do
 length=length+#v
 end
 return length
end



function ss_methods:readUInt8()
return string.byte(self:read(1))
end
function ss_methods_big:readUInt8()
return string.byte(self:read(1))
end



function ss_methods:readUInt16()
local a,b=string.byte(self:read(2),1,2)
return b*0x100+a
end
function ss_methods_big:readUInt16()
local a,b=string.byte(self:read(2),1,2)
return a*0x100+b
end



function ss_methods:readUInt32()
local a,b,c,d=string.byte(self:read(4),1,4)
return d*0x1000000+c*0x10000+b*0x100+a
end
function ss_methods_big:readUInt32()
local a,b,c,d=string.byte(self:read(4),1,4)
return a*0x1000000+b*0x10000+c*0x100+d
end



function ss_methods:readInt8()
local x=self:readUInt8()
if x>=0x80 then x=x - 0x100 end
 return x
end



function ss_methods:readInt16()
local x=self:readUInt16()
if x>=0x8000 then x=x - 0x10000 end
 return x
end



function ss_methods:readInt32()
local x=self:readUInt32()
if x>=0x80000000 then x=x - 0x100000000 end
 return x
end



function ss_methods:readFloat()
return UnpackIEEE754Float(string.byte(self:read(4),1,4))
end
function ss_methods_big:readFloat()
local a,b,c,d=string.byte(self:read(4),1,4)
return UnpackIEEE754Float(d,c,b,a)
end



function ss_methods:readDouble()
return UnpackIEEE754Double(string.byte(self:read(8),1,8))
end
function ss_methods_big:readDouble()
local a,b,c,d,e,f,g,h=string.byte(self:read(8),1,8)
return UnpackIEEE754Double(h,g,f,e,d,c,b,a)
end





function ss_methods:readUntil(byte,trim)
byte=string.char(byte)
local ret={}
for i=self.index,#self do
 local cur=self[self.index]
local find=string.find(cur,byte,self.subindex,true)
if find then
 ret[#ret+1]=string.sub(cur,self.subindex,trim&&(find-1)||find)
self.subindex=find+1
 if self.subindex>#cur then
 self.index=self.index+1
 self.subindex=1
 end
 break
 else
 if self.subindex==1 then
 ret[#ret+1]=cur
 else
 ret[#ret+1]=string.sub(cur,self.subindex)
end
 self.index=self.index+1
 self.subindex=1
 end
 end
 return table.concat(ret)
end



function ss_methods:readString()
return self:readUntil(0,true)
end



function ss_methods:writeInt8(x)
if x==math_huge||x==-math_huge||x~=x then error("Can't convert error float to integer!",2)end
 if x<0 then x=x+0x100 end
 self:write(string.char(x%0x100))
end





ss_methods.writeUInt8=ss_methods.writeInt8



function ss_methods:writeInt16(x)
if x==math_huge||x==-math_huge||x~=x then error("Can't convert error float to integer!",2)end
 if x<0 then x=x+0x10000 end
 self:write(string.char(x%0x100,bit_rshift(x,8)%0x100))
end
function ss_methods_big:writeInt16(x)
if x==math_huge||x==-math_huge||x~=x then error("Can't convert error float to integer!",2)end
 if x<0 then x=x+0x10000 end
 self:write(string.char(bit_rshift(x,8)%0x100,x%0x100))
end





ss_methods.writeUInt16=ss_methods.writeInt16



function ss_methods:writeInt32(x)
if x==math_huge||x==-math_huge||x~=x then error("Can't convert error float to integer!",2)end
 if x<0 then x=x+0x100000000 end
 self:write(string.char(x%0x100,bit_rshift(x,8)%0x100,bit_rshift(x,16)%0x100,bit_rshift(x,24)%0x100))
end
function ss_methods_big:writeInt32(x)
if x==math_huge||x==-math_huge||x~=x then error("Can't convert error float to integer!",2)end
 if x<0 then x=x+0x100000000 end
 self:write(string.char(bit_rshift(x,24)%0x100,bit_rshift(x,16)%0x100,bit_rshift(x,8)%0x100,x%0x100))
end





ss_methods.writeUInt32=ss_methods.writeInt32



function ss_methods:writeFloat(x)
self:write(string.char(PackIEEE754Float(x)))
end
function ss_methods_big:writeFloat(x)
local a,b,c,d=PackIEEE754Float(x)
self:write(string.char(d,c,b,a))
end



function ss_methods:writeDouble(x)
self:write(string.char(PackIEEE754Double(x)))
end
function ss_methods_big:writeDouble(x)
local a,b,c,d,e,f,g,h=PackIEEE754Double(x)
self:write(string.char(h,g,f,e,d,c,b,a))
end



function ss_methods:writeString(str)
self:write(str)
self:write("\0")
end





local function writeEntity(self,instance,e)
local ent=instance.Types.Entity.Unwrap(e)
self:writeInt16(ent:EntIndex())
self:writeInt32(ent:GetCreationID())
end






local function readEntity(self,instance,callback)
local index=self:readUInt16()
local creationindex=self:readUInt32()
if callback~=nil&&CLIENT then
 checkluatype(callback,TYPE_FUNCTION)
if!SF.WaitForEntity:checkCount(128)then SF.Throw("Too many callbacks for entity index!: "..index,2)end
 SF.WaitForEntity:add(index,creationindex,function(ent)
if ent~=nil then ent=instance.WrapObject(ent)end
 instance:runFunction(callback,ent)
end)
else
 return instance.WrapObject(Entity(index))
end
end



function ss_methods:getString()
return table.concat(self)
end






SF.RegisterLibrary("bit")


return function(instance)

local bit_library=instance.Libraries.bit





bit_library.arshift=bit.arshift






bit_library.band=bit.band





bit_library.bnot=bit.bnot






bit_library.bor=bit.bor





bit_library.bswap=bit.bswap






bit_library.bxor=bit.bxor






bit_library.lshift=bit.lshift






bit_library.rol=bit.rol






bit_library.ror=bit.ror






bit_library.rshift=bit_rshift





bit_library.tobit=bit.tobit






bit_library.tohex=bit.tohex









function bit_library.stringstream(stream,i,endian)
local ret=SF.StringStream(stream,i,endian)
function ret:writeEntity(e)
writeEntity(self,instance,e)
end
 function ret:readEntity(callback)
return readEntity(self,instance,callback)
end
 return ret
end




function bit_library.tableToString(t)
checkluatype(t,TYPE_TABLE)
return SF.TableToString(t,instance)
end




function bit_library.stringToTable(s)
checkluatype(s,TYPE_STRING)
return SF.StringToTable(s,instance)
end




function bit_library.compress(s)
checkluatype(s,TYPE_STRING)
if#s>1e8 then SF.Throw("String is too long!")end
 local ret=util.Compress(s)
instance:checkCpu()
return ret
end






function bit_library.decompress(s,maxSize)
checkluatype(s,TYPE_STRING)
if maxSize~=nil then
 checkluatype(maxSize,TYPE_NUMBER)
if maxSize>1e8 then
 SF.Throw("specified maximum size is too large")
end
 else
 maxSize=1e8
 end
 if#s>1e8 then SF.Throw("String is too long!")end
 if#s<=13 then return nil end
 if string.sub(s,6,13)=='\xff\xff\xff\xff\xff\xff\xff\xff'then
 return nil
 end
 local ret=util.Decompress(s,maxSize)
instance:checkCpu()
return ret
end




function bit_library.md5(s)
checkluatype(s,TYPE_STRING)
if#s>1e8 then SF.Throw("String is too long!")end
 local ret=util.MD5(s)
instance:checkCpu()
return ret
end




function bit_library.sha256(s)
checkluatype(s,TYPE_STRING)
if#s>1e8 then SF.Throw("String is too long!")end
 local ret=util.SHA256(s)
instance:checkCpu()
return ret
end




function bit_library.sha1(s)
checkluatype(s,TYPE_STRING)
if#s>1e8 then SF.Throw("String is too long!")end
 local ret=util.SHA1(s)
instance:checkCpu()
return ret
end

end
