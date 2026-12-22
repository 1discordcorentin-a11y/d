-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/afk_system/client/cl_status.lua
if not (PP and PP.UI and PP.UI.Loaded) then include("pp/interface/modules/panels/bootstrap.lua") end
hook.Add("HUDPaint","PP.AFK.PersonalStatus",function()
    local ply=LocalPlayer()
    if not IsValid(ply) or not ply:GetNW2Bool("PP_AFK",false) then return end
    local elapsed=math.floor(math.max(0,CurTime()-ply:GetNW2Float("PP_AFKSince",CurTime())))
    local duration=string.format("%02d:%02d:%02d",math.floor(elapsed/3600),math.floor(elapsed/60)%60,elapsed%60)
    PP.UI.HUD.AFK(duration)
end)
return true

