-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_hud_control.lua
PP = PP or {}
PP.HUD = PP.HUD or {}

hook.Add("HUDShouldDraw", "PP.HUD.ControlSandboxHUD", function(name)
    if name == "CHudCrosshair" and PP.HUD.GetWeaponCrosshairPolicy then
        local policy = PP.HUD.GetWeaponCrosshairPolicy()
        if policy == "provider" then return end
        if policy == "project" then return false end
    end
    if not PP.HUD.CanCustomPresenterSuppress() then return end
    if PP.HUD.IsSandboxEnabled(name) == false then
        return false
    end
end)

hook.Add("HUDDrawTargetID", "PP.HUD.ControlSandboxTargetID", function()
    if not PP.HUD.CanCustomPresenterSuppress() then return end
    if PP.HUD.ShouldSuppressLuaElement("TargetID", "TargetID") then
        return false
    end
end)

return true

