-- oink.industries
-- lua source: lua/autorun/sh_cpp.lua
CPP=CPP||{}


function CPP.CanTouch(ply,ent)
local owner=CPP.GetOwner(ent)

if owner~=ply then
 if!IsValid(owner)then
 return(ply==ent||CPP.TouchEverything[ply:EntIndex()])&&ply:GetInfoNum("cpp_ignoreworldprops",1)==0
 end

 if ply:GetInfoNum("cpp_ignoreothersprops",0)==0 then
 if ply==ent||CPP.TouchEverything[ply:EntIndex()]then
 return true
 end




 do
 local friends=CPP.Friends[owner:SteamID()]
if friends&&friends[ply:SteamID()]then return true end
 end
 end
 else
 return ply:GetInfoNum("cpp_ignoreyourprops",0)==0
 end
end


hook.Add("CanEditVariable","CPP_CheckPermission",function(ent,ply,key,val,editor)if!CPP.CanTouch(ply,ent)then return false end end)
hook.Add("CanPlayerUnfreeze","CPP_CheckPermission",function(ply,ent)if!CPP.CanTouch(ply,ent)then return false end end)
hook.Add("CanProperty","CPP_CheckPermission",function(ply,property,ent)if!CPP.CanTouch(ply,ent)then return false end end)
hook.Add("CanTool","CPP_CheckPermission",function(ply,tr,toolname,tool,button)if tr.Entity:IsValid()&&!CPP.CanTouch(ply,tr.Entity)then return false end end)
hook.Add("PhysgunPickup","CPP_CheckPermission",function(ply,ent)if!CPP.CanTouch(ply,ent)then return false end end)


CPPI=CPPI||{}
CPPI.CPPI_NOTIMPLEMENTED=-1024
CPPI.CPPI_DEFER=-512

function CPPI:GetName()
return "Classic Prop Protection"
end

function CPPI:GetVersion()
return "1.0"
end

function CPPI:GetInterfaceVersion()
return 1.3
end

local ENTITY=FindMetaTable("Entity")

function ENTITY:CPPIGetOwner()
return CPP.GetOwner(self),CPPI.CPPI_NOTIMPLEMENTED
end


























































hook.Add("Initialize","CPP_RegisterCAMI",function()
if CAMI then
 CAMI.RegisterPrivilege({
Name="CPP_Cleanup",
MinAccess="admin"
})

CAMI.RegisterPrivilege({
Name="CPP_TouchEverything",
MinAccess="admin"
})




end
end)
