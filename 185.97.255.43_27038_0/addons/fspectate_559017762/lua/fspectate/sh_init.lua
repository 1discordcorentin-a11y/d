-- oink.industries
-- lua source: addons/fspectate_559017762/lua/fspectate/sh_init.lua
if not CAMI then return end

CAMI.RegisterPrivilege{
    Name = "FSpectate",
    MinAccess = "operator"
}

CAMI.RegisterPrivilege{
    Name = "FSpectateTeleport",
    MinAccess = "operator"
}
