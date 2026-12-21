-- oink.industries
-- lua source: addons/primitive/lua/starfall/libs_sh/primitive.lua









local CheckLuaType=SF.CheckLuaType
local CheckPerms=SF.Permissions.check
local RegisterPrivilege=SF.Permissions.registerPrivilege










SF.RegisterLibrary("primitive")

return function(instance)

local CheckType=instance.CheckType
local dgetmeta=debug.getmetatable

local ents_methods,ent_meta,unwrap=instance.Types.Entity.Methods,instance.Types.Entity,instance.Types.Entity.Unwrap
local vec_meta,vunwrap=instance.Types.Vector,instance.Types.Vector.Unwrap
local ang_meta,aunwrap=instance.Types.Angle,instance.Types.Angle.Unwrap

local function isValidPrimitive(ent)
return IsValid(ent)&&scripted_ents.IsBasedOn(ent:GetClass(),"primitive_base")
end








function ents_methods:primitiveGetVars()
CheckType(self,ent_meta)

local This=unwrap(self)

if!isValidPrimitive(This)then SF.Throw("Entity is not a valid primitive",2)end

 local ret={}

for name,edit in pairs(This:GetEditingData())do
 ret[name]=edit.typename
 end

 return ret
end






































































end
