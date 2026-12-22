-- oink.industries
-- lua source: addons/script_dev/lua/autorun/client/eyefix.lua
if not _G.C_Material then _G.C_Material=_G.Material end do local a,b,c,d,e=Vector(),Angle(),0,Vector()hook.Add('RenderScene','___',function(f,g,h)a=f b=g c=h d=g:Forward()end)local Vector,Angle=Vector,Angle function EyePos()return Vector(a.x,a.y,a.z)end function EyeAngles()return Angle(b.p,b.y,b.r)end function EyeFov()return c end function EyeVector()return Vector(d.x,d.y,d.z)end function EyeProxy()return e end function SetEyeProxy(f)e=f end end
