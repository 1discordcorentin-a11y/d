-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/character_models/shared/sh_k9_prone.lua
if SERVER then AddCSLuaFile() end

local function isK9(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if PPChar and PPChar.PlayerIsK9 and PPChar.PlayerIsK9(ply) then return true end
    return PPAnimationSafety and PPAnimationSafety.IsK9Model and PPAnimationSafety.IsK9Model(ply) or false
end

PPAnimationSafety=PPAnimationSafety or {}
PPAnimationSafety.ProneGuard=PPAnimationSafety.ProneGuard or {}
local guard=PPAnimationSafety.ProneGuard
guard.isK9=isK9

local function install()
    if not prone or not isfunction(prone.CanEnter) or prone.CanEnter==guard.wrapper then return end
    local original=prone.CanEnter
    guard.wrapper=function(ply,...)
        if guard.isK9(ply) or IsValid(ply) and ply.mvp_phands_animation_playing == true then return false end
        return original(ply,...)
    end
    prone.CanEnter=guard.wrapper
end

hook.Add("prone.CanEnter","PP.K9.NoProne",function(ply)
    if isK9(ply) or IsValid(ply) and ply.mvp_phands_animation_playing == true then return false end
end)

local function restore(ply)
    if isK9(ply) and prone and prone.Exit and ply.IsProne and ply:IsProne() then prone.Exit(ply) end
end

timer.Create("PP.K9.NoProne",.5,0,function()
    install()
    if SERVER then
        for _,ply in ipairs(player.GetAll()) do restore(ply) end
    else
        restore(LocalPlayer())
    end
end)

hook.Add("InitPostEntity","PP.K9.NoProne",install)
hook.Add("OnReloaded","PP.K9.NoProne",install)
timer.Simple(0,install)

hook.Add("OnPlayerChangedTeam","PP.K9.NoProne",function(ply)
    timer.Simple(0,function() restore(ply) end)
end)

