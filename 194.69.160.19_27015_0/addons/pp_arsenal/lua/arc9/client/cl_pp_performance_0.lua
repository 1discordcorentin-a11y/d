-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/client/cl_pp_performance.lua
-- Profil client applique une fois, y compris aux anciennes valeurs archivees.
local revision = CreateClientConVar("arc9_pp_performance_revision", "0", true, false)
local version = 2
local defaults = {
    arc9_wm_attachments = "0",
    arc9_lod_distance = "0.65",
    arc9_cheapscopes = "1",
    arc9_cust_blur = "0",
    arc9_cust_light = "0",
    arc9_fx_rtblur = "0",
    arc9_fx_reloadblur = "0",
    arc9_fx_animblur = "0",
    arc9_fx_rtvm = "0",
    arc9_fx_rt_shader = "0",
    arc9_fx_rt_alwaysdraw = "0",
    arc9_fx_rt_fxaa = "0",
    arc9_fx_adsblur_new = "0",
    arc9_fx_adsblur_always = "0",
    arc9_fx_adsblur_bleeding = "0",
    arc9_fx_inspectblur = "0",
    arc9_fancy_spawnmenu = "0",
    arc9_native_shell_others = "0",
    arc9_muzzle_others = "0",
    arc9_drawprojectedlights = "0",
    arc9_center_jam = "1",
    arc9_center_overheat = "1",
    arc9_center_bipod = "1",
    arc9_center_firemode = "1",
}

ARC9.PerformanceDefaults = defaults

function ARC9.ApplyPerformanceDefaults(force)
    if !force and revision:GetInt() >= version then return false end
    for name, value in pairs(defaults) do
        if GetConVar(name) then RunConsoleCommand(name, value) end
    end
    revision:SetInt(version)
    return true
end

timer.Simple(0, function() ARC9.ApplyPerformanceDefaults(false) end)
concommand.Add("arc9_pp_performance_apply", function() ARC9.ApplyPerformanceDefaults(true) end)

