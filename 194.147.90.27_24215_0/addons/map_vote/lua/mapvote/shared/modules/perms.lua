-- oink.industries
-- lua source: addons/map_vote/lua/mapvote/shared/modules/perms.lua
MapVote.PermCanConfigure="MapVoteConfigure"
hook.Add("Initialize","RegisterPerms",function()
if!CAMI then return end
 CAMI.RegisterPrivilege{
Name=MapVote.PermCanConfigure,
MinAccess="superadmin"
}
end)
