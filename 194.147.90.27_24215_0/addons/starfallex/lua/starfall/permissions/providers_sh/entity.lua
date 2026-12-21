-- oink.industries
-- lua source: addons/starfallex/lua/starfall/permissions/providers_sh/entity.lua


local owneraccess



local cacheLifetime=CreateConVar("sf_permissions_entity_cachelife","5",{FCVAR_ARCHIVE,FCVAR_REPLICATED},"How long to store successful prop permission checks before checking again")

local ENT_META,PLY_META=FindMetaTable("Entity"),FindMetaTable("Player")
local Ent_GetNWEntity,Ent_GetTable,Ent_IsValid,Ent_SetNWEntity=ENT_META.GetNWEntity,ENT_META.GetTable,ENT_META.IsValid,ENT_META.SetNWEntity
local Ply_IsSuperAdmin,Ply_SteamID64=PLY_META.IsSuperAdmin,PLY_META.SteamID64

local checkOwner,checkCanTool,checkCanPhysgun

if CPPI then
 function SF.Permissions.getOwner(ent)
return ent:CPPIGetOwner()
end

















 do
 function checkOwner(instance,ent)
if ent==instance.player||LocalPlayer()==instance.player then return true end
 if ent:CPPIGetOwner()==instance.player then return true end
 return false,"You're not the owner of this prop"
end
 function checkCanTool(instance,ent)
if ent==instance.player||LocalPlayer()==instance.player then return true end
 if ent:CPPICanTool(instance.player,"starfall_ent_lib")then return true end
 return false,"You can't toolgun this entity"
end
 function checkCanPhysgun(instance,ent)
if ent==instance.player||LocalPlayer()==instance.player then return true end
 if ent:CPPICanPhysgun(instance.player)then return true end
 return false,"You can't physgun this entity"
end
 if!ENT_META.CPPICanTool then checkCanTool=checkOwner end
 if!ENT_META.CPPICanPhysgun then checkCanPhysgun=checkOwner end
 end
else











































































 do
 function SF.Permissions.getOwner(ent)
return Ent_GetTable(ent).SFHoloOwner||Ent_GetNWEntity(ent,"SFPP")
end

 function checkOwner(instance,ent)
if ent==instance.player||LocalPlayer()==instance.player then return true end
 if Ent_GetNWEntity(ent,"SFPP")==instance.player||Ent_GetTable(ent).SFHoloOwner==instance.player then return true end
 return false,"You're not the owner of this prop"
end
 checkCanTool=checkOwner
 checkCanPhysgun=checkOwner
 end
end

local overridesMeta={__mode="k"}

local EntityPermissionCache={
__index={
checkNormal=function(self,instance,ent,checkfunc)
local t=CurTime()
if t<self.timeout then return true end

 local result,reason=checkfunc(instance,ent)
if result then self.timeout=t+cacheLifetime:GetFloat()end
 return result,reason
 end,
checkOverrides=function(self,instance,ent,checkfunc)
local t=CurTime()
if t<self.timeout then return true end

 if table.IsEmpty(self.overrides)then
 self.check=self.checkNormal
 return self:check(instance,ent,checkfunc)
end
 local result,reason
 for overrideInst in pairs(self.overrides)do
 result,reason=checkfunc(overrideInst,ent)
if result then self.timeout=t+cacheLifetime:GetFloat()return true end
 self.overrides[overrideInst]=nil
 end
 return result,reason
 end,
addOverride=function(self,instance)
self.overrides[instance]=true
 self.check=self.checkOverrides
 end,
removeOverride=function(self,instance)
self.overrides[instance]=nil
 if table.IsEmpty(self.overrides)then
 self.check=self.checkNormal
 end
 end
},
__call=function(t)
local ret=setmetatable({
timeout=0,
overrides=setmetatable({},overridesMeta)
},t)
ret.check=ret.checkNormal
 return ret
 end
}
setmetatable(EntityPermissionCache,EntityPermissionCache)

local cacheMeta={__mode="k",__index=function(t,k)local r=EntityPermissionCache()t[k]=r return r end}

local entPermCaches=SF.EntityTable("entPermCache")
getmetatable(entPermCaches).__index=function(t,k)local r=setmetatable({},cacheMeta)t[k]=r return r end

local function check(instance,ent,checkfunc)
if!Ent_IsValid(ent)then return false,"Entity is invalid"end
 if Ply_IsSuperAdmin(instance.player)then return true end
 return entPermCaches[ent][instance]:check(instance,ent,checkfunc)
end

SF.Permissions.registerProvider({
id="entities",
name="Entity Permissions",
settingsoptions={"Owner Only","Can Tool","Can Physgun","Anything"},
defaultsetting=2,
checks={
function(instance,ent)
return check(instance,ent,checkOwner)
end,
function(instance,ent)
return check(instance,ent,checkCanTool)
end,
function(instance,ent)
return check(instance,ent,checkCanPhysgun)
end,
"allow"
}
})
