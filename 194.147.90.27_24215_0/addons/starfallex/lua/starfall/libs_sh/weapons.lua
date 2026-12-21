-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/weapons.lua

local checkluatype=SF.CheckLuaType
local ENT_META=FindMetaTable("Entity")
local WEP_META=FindMetaTable("Weapon")







SF.RegisterType("Weapon","entity",nil,WEP_META,"Entity")


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end
local Ent_GetClass,Ent_GetTable,Ent_IsValid=ENT_META.GetClass,ENT_META.GetTable,ENT_META.IsValid
local Wep_Clip1,Wep_Clip2,Wep_GetActivity,Wep_GetHoldType,Wep_GetMaxClip1,Wep_GetMaxClip2,Wep_GetNextPrimaryFire,Wep_GetNextSecondaryFire,Wep_GetPrimaryAmmoType,Wep_GetPrintName,Wep_GetSecondaryAmmoType,Wep_GetWeaponViewModel,Wep_GetWeaponWorldModel,Wep_IsCarriedByLocalPlayer,Wep_IsWeaponVisible,Wep_LastShootTime=WEP_META.Clip1,WEP_META.Clip2,WEP_META.GetActivity,WEP_META.GetHoldType,WEP_META.GetMaxClip1,WEP_META.GetMaxClip2,WEP_META.GetNextPrimaryFire,WEP_META.GetNextSecondaryFire,WEP_META.GetPrimaryAmmoType,WEP_META.GetPrintName,WEP_META.GetSecondaryAmmoType,WEP_META.GetWeaponViewModel,WEP_META.GetWeaponWorldModel,WEP_META.IsCarriedByLocalPlayer,WEP_META.IsWeaponVisible,WEP_META.LastShootTime

local weapon_methods,weapon_meta,wrap,unwrap=instance.Types.Weapon.Methods,instance.Types.Weapon,instance.Types.Weapon.Wrap,instance.Types.Weapon.Unwrap
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap

instance:AddHook("initialize",function()
weapon_meta.__tostring=ent_meta.__tostring
end)





function weapon_methods:clip1()
return Wep_Clip1(unwrap(self))
end




function weapon_methods:maxClip1()
return Wep_GetMaxClip1(unwrap(self))
end




function weapon_methods:clip2()
return Wep_Clip2(unwrap(self))
end




function weapon_methods:maxClip2()
return Wep_GetMaxClip2(unwrap(self))
end




function weapon_methods:getActivity()
return Wep_GetActivity(unwrap(self))
end




function weapon_methods:getHoldType()
return Wep_GetHoldType(unwrap(self))
end




function weapon_methods:getNextPrimaryFire()
return Wep_GetNextPrimaryFire(unwrap(self))
end




function weapon_methods:getNextSecondaryFire()
return Wep_GetNextSecondaryFire(unwrap(self))
end




function weapon_methods:getPrimaryAmmoType()
return Wep_GetPrimaryAmmoType(unwrap(self))
end




function weapon_methods:getSecondaryAmmoType()
return Wep_GetSecondaryAmmoType(unwrap(self))
end




function weapon_methods:isWeaponVisible()
return Wep_IsWeaponVisible(unwrap(self))
end




function weapon_methods:lastShootTime()
return Wep_LastShootTime(unwrap(self))
end




function weapon_methods:getToolMode()
local ent=unwrap(self)
return Ent_GetClass(ent)=="gmod_tool"&&Ent_GetTable(ent).Mode||""
end




function weapon_methods:getViewModel()
return Wep_GetWeaponViewModel(unwrap(self))
end




function weapon_methods:getWorldModel()
return Wep_GetWeaponWorldModel(unwrap(self))
end

 do



 function weapon_methods:getPrintName()
return language.GetPhrase(Wep_GetPrintName(unwrap(self)))
end




 function weapon_methods:isCarriedByLocalPlayer()
return Wep_IsCarriedByLocalPlayer(unwrap(self))
end
end

end
