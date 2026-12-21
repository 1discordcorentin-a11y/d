-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_customfog.lua
local fog_culling=CreateClientConVar("classicbox_fogpvsculling","1",true,nil)
local fog_distance=CreateClientConVar("classicbox_fogdistance","8192",true,nil,nil,0,32768)
local r,g,b=129,189,255
local max_distance=0

local function srgb_to_linear(color)
if color<=0.04045 then
 return color/ 12.92
 end

 return((color+0.055)/ 1.055)^2.4
end

local function sky_input(value)
return srgb_to_linear(value/ 255)^(1/ 2.2)
end

local sky_material=CreateMaterial("classicbox_fog","UnlitGeneric",{
["$basetexture"]="color/white",
["$ignorez"]="1"
})

local function CreateFog()
local fog_distance=max_distance>0&&math.min(fog_distance:GetInt(),max_distance)||fog_distance:GetInt()
sky_material:SetVector("$color",Vector(sky_input(r),sky_input(g),sky_input(b)))

net.Start("classicbox_config")
net.WriteBool(true)
net.WriteUInt(fog_culling:GetBool()&&fog_distance||0,16)
net.SendToServer()

if fog_distance>0 then
 hook.Add("PostDraw2DSkyBox","ClassicBox_Fog",function()
render.SetMaterial(sky_material)
render.DrawScreenQuad()
end,PRE_HOOK)

hook.Add("CalcView","ClassicBox_Fog",function(arguments)
local view=arguments[2]||{}
view.zfar=fog_distance

 return view
 end,POST_HOOK_RETURN)

hook.Add("SetupWorldFog","ClassicBox_Fog",function()
render.FogStart(fog_distance - 512)
render.FogEnd(fog_distance)
render.FogColor(r,g,b)
render.FogMaxDensity(1)
render.FogMode(1)

return true
 end)

hook.Add("SetupSkyboxFog","ClassicBox_Fog",function(scale)
render.FogStart((fog_distance - 512)*scale)
render.FogEnd(fog_distance*scale)
render.FogColor(r,g,b)
render.FogMaxDensity(1)
render.FogMode(1)

return true
 end)
else
 hook.Remove("PostDraw2DSkyBox","ClassicBox_Fog")
hook.Remove("CalcView","ClassicBox_Fog")
hook.Remove("SetupWorldFog","ClassicBox_Fog")
hook.Remove("SetupSkyboxFog","ClassicBox_Fog")
end
end

hook.Add("InitPostEntity","ClassicBox_Fog",function()
if fog_distance:GetInt()>0 then
 local fog_color=GetGlobal2Vector("ClassicBox_FogColor",false)

if fog_color then
 r,g,b=fog_color:Unpack()
end

 local fog_distance=GetGlobal2Int("ClassicBox_MaxFogDistance",false)

if fog_distance then
 max_distance=fog_distance
 end

 CreateFog()
end

 cvars.AddChangeCallback("classicbox_fogpvsculling",CreateFog)
cvars.AddChangeCallback("classicbox_fogdistance",CreateFog)
end)
