-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/client/cl_settings_menu.lua
--[[
    type,
        label - pure text
        bool
        button:
            content - text in button
            func - function(self2) end
        slider:
            min
            max
            decimals
            convar2 - same as convar, but only for input, not follow always
            func - function(self2) end   after action
        color
        coloralpha - with transparency slider
        input - text input, NOT IMPLEMENTED
        combo - dropdown menu:
            content - {{"1table of thingies", "stibb"}, {"2there", "yolo"}, {"3for some reason you need put number at start so it will be properly sorted", "foog"}, {"4though it will be not drawn in ui", "booglybop"}}
    title,
    convar to follow, (without arc9_; color selectors will automatically use _r/_g/_b)
    description to show on right
]]--

ARC9.LanguagesTable = {
{"1Français", "fr"},
}

ARC9.BadPerfromanceSettings = function() return BRANCH != "x86-64" end
ARC9.BadPerfromanceSettingsAlt = function() return BRANCH != "x86-64" or GetConVar("mat_queue_mode"):GetInt() == 0 or GetConVar("cl_threaded_bone_setup"):GetInt() < 1 end

local afterscalefunc = function(self2, self3, settingspanel)
    if IsValid(LocalPlayer()) then -- uncust the gun
        local wep = LocalPlayer():GetActiveWeapon()
        if IsValid(wep) and wep.ARC9 then
            if wep.CustomizeHUD then
                wep:SetCustomize(false)
                net.Start("ARC9_togglecustomize")
                net.WriteBool(false)
                net.SendToServer()
            end
        end
    end

    RunConsoleCommand("arc9_hud_scale", self3:GetValue())

    settingspanel:Remove() -- rebuilding
    timer.Simple(0, function()
        ARC9.Regen() -- reload fonts with new scale
        ARC9_OpenSettings()
    end)
end

local aftervmfunc = function(self2, self3, settingspanel)
    if IsValid(LocalPlayer()) then -- uncust the gun
        local wep = LocalPlayer():GetActiveWeapon()
        if IsValid(wep) and wep.ARC9 then
            if wep.CustomizeHUD then
                wep:SetCustomize(false)
                net.Start("ARC9_togglecustomize")
                net.WriteBool(false)
                net.SendToServer()
            end
        end
    end
end

ARC9.SettingsTable = {
    {
        TabName = "settings.tabname.quick",
        Warning = ARC9.BadPerfromanceSettingsAlt,
        { type = "label", text = "badconf.warning", desc = "badconf.warning.desc", important = true, showfunc = ARC9.BadPerfromanceSettingsAlt },
        { type = "label", text = "badconf.x64.title", desc = "badconf.x64.desc", showfunc = function() return BRANCH != "x86-64" end },
        { type = "label", text = "badconf.multicore.title", desc = "badconf.multicore.desc", showfunc = function() return GetConVar("mat_queue_mode"):GetInt() == 0 or GetConVar("cl_threaded_bone_setup"):GetInt() < 1 end },
        { type = "label", text = "", showfunc = ARC9.BadPerfromanceSettingsAlt },
        { type = "label", text = "", showfunc = ARC9.BadPerfromanceSettingsAlt },

        { type = "label", text = "settings.tabname.general", desc = "settings.tabname.quick.desc" },

        { type = "bool", text = "Afficher les accessoires en troisième personne", desc = "Active les modèles détaillés des armes tenues. Peut réduire les performances avec de nombreux joueurs.", convar = "wm_attachments" },
        { type = "bool", text = "settings.gameplay.cheapscopes.title", desc = "settings.gameplay.cheapscopes.desc", convar = "cheapscopes" },
        
        { type = "combo", text = "settings.quick.lang.title", desc = "settings.quick.lang.desc", convar = "language", content = ARC9.LanguagesTable, func = function(self2)
            RunConsoleCommand("arc9_reloadlangs")
        end},
        { type = "label", text = "settings.tabname.reset", desc = "settings.tabname.reset.desc" },
        { type = "button", text = "settings.client.reset.title", desc = "settings.client.reset.desc", content = "settings.reset", func = function(self2)
            RunConsoleCommand("arc9_settings_reset_client")
        end},
        { sv = true, type = "button", text = "settings.server.reset.title", desc = "settings.server.reset.desc", content = "settings.reset", func = function(self2)
            RunConsoleCommand("arc9_settings_reset_server")
        end},

        -- { sv = true, type = "bool", text = "settings.server.hud_game.hud_arc9.title", desc = "settings.server.hud_game.hud_arc9.desc", convar = "hud_force_disable" },
    },
    {
        TabName = "Indications",

        { type = "slider", text = "Échelle de l’interface", desc = "Taille des menus et des indications d’état.", convar = "hud_scalefake", min = 0.5, max = 1.5, decimals = 2, func = afterscalefunc},

        -- { type = "bool", text = "settings.hud_game.keephints.title", desc = "settings.hud_game.keephints.desc", convar = "hud_keephints" },
        -- { type = "bool", text = "settings.hud_game.nohints.title", desc = "settings.hud_game.nohints.desc", convar = "hud_nohints" },

        { type = "bool", text = "Icônes colorées", desc = "Conserve les couleurs dans les captures de préréglages et les icônes de sélection.", convar = "killfeed_colour", },

        -- { type = "label", text = "settings.tabname.glyphs", desc = "settings.tabname.glyphs.desc" },
        -- { type = "combo", text = "settings.hud_glyph.type_hud.title", desc = "settings.hud_glyph.type_hud.desc", convar = "glyph_family_hud", content = {
                -- {"1" .. ARC9:GetPhrase("settings.hud_glyph.light"), "light"},
                -- {"2" .. ARC9:GetPhrase("settings.hud_glyph.dark"), "dark"},
                -- {"3" .. ARC9:GetPhrase("settings.hud_glyph.knockout"), "knockout"},
            -- },
        -- },
        -- { type = "combo", text = "settings.hud_glyph.type_cust.title", desc = "settings.hud_glyph.type_cust.desc", convar = "glyph_family_cust", content = {
                -- {"1" .. ARC9:GetPhrase("settings.hud_glyph.light"), "light"},
                -- {"2" .. ARC9:GetPhrase("settings.hud_glyph.dark"), "dark"},
                -- {"3" .. ARC9:GetPhrase("settings.hud_glyph.knockout"), "knockout"},
            -- },
        -- },

        { type = "label", text = "settings.tabname.centerhint", desc = "settings.tabname.centerhint.desc" },

        { type = "bool", text = "settings.centerhint.bipod.title", desc = "settings.centerhint.bipod.desc", convar = "center_bipod" },
        { type = "bool", text = "settings.centerhint.jammed.title", desc = "settings.centerhint.jammed.desc", convar = "center_jam" },
        { type = "bool", text = "settings.centerhint.firemode.title", desc = "settings.centerhint.firemode.desc", convar = "center_firemode" },
        -- { type = "slider", text = "settings.centerhint.firemode_time.title", desc = "settings.centerhint.firemode_time.desc", convar = "center_firemode_time", min = 0.5, max = 2, decimals = 2 },
        { type = "bool", text = "settings.centerhint.overheat.title", desc = "settings.centerhint.overheat.desc", convar = "center_overheat" },
    },
    {
        TabName = "Optiques",

        { type = "label", text = "settings.tabname.optics", desc = "settings.tabname.optics.desc" },
        { type = "bool", text = "settings.gameplay.toggleads.title", desc = "settings.gameplay.toggleads.desc", convar = "toggleads" },
        { type = "bool", text = "settings.gameplay.cheapscopes.title", desc = "settings.gameplay.cheapscopes.desc", convar = "cheapscopes" },
        { type = "bool", text = "settings.gameplay.fx_rtvm.title", desc = "settings.gameplay.fx_rtvm.desc", convar = "fx_rtvm", parentconvar = "cheapscopes", parentinvert = true },
        { type = "bool", text = "settings.gameplay.fx_rt_fxaa.title", desc = "settings.gameplay.fx_rt_fxaa.desc", convar = "fx_rt_fxaa", parentconvar = "cheapscopes", parentinvert = true },
        { type = "bool", text = "settings.gameplay.fx_rt_shader.title", desc = "settings.gameplay.fx_rt_shader.desc", convar = "fx_rt_shader" },
        { type = "bool", text = "settings.gameplay.fx_rt_alwaysdraw.title", desc = "settings.gameplay.fx_rt_alwaysdraw.desc", convar = "fx_rt_alwaysdraw" },
        { type = "bool", text = "settings.gameplay.compensate_sens.title", desc = "settings.gameplay.compensate_sens.desc", convar = "compensate_sens" },
        { type = "slider", text = "settings.gameplay.sensmult.title", desc = "settings.gameplay.sensmult.desc", convar = "mult_sens", parentconvar = "compensate_sens", min = 0.10, max = 1, decimals = 2 },
        { type = "bool", text = "settings.gameplay.gradualsens.title", desc = "settings.gameplay.gradualsens.desc", convar = "gradual_sens", parentconvar = "compensate_sens" },

        { type = "color", text = "settings.gameplay.color.reflex.title", desc = "settings.gameplay.color.reflex.desc", convar = "reflex" },
        { type = "color", text = "settings.gameplay.color.scope.title", desc = "settings.gameplay.color.scope.desc", convar = "scope" },
        
        { type = "bool", text = "settings.blur.fx_rtblur.title", desc = "settings.blur.fx_rtblur.desc", convar = "fx_rtblur" },
        { type = "bool", text = "settings.blur.fx_adsblur.title", desc = "settings.blur.fx_adsblur.desc", convar = "fx_adsblur_new" },
        { type = "bool", text = "settings.blur.fx_adsblur_bleeding.title", desc = "settings.blur.fx_adsblur_bleeding.desc", convar = "fx_adsblur_bleeding", parentconvar = "fx_adsblur_new" },
        { type = "slider", text = "settings.blur.fx_adsblur_bleeding_amount.title", desc = "settings.blur.fx_adsblur_bleeding_amount.desc", convar = "fx_adsblur_bleeding_amount", parentconvar = "fx_adsblur_new+fx_adsblur_bleeding", min = 1, max = 60 },
        { type = "bool", text = "settings.blur.fx_adsblur_always.title", desc = "settings.blur.fx_adsblur_always.desc", convar = "fx_adsblur_always", parentconvar = "fx_adsblur_new" },

    },
    {
        TabName = "settings.tabname.visuals",

        { type = "label", text = "settings.tabname.blur", desc = "settings.tabname.blur.desc" },
        { type = "bool", text = "settings.blur.cust_blur.title", desc = "settings.blur.cust_blur.desc", convar = "cust_blur" },
        { type = "bool", text = "settings.blur.fx_reloadblur.title", desc = "settings.blur.fx_reloadblur.desc", convar = "fx_reloadblur" },
        { type = "bool", text = "settings.blur.fx_animblur.title", desc = "settings.blur.fx_animblur.desc", convar = "fx_animblur", parentconvar = "fx_reloadblur" },
        { type = "bool", text = "settings.blur.fx_inspectblur.title", desc = "settings.blur.fx_inspectblur.desc", convar = "fx_inspectblur", parentconvar = "fx_reloadblur" },
        { type = "bool", text = "settings.blur.fx_rtblur.title", desc = "settings.blur.fx_rtblur.desc", convar = "fx_rtblur" },
        { type = "bool", text = "settings.blur.fx_adsblur.title", desc = "settings.blur.fx_adsblur.desc", convar = "fx_adsblur_new" },
        { type = "bool", text = "settings.blur.fx_adsblur_bleeding.title", desc = "settings.blur.fx_adsblur_bleeding.desc", convar = "fx_adsblur_bleeding", parentconvar = "fx_adsblur_new" },
        { type = "slider", text = "settings.blur.fx_adsblur_bleeding_amount.title", desc = "settings.blur.fx_adsblur_bleeding_amount.desc", convar = "fx_adsblur_bleeding_amount", parentconvar = "fx_adsblur_new+fx_adsblur_bleeding", min = 1, max = 60 },
        { type = "bool", text = "settings.blur.fx_adsblur_always.title", desc = "settings.blur.fx_adsblur_always.desc", convar = "fx_adsblur_always", parentconvar = "fx_adsblur_new" },

        { type = "label", text = "settings.tabname.effects", desc = "settings.tabname.effects.desc" },
        { type = "bool", text = "Afficher les douilles des autres joueurs", convar = "native_shell_others", desc = "Affiche les douilles natives des armes tenues par les autres joueurs. Désactivé par défaut pour limiter la charge graphique." },
        { type = "bool", text = "settings.effects.muzzle_others.title", desc = "settings.effects.muzzle_others.desc", convar = "muzzle_others" },
        { type = "bool", text = "settings.effects.allflash.title", desc = "settings.effects.allflash.desc", convar = "allflash" },
        { type = "slider", text = "settings.effects.lod.title", desc = "settings.effects.lod.desc", convar = "lod_distance", min = 0.3, max = 3, decimals = 1 },
        { type = "slider", text = "settings.effects.indoorsound.title", desc = "settings.effects.indoorsound.desc", convar = "indoorsound", min = 0, max = 2, decimals = 0 },
        { type = "bool", text = "settings.effects.drawprojectedlights.title", desc = "settings.effects.drawprojectedlights.desc", convar = "drawprojectedlights" },

        { type = "label", text = "settings.tabname.vm", desc = "settings.tabname.vm.desc" },
        { type = "combo", text = "settings.vm.vm_bobstyle.title", desc = "settings.vm.vm_bobstyle.desc", convar = "vm_bobstyle", content = {
                {"1Bread & Darsu", "0"},
                {"2Fesiug", "1"},
                {"3Arctic", "2"},
                {"4Darsu", "3"},
                {"5Bread (exaggerated)", "4"},
                {"6Half-Life 2", "-1"},
            },
        },
        { type = "slider", text = "settings.vm.fov.title", desc = "settings.vm.fov.desc", convar = "fov", min = -40, max = 40, func = aftervmfunc },
        { type = "slider", text = "settings.vm.vm_addx.title", desc = "settings.vm.vm_addx.desc", convar = "vm_addx", min = -16, max = 16, decimals = 1, func = aftervmfunc },
        { type = "slider", text = "settings.vm.vm_addy.title", desc = "settings.vm.vm_addy.desc", convar = "vm_addy", min = -16, max = 16, decimals = 1, func = aftervmfunc },
        { type = "slider", text = "settings.vm.vm_addz.title", desc = "settings.vm.vm_addz.desc", convar = "vm_addz", min = -16, max = 16, decimals = 1, func = aftervmfunc },
        { type = "bool", text = "settings.vm.vm_cambob.title", desc = "settings.vm.vm_cambob.desc", convar = "vm_cambob" },
        { type = "bool", text = "settings.vm.vm_cambobwalk.title", desc = "settings.vm.vm_cambobwalk.desc", convar = "vm_cambobwalk", parentconvar = "vm_cambob" },
        { type = "slider", text = "settings.vm.vm_cambobintensity.title", desc = "settings.vm.vm_cambobintensity.desc", convar = "vm_cambobintensity", min = 0.1, max = 3, decimals = 2, parentconvar = "vm_cambob" },
        { type = "slider", text = "settings.vm.vm_camstrength.title", desc = "settings.vm.vm_camstrength.desc", convar = "vm_camstrength", min = 0, max = 3, decimals = 2 },
        { type = "slider", text = "settings.vm.vm_camrollstrength.title", desc = "settings.vm.vm_camrollstrength.desc", convar = "vm_camrollstrength", min = 0, max = 2, decimals = 2, parentconvar = "vm_camstrength" },
    },
    {
        TabName = "settings.tabname.gameplay",

        { type = "label", text = "settings.tabname.general", desc = "settings.tabname.general.desc" },
        { type = "bool", text = "settings.gameplay.toggleads.title", desc = "settings.gameplay.toggleads.desc", convar = "toggleads" },
        { type = "bool", text = "settings.gameplay.dtap_sights.title", desc = "settings.gameplay.dtap_sights.desc", convar = "dtap_sights" },
        { type = "bool", text = "settings.gameplay.autoreload.title", desc = "settings.gameplay.autoreload.desc", convar = "autoreload" },
        { sv = true, type = "bool", text = "settings.server.gameplay.recoilshake.title", desc = "settings.server.gameplay.recoilshake.desc", convar = "recoilshake" },
        { sv = true, type = "bool", text = "settings.server.gameplay.recoilcamshake.title", desc = "settings.server.gameplay.recoilcamshake.desc", convar = "recoilcamshake" },

        { type = "label", text = "settings.tabname.features", desc = "settings.tabname.features.desc" },
        { sv = true, type = "bool", text = "settings.server.gameplay.mod_sway.title", desc = "settings.server.gameplay.mod_sway.desc", convar = "mod_sway" },
        { sv = true, type = "bool", text = "settings.server.gameplay.breath_infinite.title", desc = "settings.server.gameplay.breath_infinite.desc", convar = "breath_infinite" },
        { type = "bool", text = "settings.gameplay.togglebreath.title", desc = "settings.gameplay.togglebreath.desc", convar = "togglebreath" },
        
        { type = "bool", text = "settings.centerhint.breath_pp.title", desc = "Applique les effets visuels du souffle lorsque le balancement de l’arme est actif.", convar = "breath_pp" },

        { sv = true, type = "bool", text = "settings.server.gameplay.mod_peek.title", desc = "settings.server.gameplay.mod_peek.desc", convar = "mod_peek" },
        { type = "bool", text = "settings.gameplay.togglepeek.title", desc = "settings.gameplay.togglepeek.desc", convar = "togglepeek", parentconvar = "mod_peek" },
        { type = "bool", text = "settings.gameplay.togglepeek_reset.title", desc = "settings.gameplay.togglepeek_reset.desc", convar = "togglepeek_reset", parentconvar = "mod_peek", requireconvar = "togglepeek" },
        { sv = true, type = "bool", text = "settings.server.gameplay.mod_nearwall.title", desc = "settings.server.gameplay.mod_nearwall.desc", convar = "mod_nearwall" },


        { sv = true, type = "bool", text = "settings.server.gameplay.manualbolt.title", desc = "settings.server.gameplay.manualbolt.desc", convar = "manualbolt" },

        { sv = true, type = "bool", text = "settings.server.gameplay.never_ready.title", desc = "settings.server.gameplay.never_ready.desc", convar = "never_ready" },
        { sv = true, type = "bool", text = "settings.server.gameplay.equipment_generate_ammo.title", desc = "settings.server.gameplay.equipment_generate_ammo.desc", convar = "equipment_generate_ammo" },
        { sv = true, type = "bool", text = "settings.server.gameplay.realrecoil.title", desc = "settings.server.gameplay.realrecoil.desc", convar = "realrecoil" },
        { sv = true, type = "bool", text = "settings.server.gameplay.mod_bodydamagecancel.title", desc = "settings.server.gameplay.mod_bodydamagecancel.desc", convar = "mod_bodydamagecancel" },
    },
    {
        TabName = "settings.tabname.customization",

        { type = "label", text = "settings.tabname.custmenu", desc = "settings.tabname.custmenu.desc" },
        { type = "color", text = "settings.custmenu.hud_color.title", desc = "settings.custmenu.hud_color.desc", convar = "hud_color" },
        { type = "slider", text = "Échelle de l’interface", desc = "Taille des menus et des indications d’état.", convar = "hud_scalefake", min = 0.5, max = 1.5, decimals = 2, func = afterscalefunc },

        { type = "bool", text = "settings.custmenu.hud_lightmode.title", desc = "settings.custmenu.hud_lightmode.desc", convar = "hud_lightmode" },
        { type = "bool", text = "settings.custmenu.hud_holiday.title", desc = "settings.custmenu.hud_holiday.desc", convar = "hud_holiday" },
        { type = "bool", text = "settings.custmenu.cust_light.title", desc = "settings.custmenu.cust_light.desc", convar = "cust_light" },
        { type = "slider", text = "settings.custmenu.cust_light_brightness.title", desc = "settings.custmenu.cust_light_brightness.desc", convar = "cust_light_brightness", min = -20, max = 30, decimals = 1, parentconvar = "cust_light" },
        { type = "bool", text = "settings.custmenu.cust_hints.title", desc = "settings.custmenu.cust_hints.desc", convar = "cust_hints" },
        { type = "bool", text = "settings.custmenu.cust_tips.title", desc = "settings.custmenu.cust_tips.desc", convar = "cust_tips", parentconvar = "cust_hints" },
        { type = "bool", text = "settings.custmenu.cust_exit_reset_sel.title", desc = "settings.custmenu.cust_exit_reset_sel.desc", convar = "cust_exit_reset_sel" },
        { type = "bool", text = "settings.custmenu.autosave.title", desc = "settings.custmenu.autosave.desc", convar = "autosave" },
        { type = "bool", text = "settings.fancyspawnmenu.title", desc = "settings.fancyspawnmenu.desc", convar = "fancy_spawnmenu" },
        { type = "combo", text = "settings.quick.lang.title", convar = "language", desc = "settings.quick.lang.desc", content = ARC9.LanguagesTable, func = function(self2)
            RunConsoleCommand("arc9_reloadlangs")
        end},
        { type = "bool", text = "settings.gameplay.controller.title", desc = "settings.gameplay.controller.desc", convar = "controller" },
        { type = "button", text = "settings.gameplay.controllerglyphs.title", desc = "settings.gameplay.controllerglyphs.desc", content = "settings.server.custmenu.blacklist.open", parentconvar = "controller", func = function(self2)
            RunConsoleCommand("arc9_settings_controller")
        end},
    },
    {
        TabName = "Personnalisation des accessoires",
        sv = true,

        { type = "label", text = "settings.tabname.customization", desc = "settings.tabname.customization.desc" },
        { sv = true, type = "bool", text = "settings.server.custmenu.atts_nocustomize.title", desc = "settings.server.custmenu.atts_nocustomize.desc", convar = "atts_nocustomize" },
    },
    {
        TabName = "Balistique", -- idk where to fit bullets
        sv = true,

        { sv = true, type = "bool", text = "settings.server.bulletphysics.ricochet.title", desc = "settings.server.bulletphysics.ricochet.desc", convar = "ricochet" },
        { sv = true, type = "bool", text = "settings.server.bulletphysics.mod_penetration.title", desc = "settings.server.bulletphysics.mod_penetration.desc", convar = "mod_penetration" },

    },
    {
        TabName = "Audio",
        {type = "slider", text = "Volume des tirs", desc = "Volume local des tirs : 0 = muet, 0,25 = 25 % (défaut), 1 = volume d'origine. Conserve les réductions des silencieux et accessoires.",
            convar = "shot_volume", min = 0, max = 1, decimals = 2},
    },
    {
        TabName = "settings.tabname.developer",
        sv = true,
        { type = "label", text = "settings.tabname.developer.settings", desc = "settings.tabname.developer.settings.desc" },
        { sv = true, type = "button", text = "settings.server.developer.reloadlangs.title", desc = "settings.server.developer.reloadlangs.desc", content = "settings.server.developer.reload", func = function(self2)
            RunConsoleCommand("arc9_reloadlangs")
        end},
        { sv = true, type = "button", text = "settings.server.developer.reloadatts.title", desc = "settings.server.developer.reloadatts.desc", content = "settings.server.developer.reload", func = function(self2)
            RunConsoleCommand("arc9_reloadatts")
        end},
        { sv = true, type = "bool", text = "settings.server.developer.dev_always_ready.title", desc = "settings.server.developer.dev_always_ready.desc", convar = "dev_always_ready" },
        { sv = true, type = "bool", text = "settings.server.developer.dev_benchgun.title", desc = "settings.server.developer.dev_benchgun.desc", convar = "dev_benchgun" },
        
        { sv = true, type = "bool", text = "settings.server.developer.dev_show_affectors.title", desc = "settings.server.developer.dev_show_affectors.desc", convar = "dev_show_affectors", },
        { sv = true, type = "bool", text = "settings.server.developer.dev_greenscreen.title", desc = "settings.server.developer.dev_greenscreen.desc", convar = "dev_greenscreen" },
        { sv = true, type = "button", text = "settings.server.developer.presets_clear.title", desc = "settings.server.developer.presets_clear.desc", content = "settings.server.developer.clear", func = function(self2)
            RunConsoleCommand("arc9_presets_clear")
        end},
        { type = "bool", text = "settings.developer.ignore_dx.title", desc = "settings.developer.ignore_dx.desc", convar = "ignore_dx" },

        { type = "label", text = "settings.tabname.assetcache", desc = "settings.tabname.assetcache.desc" },
        { sv = true, type = "bool", text = "settings.server.assetcache.precache_sounds_onfirsttake.title", desc = "settings.server.assetcache.precache_sounds_onfirsttake.desc", convar = "precache_sounds_onfirsttake" },
        { sv = true, type = "bool", text = "settings.server.assetcache.precache_attsmodels_onfirsttake.title", desc = "settings.server.assetcache.precache_attsmodels_onfirsttake.desc", convar = "precache_attsmodels_onfirsttake" },
        { sv = true, type = "bool", text = "settings.server.assetcache.precache_wepmodels_onfirsttake.title", desc = "settings.server.assetcache.precache_wepmodels_onfirsttake.desc", convar = "precache_wepmodels_onfirsttake" },
        { sv = true, type = "bool", text = "settings.server.assetcache.precache_allsounds_onstartup.title", desc = "settings.server.assetcache.precache_allsounds_onstartup.desc", convar = "precache_allsounds_onstartup" },
        { sv = true, type = "bool", text = "settings.server.assetcache.precache_attsmodels_onstartup.title", desc = "settings.server.assetcache.precache_attsmodels_onstartup.desc", convar = "precache_attsmodels_onstartup" },
        { sv = true, type = "bool", text = "settings.server.assetcache.precache_wepmodels_onstartup.title", desc = "settings.server.assetcache.precache_wepmodels_onstartup.desc", convar = "precache_wepmodels_onstartup" },
        { sv = true, type = "button", text = "settings.server.assetcache.precache_allsounds.title", desc = "settings.server.assetcache.precache_allsounds.desc", content = "settings.server.assetcache.all", func = function(self2)
            RunConsoleCommand("arc9_precache_allsounds")
        end},
        { sv = true, type = "button", text = "settings.server.assetcache.precache_attsmodels.title", desc = "settings.server.assetcache.precache_attsmodels.desc", content = "settings.server.assetcache.all", func = function(self2)
            RunConsoleCommand("arc9_precache_attsmodels")
        end},
        { sv = true, type = "button", text = "settings.server.assetcache.precache_wepmodels.title", desc = "settings.server.assetcache.precache_wepmodels.desc", content = "settings.server.assetcache.all", func = function(self2)
            RunConsoleCommand("arc9_precache_wepmodels")
        end},

    },
}

local ARC9ScreenScale = ARC9.ScreenScale
-- local mat_icon = Material("arc9/arc9_logo_ui.png", "mips smooth")
local arc9logo_layer1 = Material("arc9/logo/logo_bottom.png", "mips smooth")
local arc9logo_layer2 = Material("arc9/logo/logo_middle.png", "mips smooth")
local mat_Notif = Material("arc9/ui/info.png", "mips")
local color_Notif = Color(255, 50, 50)

local function DrawSettings(bg, page)
    local cornercut = ARC9ScreenScale(3.5)

    local buttontalling = 0
    local activedesc = ""
    local activecvar = ""

    local sheet = vgui.Create("ARC9ColumnSheet", bg)
    sheet:Dock(FILL)
    sheet:DockMargin(0, 0, ARC9ScreenScale(100), ARC9ScreenScale(1.7))
    sheet.Navigation:DockMargin(-120, 0, 0, ARC9ScreenScale(5)) -- idk why -120
    sheet.Navigation:SetWidth(ARC9ScreenScale(100))

    for k, v in pairs(ARC9.SettingsTable) do
        local newpanel = vgui.Create("DPanel", sheet)
        newpanel:Dock(FILL)
        newpanel.Paint = function(self, w, h) draw.RoundedBox(0, 0, 0, w, h, ARC9.GetHUDColor("bg")) end
        local newpanelscroll = vgui.Create("ARC9ScrollPanel", newpanel)
        newpanelscroll:Dock(FILL)
        newpanelscroll:DockMargin(ARC9ScreenScale(4), ARC9ScreenScale(4), ARC9ScreenScale(4), 0)

        for k2, v2 in ipairs(v) do
            if v2.showfunc and !v2.showfunc() then continue end

            local elpanel = vgui.Create("DPanel", newpanelscroll)
            elpanel.realtall = ARC9ScreenScale(v2.type == "label" and 14 or 21) * ((v2.type == "label" or v2.type == "bool" ) and 0.85 or 1)
            elpanel:SetTall(elpanel.realtall)
            elpanel:DockMargin(0, (k2 != 1 and v2.type == "label") and ARC9ScreenScale(4) or 0, 0, 0)
            elpanel:Dock(TOP)

            local cvmetadata = v2.convar and (ARC9.ConVarData or {})["arc9_" .. v2.convar]
            local noperms = !game.SinglePlayer() and !LocalPlayer():IsListenServerHost() and !LocalPlayer():IsAdmin()
                    and cvmetadata and !cvmetadata.client

            elpanel.Paint = function(self2, w, h)
                if v2.type == "label" and v2.text != "" then
                    surface.SetDrawColor(0, 0, 0, 75)
                    if v2.important then surface.SetDrawColor(233, 21, 21, 171) end
                    surface.DrawRect(0, 0, w, h)
                end

                local txt = ""
                local txt_desc = ARC9:GetPhrase(v2.desc) or v2.desc or ""

                if v2.sv then
                    txt_desc = txt_desc .. ARC9:GetPhrase("settings.server")
                end

                -- if v2.requireconvar then
                    -- local boolll = !GetConVar("arc9_" .. v2.requireconvar):GetBool()
                    -- if v2.requireconvaroff then boolll = !boolll end

                    -- if boolll then
                        -- txt = txt .. ARC9:GetPhrase("settings.disabled")
                        -- txt_desc = ARC9:GetPhrase("settings.disabled.desc") .. txt_desc
                    -- end
                -- end

                if v2.requireconvaroff then
                    local required = GetConVar("arc9_" .. v2.requireconvaroff)
                    local boolll = required and required:GetFloat() > 0.001

                    if v2.parentconvar then -- if both requireconvaroff and parentconvar hide it
                        if boolll then
                            self2:SetTall(1)
                            return
                        else
                            self2:SetTall(elpanel.realtall)
                        end
                    end

                    if boolll then
                        txt = txt .. ARC9:GetPhrase("settings.disabled")
                        txt_desc = ARC9:GetPhrase("settings.disabled.desc") .. txt_desc
                    end
                end

                if v2.parentconvar then
                    local cvarss = string.Split(v2.parentconvar, "+")
                    local boolll = true

                    for _, cvarr in ipairs(cvarss) do
                        local cvarr = GetConVar("arc9_" .. cvarr)
                        if !cvarr or cvarr:GetFloat() < 0.001 then
                            boolll = false
                            break
                        end
                    end

                    if !v2.parentinvert then
                        boolll = !boolll
                    end

                    if boolll then
                        self2:SetTall(1)
                        return
                    else
                        self2:SetTall(elpanel.realtall)
                    end

                    txt = "   › "
                end

                local required = v2.requireconvar and GetConVar("arc9_" .. v2.requireconvar)
                local requiredoff = v2.requireconvaroff and GetConVar("arc9_" .. v2.requireconvaroff)
                local convarperms = (v2.requireconvar and (!required or required:GetFloat() < 0.001)) or
                    (requiredoff and requiredoff:GetFloat() > 0.001)

                -- desc!!!!!!!!

                if self2:IsHovered() and activedesc != (ARC9:GetPhrase(v2.desc) or v2.desc or "") then
                    activedesc = (txt_desc or "")
                    activecvar = v2.convar and ("arc9_" .. v2.convar) or ""
                    if bg.desc then bg.desc:Remove() end

                    local desc = vgui.Create("ARC9ScrollPanel", bg)
                    desc:SetPos(bg:GetWide() - ARC9ScreenScale(97.5), ARC9ScreenScale(35))
                    desc:SetSize(ARC9ScreenScale(93), bg:GetTall() - ARC9ScreenScale(40))
                    desc.Paint = function(self2, w, h)
                        -- surface.SetDrawColor(144, 0, 0, 100)
                        -- surface.DrawRect(0, 0, w, h)
                    end
                    bg.desc = desc

                    local descmultiline = ARC9MultiLineText(activedesc, desc:GetWide() - ARC9ScreenScale(1), "ARC9_8")
                    for i, text in ipairs(descmultiline) do
                        local desc_line = vgui.Create("DPanel", desc)
                        desc_line:SetSize(desc:GetWide(), ARC9ScreenScale(8))
                        desc_line:Dock(TOP)
                        desc_line.Paint = function(self2, w, h)
                            surface.SetFont("ARC9_8")
                            surface.SetTextColor(ARC9.GetHUDColor("fg"))
                            surface.SetTextPos(ARC9ScreenScale(2), 0)
                            surface.DrawText(text)
                        end
                    end
                end

                if ARC9.IntelGPUDetected and v2.text == "settings.blur.fx_adsblur.title" then v2.text = "settings.blur.fx_adsblur.intel" end
                
                txt = txt .. (ARC9:GetPhrase(v2.text) or ARC9:GetPhrase("settings" .. "." .. (v2.convar or "") .. ".title") or v2.text or "")

                surface.SetFont("ARC9_12_Slim")
                local tw, th = surface.GetTextSize(txt)
                if noperms or convarperms then
                    surface.SetTextColor(ARC9.GetHUDColor("unowned"))
                else
                    surface.SetTextColor(ARC9.GetHUDColor("fg"))
                end

                surface.SetTextPos(ARC9ScreenScale(4), h/2 - th/2)
                surface.DrawText(txt)
            end

            local elpw, elph = bg:GetWide() - ARC9ScreenScale(232), ARC9ScreenScale(21)

            if v2.type == "label" then
                -- woopsie
            elseif v2.type == "bool" then
                local newel = vgui.Create("ARC9Checkbox", elpanel)
                newel:SetPos(elpw+ARC9ScreenScale(5), ARC9ScreenScale(4))
                if v2.convar then newel:SetConVar("arc9_" .. v2.convar) end
                if noperms then newel:SetEnabled(false) end
            elseif v2.type == "slider" then
                local newel = vgui.Create("ARC9NumSlider", elpanel)
                newel:SetPos(ARC9ScreenScale(23), ARC9ScreenScale(6))
                newel:SetSize(elpw, 30)
                newel:SetDecimals(v2.decimals or 0)
                newel:SetMin(v2.min or 0)
                newel:SetMax(v2.max or 255)
                if v2.convar then newel:SetConVar("arc9_" .. v2.convar) end
                local inputcvar = v2.convar2 and GetConVar("arc9_" .. v2.convar2)
                if inputcvar then newel:SetValue(inputcvar:GetFloat()) end
                if noperms then newel:SetEnabled(false) end

                local oldmousereleased = newel.Slider.OnMouseReleased
                newel.Slider.OnMouseReleased = function(self2, kc)
                    oldmousereleased(self2, kc)
                    if v2.func then v2.func(self2, newel, bg) end
                end
            elseif v2.type == "color" then
                local newel = vgui.Create("ARC9ColorButton", elpanel)
                newel:SetPos(elpw-ARC9ScreenScale(65), ARC9ScreenScale(6))

                local cvar = "arc9_" .. (v2.convar or "ya_dumbass")
                newel:CustomSetConvar(cvar)

                local r, g, b = GetConVar(cvar .. "_r"), GetConVar(cvar .. "_g"), GetConVar(cvar .. "_b")
                if r and g and b then
                    newel.rgbcolor = Color(r:GetInt(), g:GetInt(), b:GetInt())
                else
                    newel.rgbcolor = Color(255, 0, 0)
                    newel:SetEnabled(false)
                end

                if noperms then newel:SetEnabled(false) end
            elseif v2.type == "coloralpha" then
                local newel = vgui.Create("ARC9ColorButton", elpanel)
                newel:SetPos(elpw-ARC9ScreenScale(65), ARC9ScreenScale(6))
                newel:EnableAlpha()

                local cvar = "arc9_" .. (v2.convar or "ya_dumbass")
                newel:CustomSetConvar(cvar)

                local r, g, b, a = GetConVar(cvar .. "_r"), GetConVar(cvar .. "_g"), GetConVar(cvar .. "_b"), GetConVar(cvar .. "_a")
                if r and g and b and a then
                    newel.rgbcolor = Color(r:GetInt(), g:GetInt(), b:GetInt(), a:GetInt())
                else
                    newel.rgbcolor = Color(255, 0, 0)
                    newel:SetEnabled(false)
                end

                if noperms then newel:SetEnabled(false) end
            elseif v2.type == "input" then
                local newel = vgui.Create("ARC9InputField", elpanel)
                newel:SetPos(elpw-ARC9ScreenScale(65), ARC9ScreenScale(6))
                newel:SetText(v2.text)
                if v2.convar then newel:SetConVar("arc9_" .. v2.convar) end
                if v2.placeholder then newel:SetPlaceholderText(v2.placeholder) end
                newel.OnValueChange = function(self2)
                    if v2.func then v2.func(self2) end
                end
            elseif v2.type == "combo" then
                local newel = vgui.Create("ARC9ComboBox", elpanel)
                newel:SetPos(elpw-ARC9ScreenScale(65), ARC9ScreenScale(6))
                newel:CustomSetConvar("arc9_" .. v2.convar)

                local cvar = GetConVar("arc9_" .. v2.convar)
                local cvdata = cvar and cvar:GetString() or ""
                if !cvar then newel:SetEnabled(false) end

                for _, choice in pairs(v2.content) do
                    if tostring(choice[2]) == cvdata then
                        newel:AddChoice(choice[1], choice[2], true)
                    else
                        newel:AddChoice(choice[1], choice[2])
                    end
                end

                local oldCloseMenu = newel.CloseMenu
                newel.CloseMenu = function(self2)
                    oldCloseMenu(self2, kc)
                    if true and v2.func then v2.func(self2) end
                end

                if noperms then newel:SetEnabled(false) end
            elseif v2.type == "button" then
                local newel = vgui.Create("ARC9Button", elpanel)
                newel:SetPos(elpw-ARC9ScreenScale(65), ARC9ScreenScale(6))
                newel.text = ARC9:GetPhrase(v2.content)

                local oldmousepressed = newel.OnMousePressed
                newel.OnMousePressed = function(self2, kc)
                    oldmousepressed(self2, kc)
                    if kc == MOUSE_LEFT and v2.func then v2.func(self2) end
                end

                if noperms then newel:SetEnabled(false) end
            end
        end

        local thatsheet = sheet:AddSheet(v.TabName, newpanel)
        thatsheet.PageID = k

        thatsheet.Button:DockMargin(0, 0, ARC9ScreenScale(1.5), ARC9ScreenScale(1.7))
        thatsheet.Button:SetTall(ARC9ScreenScale(19))
        thatsheet.Button:SetText("")

        thatsheet.Button.Paint = function(self2, w, h)
            local mainbuttoncolor = ARC9.GetHUDColor("bg")
            local barbuttoncolor = ARC9.GetHUDColor("bg")
            local buttontextcolor = ARC9.GetHUDColor("fg")

            if sheet:GetActiveButton() == self2 then
                mainbuttoncolor = ARC9.GetHUDColor("hi")
                barbuttoncolor = ARC9.GetHUDColor("hi")
                buttontextcolor = ARC9.GetHUDColor("shadow")
            end

            if v.Warning and v.Warning() then
                barbuttoncolor = color_Notif
            end

            if self2:IsHovered() then
                barbuttoncolor = ARC9.GetHUDColor("hi")
            end

            surface.SetDrawColor(barbuttoncolor)
            surface.DrawRect(0, 0, ARC9ScreenScale(1.7), h)
            surface.SetDrawColor(mainbuttoncolor)

            surface.DrawRect(ARC9ScreenScale(3.4), 0, w-ARC9ScreenScale(3.4), h)

            surface.SetFont("ARC9_12")
            local tw = surface.GetTextSize(ARC9:GetPhrase(v.TabName) or v.TabName)

            surface.SetTextColor(buttontextcolor)
            surface.SetTextPos((w - tw) / 2 + ARC9ScreenScale(1.7), ARC9ScreenScale(3))

            if v.sv and noperms then
                surface.SetTextColor(ARC9.GetHUDColor("unowned"))
            end

            surface.DrawText(ARC9:GetPhrase(v.TabName) or v.TabName)

            if v.Warning and v.Warning() then
                surface.SetDrawColor(color_Notif)
                surface.SetMaterial(mat_Notif)
                surface.DrawTexturedRect(ARC9ScreenScale(8), h / 2 - h / 6, h / 3, h / 3)
            end

        end

        thatsheet.Button.DoClickOld = thatsheet.Button.DoClick
        thatsheet.Button.DoClick = function(self2)
            if v.sv and noperms then return end
            self2:DoClickOld()
            ARC9.SettingsActiveTab = k
        end

        buttontalling = buttontalling + ARC9ScreenScale(19+1.7)
    end

    bg.Paint = function(self2, w, h)
        draw.NoTexture()

        surface.SetDrawColor(ARC9.GetHUDColor("bg"))
        local talll = sheet.Navigation:GetTall() + ARC9ScreenScale(8.7)
        surface.DrawPoly({{x = cornercut, y = h}, {x = 0, y = h-cornercut}, {x = 0, y = h-math.max(ARC9ScreenScale(5), talll-buttontalling)}, {x = ARC9ScreenScale(98,4), y = h-math.max(ARC9ScreenScale(5), talll-buttontalling)}, {x = ARC9ScreenScale(98,4), y = h}}) -- left bottom panel
        surface.DrawPoly({{x = w-ARC9ScreenScale(98,4), y = h}, {x = w-ARC9ScreenScale(98,4), y = ARC9ScreenScale(25.7)}, {x = w, y = ARC9ScreenScale(25.7)}, {x = w, y = h-cornercut}, {x = w-cornercut, y = h}}) -- right panel
        surface.DrawPoly({{x = 0, y = ARC9ScreenScale(24)},{x = 0, y = cornercut},{x = cornercut, y = 0}, {x = w-cornercut, y = 0}, {x = w, y = cornercut}, {x = w, y = ARC9ScreenScale(24)}}) -- top panel

        surface.SetDrawColor(ARC9.GetHUDColor("hi"))
        surface.DrawPoly({{x = cornercut, y = h}, {x = 0, y = h-cornercut}, {x = cornercut, y = h-cornercut*.5}})
        surface.DrawPoly({{x = w, y = h-cornercut}, {x = w-cornercut, y = h}, {x = w-cornercut, y = h-cornercut*.5}})
        surface.DrawPoly({{x = cornercut, y = h-cornercut*.5}, {x = w-cornercut, y = h-cornercut*.5}, {x = w-cornercut, y = h}, {x = cornercut, y = h}, })

        -- surface.SetDrawColor(ARC9.GetHUDColor("fg"))
        -- surface.SetMaterial(mat_icon)
        -- surface.DrawTexturedRect(ARC9ScreenScale(4), ARC9ScreenScale(2), ARC9ScreenScale(20), ARC9ScreenScale(20))

        -- ARC9.DrawColoredARC9Logo(ARC9ScreenScale(4), ARC9ScreenScale(2), ARC9ScreenScale(20), ARC9.GetHUDColor("hi"))

        -- function ARC9.DrawColoredARC9Logo(x, y, s, col)
        do
            local x, y, s = ARC9ScreenScale(4), ARC9ScreenScale(2), ARC9ScreenScale(20)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(arc9logo_layer1)
            surface.DrawTexturedRect(x, y, s, s)

            surface.SetDrawColor(ARC9.GetHUDColor("hi"))
            surface.SetMaterial(arc9logo_layer2)
            surface.DrawTexturedRect(x, y, s, s)
        end

        surface.SetFont("ARC9_8_Slim")
        surface.SetTextColor(ARC9.GetHUDColor("fg"))
        surface.SetTextPos(w-ARC9ScreenScale(96), ARC9ScreenScale(26))
        surface.DrawText(activedesc != "" and ARC9:GetPhrase("settings.desc") or "") -- no title if no desc

        if activecvar != "" then -- display the cvar at the bottom of the description page
            -- V4: unavailable settings can outlive their ConVars during reloads.
            local cvar = GetConVar(activecvar)
            local r, g, b, a = GetConVar(activecvar .. "_r"), GetConVar(activecvar .. "_g"), GetConVar(activecvar .. "_b"), GetConVar(activecvar .. "_a")
            local iscolor = !cvar and r and g and b
            local freshcvar = activecvar .. " (indisponible)"
            local defaultvalue, defaultvalue2 = "indisponible", ""
            local cvarrealm = nil

            if cvar then
                freshcvar = activecvar .. " " .. cvar:GetString()
                defaultvalue = cvar:GetDefault()
            elseif iscolor then
                freshcvar = activecvar .. "_r/_g/_b" .. (a and "/_a" or "")
                local ifalpha = a and ("," .. a:GetDefault()) or ""
                if string.len(ARC9:GetPhrase("settings.default_convar")) > 17 then
                    defaultvalue = r:GetDefault() .. "," .. g:GetDefault() .. ","
                    defaultvalue2 = b:GetDefault() .. ifalpha
                else
                    defaultvalue = r:GetDefault() .. "," .. g:GetDefault() .. "," .. b:GetDefault() .. ifalpha
                end
            end

            local cvmetadata = (ARC9.ConVarData or {})[iscolor and (activecvar .. "_r") or activecvar]
            if (cvar or iscolor) and cvmetadata and !game.SinglePlayer() and !LocalPlayer():IsListenServerHost() then
                cvarrealm = cvmetadata.client and "settings.convar_client" or "settings.convar_server"
            end

            local bump = cvarrealm and ARC9ScreenScale(37.5) or ARC9ScreenScale(30)
            surface.SetTextColor(ARC9.GetHUDColor("hint"))

            surface.SetTextColor(ARC9.GetHUDColor("fg"))
            surface.SetTextPos(w-ARC9ScreenScale(90), h-bump)
            -- surface.DrawText(freshcvar)
            ARC9.DrawTextRot(self2, freshcvar, w-ARC9ScreenScale(90), h-bump, w-ARC9ScreenScale(90), h-bump, ARC9ScreenScale(85), false)
            bump = bump - ARC9ScreenScale(7.5)

            surface.SetTextColor(ARC9.GetHUDColor("hint"))
            if cvarrealm then
                surface.SetTextPos(w-ARC9ScreenScale(90), h-bump)
                surface.DrawText(ARC9:GetPhrase(cvarrealm))
                bump = bump - ARC9ScreenScale(7.5)
            end

            surface.SetTextPos(w-ARC9ScreenScale(90), h-bump)
            surface.DrawText(ARC9:GetPhrase("settings.default_convar") .. ": " .. defaultvalue)
            bump = bump - ARC9ScreenScale(7.5)

            surface.SetTextPos(w-ARC9ScreenScale(90), h-bump)
            surface.DrawText(defaultvalue2)

            local translator = {
                name = ARC9:GetPhrase("translation.name"),
                author = ARC9:GetPhrase("translation.authors")
            }

            if activecvar == "arc9_language" and translator.name then
                surface.SetTextColor(ARC9.GetHUDColor("fg"))
                surface.SetTextPos(w-ARC9ScreenScale(90), h-bump - ARC9ScreenScale(40))
                surface.DrawText(translator.name)

                ARC9.DrawTextRot(self2, translator.author, w-ARC9ScreenScale(90), h-bump - ARC9ScreenScale(32.5), w-ARC9ScreenScale(90), h-bump - ARC9ScreenScale(32.5), ARC9ScreenScale(85), false)
            end
        end

        surface.SetFont("ARC9_16")
        surface.SetTextColor(ARC9.GetHUDColor("fg"))
        surface.SetTextPos(ARC9ScreenScale(30), ARC9ScreenScale(4))
        surface.DrawText(ARC9:GetPhrase("settings.title"))
    end

    if page then
        for k, v in pairs(sheet.Items) do
            if v.PageID == page then
                v.Button:DoClick()
            end
        end
    end
end

local hoversound = "arc9/newui/uimouse_hover.ogg"
local clicksound = "arc9/newui/uimouse_click_return.ogg"

local arc9_hud_lightmode = GetConVar("arc9_hud_lightmode")

function ARC9_OpenSettings(page)
    page = page or ARC9.SettingsActiveTab
    local bg = vgui.Create("DFrame")
    bg:SetPos(0, 0)
    bg:SetSize(ScrW(), ScrH())
    bg:SetTitle("")
    bg:SetDraggable(false)
    bg:ShowCloseButton(false)        -- set to false when done please!!
    bg:SetAlpha(0)
    bg:AlphaTo(255, 0.2, 0, nil)
    bg:SetBackgroundBlur(true)
    -- bg:MakePopup()

    bg.Paint = function(self2, w, h)
        if !arc9_hud_lightmode:GetBool() then
            surface.SetDrawColor(58, 58, 58, 206)
        else
            surface.SetDrawColor(20, 20, 20, 224)
        end
        surface.DrawRect(0, 0, w, h)
    end

    local panel = vgui.Create("DFrame", bg)
    -- panel:SetSize(ARC9ScreenScale(330), ARC9ScreenScale(242))
    panel:SetSize(ScrH()*1.25, ScrH()*0.75)
    panel:MakePopup()
    panel:SetAlpha(0)
    panel:AlphaTo(255, 0.2, 0, nil)
    panel:Center()
    panel:SetTitle("")
    panel:DockPadding(0, ARC9ScreenScale(25.7), 0, 0)
    panel:ShowCloseButton(false)
    DrawSettings(panel, page)

    panel.OnRemove = function() bg:Remove() end

    local close = vgui.Create("ARC9TopButton", panel)
    close:SetPos(panel:GetWide() - ARC9ScreenScale(21+2), ARC9ScreenScale(2))
    close:SetIcon(((PP and PP.UI and PP.UI.IconMaterial and PP.UI.IconMaterial("close","arc9/ui/close.png","mips smooth")) or Material("arc9/ui/close.png","mips smooth")))
    close.DoClick = function(self2)
        surface.PlaySound(clicksound)
        -- print(ARC9.SettingsActiveTab)
        panel:AlphaTo(0, 0.1, 0, nil)
        bg:AlphaTo(0, 0.1, 0, function()
            bg:Remove()
            panel:Remove()
        end)
    end

    bg.OnMousePressed = function(self2, keycode)
        close.DoClick()
    end

    -- timer.Simple(33, function()
    --     bg:Remove()
    --     panel:Remove()
    -- end)
end

concommand.Add("arc9_settings_open", ARC9_OpenSettings)

