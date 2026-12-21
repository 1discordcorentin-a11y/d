-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/npc.lua

local checkluatype=SF.CheckLuaType
local registerprivilege=SF.Permissions.registerPrivilege
local ENT_META=FindMetaTable("Entity")
local NPC_META=FindMetaTable("NPC")


local lagCompensated














SF.RegisterType("Npc","entity",nil,NPC_META,"Entity")

return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end
local Ent_GetClass,Ent_IsLagCompensated,Ent_IsValid,Ent_Remove,Ent_SetLagCompensated=ENT_META.GetClass,ENT_META.IsLagCompensated,ENT_META.IsValid,ENT_META.Remove,ENT_META.SetLagCompensated
local Npc_AddEntityRelationship,Npc_AddRelationship,Npc_GetEnemy,Npc_Give,Npc_SetLastPosition,Npc_SetSchedule,Npc_SetTarget=NPC_META.AddEntityRelationship,NPC_META.AddRelationship,NPC_META.GetEnemy,NPC_META.Give,NPC_META.SetLastPosition,NPC_META.SetSchedule,NPC_META.SetTarget

local owrap,ounwrap=instance.WrapObject,instance.UnwrapObject
local npc_methods,npc_meta,wrap,unwrap=instance.Types.Npc.Methods,instance.Types.Npc,instance.Types.Npc.Wrap,instance.Types.Npc.Unwrap
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap

local vunwrap1
instance:AddHook("initialize",function()
npc_meta.__tostring=ent_meta.__tostring
 vunwrap1=vec_meta.QuickUnwrap1
end)

instance:AddHook("deinitialize",function()

end)


























































































































































end
