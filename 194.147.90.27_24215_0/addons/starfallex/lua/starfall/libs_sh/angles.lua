-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/angles.lua

local checkluatype=SF.CheckLuaType
local dgetmeta=debug.getmetatable
local Unpack=FindMetaTable("Angle").Unpack
local SetUnpacked=FindMetaTable("Angle").SetUnpacked









SF.RegisterType("Angle",nil,nil,FindMetaTable("Angle"),nil,function(checktype,ang_meta)
return function(ang)
return setmetatable({Unpack(ang)},ang_meta)
end,
function(obj)
checktype(obj,ang_meta,2)
return Angle(obj[1],obj[2],obj[3])
end
end)


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local ang_methods,ang_meta,awrap,unwrap=instance.Types.Angle.Methods,instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local function wrap(tbl)
return setmetatable(tbl,ang_meta)
end

local vunwrap1
instance:AddHook("initialize",function()
vunwrap1=vec_meta.QuickUnwrap1
end)

local function QuickUnwrapper()
local Ang=Angle()
return function(v)SetUnpacked(Ang,v[1],v[2],v[3])return Ang end
end
ang_meta.QuickUnwrap1=QuickUnwrapper()
ang_meta.QuickUnwrap2=QuickUnwrapper()
ang_meta.QuickUnwrap3=QuickUnwrapper()

local unwrap1=ang_meta.QuickUnwrap1








instance.env.Angle=function(p,y,r)
if p~=nil then checkluatype(p,TYPE_NUMBER)else p=0 end
 if y~=nil then checkluatype(y,TYPE_NUMBER)else y=p end
 if r~=nil then checkluatype(r,TYPE_NUMBER)else r=p end
 return wrap({p,y,r})
end




local pyr={p=1,y=2,r=3,pitch=1,yaw=2,roll=3}





function ang_meta.__newindex(t,k,v)
if pyr[k]then
 rawset(t,pyr[k],v)
else
 rawset(t,k,v)
end
end





function ang_meta.__index(t,k)
local method=ang_methods[k]
if method then
 return method
 elseif pyr[k]then
 return rawget(t,pyr[k])
end
end

local table_concat=table.concat



function ang_meta.__tostring(a)
return table_concat(a,' ',1,3)
end





function ang_meta.__mul(a,b)
if isnumber(b)then
 return wrap({a[1]*b,a[2]*b,a[3]*b})
elseif isnumber(a)then
 return wrap({b[1]*a,b[2]*a,b[3]*a})
elseif dgetmeta(a)==ang_meta&&dgetmeta(b)==ang_meta then
 return wrap({a[1]*b[1],a[2]*b[2],a[3]*b[3]})
elseif dgetmeta(a)==ang_meta then
 checkluatype(b,TYPE_NUMBER)
else
 checkluatype(a,TYPE_NUMBER)
end
end





function ang_meta.__div(a,b)
if isnumber(b)then
 return wrap({a[1]/ b,a[2]/ b,a[3]/ b})
elseif isnumber(a)then
 return wrap({a/ b[1],a/ b[2],a/ b[3]})
elseif dgetmeta(a)==ang_meta&&dgetmeta(b)==ang_meta then
 return wrap({a[1]/ b[1],a[2]/ b[2],a[3]/ b[3]})
elseif dgetmeta(a)==ang_meta then
 checkluatype(b,TYPE_NUMBER)
else
 checkluatype(a,TYPE_NUMBER)
end
end



function ang_meta.__unm(a)
return wrap({-a[1],-a[2],-a[3]})
end





function ang_meta.__eq(a,b)
return a[1]==b[1]&&a[2]==b[2]&&a[3]==b[3]
end





function ang_meta.__add(a,b)
return wrap({a[1]+b[1],a[2]+b[2],a[3]+b[3]})
end





function ang_meta.__sub(a,b)
return wrap({a[1]-b[1],a[2]-b[2],a[3]-b[3]})
end



function ang_methods:isZero()
return self[1]==0&&self[2]==0&&self[3]==0
end



function ang_methods:getForward()
return vwrap(unwrap1(self):Forward())
end



function ang_methods:getRight()
return vwrap(unwrap1(self):Right())
end



function ang_methods:getUp()
return vwrap(unwrap1(self):Up())
end






function ang_methods:rotateAroundAxis(v,deg,rad)

if rad then
 checkluatype(rad,TYPE_NUMBER)
deg=math.deg(rad)
else
 checkluatype(deg,TYPE_NUMBER)
end

 local ret=unwrap1(self)
ret:RotateAroundAxis(vunwrap1(v),deg)
return awrap(ret)
end




function ang_methods:round(idp)
self[1]=math.Round(self[1],idp)
self[2]=math.Round(self[2],idp)
self[3]=math.Round(self[3],idp)
end



function ang_methods:clone()
return wrap({self[1],self[2],self[3]})
end




function ang_methods:set(b)
self[1]=b[1]
self[2]=b[2]
self[3]=b[3]
end



function ang_methods:setZero()
self[1]=0
 self[2]=0
 self[3]=0
end




function ang_methods:setP(p)
self[1]=p
 return self
end




function ang_methods:setY(y)
self[2]=y
 return self
end




function ang_methods:setR(r)
self[3]=r
 return self
end

end
