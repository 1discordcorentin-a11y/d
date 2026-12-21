-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/color.lua

local checkluatype=SF.CheckLuaType
local dgetmeta=debug.getmetatable
local COL_META=FindMetaTable("Color")
local Col_SetUnpacked,Col_Unpack=COL_META.SetUnpacked,COL_META.Unpack

local math_Clamp=math.Clamp
local clamp=function(v)return math_Clamp(v,0,255)end

local bit_rshift=bit.rshift
local hex_to_rgb={
[3]=function(v)return{
bit_rshift(v,8)%0x10*0x11,
bit_rshift(v,4)%0x10*0x11,
v%0x10*0x11,
0xFF
}end,
[4]=function(v)return{
bit_rshift(v,12)%0x10*0x11,
bit_rshift(v,8)%0x10*0x11,
bit_rshift(v,4)%0x10*0x11,
v%0x10*0x11,
}end,
[6]=function(v)return{
bit_rshift(v,16)%0x100,
bit_rshift(v,8)%0x100,
v%0x100,
0xFF
}end,
[8]=function(v)return{
bit_rshift(v,24)%0x100,
bit_rshift(v,16)%0x100,
bit_rshift(v,8)%0x100,
v%0x100
}end,
}










SF.RegisterType("Color",nil,nil,FindMetaTable("Color"),nil,function(checktype,color_meta)
return function(clr)

local r,g,b,a=Col_Unpack(clr)
return setmetatable({tonumber(r)||255,tonumber(g)||255,tonumber(b)||255,tonumber(a)||255},color_meta)
end,
function(obj)
checktype(obj,color_meta,2)
return Color(obj[1],obj[2],obj[3],obj[4])
end
end)


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local color_methods,color_meta,cwrap,unwrap=instance.Types.Color.Methods,instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap
local function wrap(tbl)
return setmetatable(tbl,color_meta)
end

local function QuickUnwrapper()
local Col=Color(255,255,255)
return function(v)Col_SetUnpacked(Col,v[1],v[2],v[3],v[4])return Col end
end
color_meta.QuickUnwrap1=QuickUnwrapper()










function instance.env.Color(r,g,b,a)
if isstring(r)then
 local hex=string.match(r,"^#?(%x+)$")||SF.Throw("Invalid hexadecimal color",2)
local h2r=hex_to_rgb[#hex]
if h2r then
 return wrap(h2r(tonumber(hex,16)))
else
 SF.Throw("Invalid hexadecimal color length",2)
end
 else
 if r~=nil then checkluatype(r,TYPE_NUMBER)else r=255 end
 if g~=nil then checkluatype(g,TYPE_NUMBER)else g=255 end
 if b~=nil then checkluatype(b,TYPE_NUMBER)else b=255 end
 if a~=nil then checkluatype(a,TYPE_NUMBER)else a=255 end
 return wrap({r,g,b,a})
end
end





local rgb={r=1,g=2,b=3,a=4,h=1,s=2,v=3,l=3}




function color_meta.__newindex(t,k,v)
if rgb[k]then
 rawset(t,rgb[k],v)
else
 rawset(t,k,v)
end
end




function color_meta.__index(t,k)
local method=color_methods[k]
if method then
 return method
 elseif rgb[k]then
 return rawget(t,rgb[k])
end
end



function color_meta.__tostring(c)
return c[1].. " ".. c[2].. " ".. c[3].. " ".. c[4]
end



function color_meta.__concat(a,b)
return tostring(a).. tostring(b)
end





function color_meta.__eq(a,b)
return a[1]==b[1]&&a[2]==b[2]&&a[3]==b[3]&&a[4]==b[4]
end





function color_meta.__add(a,b)
return wrap({a[1]+b[1],a[2]+b[2],a[3]+b[3],a[4]+b[4]})
end





function color_meta.__sub(a,b)
return wrap({a[1]-b[1],a[2]-b[2],a[3]-b[3],a[4]-b[4]})
end





function color_meta.__mul(a,b)
if isnumber(b)then
 return wrap({a[1]*b,a[2]*b,a[3]*b,a[4]*b})
elseif isnumber(a)then
 return wrap({b[1]*a,b[2]*a,b[3]*a,b[4]*a})
elseif dgetmeta(a)==color_meta&&dgetmeta(b)==color_meta then
 return wrap({a[1]*b[1],a[2]*b[2],a[3]*b[3],a[4]*b[4]})
elseif dgetmeta(a)==color_meta then
 checkluatype(b,TYPE_NUMBER)
else
 checkluatype(a,TYPE_NUMBER)
end
end





function color_meta.__div(a,b)
if isnumber(b)then
 return wrap({a[1]/ b,a[2]/ b,a[3]/ b,a[4]/ b})
elseif isnumber(a)then
 return wrap({b[1]/ a,b[2]/ a,b[3]/ a,b[4]/ a})
elseif dgetmeta(a)==color_meta&&dgetmeta(b)==color_meta then
 return wrap({a[1]/ b[1],a[2]/ b[2],a[3]/ b[3],a[4]/ b[4]})
elseif dgetmeta(a)==color_meta then
 checkluatype(b,TYPE_NUMBER)
else
 checkluatype(a,TYPE_NUMBER)
end
end




function color_methods:rgbToHSV()
local h,s,v=ColorToHSV(self)
return wrap({h,s,v,255})
end




function color_methods:hsvToRGB()
local rgb=HSVToColor(math.Clamp(self[1]%360,0,360),math.Clamp(self[2],0,1),math.Clamp(self[3],0,1))
return wrap({rgb.r,rgb.g,rgb.b,(rgb.a||255)})
end




function color_methods:toHex(alpha)
if alpha~=nil then checkluatype(alpha,TYPE_BOOL)end
 if alpha then
 return string.format("%02x%02x%02x%02x",self[1],self[2],self[3],self[4])
else
 return string.format("%02x%02x%02x",self[1],self[2],self[3])
end
end




function color_methods:round(idp)
self[1]=math.Round(self[1],idp)
self[2]=math.Round(self[2],idp)
self[3]=math.Round(self[3],idp)
self[4]=math.Round(self[4],idp)
end



function color_methods:clone()
return wrap({self[1],self[2],self[3],self[4]})
end




function color_methods:set(b)
self[1]=b[1]
self[2]=b[2]
self[3]=b[3]
self[4]=b[4]
end




function color_methods:setR(r)
self[1]=r
 return self
end




function color_methods:setG(g)
self[2]=g
 return self
end




function color_methods:setB(b)
self[3]=b
 return self
end




function color_methods:setA(a)
self[4]=a
 return self
end

end
