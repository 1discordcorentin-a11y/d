-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/police/search/sh_config.lua
PPFouille.Config = {
    Range = 100,
    SearchDuration = 2,
    SessionDuration = 30,

    Blacklist = {
        mvp_perfecthands = true,
        weapon_hands = true,
        weapon_fists = true,
        weapon_pp_fouiller = true,
        weapon_pet = true,
        weapon_rpt_cuffed = true,
        weapon_physgun = true,
        weapon_physcannon = true,
        gmod_tool = true,
        weapon_aas_tablet_staff = true
    }
}
function PPFouille.IsProtected(class)
    return PPFouille.Config.Blacklist[string.lower(tostring(class or ""))] == true
end

