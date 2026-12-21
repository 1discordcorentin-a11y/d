-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/material.lua
local checkluatype=SF.CheckLuaType
local dsetmeta=debug.setmetatable
local registerprivilege=SF.Permissions.registerPrivilege


registerprivilege("material.load","Load material","Allows users to load a vmt material.",{client={}})
registerprivilege("material.create","Create material","Allows users to create a new custom material.",{client={}})
registerprivilege("material.imagecreate","Create material from image","Allows users to create a new material from an image file.",{client={}})
registerprivilege("material.urlcreate","Create material from online image","Allows users to create a new material from an online image.",{client={},urlwhitelist={}})
registerprivilege("material.datacreate","Create material from base64 image data","Allows users to create a new material from base64 image data.",{client={}})

local cv_max_data_material_size=CreateConVar("sf_render_maxdatamaterialsize","1000000",{FCVAR_ARCHIVE})


local allowed_shaders={
UnlitGeneric=true,
VertexLitGeneric=true,
Wireframe=true,
Refract_DX90=true,
Water_DX90=true,
Sky_DX9=true,
gmodscreenspace=true,
Modulate_DX9=true,
}

local default_values={
["$alpha"]={"SetInt",1},
["$alphatestreference"]={"SetInt",0},
["$ambientonly"]={"SetInt",0},
["$basemapalphaphongmask"]={"SetInt",0},
["$basetexture"]={"SetUndefined"},
["$basetexturetransform"]={"SetMatrix",Matrix()},
["$blendtintbybasealpha"]={"SetInt",0},
["$blendtintcoloroverbase"]={"SetInt",0},
["$bumpframe"]={"SetInt",0},
["$bumptransform"]={"SetMatrix",Matrix()},
["$cloakcolortint"]={"SetVector",Vector(1.000000,1.000000,1.000000)},
["$cloakfactor"]={"SetFloat",0},
["$cloakpassenabled"]={"SetInt",0},
["$color"]={"SetVector",Vector(1.000000,1.000000,1.000000)},
["$color2"]={"SetVector",Vector(1.000000,1.000000,1.000000)},
["$depthblend"]={"SetInt",0},
["$depthblendscale"]={"SetFloat",50},
["$detail"]={"SetUndefined"},
["$detailblendfactor"]={"SetFloat",1},
["$detailblendmode"]={"SetInt",0},
["$detailframe"]={"SetInt",0},
["$detailscale"]={"SetInt",4},
["$detailtexturetransform"]={"SetMatrix",Matrix()},
["$detailtint"]={"SetVector",Vector(1.000000,1.000000,1.000000)},
["$displacementmap"]={"SetUndefined"},
["$emissiveblendenabled"]={"SetInt",0},
["$emissiveblendscrollvector"]={"SetVector",Vector(0.000000,0.000000,0.000000)},
["$emissiveblendstrength"]={"SetFloat",0},
["$emissiveblendtint"]={"SetVector",Vector(1.000000,1.000000,1.000000)},
["$envmap"]={"SetUndefined"},
["$envmapcontrast"]={"SetFloat",0},
["$envmapframe"]={"SetInt",0},
["$envmapfresnel"]={"SetFloat",0},
["$envmapfresnelminmaxexp"]={"SetVector",Vector(0.000000,0.000000,0.000000)},
["$envmaplightscale"]={"SetFloat",0},
["$envmaplightscaleminmax"]={"SetVector",Vector(0.000000,0.000000,0.000000)},
["$envmapmask"]={"SetUndefined"},
["$envmapmaskframe"]={"SetInt",0},
["$envmapmasktransform"]={"SetMatrix",Matrix()},
["$envmapsaturation"]={"SetFloat",1},
["$envmaptint"]={"SetVector",Vector(1.000000,1.000000,1.000000)},
["$flags"]={"SetInt",201334784},
["$flashlightnolambert"]={"SetInt",0},
["$flashlighttexture"]={"SetUndefined"},
["$flashlighttextureframe"]={"SetInt",0},
["$fleshbordernoisescale"]={"SetFloat",0},
["$fleshbordersoftness"]={"SetFloat",0},
["$fleshbordertint"]={"SetVector",Vector(1.000000,1.000000,1.000000)},
["$fleshborderwidth"]={"SetFloat",0},
["$fleshdebugforcefleshon"]={"SetInt",0},
["$flesheffectcenterradius1"]={"SetVector",Vector(0.000000,0.000000,0.000000)},
["$flesheffectcenterradius2"]={"SetVector",Vector(0.000000,0.000000,0.000000)},
["$flesheffectcenterradius3"]={"SetVector",Vector(0.000000,0.000000,0.000000)},
["$flesheffectcenterradius4"]={"SetVector",Vector(0.000000,0.000000,0.000000)},
["$fleshglobalopacity"]={"SetFloat",0},
["$fleshglossbrightness"]={"SetFloat",0},
["$fleshinteriorenabled"]={"SetInt",0},
["$fleshscrollspeed"]={"SetFloat",0},
["$fleshsubsurfacetint"]={"SetVector",Vector(1.000000,1.000000,1.000000)},
["$frame"]={"SetInt",0},
["$invertphongmask"]={"SetInt",0},
["$lightwarptexture"]={"SetUndefined"},
["$linearwrite"]={"SetInt",0},
["$phong"]={"SetInt",0},
["$phongalbedotint"]={"SetFloat",0},
["$phongboost"]={"SetFloat",0},
["$phongexponent"]={"SetFloat",0},
["$phongexponenttexture"]={"SetUndefined"},
["$phongfresnelranges"]={"SetVector",Vector(0.000000,0.000000,0.000000)},
["$phongtint"]={"SetVector",Vector(0.000000,0.000000,0.000000)},
["$phongwarptexture"]={"SetUndefined"},
["$refractamount"]={"SetFloat",0},
["$rimlight"]={"SetInt",0},
["$rimlightboost"]={"SetFloat",0},
["$rimlightexponent"]={"SetFloat",0},
["$rimmask"]={"SetInt",0},
["$seamless_base"]={"SetInt",0},
["$seamless_detail"]={"SetInt",0},
["$seamless_scale"]={"SetFloat",0},
["$selfillum_envmapmask_alpha"]={"SetInt",0},
["$selfillumfresnel"]={"SetInt",0},
["$selfillumfresnelminmaxexp"]={"SetVector",Vector(0.000000,0.000000,0.000000)},
["$selfillumtint"]={"SetVector",Vector(1.000000,1.000000,1.000000)},
["$separatedetailuvs"]={"SetInt",0},
["$srgbtint"]={"SetVector",Vector(1.000000,1.000000,1.000000)},
["$time"]={"SetInt",0},
["$treesway"]={"SetInt",0},
["$treeswayfalloffexp"]={"SetFloat",1.5},
["$treeswayheight"]={"SetFloat",1000},
["$treeswayradius"]={"SetFloat",300},
["$treeswayscrumblefalloffexp"]={"SetFloat",1},
["$treeswayscrumblefrequency"]={"SetFloat",12},
["$treeswayscrumblespeed"]={"SetFloat",5},
["$treeswayscrumblestrength"]={"SetFloat",10},
["$treeswayspeed"]={"SetFloat",1},
["$treeswayspeedhighwindmultiplier"]={"SetFloat",2},
["$treeswayspeedlerpend"]={"SetFloat",6},
["$treeswayspeedlerpstart"]={"SetFloat",3},
["$treeswaystartheight"]={"SetFloat",0.10000000149012},
["$treeswaystartradius"]={"SetFloat",0.20000000298023},
["$treeswaystatic"]={"SetInt",0},
["$treeswaystrength"]={"SetFloat",10},
}

local material_bank=SF.ResourceHandler("render_usermaterials","user materials",40,"The max number of user created materials",
function(shader,i)
return CreateMaterial("sf_material_".. shader .. "_".. i,shader,{})
end,
function(shader,mat)
if shader=="UnlitGeneric"then
 mat:SetInt("$flags",32816)
end
 end,
function(shader,material)


material:SetFloat("$alpha",1)
material:SetVector("$color",Vector(1,1,1))

for k,v in pairs(default_values)do
 material[v[1]](material,k,v[2])
end
 end
)

local blacklisted_keys={
["$flags2"]=true
}
local function checkkey(key)
checkluatype(key,TYPE_STRING,2)
if blacklisted_keys[string.gsub(string.lower(key),"\x00.*","")]then SF.Throw("Blocked material key: "..key,3)end
end

local function tex2str(t)
for k,v in pairs(t)
do
 if type(v)=="ITexture"
then
 t[k]=v:GetName()
end
 end

 return t
end





SF.RegisterLibrary("material")







SF.RegisterType("Material",true,false,nil,"LockedMaterial")
SF.RegisterType("LockedMaterial",true,false)


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end


local material_library=instance.Libraries.material
local material_methods,material_meta,wrap,unwrap=instance.Types.Material.Methods,instance.Types.Material,instance.Types.Material.Wrap,instance.Types.Material.Unwrap
local lmaterial_methods,lmaterial_meta,lwrap,lunwrap=instance.Types.LockedMaterial.Methods,instance.Types.LockedMaterial,instance.Types.LockedMaterial.Wrap,instance.Types.LockedMaterial.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local col_meta,cwrap,cunwrap=instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap
local matrix_meta,mwrap,munwrap=instance.Types.VMatrix,instance.Types.VMatrix.Wrap,instance.Types.VMatrix.Unwrap

local vunwrap1
instance:AddHook("initialize",function()
vunwrap1=vec_meta.QuickUnwrap1
end)
local usermaterials={}
instance:AddHook("deinitialize",function()
for k in pairs(usermaterials)do
 material_bank:free(instance.player,k,k:GetShader())
end
end)
local materialrt={}






function material_library.load(path)
checkluatype(path,TYPE_STRING)
if string.GetExtensionFromFilename(path)then SF.Throw("The path cannot have an extension",2)end
 checkpermission(instance,path,"material.load")
local m=SF.CheckMaterial(path)
if!m||m:IsError()then SF.Throw("This material doesn't exist or is blacklisted",2)end
 return lwrap(m)
end





function material_library.getTexture(path,texture)
checkluatype(path,TYPE_STRING)
checkluatype(texture,TYPE_STRING)
local tex=Material(path):GetTexture(texture)
if tex then return tex:GetName()end
end




function material_library.getKeyValues(path)
checkluatype(path,TYPE_STRING)
return instance.Sanitize(tex2str(Material(path):GetKeyValues()))
end




function material_library.getName(path)
checkluatype(path,TYPE_STRING)
return Material(path):GetName()
end




function material_library.getShader(path)
checkluatype(path,TYPE_STRING)
return Material(path):GetShader()
end




function material_library.getWidth(path)
checkluatype(path,TYPE_STRING)
return Material(path):Width()
end




function material_library.getHeight(path)
checkluatype(path,TYPE_STRING)
return Material(path):Height()
end






function material_library.getColor(path,x,y)
checkluatype(path,TYPE_STRING)
checkluatype(x,TYPE_NUMBER)
checkluatype(y,TYPE_NUMBER)
return cwrap(Material(path):GetColor(x,y))
end





function material_library.getFloat(path,key)
checkluatype(path,TYPE_STRING)
checkluatype(key,TYPE_STRING)
return Material(path):GetFloat(key)
end





function material_library.getInt(path,key)
checkluatype(path,TYPE_STRING)
checkluatype(key,TYPE_STRING)
return Material(path):GetInt(key)
end





function material_library.getMatrix(path,key)
checkluatype(path,TYPE_STRING)
checkluatype(key,TYPE_STRING)
return mwrap(Material(path):GetMatrix(key))
end





function material_library.getString(path,key)
checkluatype(path,TYPE_STRING)
checkluatype(key,TYPE_STRING)
return Material(path):GetString(key)
end





function material_library.getVector(path,key)
checkluatype(path,TYPE_STRING)
checkluatype(key,TYPE_STRING)
return vwrap(Material(path):GetVector(key))
end





function material_library.getVectorLinear(path,key)
checkluatype(path,TYPE_STRING)
checkluatype(key,TYPE_STRING)
return vwrap(Material(path):GetVectorLinear(key))
end











function material_library.create(shader)
checkluatype(shader,TYPE_STRING)
checkpermission(instance,nil,"material.create")
if!allowed_shaders[shader]then SF.Throw("Tried to use unsupported shader: "..shader,2)end
 local m=material_bank:use(instance.player,shader)
usermaterials[m]=true
 return wrap(m)
end

local image_params={["nocull"]=true,["alphatest"]=true,["mips"]=true,["noclamp"]=true,["smooth"]=true,["ignorez"]=true,["vertexlitgeneric"]=true}





function material_library.createFromImage(path,params)
checkluatype(path,TYPE_STRING)
checkluatype(params,TYPE_STRING)

path=SF.NormalizePath(path)
local ext=string.GetExtensionFromFilename(path)
if ext~="jpg"&&ext~="png"then SF.Throw("Expected a .jpg or .png file",2)end

 if!(file.Exists("materials/".. path,"GAME")||((string.sub(path,1,5)=="data/"||string.sub(path,1,12)=="data_static/")&&file.Exists(path,"GAME")))then
 SF.Throw("The material path is invalid",2)
end

 local paramlist={}
for s in string.gmatch(string.lower(params),"%S+")do
 if!image_params[s]then SF.Throw("Invalid parameter: "..s,2)end
 paramlist[#paramlist+1]=s
 end
 checkpermission(instance,path,"material.imagecreate")
local m=Material(path,table.concat(paramlist," "))
if m:IsError()then SF.Throw("The material path is invalid",2)end
 return lwrap(m)
end


function material_methods:destroy()
local m=unwrap(self)

if materialrt[self]then
 for _,rt_name in ipairs(materialrt[self])do
 if instance.data.render.rendertargets[rt_name]then
 instance.env.render.destroyRenderTarget(rt_name)
end
 end
 materialrt[self]=nil
 end

 material_meta.sf2sensitive[self]=nil
 material_meta.sensitive2sf[m]=nil
 usermaterials[m]=nil
 material_bank:free(instance.player,m,m:GetShader())
end
function lmaterial_methods:destroy()
end




function lmaterial_methods:getName()
return lunwrap(self):GetName()
end




function lmaterial_methods:getShader()
return lunwrap(self):GetShader()
end




function lmaterial_methods:getWidth()
return lunwrap(self):Width()
end




function lmaterial_methods:getHeight()
return lunwrap(self):Height()
end






function lmaterial_methods:getColor(x,y)
checkluatype(x,TYPE_NUMBER)
checkluatype(y,TYPE_NUMBER)
return cwrap(lunwrap(self):GetColor(x,y))
end





function lmaterial_methods:getFloat(key)
checkluatype(key,TYPE_STRING)
return lunwrap(self):GetFloat(key)
end





function lmaterial_methods:getInt(key)
checkluatype(key,TYPE_STRING)
return lunwrap(self):GetInt(key)
end




function lmaterial_methods:getKeyValues()
return instance.Sanitize(tex2str(lunwrap(self):GetKeyValues()))
end





function lmaterial_methods:getMatrix(key)
checkluatype(key,TYPE_STRING)
return mwrap(lunwrap(self):GetMatrix(key))
end





function lmaterial_methods:getString(key)
checkluatype(key,TYPE_STRING)
return lunwrap(self):GetString(key)
end





function lmaterial_methods:getTexture(key)
checkluatype(key,TYPE_STRING)
local tex=lunwrap(self):GetTexture(key)
if tex then return tex:GetName()end
end





function lmaterial_methods:getVector(key)
checkluatype(key,TYPE_STRING)
return vwrap(lunwrap(self):GetVector(key))
end





function lmaterial_methods:getVectorLinear(key)
checkluatype(key,TYPE_STRING)
return vwrap(lunwrap(self):GetVectorLinear(key))
end


function material_methods:recompute()
unwrap(self):Recompute()
end




function material_methods:setFloat(key,v)
checkkey(key)
checkluatype(v,TYPE_NUMBER)
unwrap(self):SetFloat(key,v)
end




function material_methods:setInt(key,v)
checkkey(key)
checkluatype(v,TYPE_NUMBER)
unwrap(self):SetInt(key,v)
end




function material_methods:setMatrix(key,v)
checkkey(key)
unwrap(self):SetMatrix(key,munwrap(v))
end




function material_methods:setString(key,v)
checkkey(key)
checkluatype(v,TYPE_STRING)
unwrap(self):SetString(key,v)
end




function material_methods:setTexture(key,v)
checkkey(key)
checkluatype(v,TYPE_STRING)

unwrap(self):SetTexture(key,v)
end







function material_methods:setTextureURL(key,url,cb,done)
checkkey(key)
checkluatype(url,TYPE_STRING)
if cb~=nil then checkluatype(cb,TYPE_FUNCTION)end
 if done~=nil then checkluatype(done,TYPE_FUNCTION)end

 local m=unwrap(self)
local texture=m:GetTexture(key)
if!(texture&&instance.data.render.validrendertargets[texture:GetName()])then
 local name=self:getName().. key
 instance.env.render.createRenderTarget(name)
self:setTextureRenderTarget(key,name)
texture=instance.data.render.rendertargets[name]

materialrt[self]=materialrt[self]||{}
table.insert(materialrt[self],name)
end

 if#url>cv_max_data_material_size:GetInt()then
 SF.Throw("Texture URL/Data too long!",2)
end

 local _1,_2,prefix=string.find(url,"^(%w-):")
if prefix=="http"||prefix=="https"then
 checkpermission(instance,url,"material.urlcreate")
if#url>2000 then SF.Throw("URL is too long!",2)end
 url=string.gsub(url,"[^%w _~%.%-/:=%?&]",function(str)
return string.format("%%%02X",string.byte(str))
end)
SF.HTTPNotify(instance.player,url)
else
 checkpermission(instance,nil,"material.datacreate")

if!string.match(url,"^(data):image/[%w%+]+;base64,[%w/%+%=]+$")then
 SF.Throw("Texture data isn't proper base64 encoded image.",2)
end
 end

 local callback,donecallback
 if cb then
 callback=function(w,h,layout)
if w then instance:runFunction(cb,self,url,w,h,layout)else instance:runFunction(cb)end
 end
 end
 if done then
 donecallback=function()
instance:runFunction(done,self,url)
end
 end

 SF.G_HttpTextureLoader:request(SF.HttpTextureRequest(url,instance,texture,callback,donecallback))
end




function material_methods:setTextureRenderTarget(key,name)
checkkey(key)
checkluatype(name,TYPE_STRING)

local rt=instance.data.render.rendertargets[name]
if!rt then SF.Throw("Invalid rendertarget: "..name,2)end

 local m=unwrap(self)
m:SetTexture(key,rt)
end



function material_methods:setUndefined(key)
checkkey(key)
unwrap(self):SetUndefined(key)
end




function material_methods:setVector(key,v)
checkkey(key)
unwrap(self):SetVector(key,vunwrap1(v))
end



function material_methods:downloadTexture(key)
checkkey(key)

local texture=unwrap(self):GetTexture(key)||SF.Throw("This material key does not have a texture",2)

texture:Download()
end

end
