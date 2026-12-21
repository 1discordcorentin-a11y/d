-- oink.industries
-- lua source: addons/ulib/lua/ulib/shared/cami_global.lua


















local version=20211019

if CAMI&&CAMI.Version>=version then return end

CAMI=CAMI||{}
CAMI.Version=version













local CAMI_PRIVILEGE={}








function CAMI_PRIVILEGE:HasAccess(actor,target)
end




local usergroups=CAMI.GetUsergroups&&CAMI.GetUsergroups()||{
user={
Name="user",
Inherits="user",
CAMI_Source="Garry's Mod",
},
admin={
Name="admin",
Inherits="user",
CAMI_Source="Garry's Mod",
},
superadmin={
Name="superadmin",
Inherits="admin",
CAMI_Source="Garry's Mod",
}
}




local privileges=CAMI.GetPrivileges&&CAMI.GetPrivileges()||{}








function CAMI.RegisterUsergroup(usergroup,source)
if source then
 usergroup.CAMI_Source=tostring(source)
end
 usergroups[usergroup.Name]=usergroup

 hook.Call("CAMI.OnUsergroupRegistered",nil,usergroup,source)
return usergroup
end











function CAMI.UnregisterUsergroup(usergroupName,source)
if!usergroups[usergroupName]then return false end

 local usergroup=usergroups[usergroupName]
usergroups[usergroupName]=nil

 hook.Call("CAMI.OnUsergroupUnregistered",nil,usergroup,source)

return true
end



function CAMI.GetUsergroups()
return usergroups
end




function CAMI.GetUsergroup(usergroupName)
return usergroups[usergroupName]
end










function CAMI.UsergroupInherits(usergroupName,potentialAncestor)
repeat
 if usergroupName==potentialAncestor then return true end

 usergroupName=usergroups[usergroupName]&&
usergroups[usergroupName].Inherits||
usergroupName
 until!usergroups[usergroupName]||
usergroups[usergroupName].Inherits==usergroupName



 return usergroupName==potentialAncestor||potentialAncestor=="user"
end










function CAMI.InheritanceRoot(usergroupName)
if!usergroups[usergroupName]then return end

 local inherits=usergroups[usergroupName].Inherits
 while inherits~=usergroups[usergroupName].Inherits do
 usergroupName=usergroups[usergroupName].Inherits
 end

 return usergroupName
end







function CAMI.RegisterPrivilege(privilege)
privileges[privilege.Name]=privilege

 hook.Call("CAMI.OnPrivilegeRegistered",nil,privilege)

return privilege
end







function CAMI.UnregisterPrivilege(privilegeName)
if!privileges[privilegeName]then return false end

 local privilege=privileges[privilegeName]
privileges[privilegeName]=nil

 hook.Call("CAMI.OnPrivilegeUnregistered",nil,privilege)

return true
end



function CAMI.GetPrivileges()
return privileges
end




function CAMI.GetPrivilege(privilegeName)
return privileges[privilegeName]
end


local defaultAccessHandler={["CAMI.PlayerHasAccess"]=
function(_,actorPly,privilegeName,callback,targetPly,extraInfoTbl)

if!IsValid(actorPly)then return callback(true,"Fallback.")end

 local priv=privileges[privilegeName]

local fallback=extraInfoTbl&&(
!extraInfoTbl.Fallback&&actorPly:IsAdmin()||
extraInfoTbl.Fallback=="user"&&true||
extraInfoTbl.Fallback=="admin"&&actorPly:IsAdmin()||
extraInfoTbl.Fallback=="superadmin"&&actorPly:IsSuperAdmin())


if!priv then return callback(fallback,"Fallback.")end

 local hasAccess=
priv.MinAccess=="user"||
priv.MinAccess=="admin"&&actorPly:IsAdmin()||
priv.MinAccess=="superadmin"&&actorPly:IsSuperAdmin()

if hasAccess&&priv.HasAccess then
 hasAccess=priv:HasAccess(actorPly,targetPly)
end

 callback(hasAccess,"Fallback.")
end,
["CAMI.SteamIDHasAccess"]=
function(_,_,_,callback)
callback(false,"No information available.")
end
}





















function CAMI.PlayerHasAccess(actorPly,privilegeName,callback,targetPly,
extraInfoTbl)
local hasAccess,reason=nil,nil
 local callback_=callback||function(hA,r)hasAccess,reason=hA,r end

 hook.Call("CAMI.PlayerHasAccess",defaultAccessHandler,actorPly,
privilegeName,callback_,targetPly,extraInfoTbl)

if callback~=nil then return end

 if hasAccess==nil then
 local err=[[The function CAMI.PlayerHasAccess was used to find out
		whether Player %s has privilege "%s", but an admin mod did not give an
		immediate answer!]]
error(string.format(err,
actorPly:IsPlayer()&&actorPly:Nick()||tostring(actorPly),
privilegeName))
end

 return hasAccess,reason
end









function CAMI.GetPlayersWithAccess(privilegeName,callback,targetPly,
extraInfoTbl)
local allowedPlys={}
local allPlys=player.GetAll()
local countdown=#allPlys

 local function onResult(ply,hasAccess,_)
countdown=countdown - 1

 if hasAccess then table.insert(allowedPlys,ply)end
 if countdown==0 then callback(allowedPlys)end
 end

 for _,ply in ipairs(allPlys)do
 CAMI.PlayerHasAccess(ply,privilegeName,
function(...)onResult(ply,...)end,
targetPly,extraInfoTbl)
end
end














function CAMI.SteamIDHasAccess(actorSteam,privilegeName,callback,
targetSteam,extraInfoTbl)
hook.Call("CAMI.SteamIDHasAccess",defaultAccessHandler,actorSteam,
privilegeName,callback,targetSteam,extraInfoTbl)
end










function CAMI.SignalUserGroupChanged(ply,old,new,source)
hook.Call("CAMI.PlayerUsergroupChanged",nil,ply,old,new,source)
end










function CAMI.SignalSteamIDUserGroupChanged(steamId,old,new,source)
hook.Call("CAMI.SteamIDUsergroupChanged",nil,steamId,old,new,source)
end
