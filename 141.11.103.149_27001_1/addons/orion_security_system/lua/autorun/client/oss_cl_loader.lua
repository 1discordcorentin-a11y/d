-- oink.industries
-- lua source: addons/orion_security_system/lua/autorun/client/oss_cl_loader.lua
include("orion_security_system/config.lua")
include("orion_security_system/client/cl_oss.lua")

net.Receive("OSS_Reload", function()
	notification.AddLegacy("O.S.S rechargé.", NOTIFY_HINT, 3)
end)

