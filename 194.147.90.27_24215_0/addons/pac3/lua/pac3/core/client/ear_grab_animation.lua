-- oink.industries
-- lua source: addons/pac3/lua/pac3/core/client/ear_grab_animation.lua

hook.Add("PostGamemodeLoaded","pac_ear_grab_animation",function()
if GAMEMODE.GrabEarAnimation then
 local original_ear_grab_animation=GAMEMODE.GrabEarAnimation
 GAMEMODE.GrabEarAnimation=function(_,ply)
if ply.pac_disable_ear_grab then return end
 return original_ear_grab_animation(_,ply)
end
 end
end)
