-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/hands/entries/sh_perfecthands_compats.lua
return function(...)
local path = "mvp/packages/perfecthands/sh_package.lua"
if SERVER then AddCSLuaFile(path) end
include(path)

if CLIENT then
    local function isPlayingAnim()
        local ply = LocalPlayer()
        return IsValid(ply) and ply.mvp_phands_animation_playing == true
    end

    hook.Add("VManipPrePlayAnim", "mvp_perfecthands", function() if isPlayingAnim() then return false end end)

    hook.Add("ShouldDisableLegs", "mvp_perfecthands", function() if isPlayingAnim() then return true end end)

    hook.Add("pac_Initialized", "mvp.perfecthands.PAC3", function()
        if not pac or pac.mvp_perfecthands_ResetBonesWrapped or not isfunction(pac.ResetBones) then return end
        local oldResetBones = pac.ResetBones
        pac.mvp_perfecthands_ResetBonesWrapped = true

        function pac.ResetBones(ent)
            if IsValid(ent) and ent.mvp_phands_animation_playing == true then return end
            return oldResetBones(ent)
        end
    end)

    local ShmovmentConvar = GetConVar("cl_luc_headbob")
    if (ShmovmentConvar) then
        local oldShmovment = ShmovmentConvar:GetBool()
        hook.Add("mvp.phands.CameraCreated", "mvp.perfecthands.ShmovmentCompat", function()
            oldShmovment = ShmovmentConvar:GetBool()
            ShmovmentConvar:SetBool(false)
        end)

        hook.Add("mvp.phands.CameraDestroyed", "mvp.perfecthands.ShmovmentCompat", function()
            ShmovmentConvar:SetBool(oldShmovment)
        end)
    end
end

end

