-- oink.industries
-- lua source: addons/gmod_badges/lua/badges/client/cl_badges_list.lua
hook.Add("InitPostEntity","Linux_Badge",function()
if system.IsLinux()then
 net.Start("badges_linuxbadge")
net.SendToServer()
end
end)
