-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/vmatrix.lua

local checkluatype=SF.CheckLuaType
local dgetmeta=debug.getmetatable







SF.RegisterType("VMatrix",true,false,FindMetaTable("VMatrix"))


return function(instance)

local vmatrix_methods,vmatrix_meta,wrap,unwrap=instance.Types.VMatrix.Methods,instance.Types.VMatrix,instance.Types.VMatrix.Wrap,instance.Types.VMatrix.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap

local vunwrap1
local aunwrap1
instance:AddHook("initialize",function()
vunwrap1=vec_meta.QuickUnwrap1
 aunwrap1=ang_meta.QuickUnwrap1
end)


local function vwrap2(tbl)
return setmetatable(tbl,vec_meta)
end







function instance.env.Matrix(t,v)
local m
 if t~=nil then
 checkluatype(t,TYPE_TABLE)
if dgetmeta(t)==ang_meta then
 m=Matrix()
m:SetAngles(aunwrap1(t))
else
 m=Matrix(t)
end
 else
 m=Matrix()
end
 if v~=nil then
 m:SetTranslation(vunwrap1(v))
end
 return wrap(m)
end



function vmatrix_meta:__tostring()
return unwrap(self):__tostring()
end



function vmatrix_methods:getAngles()
return awrap(unwrap(self):GetAngles())
end



function vmatrix_methods:getScale()
return vwrap(unwrap(self):GetScale())
end



function vmatrix_methods:getTranslation()
return vwrap(unwrap(self):GetTranslation())
end





function vmatrix_methods:getField(row,column)
return unwrap(self):GetField(row,column)
end




function vmatrix_methods:rotate(ang)
unwrap(self):Rotate(aunwrap1(ang))
end





function vmatrix_methods:getRotatedAroundAxis(axis,ang)
local r=wrap(Matrix())
r:setAxisAngle(axis,ang)
return r*self
end



function vmatrix_methods:getInverse()
return wrap(unwrap(self):GetInverse())
end



function vmatrix_methods:getInverseTR()
return wrap(unwrap(self):GetInverseTR())
end



function vmatrix_methods:getForward()
return vwrap(unwrap(self):GetForward())
end



function vmatrix_methods:getRight()
return vwrap(unwrap(self):GetRight())
end



function vmatrix_methods:getUp()
return vwrap(unwrap(self):GetUp())
end




function vmatrix_methods:setScale(vec)
unwrap(self):SetScale(vunwrap1(vec))
end




function vmatrix_methods:scale(vec)
unwrap(self):Scale(vunwrap1(vec))
end




function vmatrix_methods:scaleTranslation(num)
checkluatype(num,TYPE_NUMBER)
unwrap(self):ScaleTranslation(num)
end




function vmatrix_methods:setAngles(ang)
unwrap(self):SetAngles(aunwrap1(ang))
end




function vmatrix_methods:setTranslation(vec)
unwrap(self):SetTranslation(vunwrap1(vec))
end




function vmatrix_methods:setForward(forward)
unwrap(self):SetForward(vunwrap1(forward))
end




function vmatrix_methods:setRight(right)
unwrap(self):SetRight(vunwrap1(right))
end




function vmatrix_methods:setUp(up)
unwrap(self):SetUp(vunwrap1(up))
end






function vmatrix_methods:setField(row,column,value)
unwrap(self):SetField(row,column,value)
end



function vmatrix_methods:clone()
return wrap(Matrix(unwrap(self)))
end



function vmatrix_methods:unpack()
return unwrap(self):Unpack()
end




function vmatrix_methods:setUnpacked(...)
unwrap(self):SetUnpacked(...)
end




function vmatrix_methods:set(src)
unwrap(self):Set(unwrap(src))
end



function vmatrix_methods:setIdentity()
unwrap(self):Identity()
end



function vmatrix_methods:isIdentity()
return unwrap(self):IsIdentity()
end



function vmatrix_methods:isRotationMatrix()
return unwrap(self):IsRotationMatrix()
end




function vmatrix_methods:invert()
return unwrap(self):Invert()
end



function vmatrix_methods:invertTR()
unwrap(self):InvertTR()
end



function vmatrix_methods:translate(vec)
unwrap(self):Translate(vunwrap1(vec))
end



function vmatrix_methods:toTable()
return unwrap(self):ToTable()
end





function vmatrix_methods:setAxisAngle(axis,ang)
local x,y,z=axis[1],axis[2],axis[3]
local c=math.cos(ang)
local s=math.sin(ang)
local cinv=1 - c

 local xycinv=x*y*cinv
 local xzcinv=x*z*cinv
 local yzcinv=y*z*cinv

 local xs=x*s
 local ys=y*s
 local zs=z*s

 unwrap(self):SetUnpacked(
c+x^2*cinv,xycinv - zs,xzcinv+ys,0,
xycinv+zs,c+y^2*cinv,yzcinv - xs,0,
xzcinv - ys,yzcinv+xs,c+z^2*cinv,0,
0,0,0,1)
end




function vmatrix_methods:getAxisAngle()
local epsilon=0.00001

 local m00,m01,m02,m03,
m10,m11,m12,m13,
m20,m21,m22,m23=unwrap(self):Unpack()

if math.abs(m01-m10)<epsilon&&math.abs(m02-m20)<epsilon&&math.abs(m12-m21)<epsilon then

 if math.abs(m01+m10)<epsilon&&math.abs(m02+m20)<epsilon&&math.abs(m12+m21)<epsilon&&math.abs(m00+m11+m22-3)<epsilon then
 return vwrap2({1,0,0}),0
 end

 local xx=(m00+1)/2
 local yy=(m11+1)/2
 local zz=(m22+1)/2
 local xy=(m01+m10)/4
 local xz=(m02+m20)/4
 local yz=(m12+m21)/4
 if xx>yy&&xx>zz then
 if xx<epsilon then
 return vwrap2({0,0.7071,0.7071}),math.pi
 else
 local x=math.sqrt(xx)
return vwrap2({x,xy/x,xz/x}),math.pi
 end
 elseif yy>zz then
 if yy<epsilon then
 return vwrap2({0.7071,0,0.7071}),math.pi
 else
 local y=math.sqrt(yy)
return vwrap2({y,xy/y,yz/y}),math.pi
 end
 else
 if zz<epsilon then
 return vwrap2({0.7071,0.7071,0}),math.pi
 else
 local z=math.sqrt(zz)
return vwrap2({z,xz/z,yz/z}),math.pi
 end
 end
 end

 local axis={m21 - m12,m02 - m20,m10 - m01}
local s=math.sqrt(axis[1]^2+axis[2]^2+axis[3]^2)
if math.abs(s)<epsilon then s=1 end
 axis[1]=axis[1]/s
 axis[2]=axis[2]/s
 axis[3]=axis[3]/s
 return vwrap2(axis),math.acos(math.max(math.min((m00+m11+m22 - 1)/2,1),-1))
end





function vmatrix_meta.__add(lhs,rhs)
return wrap(unwrap(lhs)+unwrap(rhs))
end





function vmatrix_meta.__sub(lhs,rhs)
return wrap(unwrap(lhs)- unwrap(rhs))
end





function vmatrix_meta.__mul(lhs,rhs)
local rhsmeta=dgetmeta(rhs)
if rhsmeta==vmatrix_meta then
 return wrap(unwrap(lhs)*unwrap(rhs))
elseif rhsmeta==vec_meta then
 return vwrap(unwrap(lhs)*vunwrap1(rhs))
else
 SF.Throw("Matrix must be multiplied with another matrix or vector on right hand side",2)
end
end

end
