-- oink.industries
-- lua source: addons/gmod_badges/lua/autorun/sh_badges_init.lua




do
 net.Receive("badges_received",function()
local ply=net.ReadPlayer()

if IsValid(ply)then
 chat.AddText(ply," получил достижение ",Color(255,255,100),net.ReadString())
end
 end)

include("badges/client/cl_badges_list.lua")
end
