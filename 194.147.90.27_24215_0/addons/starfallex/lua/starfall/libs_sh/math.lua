-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/math.lua

local checkluatype=SF.CheckLuaType








SF.RegisterLibrary("math")

return function(instance)

local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap

local vunwrap1,vunwrap2,vunwrap3
local aunwrap1,aunwrap2
instance:AddHook("initialize",function()
vunwrap1,vunwrap2,vunwrap3=vec_meta.QuickUnwrap1,vec_meta.QuickUnwrap2,vec_meta.QuickUnwrap3
 aunwrap1,aunwrap2=ang_meta.QuickUnwrap1,ang_meta.QuickUnwrap2
end)

local math_library=instance.Libraries.math





math_library.abs=math.abs





math_library.sign=math.Sign





math_library.acos=math.acos






math_library.angleDifference=math.AngleDifference







math_library.approach=math.Approach







math_library.approachAngle=math.ApproachAngle





math_library.asin=math.asin





math_library.atan=math.atan






math_library.atan2=math.atan2





math_library.binToInt=math.BinToInt








math_library.calcBSplineN=math.calcBSplineN





math_library.ceil=math.ceil







math_library.clamp=math.Clamp





math_library.cos=math.cos





math_library.cosh=math.cosh





math_library.deg=math.deg








math_library.distance=math.Distance







math_library.easeInOut=math.EaseInOut





math_library.exp=math.exp





math_library.floor=math.floor






math_library.fmod=math.fmod






math_library.frexp=math.frexp

math_library.huge=math.huge





math_library.intToBin=math.IntToBin






math_library.ldexp=math.ldexp







math_library.log=math.log





math_library.log10=math.log10





math_library.max=math.max





math_library.min=math.Min






math_library.modf=math.modf





math_library.normalizeAngle=math.NormalizeAngle

math_library.pi=math.pi

math_library.tau=math.tau






math_library.pow=math.pow





math_library.factorial=math.Factorial





math_library.rad=math.rad






math_library.rand=math.Rand








math_library.random=math.random









math_library.remap=math.Remap






math_library.round=math.Round





math_library.sin=math.sin





math_library.sinh=math.sinh





math_library.sqrt=math.sqrt





math_library.tan=math.tan





math_library.tanh=math.tanh







math_library.timeFraction=math.TimeFraction






math_library.truncate=math.Truncate







function math_library.bSplinePoint(tDiff,tPoints,tMax)
return vwrap(math.BSplinePoint(tDiff,instance.Unsanitize(tPoints),tMax))
end







function math_library.lerp(t,from,to)
checkluatype(t,TYPE_NUMBER)
checkluatype(from,TYPE_NUMBER)
checkluatype(to,TYPE_NUMBER)
return Lerp(t,from,to)
end







function math_library.lerpAngle(ratio,from,to)
checkluatype(ratio,TYPE_NUMBER)
return awrap(LerpAngle(ratio,aunwrap1(from),aunwrap2(to)))
end







function math_library.lerpVector(ratio,from,to)
checkluatype(ratio,TYPE_NUMBER)
return vwrap(LerpVector(ratio,vunwrap1(from),vunwrap2(to)))
end








function math_library.distanceToLine(lineStart,lineEnd,pointPos)
local nearDist,nearPoint,startDist=util.DistanceToLine(vunwrap1(lineStart),vunwrap2(lineEnd),vunwrap3(pointPos))
return nearDist,vwrap(nearPoint),startDist
end







function math_library.bezierVector(r,v1,v2,v3)
local ri=1-r
 local c1=ri^2
 local c2=2*ri*r
 local c3=r^2
 return setmetatable({
c1*v1[1]+c2*v2[1]+c3*v3[1],
c1*v1[2]+c2*v2[2]+c3*v3[2],
c1*v1[3]+c2*v2[3]+c3*v3[3]}
,instance.Types.Vector)
end








function math_library.bezierVectorCubic(r,v1,v2,v3,v4)
local r2=r*r
 local ri=1 - r
 local ri2=ri*ri

 local c1=ri2*ri
 local c2=3*ri2*r
 local c3=3*ri*r2
 local c4=r2*r

 return setmetatable({
c1*v1[1]+c2*v2[1]+c3*v3[1]+c4*v4[1],
c1*v1[2]+c2*v2[2]+c3*v3[2]+c4*v4[2],
c1*v1[3]+c2*v2[3]+c3*v3[3]+c4*v4[3]}
,instance.Types.Vector)
end







function math_library.sharedRandom(uniqueName,Min,Max,additionalSeed)
checkluatype(uniqueName,TYPE_STRING)
if additionalSeed~=nil then checkluatype(additionalSeed,TYPE_NUMBER)end
 return util.SharedRandom(uniqueName,Min,Max,additionalSeed)
end





math_library.easeInBack=math.ease.InBack





math_library.easeInBounce=math.ease.InBounce





math_library.easeInCirc=math.ease.InCirc





math_library.easeInCubic=math.ease.InCubic





math_library.easeInElastic=math.ease.InElastic





math_library.easeInExpo=math.ease.InExpo





math_library.easeInOutBack=math.ease.InOutBack





math_library.easeInOutBounce=math.ease.InOutBounce





math_library.easeInOutCirc=math.ease.InOutCirc





math_library.easeInOutCubic=math.ease.InOutCubic





math_library.easeInOutElastic=math.ease.InOutElastic





math_library.easeInOutExpo=math.ease.InOutExpo





math_library.easeInOutQuad=math.ease.InOutQuad





math_library.easeInOutQuart=math.ease.InOutQuart





math_library.easeInOutQuint=math.ease.InOutQuint





math_library.easeInOutSine=math.ease.InOutSine





math_library.easeInQuad=math.ease.InQuad





math_library.easeInQuart=math.ease.InQuart





math_library.easeInQuint=math.ease.InQuint





math_library.easeInSine=math.ease.InSine





math_library.easeOutBack=math.ease.OutBack





math_library.easeOutBounce=math.ease.OutBounce





math_library.easeOutCirc=math.ease.OutCirc





math_library.easeOutCubic=math.ease.OutCubic





math_library.easeOutElastic=math.ease.OutElastic





math_library.easeOutExpo=math.ease.OutExpo





math_library.easeOutQuad=math.ease.OutQuad





math_library.easeOutQuart=math.ease.OutQuart





math_library.easeOutQuint=math.ease.OutQuint





math_library.easeOutSine=math.ease.OutSine





function math_library.mean(numbers)
checkluatype(numbers,TYPE_TABLE)

local sum=0

 for i=1,#numbers do
 sum=sum+numbers[i]
end

 return sum/#numbers
end







function math_library.unitConversion(to,from)
return to/(from||1)
end

end
