-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/convar.lua

local checkluatype=SF.CheckLuaType
local PLY_META=FindMetaTable("Player")

do
 SF.Permissions.registerPrivilege("convar","Read ConVars","Allows Starfall to read your game settings",{client={}})
end






SF.RegisterLibrary("convar")

return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end
local Ply_GetInfo=PLY_META.GetInfo

local convar_library=instance.Libraries.convar

 do

local function getValidConVar(name)
checkpermission(instance,nil,"convar")
checkluatype(name,TYPE_STRING)

local cvar=GetConVar(name)
if!cvar then SF.Throw("Trying to access non-existent ConVar",3)end
 return cvar
end






function convar_library.exists(name)
checkpermission(instance,nil,"convar")
checkluatype(name,TYPE_STRING)
return GetConVar(name)~=nil
end





function convar_library.getDefault(name)
return getValidConVar(name):GetDefault()
end





function convar_library.getMin(name)
return getValidConVar(name):GetMin()
end





function convar_library.getMax(name)
return getValidConVar(name):GetMax()
end






function convar_library.getBool(name)
return getValidConVar(name):GetBool()
end






function convar_library.getInt(name)
return getValidConVar(name):GetInt()
end





function convar_library.getFloat(name)
return getValidConVar(name):GetFloat()
end





function convar_library.getString(name)
return getValidConVar(name):GetString()
end






function convar_library.getFlags(name)
return getValidConVar(name):GetFlags()
end






function convar_library.hasFlag(name,flag)
checkluatype(flag,TYPE_NUMBER)
return getValidConVar(name):IsFlagSet(flag)
end

end




function convar_library.getUserInfo(name)
checkluatype(name,TYPE_STRING)
do
 checkpermission(instance,name,"convar")
end
 local ply=SERVER&&instance.player||LocalPlayer()
return IsValid(ply)&&Ply_GetInfo(ply,name)||""
end

end
