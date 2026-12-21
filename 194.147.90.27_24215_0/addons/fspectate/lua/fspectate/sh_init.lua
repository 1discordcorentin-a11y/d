-- oink.industries
-- lua source: addons/fspectate/lua/fspectate/sh_init.lua
if!CAMI then return end

CAMI.RegisterPrivilege{
Name="FSpectate",
MinAccess="admin"
}

CAMI.RegisterPrivilege{
Name="FSpectateTeleport",
MinAccess="admin"
}
