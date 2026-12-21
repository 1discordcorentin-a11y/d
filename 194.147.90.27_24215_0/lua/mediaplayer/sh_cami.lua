-- oink.industries
-- lua source: lua/mediaplayer/sh_cami.lua



















local privileges={
{
Name="MediaPlayer_ClearCache",
MinAccess="superadmin",
Description="Truncate the mediaplayer_metadata SQL table, clearing all cached media metadata."
},
{
Name="MediaPlayer_Admin",
MinAccess="admin",
Description="Full admin control over any media player (skip, seek, pause, remove, repeat, shuffle, lock, bypass whitelist)"
},
{
Name="MediaPlayer_Skip",
MinAccess="admin",
Description="Skip the currently playing media on any media player"
},
{
Name="MediaPlayer_Seek",
MinAccess="admin",
Description="Seek within the currently playing media on any media player"
},
{
Name="MediaPlayer_Remove",
MinAccess="admin",
Description="Remove any queued media from any media player (not just own)"
},
{
Name="MediaPlayer_QueueControl",
MinAccess="admin",
Description="Toggle repeat, shuffle, and lock on any media player"
},
{
Name="MediaPlayer_BypassWhitelist",
MinAccess="admin",
Description="Bypass media player service whitelist restrictions"
},
}


hook.Add("Initialize","InitMediaPlayerPrivileges",function()
if CAMI then
 for _,priv in ipairs(privileges)do
 CAMI.RegisterPrivilege(priv)
end
 end
end)









function MediaPlayer.PlayerHasPrivilege(ply,privilege)
if!IsValid(ply)then return false end
 if!CAMI then return ply:IsAdmin()end



 local hasAccess=false

 if CAMI.PlayerHasAccess then
 local success,result=pcall(function()
return CAMI.PlayerHasAccess(ply,privilege,function(b)
hasAccess=b
 end)
end)


if success&&result~=nil then
 return result
 end


 if hasAccess then
 return true
 end
 end


 return ply:IsAdmin()
end









function MediaPlayer.PlayerHasAnyPrivilege(ply,privilege)
return MediaPlayer.PlayerHasPrivilege(ply,"MediaPlayer_Admin")||
MediaPlayer.PlayerHasPrivilege(ply,privilege)
end









function MediaPlayer.PlayerHasAnyMediaPrivilege(ply)
if!IsValid(ply)then return false end
 if!CAMI then return ply:IsAdmin()end


 if MediaPlayer.PlayerHasPrivilege(ply,"MediaPlayer_Admin")then return true end


 local granularPrivileges={
"MediaPlayer_Skip",
"MediaPlayer_Seek",
"MediaPlayer_Remove",
"MediaPlayer_QueueControl",
"MediaPlayer_BypassWhitelist",
}

for _,priv in ipairs(granularPrivileges)do
 if MediaPlayer.PlayerHasPrivilege(ply,priv)then
 return true
 end
 end

 return false
end
