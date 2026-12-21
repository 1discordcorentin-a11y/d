-- oink.industries
-- lua source: addons/fspectate/lua/sh_cami.lua











































local version=20150902.1

if CAMI&&CAMI.Version>=version then return end

CAMI=CAMI||{}
CAMI.Version=version






local usergroups=CAMI.GetUsergroups&&CAMI.GetUsergroups()||{
user={
Name="user",
Inherits="user"
},
admin={
Name="admin",
Inherits="user"
},
superadmin={
Name="superadmin",
Inherits="admin"
}
}






local privileges=CAMI.GetPrivileges&&CAMI.GetPrivileges()||{}





















function CAMI.RegisterUsergroup(usergroup,source)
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




















function CAMI.UsergroupInherits(usergroupName1,usergroupName2)
repeat
 if usergroupName1==usergroupName2 then return true end

 usergroupName1=usergroups[usergroupName1]&&
usergroups[usergroupName1].Inherits||
usergroupName1
 until!usergroups[usergroupName1]||
usergroups[usergroupName1].Inherits==usergroupName1



 return usergroupName1==usergroupName2||usergroupName2=="user"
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
function(_,actorPly,privilegeName,callback,_,extraInfoTbl)

if!IsValid(actorPly)then return callback(true,"Fallback.")end

 local priv=privileges[privilegeName]

local fallback=extraInfoTbl&&(
!extraInfoTbl.Fallback&&actorPly:IsAdmin()||
extraInfoTbl.Fallback=="user"&&true||
extraInfoTbl.Fallback=="admin"&&actorPly:IsAdmin()||
extraInfoTbl.Fallback=="superadmin"&&actorPly:IsSuperAdmin())


if!priv then return callback(fallback,"Fallback.")end

 callback(
priv.MinAccess=="user"||
priv.MinAccess=="admin"&&actorPly:IsAdmin()||
priv.MinAccess=="superadmin"&&actorPly:IsSuperAdmin()
,"Fallback.")
end,
["CAMI.SteamIDHasAccess"]=
function(_,_,_,callback)
callback(false,"No information available.")
end
}
function CAMI.PlayerHasAccess(actorPly,privilegeName,callback,targetPly,
extraInfoTbl)
hook.Call("CAMI.PlayerHasAccess",defaultAccessHandler,actorPly,
privilegeName,callback,targetPly,extraInfoTbl)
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

 for _,ply in pairs(allPlys)do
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
