-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/client/cl_pp.lua
hook.Add("PostDrawHUD", "ARC9_SSE_PP", function()
    if !IsValid(LocalPlayer()) then return end
    local wpn = LocalPlayer():GetActiveWeapon()

    if !IsValid(wpn) then return end
    if !wpn.ARC9 then return end

    wpn:HoldBreathPP()
end)

function ARC9.GetFlatScopeFilter(ply)
    if PPGM.EMP.LocalActive() then return end
    if not IsValid(ply) then return end
    local weapon=ply:GetActiveWeapon()
    if not IsValid(weapon) or not weapon.ARC9 or weapon:GetSightAmount()<=.75 then return end
    local sight=weapon:GetSight()
    if sight and sight.FlatScope then return sight.FlatScopeCC end
end

hook.Add("RenderScreenspaceEffects","ARC9_SSE_PP.Optic",function()
    local ply=LocalPlayer()
    local grade=ARC9.GetFlatScopeFilter(ply)
    if not grade then return end
    if ARC9.OverDraw or ARC9.RTScopeRender or render.GetRenderTarget()~=nil then return end
    local vision=PP and PP.UI and PP.UI.Vision
    if vision and vision.IsPrimaryView and not vision.IsPrimaryView(ply) then return end
    DrawColorModify(grade)
end)

