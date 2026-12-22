-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_night_vision.lua
local V=PP.UI.Vision
V.NightVisionState=V.NightVisionState or {}
local state=V.NightVisionState

function V.NightVisionSource(ply)
    if PPGM and PPGM.EMP and PPGM.EMP.LocalActive() then return end
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
    if ply:InVehicle() and ply.lvsGetVehicle then
        local vehicle=ply:lvsGetVehicle()
        if IsValid(vehicle) and vehicle.HasVision and vehicle.GetVisionMode and vehicle:GetDriver()==ply
            and vehicle:GetVisionMode()~=0 then return end
    end
    local aug=PP_Augmentations
    local mode=aug and isfunction(aug.GetActiveEyeMode) and aug.GetActiveEyeMode(ply)
    if mode==1 then return "implant" end
    if mode==2 or mode==3 then return end
    local pathfinder=PPPathfinder
    if pathfinder and isfunction(pathfinder.IsOpticFilterActive) and pathfinder.IsOpticFilterActive() then return end
	-- L'autorisation vient du serveur, le bodygroup local peut être en retard.
	if ply:GetNW2Bool("PPChar_HelmetNVG", false) then
        return "helmet"
    end
    local weapon=ply:GetActiveWeapon()
    if IsValid(weapon) and weapon:GetClass()=="weapon_rpw_binoculars_nvg" and weapon:GetNWBool("nvon",true)
        and weapon.IsRPWOpticsVisible and weapon:IsRPWOpticsVisible(ply) then return "binoculars" end
end

function V.StopNightVisionLight()
    if IsValid(state.lamp) then state.lamp:Remove() end
    state.lamp=nil state.frame=nil
end

function V.UpdateNightVisionLight(ply)
    if not V.CanApplyOperatorVision(ply) or not V.NightVisionSource(ply) then V.StopNightVisionLight() return end
    if state.frame==FrameNumber() and IsValid(state.lamp) then return end
    if not IsValid(state.lamp) then
        state.lamp=ProjectedTexture()
        if not IsValid(state.lamp) then state.lamp=nil return end

        local texture=file.Exists("materials/effects/flashlight/soft.vtf","GAME")
            and "effects/flashlight/soft" or "effects/flashlight001"
        state.lamp:SetTexture(texture) state.lamp:SetFarZ(750)
        state.lamp:SetBrightness(2) state.lamp:SetFOV(110) state.lamp:SetEnableShadows(false)
        state.lamp:SetColor(Color(255,255,255))
    end
    state.lamp:SetPos(ply:EyePos()) state.lamp:SetAngles(ply:EyeAngles()) state.lamp:Update()
    state.frame=FrameNumber()
end

hook.Add("Think","PP.UI.NightVisionLight",function() V.UpdateNightVisionLight(LocalPlayer()) end)
hook.Add("RenderScreenspaceEffects","PP.UI.NightVision",function()
    local ply=LocalPlayer()
    if V.CanApplyOperatorVision(ply) and V.NightVisionSource(ply) then V.NightVision() end
end)
for _,event in ipairs({"ShutDown","PreCleanupMap","OnReloaded"}) do
    hook.Add(event,"PP.UI.NightVisionCleanup",V.StopNightVisionLight)
end

