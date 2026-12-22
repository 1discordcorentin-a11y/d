-- oink.industries
-- lua source: addons/gmodrp_content/lua/autorun/ptp_cnvars.lua
if GetConVar("sv_ptp_dashing_disable") == nil then
    CreateConVar("sv_ptp_dashing_disable", "0", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE })
end

if GetConVar("sv_ptp_damage_multiplier") == nil then
    CreateConVar("sv_ptp_damage_multiplier", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE })
end

if GetConVar("sv_ptp_force_multiplier") == nil then
    CreateConVar("sv_ptp_force_multiplier", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE })
end

if GetConVar("sv_ptp_default_mags") == nil then
    CreateConVar("sv_ptp_default_mags", "3", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE })
end

if GetConVar("sv_ptp_recoil_multiplier") == nil then
    CreateConVar("sv_ptp_recoil_multiplier", "1", { FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE })
end

sound.Add({
    name = 			"pap.Single",
    channel = 		CHAN_ITEM,
    volume = 		1,
    sound = 			"weapons/universal/pap.wav"
})
sound.Add({
    name = 			"iron_in.Single",
    channel = 		CHAN_ITEM,
    volume = 		1,
    sound = 			"weapons/universal/iron_in.wav"
})

sound.Add({
    name = 			"iron_out.Single",
    channel = 		CHAN_ITEM,
    volume = 		1,
    sound = 			"weapons/universal/iron_out.wav"
})

sound.Add({
    name = 			"zoom_scope.Single",
    channel = 		CHAN_ITEM,
    volume = 		1,
    sound = 			"weapons/universal/zoom.wav"
})

