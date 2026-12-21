-- oink.industries
-- lua source: lua/glide/sh_vsweps.lua











Glide.WeaponRegistry=Glide.WeaponRegistry||{}

function Glide.CreateVehicleWeapon(className,data)
local class=Glide.WeaponRegistry[className]
assert(class,"Tried to create invalid weapon class: ".. className)

return setmetatable(data||{},{__index=class})
end

local function ValidateTableKey(tbl,key,expectedType)
local value=tbl[key]

if value==nil then
 return
 end

 local actualType=type(value)

assert(actualType==expectedType,"Invalid type for property '".. key ..
 "' (expected a ".. expectedType .. ", but got a ".. actualType .. ")")
end

local function RunWeaponScript(path,className)
local func=CompileFile(path)
if!func then
 Glide.Print("Failed to load vehicle weapon script '%s'!",className)
return
 end
 func()


VSWEP.ClassName=className


 do
 ValidateTableKey(VSWEP,"Name","string")
ValidateTableKey(VSWEP,"Icon","string")
end


















end

local function RefreshInheritance(className)

if className=="base"then return end


 local class=Glide.WeaponRegistry[className]
local baseClassName=class.Base

 if type(baseClassName)~="string"then
 ErrorNoHalt(className .. ": Invalid base class type! (string expected, got ".. type(baseClassName).. ")\n")
return
 end


 local baseClass=Glide.WeaponRegistry[baseClassName]

if baseClass==nil then
 ErrorNoHalt(className .. ": Invalid base class: ".. baseClassName .. "\n")
return
 end


 class.BaseClass=baseClass


 setmetatable(class,{__index=baseClass})
end

function Glide.ReloadWeaponScript(className)
local path="glide/vsweps/".. className .. ".lua"

if!file.Exists(path,"LUA")then
 Glide.Print("Vehicle weapon script '%s' does not exist!",className)
return
 end

 Glide.PrintDev("Reloading vehicle weapon script '%s'",className)

local registry=Glide.WeaponRegistry


 if registry[className]then

 VSWEP=registry[className]
else

 VSWEP={}
end


 local success=ProtectedCall(RunWeaponScript,path,className)
if success then
 registry[className]=VSWEP
 else
 Glide.Print("Failed to load vehicle weapon script '%s'!",className)
end

 VSWEP=nil
end


function Glide.InitializeVSWEPS()

local files=file.Find("glide/vsweps/*.lua","LUA")

for _,fileName in ipairs(files)do
 Glide.ReloadWeaponScript(string.StripExtension(fileName))
end




 for className,_ in pairs(Glide.WeaponRegistry)do
 RefreshInheritance(className)
end
end





 do
 return
end
