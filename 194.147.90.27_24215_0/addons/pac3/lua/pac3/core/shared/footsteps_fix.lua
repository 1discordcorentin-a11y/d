-- oink.industries
-- lua source: addons/pac3/lua/pac3/core/shared/footsteps_fix.lua

if game.SinglePlayer()then






























 do
 net.Receive("pac_footstep",function(len)
local ply=net.ReadEntity()
local pos=net.ReadVector()
local snd=net.ReadString()
local vol=net.ReadFloat()

if ply:IsValid()then
 hook.Run("pac_PlayerFootstep",ply,pos,snd,vol)
end
 end)
net.Receive("pac_footstep_request_state_update",function()
net.Start("pac_signal_mute_footstep")
net.WriteBool(LocalPlayer().pac_mute_footsteps)
net.SendToServer()
end)
end
else
 hook.Add("PlayerFootstep","footstep_fix",function(ply,pos,_,snd,vol)
return hook.Run("pac_PlayerFootstep",ply,pos,snd,vol)
end)
end
