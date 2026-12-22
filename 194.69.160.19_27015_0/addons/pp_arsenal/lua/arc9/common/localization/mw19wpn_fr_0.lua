-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/common/localization/mw19wpn_fr.lua
L = {} -- English, UO by Moka

local lineb = "\n"

local changeammo = { -- UO
pistol = lineb .. "Change le type de munitions en <color=255,255,100>munitions pour pistolet</color>.",
["357"] = lineb .. "Change le type de munitions en <color=255,255,100>munitions Magnum</color>.",
smg1 = lineb .. "Change le type de munitions en <color=255,255,100>munitions pour carabine</color>.",
ar2 = lineb .. "Change le type de munitions en <color=255,255,100>munitions pour fusil d'assaut</color>.",
buckshot = lineb .. "Change le type de munitions en <color=255,255,100>munitions pour fusil à pompe</color>.",
sniperpenetratedround = lineb .. "Change le type de munitions en <color=255,255,100>munitions pour fusil de précision</color>.",
smg1_grenade = lineb .. "Change le type de munitions en <color=255,255,100>grenades à fusil</color>.",
xbowbolt = lineb .. "Change le type de munitions en <color=255,255,100>carreaux d'arbalète</color>.",
}

//////////////////////////////////////////////////////////////////////
////////////////////////////////////////// Notes
-- 1) If "-- UO" is listed after the string, it is unofficial and its translation is not taken from MW19.
-- Therefore they will either remain untranslated (and remain in English) or require community contribution to fix.

-- 2) If a string uses "ARC9:GetPhrase" in it, then do not touch it. It uses another localization as its quick access.

///////////////////////////// Various Universal Information
//////////////////// Settings

//////////////////// Trivia
/////////// Caliber -- UO
L["mw19_caliber"] = "Calibre3"

L["mw19_caliber_556"] = "5.56 NATO" -- Kilo 141, M4A1, FR 5.56, M13, RAM-7, Grau 5.56, SA87, Holger-26, Bruen Mk9, FiNN LMG
L["mw19_caliber_762"] = "7.62 NATO" -- FAL, FN Scar 17, M91, EBR-14
L["mw19_caliber_762soviet"] = "7,62 soviétique" -- AK-47, CR-56 AMAX, SKS
L["mw19_caliber_762mmr"] = "7,62 × 54 mm R" -- PKM, Dragunov
L["mw19_caliber_792mauser"] = "7,92 Mauser" -- MG34, Kar98k
L["mw19_caliber_545"] = "5.45×39mm" -- AN-94
L["mw19_caliber_127x55"] = "12.7×55mm" -- Oden
L["mw19_caliber_127x108"] = "12.7×108mm" -- HDR
L["mw19_caliber_939"] = "9×39mm" -- AS VAL
L["mw19_caliber_919"] = "9 mm Parabellum" -- AUG, MP5, Uzi, ISO, CX-9, M19, Renetti
L["mw19_caliber_57x28"] = "5.7×28mm" -- P90
L["mw19_caliber_918"] = "9 mm Makarov" -- PP19 Bizon, Sykov
L["mw19_caliber_46x30"] = "4.6×30mm" -- MP7
L["mw19_caliber_45acp"] = ".45 ACP" -- Striker 45, Fennec, X16, 1911
L["mw19_caliber_12gauge"] = "Calibre 12" -- All Shotguns
L["mw19_caliber_338"] = ".338 Norma Mag" -- RAAL MG
L["mw19_caliber_45-70"] = ".45-70 Government" -- MK2 Carbine
L["mw19_caliber_bolt"] = "Carreau de 20 pouces" -- Crossbow
L["mw19_caliber_300"] = ".300 Win Mag" -- SP-R 208
L["mw19_caliber_50bmg"] = ".50 BMG" -- AX-50, Rytec AMR
L["mw19_caliber_357"] = ".357 Magnum" -- .357
L["mw19_caliber_50p"] = ".50 pistolet" -- .50 GS

/////////// Country of Origin -- UO
L["mw19_country"] = "Pays d'origine1"

L["mw19_country_austria"] = "Autriche"
L["mw19_country_belgium"] = "Belgique"
L["mw19_country_czechrepublic"] = "République tchèque"
L["mw19_country_france"] = "France"
L["mw19_country_germany"] = "Allemagne"
L["mw19_country_israel"] = "Israël"
L["mw19_country_italy"] = "Italie"
L["mw19_country_russia"] = "Russie"
L["mw19_country_southafrica"] = "Afrique du Sud"
L["mw19_country_sovietunion"] = "Union soviétique"
L["mw19_country_sweden"] = "Suède"
L["mw19_country_switzerland"] = "Suisse"
L["mw19_country_uk"] = "Royaume-Uni"
L["mw19_country_usa"] = "États-Unis"
L["mw19_country_japan"] = "Japon"

/////////// Manufacturer
L["mw19_manufacturer"] = "Fabricant2" -- UO

L["mw19_manufacturer_singuard"] = "Singuard Arms" -- Kilo 141

L["mw19_manufacturer_forgetac"] = "FORGE TAC Manufacturing" -- M4A1, FR 5.56, FN Scar 17, RAM-7, P90, Striker 45, Fennec, CX-9, R9-0, Holger-26, EBR-14, .50 GS

L["mw19_manufacturer_tempus"] = "Tempus Armament Inc." -- M13, 725, Bruen Mk9, FiNN LMG

L["mw19_manufacturer_verdansk"] = "Verdansk Arms Plant" -- AN-94, AS VAL, SKS

L["mw19_manufacturer_fss"] = "FSS" -- MP5, MP7, M91, MK2 Carbine

L["mw19_manufacturer_cronen"] = "Cronen Industries" -- Uzi

L["mw19_manufacturer_zlr"] = "ZLR Special Inc." -- ISO, RAAL MG

L["mw19_manufacturer_xrk"] = "XRK" -- Model 680, JAK-12, M19

L["mw19_manufacturer_vlk"] = "VLK Inc." -- VLK Rogue

L["mw19_manufacturer_sloan"] = "Sloan Precision" -- SP-R 208

L["mw19_manufacturer_cronen"] = "Cronen" -- AX-50

L["mw19_manufacturer_silverfield"] = "Silverfield Ordnance" -- Rytec AMR, Renetti

L["mw19_manufacturer_corvus"] = "Corvus Defence" -- M19

L["mw19_manufacturer_stvol"] = "Stvol Tactical" -- PILA

/////////// Weight -- UO
L["mw19_weight"] = "Poids (Loaded)4"
L["mw19_weight_val"] = "%s kg / ~%s lb"

/////////// Projectile Weight -- UO
L["mw19_weight_projectile"] = "Projectile Poids5"
L["mw19_weight_projectile_val"] = "%s g"

/////////// Authors -- UO
L["mw19_assets"] = "Ressources2"
L["mw19_author"] = "Auteur1"

/////////// Weapon Categories
L["mw19_category_weapon_ar"] = "Fusils d'assaut"
L["mw19_category_weapon_smg"] = "Mitraillettes"
L["mw19_category_weapon_shotgun"] = "Fusils à pompe"
L["mw19_category_weapon_lmg"] = "Mitrailleuses"
L["mw19_category_weapon_marksman"] = "Fusils tactiques"
L["mw19_category_weapon_sniper"] = "Fusils de précision"
L["mw19_category_weapon_melee"] = "Mêlée"
L["mw19_category_weapon_throwable"] = "Mortel & Tactique"

L["mw19_category_weapon_handgun"] = "Armes de poing"
L["mw19_category_weapon_handgun_akimbo"] = "Armes de poing (Akimbo)"
L["mw19_category_weapon_launcher"] = "Lanceurs"

/////////// Weapon Classes
L["mw19_class_weapon_ar"] = "Fusil d'assaut"
L["mw19_class_weapon_smg"] = "Mitraillette"
L["mw19_class_weapon_shotgun"] = "Fusil à pompe"
L["mw19_class_weapon_lmg"] = "Mitrailleuse"
L["mw19_class_weapon_marksman"] = "Fusil tactique"
L["mw19_class_weapon_sniper"] = "Fusil de précision"
L["mw19_class_weapon_melee"] = "Mêlée"
L["mw19_class_weapon_lethal"] = "Mortel"
L["mw19_class_weapon_tactical"] = "Tactique"
L["mw19_class_weapon_grenade"] = "Grenade" -- UO

L["mw19_class_weapon_handgun"] = "Arme de poing"
L["mw19_class_weapon_launcher"] = "Lanceur"

//////////////////////////////////////////////////////////////////////
///////////////////////////// Attachments
//////////////////// Customize
L["mw19_category_camouflage"] = "Camouflage"
L["mw19_category_reticle"] = "Réticule"
L["mw19_category_charm"] = "Porte-bonheur"
L["mw19_category_sticker"] = "Autocollant"

//////////////////// Attachment Categories
L["mw19_category_muzzle"] = "Bouche"
L["mw19_category_barrel"] = "Canon"
L["mw19_category_laser"] = "Laser"
L["mw19_category_optic"] = "Optique"
L["mw19_category_stock"] = "Crosse"
L["mw19_category_underbarrel"] = "Sous-canon"
L["mw19_category_magazine"] = "Chargeur"
L["mw19_category_reargrip"] = "Poignée arrière"

-- Specific to Handguns
L["mw19_category_triggeraction"] = "Mécanisme de détente"

-- Specific to the R9-0 Shotgun
L["mw19_category_pumps"] = "Pompes"

-- Specific to the 725 Shotgun
L["mw19_category_guard"] = "Garde-main"

-- Specific to the VLK Rogue Shotgun
L["mw19_category_pumpgrip"] = "Poignée de pompe"

-- Specific to the Crossbow Marksman Rifle
L["mw19_category_cable"] = "Câble"
L["mw19_category_arms"] = "Branches"
L["mw19_category_bolt"] = "Culasse"

-- Specific to the SP-R 208 Marksman Rifle
L["mw19_category_boltassembly"] = "Ensemble de culasse"

-- Custom ones for the addon
L["mw19_category_ammo"] = "Munitions" -- UO
L["mw19_category_function"] = "Fonctionnement" -- UO
L["mw19_category_grip"] = "Poignée avant" -- UO
L["mw19_category_misc"] = "Divers" -- UO
L["mw19_category_rails"] = "Rails" -- UO
L["mw19_category_receiver"] = "Boîtier" -- UO
L["mw19_category_skins"] = "Apparences" -- UO
L["mw19_category_slide"] = "Glissière" -- UO, "Pistol Slide"
L["mw19_category_stats"] = "Statistiques" -- UO
L["mw19_category_view"] = "Vue" -- UO

//////////////////// Folder Names
-- Stocks
L["mw19_folder_tube2"] = "Tube" -- UO

-- Other
L["mw19_folder_other2"] = "Autre" -- UO
L["mw19_folder_side2"] = "Côté" -- UO

//////////////////// Firemodes
-- L["mw19_firemode_pump"] = "PUMP"

L["mw19_firemode_single"] = "COUP PAR COUP" -- UO
L["mw19_firemode_double"] = "DOUBLE" -- UO
L["mw19_firemode_throwable"] = "À LANCER" -- UO
L["mw19_firemode_plant"] = "À POSER" -- UO, "Plant" the bomb
L["mw19_firemode_melee"] = "CORPS À CORPS" -- UO
L["mw19_firemode_lockon"] = "LOCK-ACTIVÉ" -- UO
L["mw19_firemode_lockon_top"] = "LOCK-DÉSACTIVÉ (GROUND)" -- UO
L["mw19_firemode_guided"] = "GUIDÉ" -- UO
L["mw19_firemode_unguided"] = "NON GUIDÉ" -- UO

//////////////////////////////////////////////////////////////////////
///////////////////////////// Base Attachments
-- Stats
L["mw19_optic_stat_zoom2"] = "Grossissement" -- Most scopes
L["mw19_ammo_stat_ignite_chance"] = "Activé Hit: Chance to Ignite Target" -- UO

////////////////////  Default Scopes
L["cod2019_optic_default_svd.printname"] = "Lunette d'origine" -- UO
L["cod2019_optic_default_svd.compactname"] = "D'origine" -- UO
L["cod2019_optic_default_svd.description"] = "Lunette d'origine du Dragunov à grossissement <color=100,255,100>5.5x</color>. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

L["cod2019_optic_default_hdr.printname"] = ARC9:GetPhrase("cod2019_optic_default_svd.printname") or "Lunette d'origine" -- UO
L["cod2019_optic_default_hdr.compactname"] = ARC9:GetPhrase("cod2019_optic_default_svd.compactname") or "D'origine" -- UO
L["cod2019_optic_default_hdr.description"] = "Lunette d'origine du HDR à grossissement <color=100,255,100>6.0x</color>. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

L["cod2019_optic_default_ax50.printname"] = ARC9:GetPhrase("cod2019_optic_default_svd.printname") or "Lunette d'origine" -- UO
L["cod2019_optic_default_ax50.compactname"] = ARC9:GetPhrase("cod2019_optic_default_svd.compactname") or "D'origine" -- UO
L["cod2019_optic_default_ax50.description"] = "Lunette d'origine de l'AX-50 à grossissement <color=100,255,100>5.5x</color>. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

L["cod2019_optic_default_rytec.printname"] = ARC9:GetPhrase("cod2019_optic_default_svd.printname") or "Lunette d'origine" -- UO
L["cod2019_optic_default_rytec.compactname"] = ARC9:GetPhrase("cod2019_optic_default_svd.compactname") or "D'origine" -- UO
L["cod2019_optic_default_rytec.description"] = "Lunette d'origine du Rytec AMR à grossissement <color=100,255,100>4.5x</color>. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

L["cod2019_optic_default_strela.printname"] = ARC9:GetPhrase("cod2019_optic_default_svd.printname") or "Lunette d'origine" -- UO
L["cod2019_optic_default_strela.compactname"] = ARC9:GetPhrase("cod2019_optic_default_svd.compactname") or "D'origine" -- UO
L["cod2019_optic_default_strela.description"] = "Viseur d'origine du Strela-P à grossissement <color=100,255,100>3.0x</color>."

L["cod2019_optic_default_pila.printname"] = ARC9:GetPhrase("cod2019_optic_default_svd.printname") or "Lunette d'origine" -- UO
L["cod2019_optic_default_pila.compactname"] = ARC9:GetPhrase("cod2019_optic_default_svd.compactname") or "D'origine" -- UO
L["cod2019_optic_default_pila.description"] = "Viseur d'origine du PILA à grossissement <color=100,255,100>3.0x</color>."

L["cod2019_optic_default_m32.printname"] = "MGL-32 Grenade Launcher Viseur"
L["cod2019_optic_default_m32.compactname"] = "MGL GLS"
L["cod2019_optic_default_m32.description"] = "Viseur d'origine du MGL-32 à grossissement <color=100,255,100>3.5x</color>."

////////////////////  Ammo
L["cod2019_ammo_ap.printname"] = "Perforantes Cartouches" -- UO
L["cod2019_ammo_ap.compactname"] = "AP" -- UO
L["cod2019_ammo_ap.description"] = "Munitions en matériau durci conçues pour perforer les blindages.\nForte pénétration, mais potentiel de blessure réduit." -- UO

L["cod2019_ammo_hr.printname"] = "Cartouches à fort ricochet" -- UO
L["cod2019_ammo_hr.compactname"] = "RIC" -- UO
L["cod2019_ammo_hr.description"] = "Munitions en matériau tendre conçues pour ricocher sur les surfaces.\nForte capacité de ricochet, mais dégâts réduits." -- UO

L["cod2019_ammo_fra.printname"] = "Pointe creuse Cartouches" -- UO
L["cod2019_ammo_fra.compactname"] = "HP" -- UO
L["cod2019_ammo_fra.description"] = "Munitions à pointe creuse se dilatant dans la cible pour la neutraliser plus facilement.\nTrès utilisées par la police et les civils pour leur faible pénétration et leur faible risque de ricochet." -- UO

L["cod2019_ammo_subsonic.printname"] = "Profil bas Cartouches" -- UO
L["cod2019_ammo_subsonic.compactname"] = "BR" -- UO
L["cod2019_ammo_subsonic.description"] = "Munitions à charge de poudre réduite pour faciliter le maniement.\nAméliorent le contrôle du recul, au détriment de la portée." -- UO

L["cod2019_ammo_tracer_col.printname"] = "Cartouches traçantes à la couleur de l'arme" -- UO
L["cod2019_ammo_tracer_col.compactname"] = "TRA" -- UO
L["cod2019_ammo_tracer_col.description"] = "Munitions traçantes dont la couleur correspond à celle de votre physgun.\n\nPlutôt sympa, non ?" -- UO

L["cod2019_ammo_tracer_random.printname"] = "Rainbow Tracer Cartouches" -- UO
L["cod2019_ammo_tracer_random.compactname"] = "ARC" -- UO
L["cod2019_ammo_tracer_random.description"] = "Munitions traçantes aux différentes couleurs de l'arc-en-ciel." -- UO

L["cod2019_ammo_db.printname"] = "Incendiaire Cartouches" -- UO
L["cod2019_ammo_db.compactname"] = "Inc." -- UO
L["cod2019_ammo_db.description"] = "Munitions incendiaires pouvant enflammer les cibles à l'impact." -- UO

L["cod2019_ammo_he.printname"] = "Cartouches hautement explosives" -- UO
L["cod2019_ammo_he.compactname"] = "HE" -- UO
L["cod2019_ammo_he.description"] = "Munitions explosives sacrifiant les dégâts directs pour infliger des dégâts autour du point d'impact.\nL'effet est spectaculaire, mais les projectiles ne peuvent emporter qu'une très petite charge explosive." -- UO

////////// Shotgun Ammo
L["cod2019_ammo_sg_magnum.printname"] = "Chevrotine Magnum 8,5 mm" -- UO
L["cod2019_ammo_sg_magnum.compactname"] = "MAG" -- UO
L["cod2019_ammo_sg_magnum.description"] = "Chevrotine puissante contenant moins de plombs, mais de plus grande taille.\nAméliore la puissance à courte portée, au détriment de la portée et de la précision." -- UO

L["cod2019_ammo_sg_slug.printname"] = "12mm Full-bore Balle pleine" -- UO
L["cod2019_ammo_sg_slug.compactname"] = "BALLE PLEINE" -- UO
L["cod2019_ammo_sg_slug.description"] = "Projectile unique de grande taille chargé dans une cartouche de fusil à pompe.\nSa forme aérodynamique augmente fortement la portée efficace." -- UO

L["cod2019_ammo_sg_flechette.printname"] = "Flechette Cartouches" -- UO
L["cod2019_ammo_sg_flechette.compactname"] = "FLÉ" -- UO
L["cod2019_ammo_sg_flechette.description"] = "Charge contenant des projectiles fins en forme de fléchette.\nResserre la dispersion et augmente la portée et la pénétration, au détriment de la puissance d'arrêt." -- UO

L["cod2019_ammo_sg_frag.printname"] = "« FRAG-12 » hautement explosives" -- UO
L["cod2019_ammo_sg_frag.compactname"] = "FRAG-12" -- UO
L["cod2019_ammo_sg_frag.description"] = "Charge contenant un projectile unique rempli d'un composé explosif.\nInflige des dégâts dans un petit rayon autour du point d'impact." -- UO

L["cod2019_ammo_sg_rebounder.printname"] = "10mm Rebounder Cartouches" -- UO
L["cod2019_ammo_sg_rebounder.compactname"] = "RIC" -- UO
L["cod2019_ammo_sg_rebounder.description"] = "Charge contenant des plombs spéciaux ayant une forte probabilité de ricochet.\nLes plombs rebondissent quel que soit l'angle et infligent davantage de dégâts après chaque ricochet.\nLes dégâts directs à l'impact sont toutefois réduits." -- UO

L["cod2019_ammo_sg_frag_x4.printname"] = "« FRAG-12 » hautement explosives x4" -- UO
L["cod2019_ammo_sg_frag_x4.compactname"] = "FRAG-12 x4" -- UO
L["cod2019_ammo_sg_frag_x4.description"] = "Charge contenant quatre projectiles remplis de composés explosifs.\nInflige des dégâts dans un petit rayon autour du point d'impact." -- UO

L["cod2019_ammo_sg_db.printname"] = "« Souffle du dragon »" -- UO
L["cod2019_ammo_sg_db.compactname"] = "SD" -- UO
L["cod2019_ammo_sg_db.description"] = "Charge contenant des plombs de magnésium qui enflamment la cible à l'impact." -- UO

////////////////////  Etc.
L["cod2019_etc_ammo_extend.printname"] = "Léger Allongé Mag" -- UO
L["cod2019_etc_ammo_extend.compactname"] = "Léger EM" -- UO
L["cod2019_etc_ammo_extend.description"] = "Chargeurs personnalisés allongés emportant <color=100,255,100>33%</color> de munitions supplémentaires." -- UO

L["cod2019_attach_grip_support.printname"] = "Poignée Support" -- UO
L["cod2019_attach_grip_support.compactname"] = "Poignée S." -- UO
L["cod2019_attach_grip_support.description"] = "Permet d'installer des poignées avant sur les armes de poing. <color=255,100,100>Ne permet pas d'installer aussi des lasers.</color>" -- UO

L["cod2019_view_alt_pistol.printname"] = "Vue alternative" -- UO
L["cod2019_view_alt_pistol.compactname"] = "Vue alt." -- UO
L["cod2019_view_alt_pistol.description"] = "Angle de vue alternatif." -- UO

L["cod2019_attach_laser_rail.printname"] = "Support de laser" -- UO
L["cod2019_attach_laser_rail.compactname"] = "Supp. laser" -- UO
L["cod2019_attach_laser_rail.description"] = "Permet d'installer des viseurs laser sur votre arme." -- UO

L["cod2019_attach_laser_rail_2.printname"] = ARC9:GetPhrase("cod2019_attach_laser_rail.printname")
L["cod2019_attach_laser_rail_2.compactname"] = ARC9:GetPhrase("cod2019_attach_laser_rail.compactname")
L["cod2019_attach_laser_rail_2.description"] = "Permet d'installer de petits viseurs laser cylindriques sur votre arme." -- UO

L["cod2019_attach_laser_cylinder.printname"] = ARC9:GetPhrase("cod2019_attach_laser_rail.printname")
L["cod2019_attach_laser_cylinder.compactname"] = ARC9:GetPhrase("cod2019_attach_laser_rail.compactname")
L["cod2019_attach_laser_cylinder.description"] = ARC9:GetPhrase("cod2019_attach_laser_rail.description")

L["cod2019_attach_laser_cylinder_2.printname"] = ARC9:GetPhrase("cod2019_attach_laser_rail.printname")
L["cod2019_attach_laser_cylinder_2.compactname"] = ARC9:GetPhrase("cod2019_attach_laser_rail.compactname")
L["cod2019_attach_laser_cylinder_2.description"] = ARC9:GetPhrase("cod2019_attach_laser_rail_2.description")

////////////////////  Grips
L["cod2019_attach_grip_foregrip_side.printname"] = "ARC Poignée avant" -- UO
L["cod2019_attach_grip_foregrip_side.compactname"] = "ARC" -- UO
L["cod2019_attach_grip_foregrip_side.description"] = "La poignée avant allongée réduit le recul vertical et stabilise le tir au jugé pour les tactiques de guérilla rapides." -- cod2019_grips_merc.description

L["cod2019_grips_none.printname"] = "Prise alternative" -- UO
L["cod2019_grips_none.compactname"] = "Prise alt." -- UO
L["cod2019_grips_none.description"] = "Style de prise en main alternatif." -- UO

L["cod2019_grips_none2.printname"] = "Prise alternative II" -- UO
L["cod2019_grips_none2.compactname"] = "Prise alt. II" -- UO
L["cod2019_grips_none2.description"] = ARC9:GetPhrase("cod2019_grips_none.description") or "Style de prise en main alternatif." -- UO

L["cod2019_grips_alt_cclamp.printname"] = "Prise en pince" -- UO
L["cod2019_grips_alt_cclamp.compactname"] = "En pince" -- UO
L["cod2019_grips_alt_cclamp.description"] = ARC9:GetPhrase("cod2019_grips_none.description")

L["cod2019_grips_alt_nocclamp.printname"] = "Sans prise en pince" -- UO
L["cod2019_grips_alt_nocclamp.compactname"] = "Sans pince" -- UO
L["cod2019_grips_alt_nocclamp.description"] = ARC9:GetPhrase("cod2019_grips_none.description")

L["cod2019_striker45_noclamp.printname"] = ARC9:GetPhrase("cod2019_grips_alt_nocclamp.printname")
L["cod2019_striker45_noclamp.compactname"] = ARC9:GetPhrase("cod2019_grips_alt_nocclamp.compactname")
L["cod2019_striker45_noclamp.description"] = ARC9:GetPhrase("cod2019_grips_none.description")

////////////////////  Perks












////////////////////  Scopes
L["cod2019_model680_iron.printname"] = "Remove Support de viseur" -- UO
L["cod2019_model680_iron.compactname"] = "R. Viseur M." -- UO
L["cod2019_model680_iron.description"] = "Retire le support de viseur du Model 680 pour affiner son profil." -- UO

////////////////////  Stocks
L["cod2019_stock_vlk.printname"] = "VLK Rogue Crosse" -- UO
L["cod2019_stock_vlk.compactname"] = "Rogue" -- UO
L["cod2019_stock_vlk.description"] = "Crosse conçue pour améliorer l'agilité pendant la visée." -- mw19stockdesc.light

L["cod2019_stock_amax.printname"] = "CR-56 AMAX Crosse" -- UO
L["cod2019_stock_amax.compactname"] = "AMAX" -- UO
L["cod2019_stock_amax.description"] = "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée." -- mw19stockdesc.vlight

L["cod2019_stock_slima.printname"] = "RAAL MG Crosse" -- UO
L["cod2019_stock_slima.compactname"] = "RAAL MG" -- UO
L["cod2019_stock_slima.description"] = "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement." -- mw19stockdesc.medium

L["cod2019_stock_m4.printname"] = "M4A1 Crosse" -- UO
L["cod2019_stock_m4.compactname"] = "M4A1" -- UO
L["cod2019_stock_m4.description"] = "Crosse robuste stabilisant la visée pour les tirs de précision." -- mw19stockdesc.heavy

L["cod2019_stock_origin12.printname"] = "Crosse de fusil à pompe Origin 12" -- UO
L["cod2019_stock_origin12.compactname"] = "Origin 12" -- UO
L["cod2019_stock_origin12.description"] = ARC9:GetPhrase("cod2019_stock_vlk.description")

L["cod2019_m32_stock_retract.printname"] = "Shortened Crosse" -- UO
L["cod2019_m32_stock_retract.compactname"] = "Raccourcie" -- UO
L["cod2019_m32_stock_retract.description"] = "Raccourcit la crosse pour améliorer <color=100,255,100>l'agilité.</color>" -- UO

////////////////////  Buffer Tubes
L["cod2019_stock_tube.printname"] = "FTAC Léger Tube de crosse" -- UO
L["cod2019_stock_tube.compactname"] = "FTAC L." -- UO
L["cod2019_stock_tube.description"] = "Tube de crosse en aluminium permettant l'installation de crosses de remplacement." -- UO

L["cod2019_stock_tube_vlk.printname"] = "VLK Tube de crosse" -- UO
L["cod2019_stock_tube_vlk.compactname"] = "VLK" -- UO
L["cod2019_stock_tube_vlk.description"] = "Tube de crosse personnalisé permettant l'installation de crosses de remplacement." -- UO

L["cod2019_stock_tube_origin12.printname"] = "FTAC Tube de crosse" -- UO
L["cod2019_stock_tube_origin12.compactname"] = "FTAC" -- UO
L["cod2019_stock_tube_origin12.description"] = "Tube de crosse robuste permettant l'installation de crosses de remplacement." -- UO

////////////////////  EFT (Escape from Tarkov) Support
L["cod2019_eft_grips.printname"] = "Poignées « EFT »" -- UO
L["cod2019_eft_grips.compactname"] = "EFT" -- UO
L["cod2019_eft_grips.description"] = "Permet d'installer les poignées avant des extensions <color=255,255,100>Escape from Tarkov</color>.\n\nRemarque : ressources non optimisées, susceptibles de produire des <color=255,100,100>défauts visuels</color>.\nL'« ergonomie » n'a <color=255,100,100>aucun effet</color>." -- UO

L["cod2019_eft_muzzle.printname"] = "Bouches « EFT »" -- UO
L["cod2019_eft_muzzle.compactname"] = ARC9:GetPhrase("cod2019_eft_grips.compactname")
L["cod2019_eft_muzzle.description"] = "Permet d'installer les accessoires de bouche des extensions <color=255,255,100>Escape from Tarkov</color>.\n\nRemarque : ressources non optimisées, susceptibles de produire des <color=255,100,100>défauts visuels</color>.\nL'« ergonomie » n'a <color=255,100,100>aucun effet</color>." -- UO

L["cod2019_eft_scopes.printname"] = "Optiques « EFT »" -- UO
L["cod2019_eft_scopes.compactname"] = ARC9:GetPhrase("cod2019_eft_grips.compactname")
L["cod2019_eft_scopes.description"] = "Permet d'installer les optiques des extensions <color=255,255,100>Escape from Tarkov</color>.\n\nRemarque : ressources non optimisées, susceptibles de produire des <color=255,100,100>défauts visuels</color>.\nL'« ergonomie » n'a <color=255,100,100>aucun effet</color>." -- UO

L["cod2019_eft_scopes_pistol.printname"] = ARC9:GetPhrase("cod2019_eft_scopes.printname")
L["cod2019_eft_scopes_pistol.compactname"] = ARC9:GetPhrase("cod2019_eft_grips.compactname")
L["cod2019_eft_scopes_pistol.description"] = ARC9:GetPhrase("cod2019_eft_scopes.description")

L["cod2019_eft_stocks.printname"] = "Crosses « EFT »" -- UO
L["cod2019_eft_stocks.compactname"] = ARC9:GetPhrase("cod2019_eft_grips.compactname")
L["cod2019_eft_stocks.description"] = "Permet d'installer les crosses des extensions <color=255,255,100>Escape from Tarkov</color>.\n\nRemarque : ressources non optimisées, susceptibles de produire des <color=255,100,100>défauts visuels</color>.\nL'« ergonomie » n'a <color=255,100,100>aucun effet</color>." -- UO

L["cod2019_eft_tactical.printname"] = "Équipements tactiques « EFT »" -- UO
L["cod2019_eft_tactical.compactname"] = ARC9:GetPhrase("cod2019_eft_grips.compactname")
L["cod2019_eft_tactical.description"] = "Permet d'installer les équipements tactiques des extensions <color=255,255,100>Escape from Tarkov</color>.\n\nRemarque : ressources non optimisées, susceptibles de produire des <color=255,100,100>défauts visuels</color>.\nL'« ergonomie » n'a <color=255,100,100>aucun effet</color>." -- UO

L["cod2019_eft_tactical_pistl.printname"] = "Grands équipements tactiques « EFT »" -- UO
L["cod2019_eft_tactical_pistl.compactname"] = ARC9:GetPhrase("cod2019_eft_grips.compactname")
L["cod2019_eft_tactical_pistl.description"] = "Permet d'installer les grands équipements tactiques des extensions <color=255,255,100>Escape from Tarkov</color>.\n\nRemarque : ressources non optimisées, susceptibles de produire des <color=255,100,100>défauts visuels</color>.\nL'« ergonomie » n'a <color=255,100,100>aucun effet</color>." -- UO

////////////////////  GSR (Gunsmith Reloaded) Support
L["cod2019_attach_support_gsr_laser_pstl.printname"] = "Lasers « GSR »" -- UO
L["cod2019_attach_support_gsr_laser_pstl.compactname"] = "GSR" -- UO
L["cod2019_attach_support_gsr_laser_pstl.description"] = "Permet d'installer les accessoires laser de l'extension <color=255,255,100>Gunsmith Reloaded</color>.\n\nRemarque : ressources non optimisées, susceptibles de produire des <color=255,100,100>défauts visuels</color>." -- UO

L["cod2019_attach_support_gsr_optics.printname"] = "Optiques « GSR »" -- UO
L["cod2019_attach_support_gsr_optics.compactname"] = ARC9:GetPhrase("cod2019_attach_support_gsr_laser_pstl.compactname")
L["cod2019_attach_support_gsr_optics.description"] = "Permet d'installer les optiques des extensions <color=255,255,100>Gunsmith Reloaded</color>.\n\nRemarque : ressources non optimisées, susceptibles de produire des <color=255,100,100>défauts visuels</color>." -- UO

L["cod2019_attach_support_gsr_optics_pistols.printname"] = ARC9:GetPhrase("cod2019_attach_support_gsr_optics.printname")
L["cod2019_attach_support_gsr_optics_pistols.compactname"] = ARC9:GetPhrase("cod2019_attach_support_gsr_laser_pstl.compactname")
L["cod2019_attach_support_gsr_optics_pistols.description"] = ARC9:GetPhrase("cod2019_attach_support_gsr_optics.description")

L["cod2019_attach_support_gsr_muzzles.printname"] = "Bouches « GSR »" -- UO
L["cod2019_attach_support_gsr_muzzles.compactname"] = ARC9:GetPhrase("cod2019_attach_support_gsr_laser_pstl.compactname")
L["cod2019_attach_support_gsr_muzzles.description"] = "Permet d'installer les accessoires de bouche de l'extension <color=255,255,100>Gunsmith Reloaded</color>.\n\nRemarque : ressources non optimisées, susceptibles de produire des <color=255,100,100>défauts visuels</color>." -- UO

L["cod2019_attach_support_gsr_muzzles_pistols.printname"] = ARC9:GetPhrase("cod2019_attach_support_gsr_muzzles.printname")
L["cod2019_attach_support_gsr_muzzles_pistols.compactname"] = ARC9:GetPhrase("cod2019_attach_support_gsr_laser_pstl.compactname")
L["cod2019_attach_support_gsr_muzzles_pistols.description"] = ARC9:GetPhrase("cod2019_attach_support_gsr_muzzles.description")

L["cod2019_attach_support_gsr_muzzles_alt.printname"] = ARC9:GetPhrase("cod2019_attach_support_gsr_muzzles.printname")
L["cod2019_attach_support_gsr_muzzles_alt.compactname"] = ARC9:GetPhrase("cod2019_attach_support_gsr_laser_pstl.compactname")
L["cod2019_attach_support_gsr_muzzles_alt.description"] = ARC9:GetPhrase("cod2019_attach_support_gsr_muzzles.description")

L["cod2019_attach_support_gsr_grips.printname"] = "Poignées « GSR »" -- UO
L["cod2019_attach_support_gsr_grips.compactname"] = ARC9:GetPhrase("cod2019_attach_support_gsr_laser_pstl.compactname")
L["cod2019_attach_support_gsr_grips.description"] = "Permet d'installer les poignées avant de l'extension <color=255,255,100>Gunsmith Reloaded</color>.\n\nRemarque : ressources non optimisées, susceptibles de produire des <color=255,100,100>défauts visuels</color>." -- UO

////////////////////  Custom Crossbow Ammo
L["cod2019_ammo_crossbow_rock.printname"] = "Pierre FTAC de 30 g" -- UO
L["cod2019_ammo_crossbow_rock.compactname"] = "Pierre" -- UO
L["cod2019_ammo_crossbow_rock.description"] = "Remplace les carreaux aérodynamiques par une <color=100,255,100>pierre</color>.\n\nPour le <color=100,255,100>tailleur de pierre</color> qui sommeille en nous." -- UO

L["cod2019_ammo_crossbow_he.printname"] = "FTAC Contact 20\" Carreaux" -- UO
L["cod2019_ammo_crossbow_he.compactname"] = "Contact" -- UO
L["cod2019_ammo_crossbow_he.description"] = "Carreaux à pointe contenant un <color=255,255,100>composé explosif à basse pression</color>. <color=255,100,100>Les carreaux ne peuvent pas être récupérés</color> et ne sont pas détectés par les systèmes Trophy." -- UO

////////////////////  Custom RPG-7 Ammo
L["cod2019_ammo_rpg_rock.printname"] = "« Bêche » de 37 pouces" -- UO
L["cod2019_ammo_rpg_rock.compactname"] = "« Bêche »" -- UO
L["cod2019_ammo_rpg_rock.description"] = "Remplace les charges hautement explosives par des <color=100,255,100>bêches</color> bien affûtées.\nQu'ils creusent leur propre tombe." -- UO

L["cod2019_ammo_rpg_harpoon.printname"] = "Harpon de 37 pouces" -- UO
L["cod2019_ammo_rpg_harpoon.compactname"] = "Harpon" -- UO
L["cod2019_ammo_rpg_harpoon.description"] = "Remplace les charges hautement explosives par des <color=100,255,100>harpons</color> très pointus.\nIls ne nous échapperont pas." -- UO

////////////////////  Custom MGL-32 Ammo
L["cod2019_ammo_gl_rock.printname"] = "40 mm à pierre" -- UO
L["cod2019_ammo_gl_rock.compactname"] = "Pierre" -- UO
L["cod2019_ammo_gl_rock.description"] = "Cartouches personnalisées de 40 mm remplies de <color=100,255,100>pierres</color>." -- UO

L["cod2019_ammo_gl_flash.printname"] = "40 mm aveuglant" -- UO
L["cod2019_ammo_gl_flash.compactname"] = "Aveuglante" -- UO
L["cod2019_ammo_gl_flash.description"] = "Cartouches personnalisées de 40 mm à charge <color=100,255,100>aveuglante</color> non létale, conçues pour aveugler temporairement l'ennemi." -- UO, partially taken from M203 40mm Flash

L["cod2019_ammo_gl_inc.printname"] = "40mm Incendiaire" -- UO
L["cod2019_ammo_gl_inc.compactname"] = "Incendiaire" -- UO
L["cod2019_ammo_gl_inc.description"] = "Cartouches personnalisées de 40 mm à charge <color=100,255,100>incendiaire</color> létale." -- UO, partially taken from M203 40mm Incendiary

L["cod2019_ammo_gl_smoke.printname"] = "40 mm fumigène" -- UO
L["cod2019_ammo_gl_smoke.compactname"] = "Fumigène" -- UO
L["cod2019_ammo_gl_smoke.description"] = "Cartouches personnalisées de 40 mm à charge <color=100,255,100>fumigène</color> non létale, conçues pour dissimuler vos déplacements." -- UO, partially taken from M203 40mm Smokescreen

L["cod2019_ammo_gl_gas.printname"] = "40 mm gaz" -- UO
L["cod2019_ammo_gl_gas.compactname"] = "Gaz" -- UO
L["cod2019_ammo_gl_gas.description"] = "Cartouches personnalisées de 40 mm à charge de <color=100,255,100>gaz</color> partiellement létal, créant un nuage au point d'impact.\nPlusieurs tirs au même endroit <color=100,255,100>augmentent sa létalité</color>." -- UO

L["cod2019_ammo_gl_slug.printname"] = "40 mm à balle pleine" -- UO
L["cod2019_ammo_gl_slug.compactname"] = "Balle pleine" -- UO
L["cod2019_ammo_gl_slug.description"] = "Cartouches personnalisées de 40 mm contenant de grandes <color=100,255,100>balles pleines</color>." -- UO

L["cod2019_ammo_gl_sticky.printname"] = "40 mm Semtex" -- UO
L["cod2019_ammo_gl_sticky.compactname"] = "Semtex" -- UO
L["cod2019_ammo_gl_sticky.description"] = "Cartouches personnalisées de 40 mm contenant des grenades <color=100,255,100>Semtex</color> létales, adhérant aux surfaces et explosant après un court délai." -- UO

L["cod2019_ammo_gl_mine.printname"] = "40 mm de proximité" -- UO
L["cod2019_ammo_gl_mine.compactname"] = "Prox." -- UO
L["cod2019_ammo_gl_mine.description"] = "Cartouches personnalisées de 40 mm à charge déclenchée par <color=100,255,100>proximité</color>, adhérant aux surfaces." -- UO

L["cod2019_ammo_gl_energy.printname"] = "40 mm IEM" -- UO
L["cod2019_ammo_gl_energy.compactname"] = "IEM" -- UO
L["cod2019_ammo_gl_energy.description"] = "Grenade de 40 mm à <color=100,255,100>impulsion électromagnétique</color>. Brouille temporairement les véhicules, les implants et les équipements électroniques proches." -- UO

L["cod2019_ammo_gl_seeker.printname"] = "40 mm chercheur" -- UO
L["cod2019_ammo_gl_seeker.compactname"] = "Chercheuse" -- UO
L["cod2019_ammo_gl_seeker.description"] = "Cartouches personnalisées de 40 mm contenant des grenades <color=100,255,100>chercheuses</color> insensibles à la chute et pouvant verrouiller les cibles en visée.\nInspirées du <color=175,175,255>Seeker Six</color> de <color=255,25,25>Killing Floor</color>." -- UO

L["cod2019_ammo_gl_buck.printname"] = "40 mm chevrotine" -- UO
L["cod2019_ammo_gl_buck.compactname"] = "Chevrotine" -- UO
L["cod2019_ammo_gl_buck.description"] = "Cartouches personnalisées de 40 mm remplies de <color=100,255,100>chevrotine</color>." -- UO

////////////////////  Custom PILA Ammo
L["cod2019_pila_ammo_guided.printname"] = "Roquettes guidées" -- UO
L["cod2019_pila_ammo_guided.compactname"] = "Guidée" -- UO
L["cod2019_pila_ammo_guided.description"] = "Remplace les roquettes non guidées par des roquettes hautement explosives <color=100,255,100>guidées</color>." -- UO

////////////////////  Custom JOKR Ammo
L["cod2019_jokr_ammo_guided.printname"] = ARC9:GetPhrase("cod2019_pila_ammo_guided.printname")
L["cod2019_jokr_ammo_guided.compactname"] = ARC9:GetPhrase("cod2019_pila_ammo_guided.compactname")
L["cod2019_jokr_ammo_guided.description"] = "Remplace les roquettes à verrouillage par des roquettes hautement explosives <color=100,255,100>guidées</color>. <color=255,100,100>Supprime le verrouillage de cible</color>." -- UO

L["cod2019_jokr_ammo_airstrike.printname"] = "Roquettes à sous-munitions"
L["cod2019_jokr_ammo_airstrike.compactname"] = "Sous-munitions"
L["cod2019_jokr_ammo_airstrike.description"] = "Roquettes se divisant en mini-roquettes <color=100,255,100>à guidage thermique</color> à proximité de leur cible." -- UO

////////////////////  Custom MGL-32 Ammo
L["cod2019_ammo_ubgl_rock.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_rock.printname")
L["cod2019_ammo_ubgl_rock.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_rock.compactname")
L["cod2019_ammo_ubgl_rock.description"] = ARC9:GetPhrase("cod2019_ammo_gl_rock.description")

L["cod2019_ammo_ubgl_flash.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_flash.printname")
L["cod2019_ammo_ubgl_flash.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_flash.compactname")
L["cod2019_ammo_ubgl_flash.description"] = ARC9:GetPhrase("cod2019_ammo_gl_flash.description")

L["cod2019_ammo_ubgl_inc.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_inc.printname")
L["cod2019_ammo_ubgl_inc.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_inc.compactname")
L["cod2019_ammo_ubgl_inc.description"] = ARC9:GetPhrase("cod2019_ammo_gl_inc.description")

L["cod2019_ammo_ubgl_smoke.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_smoke.printname")
L["cod2019_ammo_ubgl_smoke.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_smoke.compactname")
L["cod2019_ammo_ubgl_smoke.description"] = ARC9:GetPhrase("cod2019_ammo_gl_smoke.description")

L["cod2019_ammo_ubgl_gas.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_gas.printname")
L["cod2019_ammo_ubgl_gas.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_gas.compactname")
L["cod2019_ammo_ubgl_gas.description"] = ARC9:GetPhrase("cod2019_ammo_gl_gas.description")

L["cod2019_ammo_ubgl_slug.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_slug.printname")
L["cod2019_ammo_ubgl_slug.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_slug.compactname")
L["cod2019_ammo_ubgl_slug.description"] = ARC9:GetPhrase("cod2019_ammo_gl_slug.description")

L["cod2019_ammo_ubgl_sticky.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_sticky.printname")
L["cod2019_ammo_ubgl_sticky.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_sticky.compactname")
L["cod2019_ammo_ubgl_sticky.description"] = ARC9:GetPhrase("cod2019_ammo_gl_sticky.description")

L["cod2019_ammo_ubgl_mine.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_mine.printname")
L["cod2019_ammo_ubgl_mine.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_mine.compactname")
L["cod2019_ammo_ubgl_mine.description"] = ARC9:GetPhrase("cod2019_ammo_gl_mine.description")

L["cod2019_ammo_ubgl_energy.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_energy.printname")
L["cod2019_ammo_ubgl_energy.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_energy.compactname")
L["cod2019_ammo_ubgl_energy.description"] = ARC9:GetPhrase("cod2019_ammo_gl_energy.description")

L["cod2019_ammo_ubgl_seeker.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_seeker.printname")
L["cod2019_ammo_ubgl_seeker.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_seeker.compactname")
L["cod2019_ammo_ubgl_seeker.description"] = ARC9:GetPhrase("cod2019_ammo_gl_seeker.description")

L["cod2019_ammo_ubgl_buck.printname"] = ARC9:GetPhrase("cod2019_ammo_gl_buck.printname")
L["cod2019_ammo_ubgl_buck.compactname"] = ARC9:GetPhrase("cod2019_ammo_gl_buck.compactname")
L["cod2019_ammo_ubgl_buck.description"] = ARC9:GetPhrase("cod2019_ammo_gl_buck.description")

L["cod2019_ammo_ubgl_sg_magnum.printname"] = ARC9:GetPhrase("cod2019_ammo_sg_magnum.printname") or "Chevrotine Magnum 8,5 mm"
L["cod2019_ammo_ubgl_sg_magnum.compactname"] = ARC9:GetPhrase("cod2019_ammo_sg_magnum.compactname") or "MAG"
L["cod2019_ammo_ubgl_sg_magnum.description"] = ARC9:GetPhrase("cod2019_ammo_sg_magnum.description") or "Chevrotine puissante contenant moins de plombs, mais de plus grande taille.\nAméliore la puissance à courte portée, au détriment de la portée et de la précision."

L["cod2019_ammo_ubgl_sg_slug.printname"] = ARC9:GetPhrase("cod2019_ammo_sg_slug.printname") or "12mm Full-bore Balle pleine"
L["cod2019_ammo_ubgl_sg_slug.compactname"] = ARC9:GetPhrase("cod2019_ammo_sg_slug.compactname") or "BALLE PLEINE"
L["cod2019_ammo_ubgl_sg_slug.description"] = ARC9:GetPhrase("cod2019_ammo_sg_slug.description") or "Projectile unique de grande taille chargé dans une cartouche de fusil à pompe.\nSa forme aérodynamique augmente fortement la portée efficace."

L["cod2019_ammo_ubgl_sg_flechette.printname"] = ARC9:GetPhrase("cod2019_ammo_sg_flechette.printname") or "Flechette Cartouches"
L["cod2019_ammo_ubgl_sg_flechette.compactname"] = ARC9:GetPhrase("cod2019_ammo_sg_flechette.compactname") or "FLÉ"
L["cod2019_ammo_ubgl_sg_flechette.description"] = ARC9:GetPhrase("cod2019_ammo_sg_flechette.description") or "Charge contenant des projectiles fins en forme de fléchette.\nResserre la dispersion et augmente la portée et la pénétration, au détriment de la puissance d'arrêt."

L["cod2019_ammo_ubgl_sg_frag.printname"] = ARC9:GetPhrase("cod2019_ammo_sg_frag.printname") or "« FRAG-12 » hautement explosives"
L["cod2019_ammo_ubgl_sg_frag.compactname"] = ARC9:GetPhrase("cod2019_ammo_sg_frag.compactname") or "FRAG-12"
L["cod2019_ammo_ubgl_sg_frag.description"] = ARC9:GetPhrase("cod2019_ammo_sg_frag.description") or "Charge contenant un projectile unique rempli d'un composé explosif.\nInflige des dégâts dans un petit rayon autour du point d'impact."

L["cod2019_ammo_ubgl_sg_rebounder.printname"] = ARC9:GetPhrase("cod2019_ammo_sg_rebounder.printname") or "10mm Rebounder Cartouches"
L["cod2019_ammo_ubgl_sg_rebounder.compactname"] = ARC9:GetPhrase("cod2019_ammo_sg_rebounder.compactname") or "RIC"
L["cod2019_ammo_ubgl_sg_rebounder.description"] = ARC9:GetPhrase("cod2019_ammo_sg_rebounder.description") or "Charge contenant des plombs spéciaux ayant une forte probabilité de ricochet.\nLes plombs rebondissent quel que soit l'angle et infligent davantage de dégâts après chaque ricochet.\nLes dégâts directs à l'impact sont toutefois réduits."

L["cod2019_ammo_ubgl_sg_frag_x4.printname"] = ARC9:GetPhrase("cod2019_ammo_sg_frag_x4.printname") or "« FRAG-12 » hautement explosives x4"
L["cod2019_ammo_ubgl_sg_frag_x4.compactname"] = ARC9:GetPhrase("cod2019_ammo_sg_frag_x4.compactname") or "FRAG-12 x4"
L["cod2019_ammo_ubgl_sg_frag_x4.description"] = ARC9:GetPhrase("cod2019_ammo_sg_frag_x4.description") or "Charge contenant quatre projectiles remplis de composés explosifs.\nInflige des dégâts dans un petit rayon autour du point d'impact."

L["cod2019_ammo_ubgl_sg_db.printname"] = ARC9:GetPhrase("cod2019_ammo_sg_db.printname") or "« Souffle du dragon »"
L["cod2019_ammo_ubgl_sg_db.compactname"] = ARC9:GetPhrase("cod2019_ammo_sg_db.compactname") or "SD"
L["cod2019_ammo_ubgl_sg_db.description"] = ARC9:GetPhrase("cod2019_ammo_sg_db.description") or "Charge contenant des plombs de magnésium qui enflamment la cible à l'impact."

//////////////////////////////////////////////////////////////////////
///////////////////////////// Weapon Names, Descriptions and unique attachments
//////////////////// Weapon Names
L["mw19_weapon_kilo141"] = "Kilo 141"
L["mw19_weapon_fal"] = "FAL"
L["mw19_weapon_m4a1"] = "M4A1"
L["mw19_weapon_fr556"] = "FR 5.56"
L["mw19_weapon_oden"] = "Oden"
L["mw19_weapon_m13"] = "M13"
L["mw19_weapon_scar"] = "FN Scar 17"
L["mw19_weapon_ak47"] = "AK-47"
L["mw19_weapon_ram7"] = "RAM-7"
L["mw19_weapon_grau"] = "Grau 5.56"
L["mw19_weapon_cr56"] = "CR-56 AMAX"
L["mw19_weapon_an94"] = "AN-94"
L["mw19_weapon_asval"] = "AS VAL"

L["mw19_weapon_aug"] = "AUG"
L["mw19_weapon_p90"] = "P90"
L["mw19_weapon_mp5"] = "MP5"
L["mw19_weapon_uzi"] = "Uzi"
L["mw19_weapon_pp19"] = "PP19 Bizon"
L["mw19_weapon_mp7"] = "MP7"
L["mw19_weapon_striker"] = "Striker 45"
L["mw19_weapon_fennec"] = "Fennec"
L["mw19_weapon_iso"] = "ISO"
L["mw19_weapon_cx9"] = "CX-9"

L["mw19_weapon_m680"] = "Model 680"
L["mw19_weapon_r90"] = "R9-0 Shotgun"
L["mw19_weapon_725"] = "725"
L["mw19_weapon_origin12"] = "Origin 12 Shotgun"
L["mw19_weapon_vlk"] = "VLK Rogue"
L["mw19_weapon_aa12"] = "JAK-12"

L["mw19_weapon_pkm"] = "PKM"
L["mw19_weapon_sa87"] = "SA87"
L["mw19_weapon_m91"] = "M91"
L["mw19_weapon_mg34"] = "MG34"
L["mw19_weapon_holger"] = "Holger-26"
L["mw19_weapon_bruen"] = "Bruen Mk9"
L["mw19_weapon_finn"] = "FiNN LMG"
L["mw19_weapon_raal"] = "RAAL MG"

L["mw19_weapon_ebr"] = "EBR-14"
L["mw19_weapon_mk2"] = "MK2 Carbine"
L["mw19_weapon_kar98"] = "Kar98k"
L["mw19_weapon_crossbow"] = "Crossbow"
L["mw19_weapon_sks"] = "SKS"
L["mw19_weapon_spr"] = "SP-R 208"

L["mw19_weapon_dragunov"] = "Dragunov"
L["mw19_weapon_hdr"] = "HDR"
L["mw19_weapon_ax50"] = "AX-50"
L["mw19_weapon_rytec"] = "Rytec AMR"

L["mw19_weapon_shield"] = "Riot Shield"

L["mw19_weapon_glock"] = "X16"
L["mw19_weapon_1911"] = "1911"
L["mw19_weapon_357"] = ".357"
L["mw19_weapon_m19"] = "M19"
L["mw19_weapon_deagle"] = ".50 GS"
L["mw19_weapon_m9"] = "Renetti"
L["mw19_weapon_makarov"] = "Sykov"

L["mw19_weapon_pila"] = "PILA"
L["mw19_weapon_strela"] = "Strela-P"
L["mw19_weapon_javelin"] = "JOKR"
L["mw19_weapon_rpg"] = "RPG-7"
L["mw19_weapon_mgl"] = "MGL-32"

L["mw19_weapon_knife"] = "Couteau"
L["mw19_weapon_stick"] = "Kali Sticks"
L["mw19_weapon_sword"] = "Dual Kodachis"

L["mw19_weapon_akimbo"] = "%s Akimbo"

L["mw19_weapon_nade_claymore"] = "Claymore"
L["mw19_weapon_nade_frag"] = "Grenade frag"
L["mw19_weapon_nade_molotov"] = "Cocktail Molotov"
L["mw19_weapon_nade_c4"] = "C4"
L["mw19_weapon_nade_semtex"] = "Semtex"
L["mw19_weapon_nade_knife"] = "Couteau de lancer"
L["mw19_weapon_nade_proximity"] = "Mine de proximité"
L["mw19_weapon_nade_thermite"] = "Thermite"
L["mw19_weapon_nade_thermite_alt"] = "Grenade thermite" -- UO
L["mw19_weapon_nade_drillcharge"] = "Charge perforante" -- UO

L["mw19_weapon_nade_flash"] = "Grenade flash"
L["mw19_weapon_nade_stun"] = "Grenade paralysante"
L["mw19_weapon_nade_smoke"] = "Grenade fumigène"
L["mw19_weapon_nade_snapshot"] = "Grenade sensorielle"
L["mw19_weapon_nade_heartbeat"] = "Capteur cardiaque"
L["mw19_weapon_nade_stim"] = "Stimulant"
L["mw19_weapon_nade_decoy"] = "Grenade-leurre"
L["mw19_weapon_nade_gas"] = "Grenade lacrymogènge"

L["mw19_weapon_minigun"] = "Minigun"-- UO
L["mw19_weapon_fists"] = "Poings" -- UO
L["mw19_weapon_nade_rock"] = "Pierre" -- UO

//////////////////// Weapon Descriptions
L["mw19_weapon_kilo141_desc"] = "Fusil d'assaut automatique doté d'une conception ergonomique qui facilite son maniement et dont la cadence de tir stable minimise le recul."
L["mw19_weapon_fal_desc"] = "Fusil d'assaut semi-automatique à cadence de tir élevée qui permet d'enchaîner plus rapidement les tirs."
L["mw19_weapon_m4a1_desc"] = "Fusil d'assaut automatique et polyvalent. En maîtrisant ses tirs, cette arme peut se révéler très efficace à distance."
L["mw19_weapon_fr556_desc"] = "Fusil d'assaut bullpup tirant des rafales de 3 coups. Une rafale bien placée peut être extrêmement mortelle à moyenne portée."
L["mw19_weapon_oden_desc"] = "Fusil d'assaut automatique bullpup à cadence de tir lente permettant un meilleur contrôle des munitions 12,7x55 mm."
L["mw19_weapon_m13_desc"] = "Fusil d'assaut automatique utilisant un système de piston qui garantit une cadence de tir élevée et un faible recul."
L["mw19_weapon_scar_desc"] = "Fusil d'assaut automatique utilisant des balles de gros calibre. Idéal pour infliger de lourds dégâts à longue portée."
L["mw19_weapon_ak47_desc"] = "Fusil d'assaut automatique fiable qui accueille des munitions soviétiques de calibre 7,62 mm. Nécessite de pouvoir gérer efficacement le recul important."
L["mw19_weapon_ram7_desc"] = "Fusil d'assaut bullpup automatique compact qui se prête parfaitement au combat rapproché."
L["mw19_weapon_grau_desc"] = "Ce fusil d'assaut modulaire calibre 5,56 est léger et maniable, pour une portée exceptionnelle. Un artisanat de précision et des canons de pointe supplémentaires confèrent à cette arme un potentiel inégalé."
L["mw19_weapon_cr56_desc"] = "Ce fusil d'assaut automatique de calibre 7,62 x 39 mm est léger, compact et puissant. Conçu exclusivement pour un usage militaire, le modèle standard est redoutable à moyenne portée et peut être configuré pour diverses stratégies offensives."
L["mw19_weapon_an94_desc"] = "Ce fusil d'assaut 5,45 x 39 mm russe de pointe possède une fonctionnalité de <color=255,255,100>rafales</color> unique. Le premier tir est immédiatement suivi d'une seconde rafale avant que le recul ne soit ressenti. Ces balles forment un groupe serré, pour des dégâts potentiels augmentés. Le mécanisme est nourri par un chargeur incliné, et un récepteur réciproque aide à garder le contrôle sur le recul."
L["mw19_weapon_asval_desc"] = "Avec ses munitions 9 x 39 mm <color=255,255,100>subsoniques</color> et son <color=255,255,100>silencieux</color> intégral, l'AS VAL a été conçu tout spécialement pour mêler discrétion, précision et force de pénétration. Cette arme fera des ravages aux mains des opérateurs capables de gérer son recul et sa cadence de tir particulièrement élevée."

L["mw19_weapon_aug_desc"] = "Arme automatique modulable adaptée aux déplacements et aux combats rapprochés."
L["mw19_weapon_p90_desc"] = "Mitraillette automatique bullbup. Son chargeur monté unique contient une grande quantité de munitions à grande vélocité 5,7 x 28 mm."
L["mw19_weapon_mp5_desc"] = "Mitraillette automatique 9mm. Elle offre un équilibre parfait entre stabilité, mobilité et puissance."
L["mw19_weapon_uzi_desc"] = "Mitraillette automatique à culasse ouverte : simple, stable et efficace."
L["mw19_weapon_pp19_desc"] = "Mitraillette automatique équilibrée avec un chargeur hélicoïdal haute capacité."
L["mw19_weapon_mp7_desc"] = "Arme automatique compacte offrant une cadence de tir élevée et un faible recul."
L["mw19_weapon_striker_desc"] = "Mitraillette infligeant de lourds dégâts et accueillant des munitions calibre .45 Auto. Sa portée dépasse celle des autres armes de sa classe. Une vitesse de tir modérée permet de garder le contrôle de l'arme, même en mode automatique."
L["mw19_weapon_fennec_desc"] = "Mitraillette automatique et agressive offrant un faible recul et une cadence de tir incroyablement élevée, idéale pour faire le ménage dans une pièce ou attaquer en première ligne."
L["mw19_weapon_iso_desc"] = "Mitraillette de précision 9 mm disposant d'une cadence de tir élevée. Cette arme légère et fiable est conçue pour les affrontements à courte distance."
L["mw19_weapon_cx9_desc"] = "Cette mitraillette dispose d'une manÅ“uvrabilité supérieure et d'une cadence de tir élevée. Particulièrement efficace dans les combats rapprochés."

L["mw19_weapon_m680_desc"] = "Fusil à pompe fiable et équilibré de calibre .12."
L["mw19_weapon_r90_desc"] = "Arme dont le double canon permet deux tirs rapides avant chaque rechargement."
L["mw19_weapon_725_desc"] = "Fusil à canon basculant avec une capacité de 2 cartouches. Son canon long suralésé et son choke cylindrique permettent de limiter la dispersion tout en infligeant un maximum de dégâts à longue portée."
L["mw19_weapon_origin12_desc"] = "Fusil à pompe semi-automatique avec des chargeurs grande capacité permettant de tirer en continu. Efficace à courte portée."
L["mw19_weapon_vlk_desc"] = "Un fusil à pompe calibre 12 maniable signé VLK, disposant de nombreuses options de modifications de portée, de stabilité et de maniabilité."
L["mw19_weapon_aa12_desc"] = "Fusil à pompe automatique à verrou ouvert équipé d'un système d'expulsion du gaz réduisant le recul. Ce fusil à pompe de combat décharge du plomb à longue portée et à une cadence stable."

L["mw19_weapon_pkm_desc"] = "Mitrailleuse automatique légère tirant des balles de calibre 7,62 mm. Elle dispose d'une cadence de tir correcte et inflige de lourds dégâts."
L["mw19_weapon_sa87_desc"] = "Mitrailleuse automatique bullpup. Sa cadence de tir réduite et ses munitions de 5,56 mm lui garantissent une bonne stabilité et une excellente efficacité à longue portée."
L["mw19_weapon_m91_desc"] = "Mitrailleuse robuste qui sacrifie sa mobilité contre une meilleure stabilité. Ses balles de gros calibre seront idéales contre les cibles éloignées."
L["mw19_weapon_mg34_desc"] = "Arme automatique à cadence de tir élevée et dotée de munitions Mauser 7,92 mm mortelles. Les mitrailleuses datant de la seconde guerre mondiale restent encore aujourd'hui de bonne facture, et sont très efficaces sur le champ de bataille."
L["mw19_weapon_holger_desc"] = "Mitrailleuse automatique polyvalente de calibre 5,56 mm. Son design peut être modifié pour s'adapter à toutes les portées."
L["mw19_weapon_bruen_desc"] = "Cette mitrailleuse de calibre 5,56 dispose d'un système de refroidissement par air, d'une cadence de tir compétitive et d'une excellente stabilité qui vous permettront de dominer les combats à moyenne et longue portée."
L["mw19_weapon_finn_desc"] = "Mitrailleuse 5.56 à culasse ouverte ultra-légère, à la cadence de tir faible et au contrôle du recul avancé, qui confèrent au Finn une précision de tir automatique exceptionnelle."
L["mw19_weapon_raal_desc"] = "La mitrailleuse légère d'assaut et de reconnaissance auxiliaire offre une faible cadence de tir et un canon réciproque pour compenser le recul des puissantes munitions de calibre .338. Sa fabrication en titane lui permet de conserver un poids raisonnable."

L["mw19_weapon_ebr_desc"] = "Fusil tactique semi-automatique à longue portée. L’équilibre parfait entre cadence de tir et puissance de feu."
L["mw19_weapon_mk2_desc"] = "Fusil à levier très précis. Il neutralisera n'importe quel ennemi d'une balle bien placée dans la tête ou la poitrine."
L["mw19_weapon_kar98_desc"] = "Fusil à verrou utilisant des munitions Mauser 7,92 mm. Une relique de la Seconde Guerre mondiale qui demeure particulièrement mortelle entre les mains d'un tireur d'élite."
L["mw19_weapon_crossbow_desc"] = "Arbalète silencieuse et maniable tirant des carreaux de 508 mm. Les carreaux standard sont récupérables et ne sont pas détectés par les systèmes Trophy."
L["mw19_weapon_sks_desc"] = "Carabine semi-automatique légère qui accueille des munitions de calibre 7,62 x 39 mm. Ce fusil soviétique puissant et maniable privilégie l'efficacité sur la précision. Il possède une cadence de tir plus rapide que d'autres armes de sa catégorie, mais une balle bien placée pourra rendre inutile tout tir supplémentaire. Ce fusil tactique classique a participé à de nombreuses batailles, et ses configurations d'armurerie uniques sont la preuve de sa polyvalence au cours de l'histoire."
L["mw19_weapon_spr_desc"] = "Fusil à verrou fiable et puissant de Sloan Precision. Tire des cartouches .300 Win. Cette arme, aussi utile à des fins militaires que civiles, offre tout un tas d'options de personnalisation."

L["mw19_weapon_dragunov_desc"] = "Une arme de conception soviétique qui utilise des balles de P,62mm x 54 mm R. Ce fusil de précision semi-automatique permet d'enchaîner rapidement les tirs."
L["mw19_weapon_hdr_desc"] = "Fusil de précision antimatériel à verrou qui accueille des munitions de calibre 12,7 x 108 mm. Ses cartouches de 745 grains ont une vitesse initiale réduite, mais sont dévastatrices à très longue portée."
L["mw19_weapon_ax50_desc"] = "Puissant fusil de précision à verrou utilisant des munitions de calibre .50 BMG. Ses balles renforcées au tungstène sont rapides et puissantes, mais l'arme requiert une grande précision pour les tirs à longue distance."
L["mw19_weapon_rytec_desc"] = "Ce fusil anti-matériel semi-automatique accueille des munitions .50 BMG pour une efficacité inégalée à longue distance. Bien qu'officiellement expérimentale, une variante disposant de munitions 25 x 59 mm hautement explosives a déjà fait ses preuves lors de nombreuses missions classées top secret."

L["mw19_weapon_shield_desc"] = "Bouclier résistant aux balles et aux explosions. Permet d'augmenter les dégâts de corps à corps."

L["mw19_weapon_glock_desc"] = "Pistolet semi-automatique tirant des munitions de calibre .45 ACP. Une arme très utile en situation de combat rapproché."
L["mw19_weapon_1911_desc"] = "Une arme de poing semi-automatique et équilibrée dotée d'une cadence de tir modérée. Sa portée est légèrement supérieure à celle des autres pistolets .45 ACP."
L["mw19_weapon_357_desc"] = "Un revolver qui tire des balles de calibre Magnum .357 pour des dégâts élevés à distance."
L["mw19_weapon_m19_desc"] = "Pistolet 9 mm semi-automatique à la stabilité excellente et à la cadence de tir élevée."
L["mw19_weapon_deagle_desc"] = "La plus puissante des armes de poing semi-automatiques disponibles. Inflige de lourds dégâts à moyenne portée."
L["mw19_weapon_m9_desc"] = "Pistolet semi-automatique 9 mm parfaitement équilibré. Cette arme de poing ne paie pas de mine, c’est sûr, mais elle excelle pour tout ce qui implique du combat rapproché et permet, comme toutes les autres armes de sa catégorie, d’adopter plusieurs stratégies d’engagement."
L["mw19_weapon_makarov_desc"] = "Particulièrement efficace dans les combats rapprochés, cette arme de poing à double ou simple action est équipée de mods personnalisés indispensables à tout arsenal."

L["mw19_weapon_pila_desc"] = "Lance-missiles sol-air portable à guidage infrarouge, avec une option de tir libre. Les missiles autopropulsés ont une vitesse élevée et une puissance explosive modérée."
L["mw19_weapon_strela_desc"] = "Lanceur sans recul de 84 mm tirant un projectile explosif à très grande vitesse. La munition perforante non guidée a une faible puissance explosive, mais dévaste les véhicules à l'impact."
L["mw19_weapon_javelin_desc"] = "Lance-missiles portable à verrouillage doté d'une forte puissance explosive. Les missiles guidés par infrarouge attaquent par le dessus, et peuvent ainsi détruire les véhicules blindés."
L["mw19_weapon_rpg_desc"] = "Lance-roquettes non guidées aux munitions autopropulsées lentes mais à forte puissance explosive."
L["mw19_weapon_mgl_desc"] = "Lance-grenades à tir rapide alimenté par un barillet de 6 coups. Peut utiliser différentes munitions de 40 mm selon le rôle recherché." -- UO

L["mw19_weapon_knife_desc"] = "Couteau tactique de combat rapproché. Modèle militaire standard, utilisé pour les éliminations rapides et discrètes."
L["mw19_weapon_stick_desc"] = "Ces doubles bâtons offrent une agilité hors du commun pour approcher une cible en toute tranquillité. Robustes et légers, ils vous permettent d'enchaîner les attaques sans laisser le temps à votre ennemi de réagir."
L["mw19_weapon_sword_desc"] = "Les lames en acier au carbone forgées à la main offrent un tranchant maximal pour éliminer silencieusement les ennemis."

local quicknade = "\n\nCompatible avec le « lancer rapide ». Nécessite une touche assignée à « <color=175,175,255>+grenade1</color> »." -- UO

L["mw19_weapon_nade_claymore_desc"] = "Mine explosive à déclencheur de proximité." .. quicknade
L["mw19_weapon_nade_frag_desc"] = "Grenade à fragmentation pouvant être gardée un instant en main après dégoupillage." .. quicknade
L["mw19_weapon_nade_molotov_desc"] = "Dispositif incendiaire improvisé qui explose à l'impact." .. quicknade
-- L["mw19_weapon_nade_c4_desc"] = "Large explosive that sticks to surfaces and can be detonated remotely with {ATTACK} when the equipment is depleted.\n\nDouble-tapping {USE} always detonates the explosives." .. quicknade
L["mw19_weapon_nade_c4_desc"] = "Un explosif qui se colle aux surfaces et que vous pouvez déclencher à distance avec {ATTACK} lorsque l'équipement est épuisé." .. quicknade
L["mw19_weapon_nade_semtex_desc"] = "Grenade adhésive avec minuteur." .. quicknade
L["mw19_weapon_nade_knife_desc"] = "Couteau récupérable qui peut être lancé pour éliminer rapidement et silencieusement les ennemis." .. quicknade
L["mw19_weapon_nade_proximity_desc"] = "Explosif doté d'un système de déclenchement à proximité. Inflige de lourds dégâts aux véhicules." .. quicknade
L["mw19_weapon_nade_thermite_desc"] = "Explosif qui brûle intensément pendant un court instant après l'impact. Se colle aux surfaces." .. quicknade
L["mw19_weapon_nade_drillcharge_desc"] = "Charge à lance thermique capable de traverser une surface avant d'exploser." .. quicknade -- UO from MWII desc.

L["mw19_weapon_nade_flash_desc"] = "Aveugle et assourdit les cibles." .. quicknade
L["mw19_weapon_nade_stun_desc"] = "Ralentit les déplacements et la visée." .. quicknade
L["mw19_weapon_nade_smoke_desc"] = "Déploie un écran de fumée qui bloque la vision." .. quicknade
L["mw19_weapon_nade_snapshot_desc"] = "Permet à votre escouade de voir les ennemis pris dans le rayon de l'explosion pendant un court instant." .. quicknade
L["mw19_weapon_nade_heartbeat_desc"] = "Appareil donnant des informations basiques sur les ennemis proches." .. quicknade
L["mw19_weapon_nade_stim_desc"] = "Stimulant militaire qui cautérise les blessures et réinitialise le temps de rechargement du sprint tactique." .. quicknade
L["mw19_weapon_nade_decoy_desc"] = "Grenade qui simule de faux bruits de tirs et de fausses signatures radar pour perturber l'ennemi." .. quicknade
L["mw19_weapon_nade_gas_desc"] = "Explose à l'impact et libère un nuage de gaz lacrymogène qui ralentit les mouvements, brouille la vision et provoque une forte toux." .. quicknade

L["mw19_weapon_minigun_desc"] = "Mitrailleuse rotative portable à très haute cadence de tir." -- UO
L["mw19_weapon_fists_desc"] = "Quand tout échoue, ouvrez-vous un passage à coups de poing. Les poings n'ont jamais besoin d'être rechargés : ils sont toujours prêts." -- UO
L["mw19_weapon_nade_rock_desc"] = "Pour frapper un ennemi avec un objet « non létal », ou détourner l'attention des gardes afin de passer discrètement." -- UO

//////////////////// Custom Weapon Names -- all UO
L["mw19_weapon_m4a1_friend"] = "Petit compagnon"
L["mw19_weapon_fr556_avancer"] = "FR Avancer"
L["mw19_weapon_grau_imbel"] = "Grau Intruso"

//////////////////// True Weapon Names
L["mw19_weapon_true_kilo141"] = "H&K HK433"
L["mw19_weapon_true_fal"] = "FN FAL"
L["mw19_weapon_true_m4a1"] = "Colt Model 933"
L["mw19_weapon_true_fr556"] = "FAMAS F1"
L["mw19_weapon_true_oden"] = "Oden"
L["mw19_weapon_true_m13"] = "SIG Sauer MCX"
L["mw19_weapon_true_scar"] = "FN SCAR-H"
L["mw19_weapon_true_ram7"] = "IWI Tavor CTAR-21"
L["mw19_weapon_true_grau"] = "SIG SG 552"
L["mw19_weapon_true_cr56"] = "IWI Galil ACE"
 
L["mw19_weapon_true_aug"] = "Steyr AUG A3 9mm XS"
L["mw19_weapon_true_p90"] = "FN P90 TR"
L["mw19_weapon_true_mp5"] = "H&K MP5A3"
L["mw19_weapon_true_uzi"] = "IMI Uzi"
L["mw19_weapon_true_pp19"] = "PP-19 Bizon"
L["mw19_weapon_true_mp7"] = "H&K MP7"
L["mw19_weapon_true_striker"] = "LWRC SMG-45"
L["mw19_weapon_true_fennec"] = "KRISS Vector"
L["mw19_weapon_true_iso"] = "B&T APC9 K PRO G"
L["mw19_weapon_true_cx9"] = "CZ Scorpion Evo 3 A1"

L["mw19_weapon_true_m680"] = "Remington 870 MCS"
L["mw19_weapon_true_r90"] = "DP-12"
L["mw19_weapon_true_725"] = "Browning Citori 725"
L["mw19_weapon_true_origin12"] = "Fostech Origin-12"
L["mw19_weapon_true_vlk"] = "M26 MASS"
L["mw19_weapon_true_aa12"] = "AA-12"

L["mw19_weapon_true_sa87"] = "L96A1"
L["mw19_weapon_true_m91"] = "H&K MG5"
L["mw19_weapon_true_holger"] = "H&K MG36"
L["mw19_weapon_true_bruen"] = "FN Minimi"
L["mw19_weapon_true_finn"] = "Knight's Armament LAMG"
L["mw19_weapon_true_raal"] = "SIG Sauer MG 338"

L["mw19_weapon_true_ebr"] = "M14 EBR"
L["mw19_weapon_true_mk2"] = "Marlin Model 1895"
L["mw19_weapon_true_kar98"] = "Karabiner 98k"
L["mw19_weapon_true_sks"] = "Zastava M59/66"
L["mw19_weapon_true_spr"] = "M24 SWS"

L["mw19_weapon_true_dragunov"] = "SVD Dragunov"
L["mw19_weapon_true_ax50"] = "Accuracy International AX50"
L["mw19_weapon_true_rytec"] = "Barrett XM109"

L["mw19_weapon_true_glock"] = "Glock 21"
L["mw19_weapon_true_1911"] = "Kimber Custom TLE/RL II"
L["mw19_weapon_true_m19"] = "SIG Sauer P320 RX"
L["mw19_weapon_true_deagle"] = "Desert Eagle Mark XIX"
L["mw19_weapon_true_m9"] = "Beretta M9A3"
L["mw19_weapon_true_makarov"] = "Makarov PM"

L["mw19_weapon_true_pila"] = "SA-25"
L["mw19_weapon_true_strela"] = "Carl Gustaf M4"
L["mw19_weapon_true_javelin"] = "FGM-148 Javelin"
L["mw19_weapon_true_mgl"] = "Milkor Mark 14"

