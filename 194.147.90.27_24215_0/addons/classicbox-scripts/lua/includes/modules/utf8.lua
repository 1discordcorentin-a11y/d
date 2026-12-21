-- oink.industries
-- lua source: addons/classicbox-scripts/lua/includes/modules/utf8.lua
local string_byte=string.byte
local string_char=string.char
local string_sub=string.sub
local table_concat=table.concat
local math_max=math.max
local bit_band=bit.band
local bit_bor=bit.bor
local bit_lshift=bit.lshift
local bit_rshift=bit.rshift
local select=select
local ipairs=ipairs
local unpack=unpack
local error=error

module("utf8")





charpattern="[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*"





local function str_rel_to_abs(str,start_pos,end_pos)
local length=#str

 start_pos=start_pos>0&&start_pos||math_max(length+start_pos+1,1)

if start_pos<1||start_pos>length+1 then
 error("bad index to string (out of range)",3)
end

 if end_pos==nil then
 return start_pos
 end

 end_pos=end_pos>0&&end_pos||math_max(length+end_pos+1,1)

if end_pos<1||end_pos>length+1 then
 error("bad index to string (out of range)",3)
end

 return start_pos,end_pos
end






local function decode(str,index)
local byte_1,byte_2,byte_3,byte_4=string_byte(str,index,index+3)


if byte_1==nil then
 return nil
 end


 if byte_1<0x80 then
 return byte_1,1
 end


 if byte_1<0xC2||byte_1>0xF4 then
 return nil
 end


 if byte_2==nil||byte_2<0x80||byte_2>0xBF then
 return nil
 end


 if byte_1<0xE0 then
 return bit_bor(bit_lshift(bit_band(byte_1,0x1F),6),bit_band(byte_2,0x3F)),2
 end


 if(byte_1==0xE0&&byte_2<0xA0)||(byte_1==0xED&&byte_2>0x9F)||(byte_1==0xF0&&byte_2<0x90)||(byte_1==0xF4&&byte_2>0x8F)then
 return nil
 end

 if byte_3==nil||byte_3<0x80||byte_3>0xBF then
 return nil
 end


 if byte_1<0xF0 then
 return bit_bor(bit_lshift(bit_band(byte_1,0x0F),12),bit_lshift(bit_band(byte_2,0x3F),6),bit_band(byte_3,0x3F)),3
 end

 if byte_4==nil||byte_4<0x80||byte_4>0xBF then
 return nil
 end


 return bit_bor(bit_lshift(bit_band(byte_1,0x07),18),bit_lshift(bit_band(byte_2,0x3F),12),bit_lshift(bit_band(byte_3,0x3F),6),bit_band(byte_4,0x3F)),4
end




local function encode(value)
if value<0x80 then
 return string_char(value)
elseif value<0x800 then
 return string_char(
bit_bor(0xC0,bit_band(bit_rshift(value,6),0x1F)),
bit_bor(0x80,bit_band(value,0x3F))
)
elseif value<0x10000 then
 return string_char(
bit_bor(0xE0,bit_band(bit_rshift(value,12),0x0F)),
bit_bor(0x80,bit_band(bit_rshift(value,6),0x3F)),
bit_bor(0x80,bit_band(value,0x3F))
)
else
 return string_char(
bit_bor(0xF0,bit_band(bit_rshift(value,18),0x07)),
bit_bor(0x80,bit_band(bit_rshift(value,12),0x3F)),
bit_bor(0x80,bit_band(bit_rshift(value,6),0x3F)),
bit_bor(0x80,bit_band(value,0x3F))
)
end
end




function char(...)

if select("#",...)==1 then
 local value=...

if value==nil then
 return ""
end

 if value<0||value>0x10FFFF||(value>=0xD800&&value<=0xDFFF)then
 error("bad argument #1 to char (out of range)",2)
end

 return encode(value)
end

 local buf={}

for key,value in ipairs({...})do
 if value<0||value>0x10FFFF||(value>=0xD800&&value<=0xDFFF)then
 error("bad argument #".. key .. " to char (out of range)",2)
end

 buf[key]=encode(value)
end

 return table_concat(buf)
end





function codes(str)
local index=1
 local length=#str

 return function()

if index>length then
 return nil
 end

 local code_point,sequence_length=decode(str,index)

if code_point==nil then
 error("invalid UTF-8 code",2)
end

 local start_pos=index
 index=index+sequence_length

 return start_pos,code_point
 end
end





function codepoint(str,start_pos,end_pos)
start_pos,end_pos=str_rel_to_abs(str,start_pos||1,end_pos||start_pos||1)

local code_point,sequence_length=decode(str,start_pos)

if code_point==nil then
 error("invalid UTF-8 code",2)
end


 local seq_end_pos=start_pos+sequence_length - 1

 if seq_end_pos>=end_pos then
 return code_point
 end

 local ret={code_point}
local count=1

 repeat
 start_pos=seq_end_pos+1

 code_point,sequence_length=decode(str,start_pos)

if code_point==nil then
 error("invalid UTF-8 code",2)
end

 seq_end_pos=start_pos+sequence_length - 1

 count=count+1
 ret[count]=code_point
 until seq_end_pos>=end_pos

 return unpack(ret,1,count)
end





function len(str,start_pos,end_pos)
start_pos,end_pos=str_rel_to_abs(str,start_pos||1,end_pos||-1)

local length=#str
 local count=0

 while end_pos>=start_pos&&start_pos<=length do
 local code_point,sequence_length=decode(str,start_pos)


if code_point==nil then
 return false,start_pos
 end


 start_pos=start_pos+sequence_length


 count=count+1
 end

 return count
end






function offset(str,n,start_pos)
local length=#str

 if start_pos&&(start_pos>length||-start_pos>length||start_pos==0)then
 error("bad index to string (out of range)",2)
end

 local pos=(n>=0)&&1||length
 pos=str_rel_to_abs(str,start_pos||pos)


if start_pos==nil&&n<0 then
 while pos>1&&decode(str,pos)==nil do
 pos=pos - 1
 end
 end


 if n==0 then
 while pos>0&&decode(str,pos)==nil do
 pos=pos - 1
 end

 return pos
 end




 local _,sequence_length=decode(str,pos)

if sequence_length==nil then
 error("initial position is a continuation byte",2)
end


 if n<0 then
 for _=1,-n do
 pos=pos - 1

 while pos>0&&decode(str,pos)==nil do
 pos=pos - 1
 end

 if pos<1 then
 return nil
 end
 end

 return pos
 end


 for _=1,n do

 pos=pos+sequence_length

 while pos<=length do
 _,sequence_length=decode(str,pos)

if sequence_length~=nil then
 break
 end

 pos=pos+1
 end

 if pos>length then
 return nil
 end
 end

 return pos
end





function force(str)
local length=#str


 if length==0 then
 return str
 end

 local buf={}
local count=0

 local cur_pos=1
 local valid_start=1

 while cur_pos<=length do
 local code_point,sequence_length=decode(str,cur_pos)

if code_point==nil then
 if valid_start<cur_pos then
 count=count+1
 buf[count]=string_sub(str,valid_start,cur_pos - 1)
end

 count=count+1
 buf[count]="\xEF\xBF\xBD"

cur_pos=cur_pos+1
 valid_start=cur_pos
 else
 cur_pos=cur_pos+sequence_length
 end
 end

 if count==0 then
 return str
 end

 if valid_start<=length then
 count=count+1
 buf[count]=string_sub(str,valid_start,length)
end

 return table_concat(buf)
end




function sub(str,char_start,char_end)
local length=#str


 if char_start<0||(char_end~=nil&&char_end<0)then
 local count=0
 local pos=1

 while pos<=length do
 local code_point,sequence_length=decode(str,pos)

if code_point==nil then
 error("invalid UTF-8 code",2)
end

 pos=pos+sequence_length
 count=count+1
 end

 if char_start<0 then
 char_start=math_max(char_start+count+1,0)
end

 if char_end~=nil&&char_end<0 then
 char_end=math_max(char_end+count+1,0)
end
 end


 if char_start<1 then
 char_start=1
 end

 if char_end~=nil&&char_end<char_start then
 return ""
end

 local start_byte=nil
 local count=0
 local pos=1

 while pos<=length do
 local code_point,sequence_length=decode(str,pos)

if code_point==nil then
 error("invalid UTF-8 code",2)
end

 count=count+1

 if count==char_start then
 start_byte=pos
 end

 if count==char_end then
 return string_sub(str,start_byte,pos+sequence_length - 1)
end

 pos=pos+sequence_length
 end

 if start_byte==nil then
 return ""
end

 return string_sub(str,start_byte,length)
end




function GetChar(str,index)
return sub(str,index,index)
end
