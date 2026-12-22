-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_pp_remote_view_prone.lua
local function load()
if SERVER then AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_pp_remote_view_prone.lua") end

hook.Add("prone.CanEnter","PP.AirSupport.NoProneInRemoteView",function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("PPAC130_Active",false)
        or ply:GetNW2Bool("PP_SquadView.Fullscreen",false) then return false end
end)

end
load()
return true

