-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/common/localization/mw19atts_fr.lua
L = {} -- English by Moka

//////////////////////////////////////////////////////////////////////
////////////////////////////////////////// Notes
-- Stats from https://sym.gg/legacy/?game=warzone&page=gunsmith

-- 1) If "-- UO" is listed after the string, it is unofficial and its translation is not taken from MW19.
-- Therefore they will either remain untranslated (and remain in English) or require community contribution to fix.

//////////////////////////////////////////////////////////////////////
///////////////////////////// Attachments
//////////////////// Attachment Categories
L["mw19_category_muzzle2"] = "Bouche"
L["mw19_category_barrel2"] = "Canon"
L["mw19_category_laser2"] = "Laser"
L["mw19_category_optic2"] = "Optique"
L["mw19_category_stock2"] = "Crosse"
L["mw19_category_underbarrel2"] = "Sous-canon"
L["mw19_category_magazine2"] = "Chargeur"
L["mw19_category_reargrip2"] = "Poignée arrière"

L["mw19_category_ammo2"] = "Munitions" -- UO
L["mw19_category_pump"] = "Pompe" -- UO?

//////////////////// Folder Names
-- Optics
L["mw19_folder_rds"] = "Reflex" -- UO
L["mw19_folder_scope"] = "Lunette" -- UO

-- Muzzles
L["mw19_folder_muzzle"] = "Bouche" -- UO
L["mw19_folder_suppressor"] = "Silencieux" -- UO

-- Stocks
L["mw19_folder_tube"] = "Tube" -- UO

-- Underbarrels
L["mw19_folder_40mm"] = "40 MM" -- UO

-- Other
L["mw19_folder_other"] = "Autre" -- UO
L["mw19_folder_side"] = "Côté" -- UO

//////////////////// Toggle Stats Names
L["mw19_togglestat_off"] = "Désactivé" -- UO
L["mw19_togglestat_on"] = "Activé" -- UO

//////////////////// Firemodes
L["mw19_firemode_pump"] = "POMPE"

///////////////////////////// Attachments
//////////////////// Optics
-- Stats
L["mw19_optic_stat_precision"] = "Visée de précision" -- Most reflex
L["mw19_optic_stat_zoom"] = "Grossissement" -- Most scopes
L["mw19_optic_stat_toggle_holo"] = "Basculer holographique / reconnaissance" -- 4.0x Flip Hybrid
L["mw19_optic_stat_toggle_rds"] = "Basculer reflex / reconnaissance" -- Integral Hybrid
L["mw19_optic_stat_toggle_thermal"] = "Basculer reflex / thermique" -- Thermal Hybrid
L["mw19_optic_stat_thermal"] = "Identification thermique des cibles" -- Soloero NVG Enhanced

-- Reflex Sights
L["cod2019_optic_reflex_west03.printname"] = "Viseur reflex Opérateur"
L["cod2019_optic_reflex_west03.compactname"] = "Opérateur"
L["cod2019_optic_reflex_west03.description"] = "Viseur reflex d'origine américaine. Améliore la précision."

L["cod2019_optic_reflex_west.printname"] = "Viseur holographique Corp Combat"
L["cod2019_optic_reflex_west.compactname"] = "Corp Combat"
L["cod2019_optic_reflex_west.description"] = "Viseur holographique avancé d'origine américaine."

L["cod2019_optic_aimop.printname"] = "Viseur reflex Aim-Op"
L["cod2019_optic_aimop.compactname"] = "Aim-Op"
L["cod2019_optic_aimop.description"] = "Viseur reflex d'origine occidentale. Améliore la précision."

L["cod2019_optic_aimop_alt.printname"] = "Viseur reflex Aim-Op (profil bas)"
L["cod2019_optic_aimop_alt.compactname"] = "Aim-Op PB"
L["cod2019_optic_aimop_alt.description"] = ARC9:GetPhrase("cod2019_optic_aimop.description") or "Viseur reflex d'origine occidentale. Améliore la précision."

L["cod2019_optic_minireddot1.printname"] = "Mini viseur reflex G.I."
L["cod2019_optic_minireddot1.compactname"] = "G.I. Mini"
L["cod2019_optic_minireddot1.description"] = "Le viseur reflex miniature G.I. possède un cadre large et fin pour dégager le champ de vision."

L["cod2019_optic_minireddot1_alt.printname"] = ARC9:GetPhrase("cod2019_optic_minireddot1.printname") or "Mini viseur reflex G.I."
L["cod2019_optic_minireddot1_alt.compactname"] = ARC9:GetPhrase("cod2019_optic_minireddot1.compactname") or "G.I. Mini"
L["cod2019_optic_minireddot1_alt.description"] = ARC9:GetPhrase("cod2019_optic_minireddot1.description") or "Le viseur reflex miniature G.I. possède un cadre large et fin pour dégager le champ de vision."

L["cod2019_optic_minireddot1_scope.printname"] = ARC9:GetPhrase("cod2019_optic_minireddot1.printname") or "Mini viseur reflex G.I."
L["cod2019_optic_minireddot1_scope.compactname"] = ARC9:GetPhrase("cod2019_optic_minireddot1.compactname") or "G.I. Mini"
L["cod2019_optic_minireddot1_scope.description"] = ARC9:GetPhrase("cod2019_optic_minireddot1.description") or "Le viseur reflex miniature G.I. possède un cadre large et fin pour dégager le champ de vision."

L["cod2019_optic_holo_east.printname"] = "Viseur holographique APX5"
L["cod2019_optic_holo_east.compactname"] = "APX5"
L["cod2019_optic_holo_east.description"] = "Viseur holographique avancé d'origine russe."

L["cod2019_optic_minireddot2.printname"] = "Mini viseur reflex Cronen LP945"
L["cod2019_optic_minireddot2.compactname"] = "Cronen"
L["cod2019_optic_minireddot2.description"] = "Le cadre circulaire du viseur reflex Cronen aide à rester concentré sur la cible."

L["cod2019_optic_minireddot2_alt.printname"] = ARC9:GetPhrase("cod2019_optic_minireddot2.printname") or "Mini viseur reflex Cronen LP945"
L["cod2019_optic_minireddot2_alt.compactname"] = ARC9:GetPhrase("cod2019_optic_minireddot2.compactname") or "Cronen"
L["cod2019_optic_minireddot2_alt.description"] = ARC9:GetPhrase("cod2019_optic_minireddot2.description") or "Le cadre circulaire du viseur reflex Cronen aide à rester concentré sur la cible."

L["cod2019_optic_minireddot2_scope.printname"] = ARC9:GetPhrase("cod2019_optic_minireddot2.printname") or "Mini viseur reflex Cronen LP945"
L["cod2019_optic_minireddot2_scope.compactname"] = ARC9:GetPhrase("cod2019_optic_minireddot2.compactname") or "Cronen"
L["cod2019_optic_minireddot2_scope.description"] = ARC9:GetPhrase("cod2019_optic_minireddot2.description") or "Le cadre circulaire du viseur reflex Cronen aide à rester concentré sur la cible."

L["cod2019_optic_reflex_east.printname"] = "Viseur reflex Vipère"
L["cod2019_optic_reflex_east.compactname"] = "Vipère"
L["cod2019_optic_reflex_east.description"] = "Viseur reflex de précision d'origine russe."

L["cod2019_optic_reflex_east02.printname"] = "Viseur reflex Monocle"
L["cod2019_optic_reflex_east02.compactname"] = "Monocle"
L["cod2019_optic_reflex_east02.description"] = "Viseur reflex russe au cadre discret, facilitant le suivi des cibles."

L["cod2019_optic_reflex_west02.printname"] = "Viseur holographique PBX Holo 7"
L["cod2019_optic_reflex_west02.compactname"] = "PBX"
L["cod2019_optic_reflex_west02.description"] = "Viseur holographique avancé d'origine américaine."

L["cod2019_optic_minireddot3.printname"] = "Mini viseur reflex Solozero Optics"
L["cod2019_optic_minireddot3.compactname"] = "Solozero"
L["cod2019_optic_minireddot3.description"] = "Le viseur de précision polyvalent Solozero Optics offre un champ de vision équilibré."

L["cod2019_optic_minireddot3_alt.printname"] = ARC9:GetPhrase("cod2019_optic_minireddot3.printname") or "Mini viseur reflex Solozero Optics"
L["cod2019_optic_minireddot3_alt.compactname"] = ARC9:GetPhrase("cod2019_optic_minireddot3.compactname") or "Solozero"
L["cod2019_optic_minireddot3_alt.description"] = ARC9:GetPhrase("cod2019_optic_minireddot3.description") or "Le viseur de précision polyvalent Solozero Optics offre un champ de vision équilibré."

L["cod2019_optic_minireddot3_scope.printname"] = ARC9:GetPhrase("cod2019_optic_minireddot3.printname") or "Mini viseur reflex Solozero Optics"
L["cod2019_optic_minireddot3_scope.compactname"] = ARC9:GetPhrase("cod2019_optic_minireddot3.compactname") or "Solozero"
L["cod2019_optic_minireddot3_scope.description"] = ARC9:GetPhrase("cod2019_optic_minireddot3.description") or "Le viseur de précision polyvalent Solozero Optics offre un champ de vision équilibré."

-- Reflex Sights (Handguns)
L["cod2019_optic_reflex_west03_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_reflex_west03.printname") or "Viseur reflex Opérateur"
L["cod2019_optic_reflex_west03_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_reflex_west03.compactname") or "Opérateur"
L["cod2019_optic_reflex_west03_pistol.description"] = ARC9:GetPhrase("cod2019_optic_reflex_west03.description") or "Viseur reflex d'origine américaine. Améliore la précision."

L["cod2019_optic_reflex_west_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_reflex_west.printname") or "Viseur holographique Corp Combat"
L["cod2019_optic_reflex_west_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_reflex_west.compactname") or "Corp Combat"
L["cod2019_optic_reflex_west_pistol.description"] = ARC9:GetPhrase("cod2019_optic_reflex_west.description") or "Viseur holographique avancé d'origine américaine."

L["cod2019_optic_aimop_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_aimop.printname") or "Viseur reflex Aim-Op"
L["cod2019_optic_aimop_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_aimop.compactname") or "Aim-Op"
L["cod2019_optic_aimop_pistol.description"] = ARC9:GetPhrase("cod2019_optic_aimop.description") or "Viseur reflex d'origine occidentale. Améliore la précision."

L["cod2019_optic_aimop_alt_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_aimop_alt.printname") or "Viseur reflex Aim-Op (profil bas)"
L["cod2019_optic_aimop_alt_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_aimop_alt.compactname") or "Aim-Op PB"
L["cod2019_optic_aimop_alt_pistol.description"] = ARC9:GetPhrase("cod2019_optic_aimop.description") or "Viseur reflex d'origine occidentale. Améliore la précision."

L["cod2019_optic_minireddot1_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_minireddot1.printname") or "Mini viseur reflex G.I."
L["cod2019_optic_minireddot1_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_minireddot1.compactname") or "G.I. Mini"
L["cod2019_optic_minireddot1_pistol.description"] = ARC9:GetPhrase("cod2019_optic_minireddot1.description") or "Le viseur reflex miniature G.I. possède un cadre large et fin pour dégager le champ de vision."

L["cod2019_optic_holo_east_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_holo_east.printname") or "Viseur holographique APX5"
L["cod2019_optic_holo_east_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_holo_east.compactname") or "APX5"
L["cod2019_optic_holo_east_pistol.description"] = ARC9:GetPhrase("cod2019_optic_holo_east.description") or "Viseur holographique avancé d'origine russe."

L["cod2019_optic_minireddot2_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_minireddot2.printname") or "Mini viseur reflex Cronen LP945"
L["cod2019_optic_minireddot2_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_minireddot2.compactname") or "Cronen"
L["cod2019_optic_minireddot2_pistol.description"] = ARC9:GetPhrase("cod2019_optic_minireddot2.description") or "Le cadre circulaire du viseur reflex Cronen aide à rester concentré sur la cible."

L["cod2019_optic_reflex_east_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_reflex_east.printname") or "Viseur reflex Vipère"
L["cod2019_optic_reflex_east_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_reflex_east.compactname") or "Vipère"
L["cod2019_optic_reflex_east_pistol.description"] = ARC9:GetPhrase("cod2019_optic_reflex_east.description") or "Viseur reflex de précision d'origine russe."

L["cod2019_optic_reflex_east02_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_reflex_east02.printname") or "Viseur reflex Monocle"
L["cod2019_optic_reflex_east02_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_reflex_east02.compactname") or "Monocle"
L["cod2019_optic_reflex_east02_pistol.description"] = ARC9:GetPhrase("cod2019_optic_reflex_east02.description") or "Viseur reflex russe au cadre discret, facilitant le suivi des cibles."

L["cod2019_optic_reflex_west02_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_reflex_west02.printname") or "Viseur holographique PBX Holo 7"
L["cod2019_optic_reflex_west02_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_reflex_west02.compactname") or "PBX"
L["cod2019_optic_reflex_west02_pistol.description"] = ARC9:GetPhrase("cod2019_optic_reflex_west02.description") or "Viseur holographique avancé d'origine américaine."

L["cod2019_optic_minireddot3_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_minireddot3.printname") or "Mini viseur reflex Solozero Optics"
L["cod2019_optic_minireddot3_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_minireddot3.compactname") or "Solozero"
L["cod2019_optic_minireddot3_pistol.description"] = ARC9:GetPhrase("cod2019_optic_minireddot3.description") or "Le viseur de précision polyvalent Solozero Optics offre un champ de vision équilibré."

L["cod2019_optic_reflex_west05_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_reflex_west05.printname") or "Viseur reflex Cronen Élite"
L["cod2019_optic_reflex_west05_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_reflex_west05.compactname") or "Cronen Élite"
L["cod2019_optic_reflex_west05_pistol.description"] = ARC9:GetPhrase("cod2019_optic_aimop.description") or "Viseur reflex d'origine occidentale. Améliore la précision."

-- Scopes
L["cod2019_optic_scope_scout.printname"] = "Optique de combat Reconnaissance"
L["cod2019_optic_scope_scout.compactname"] = "Reconnaissance"
L["cod2019_optic_scope_scout.description"] = "Optique de précision à grossissement <color=100,255,100>3.25x</color> pour acquérir les cibles à longue portée."

L["cod2019_optic_hybrid_west02.printname"] = "Hybride basculante 4,0x"
L["cod2019_optic_hybrid_west02.compactname"] = "Hybride basc."
L["cod2019_optic_hybrid_west02.description"] = "Optique longue portée <color=100,255,100>4.0x</color> basculant manuellement vers un viseur holographique pour les courtes distances."

L["cod2019_optic_vlk3.printname"] = "Optique VLK 3,0x"
L["cod2019_optic_vlk3.compactname"] = "VLK"
L["cod2019_optic_vlk3.description"] = "Optique de combat russe à grossissement <color=100,255,100>3.0x</color> pour une acquisition fiable des cibles."

L["cod2019_optic_hybrid_west.printname"] = "Hybride intégrée"
L["cod2019_optic_hybrid_west.compactname"] = "Intégrée"
L["cod2019_optic_hybrid_west.description"] = "Lunette de reconnaissance <color=100,255,100>3.25x</color> avec viseur reflex intégré pour passer rapidement d'un viseur à l'autre."

L["cod2019_optic_cronen.printname"] = "Optique Cronen C480 Pro"
L["cod2019_optic_cronen.compactname"] = "Cronen"
L["cod2019_optic_cronen.description"] = "Optique avancée à grossissement <color=100,255,100>3.5x</color> pour une excellente acquisition des cibles."

L["cod2019_optic_thermal_west_01.printname"] = "Solozero nocturne améliorée"
L["cod2019_optic_thermal_west_01.compactname"] = "Solozero A."
L["cod2019_optic_thermal_west_01.description"] = "Vision nocturne avancée de génération 3 à grossissement <color=100,255,100>3.25x</color>, avec superposition thermique pour mieux observer l'environnement. <color=255,100,100>Incompatible avec les lunettes de vision nocturne.</color>"

L["cod2019_optic_scope_mike14.printname"] = "Lunette de précision"
L["cod2019_optic_scope_mike14.compactname"] = "Précision"
L["cod2019_optic_scope_mike14.description"] = "Lunette puissante à grossissement <color=100,255,100>4.4x</color> pour les affrontements à longue portée. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

L["cod2019_optic_thermal_east.printname"] = "Optique thermique Mercenaire"
L["cod2019_optic_thermal_east.compactname"] = "Mercenaire thermique"
L["cod2019_optic_thermal_east.description"] = "La lunette thermique <color=100,255,100>3.25x</color> fait ressortir les cibles et permet de voir dans toutes les conditions d'éclairage. <color=255,100,100>Incompatible avec les lunettes de vision nocturne.</color>"

L["mw19_optic_thermal.printname"] = "Hybride thermique"
L["mw19_optic_thermal.compactname"] = "Thermique"
L["mw19_optic_thermal.description"] = "Lunette thermique <color=100,255,100>3.25x</color> avec viseur reflex latéral pour basculer rapidement l'imagerie thermique. <color=255,100,100>Incompatible avec les lunettes de vision nocturne.</color>"

L["mw19_optic_canted.printname"] = "Hybride déportée"
L["mw19_optic_canted.compactname"] = "Déportée"
L["mw19_optic_canted.description"] = "Lunette de reconnaissance <color=100,255,100>3.25x</color> avec viseur reflex latéral pour changer rapidement de distance d'engagement."

L["cod2019_optic_scope_vz.printname"] = "Lunette à grossissement variable"
L["cod2019_optic_scope_vz.compactname"] = "Gross. var."
L["cod2019_optic_scope_vz.description"] = "Lunette avancée à grossissement variable de <color=100,255,100>3.0x</color> à <color=100,255,100>6.1x</color> pour les longues distances. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

L["cod2019_optic_reflex_west05_hybrid.printname"] = "Cronen 2x2 Élite"
L["cod2019_optic_reflex_west05_hybrid.compactname"] = ARC9:GetPhrase("cod2019_optic_reflex_west05.compactname") or "Cronen Élite"
L["cod2019_optic_reflex_west05_hybrid.description"] = "Optique avancée à grossissement <color=100,255,100>4.0x</color> pour une excellente acquisition des cibles."

-- Scopes for Handguns
L["cod2019_optic_scope_scout_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_scope_scout.printname") or "Optique de combat Reconnaissance"
L["cod2019_optic_scope_scout_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_scope_scout.compactname") or "Reconnaissance"
L["cod2019_optic_scope_scout_pistol.description"] = "Optique de précision pour pistolet à grossissement <color=100,255,100>2.75x</color> pour acquérir les cibles à longue portée."

L["cod2019_optic_vlk3_pistol.printname"] = "Optique VLK 2,5x"
L["cod2019_optic_vlk3_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_vlk3.compactname") or "VLK"
L["cod2019_optic_vlk3_pistol.description"] = "Optique russe pour pistolet à grossissement <color=100,255,100>2.5x</color> pour une acquisition fiable des cibles."

L["cod2019_optic_cronen_pistol.printname"] = ARC9:GetPhrase("cod2019_optic_cronen.printname") or "Optique Cronen C480 Pro"
L["cod2019_optic_cronen_pistol.compactname"] = ARC9:GetPhrase("cod2019_optic_cronen.compactname") or "Cronen"
L["cod2019_optic_cronen_pistol.description"] = "Optique avancée pour pistolet à grossissement <color=100,255,100>3.0x</color> pour une excellente acquisition des cibles."

-- Scopes for Sniper Rifles
L["cod2019_optic_scope_scout_sniper.printname"] = ARC9:GetPhrase("cod2019_optic_scope_scout.printname") or "Optique de combat Reconnaissance"
L["cod2019_optic_scope_scout_sniper.compactname"] = ARC9:GetPhrase("cod2019_optic_scope_scout.compactname") or "Reconnaissance"
L["cod2019_optic_scope_scout_sniper.description"] = "Optique à grossissement réduit <color=100,255,100>3.25x</color>, pour privilégier l'agilité à la portée."

L["cod2019_optic_vlk3_sniper.printname"] = ARC9:GetPhrase("cod2019_optic_vlk3.printname") or "Optique VLK 3,0x"
L["cod2019_optic_vlk3_sniper.compactname"] = ARC9:GetPhrase("cod2019_optic_vlk3.compactname") or "VLK"
L["cod2019_optic_vlk3_sniper.description"] = "Optique de combat russe à grossissement <color=100,255,100>3.0x</color> pour les affrontements à courte portée."

L["mw19_optic_thermal_sniper.printname"] = "Lunette de précision thermique"
L["mw19_optic_thermal_sniper.compactname"] = "Thermique"
L["mw19_optic_thermal_sniper.description"] = "Lunette thermique de précision puissante à grossissement <color=100,255,100>8x</color>, révélant les signatures thermiques des cibles dans toutes les conditions d'éclairage. <color=255,100,100>Incompatible avec les lunettes de vision nocturne. Le reflet de la lunette est visible par les ennemis.</color>"

L["cod2019_optic_scope_vz_sniper.printname"] = ARC9:GetPhrase("cod2019_optic_scope_vz.printname") or "Lunette à grossissement variable"
L["cod2019_optic_scope_vz_sniper.compactname"] = ARC9:GetPhrase("cod2019_optic_scope_vz.compactname") or "Gross. var."
L["cod2019_optic_scope_vz_sniper.description"] = "Lunette avancée à grossissement variable de <color=100,255,100>5.0x</color> à <color=100,255,100>12.1x</color> pour les très longues distances. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

L["cod2019_optic_thermalsnpr_west01.printname"] = "Lunette thermique à double grossissement"
L["cod2019_optic_thermalsnpr_west01.compactname"] = "Thermique DP"
L["cod2019_optic_thermalsnpr_west01.description"] = "Lunette thermique avancée à grossissement variable de <color=100,255,100>5.0x</color> à <color=100,255,100>12.1x</color> pour les très longues distances, quel que soit l'éclairage. <color=255,100,100>Incompatible avec les lunettes de vision nocturne. Le reflet de la lunette est visible par les ennemis.</color>"

L["cod2019_optic_cronen_sniper.printname"] = ARC9:GetPhrase("cod2019_optic_cronen.printname") or "Optique Cronen C480 Pro"
L["cod2019_optic_cronen_sniper.compactname"] = ARC9:GetPhrase("cod2019_optic_cronen.compactname") or "Cronen"
L["cod2019_optic_cronen_sniper.description"] = "Optique avancée à grossissement <color=100,255,100>3.5x</color> pour une acquisition rapide des cibles."

-- Weapon Name Alterations
L["mw19_weapon_att_hybrid"] = "Hybride %s"
L["mw19_weapon_att_thermal"] = "%s Thermique"
L["mw19_weapon_att_hybrid_thermal"] = "%s Hybrid Thermique"
L["mw19_weapon_att_variable"] = "Grossissement variable %s"

//////////////////// Optic Reticles
///////// Holo Reticle, Corp Combat Holo Sight
L["mw19_optic_reticle_01.printname"] = "Courbe descendante"
L["mw19_optic_reticle_01.compactname"] = "C. D."

L["mw19_optic_reticle_07.printname"] = "Sorcière"
L["mw19_optic_reticle_07.compactname"] = "S."

L["mw19_optic_reticle_11.printname"] = "Îlot"
L["mw19_optic_reticle_11.compactname"] = "Î."

L["mw19_optic_reticle_12.printname"] = "Invocateur"
L["mw19_optic_reticle_12.compactname"] = "I."

L["mw19_optic_reticle_13.printname"] = "Orbite"
L["mw19_optic_reticle_13.compactname"] = "O."

L["mw19_optic_reticle_23.printname"] = "Combat rapproché"
L["mw19_optic_reticle_23.compactname"] = "C. R."

L["mw19_optic_reticle_25.printname"] = "Lever de soleil"
L["mw19_optic_reticle_25.compactname"] = "I."

L["mw19_optic_reticle_26.printname"] = "Mauvais œil"
L["mw19_optic_reticle_26.compactname"] = "M. Œ."

L["mw19_optic_reticle_32.printname"] = "Bleu Dot"
L["mw19_optic_reticle_32.compactname"] = "P. B."

///////// Reflex Reticle, Operator Reflex Sight
L["mw19_optic_reticle_02.printname"] = "Carotte"
L["mw19_optic_reticle_02.compactname"] = "C."

L["mw19_optic_reticle_03.printname"] = "Add Pointe"
L["mw19_optic_reticle_03.compactname"] = "P. V."

L["mw19_optic_reticle_04.printname"] = "Tache solaire"
L["mw19_optic_reticle_04.compactname"] = "I."

L["mw19_optic_reticle_05.printname"] = "Cloche dorée"
L["mw19_optic_reticle_05.compactname"] = "C. D."

L["mw19_optic_reticle_06.printname"] = "Standard"
L["mw19_optic_reticle_06.compactname"] = "STD"

L["mw19_optic_reticle_08.printname"] = "Équilibre parfait"
L["mw19_optic_reticle_08.compactname"] = "É. P."

L["mw19_optic_reticle_09.printname"] = "Division"
L["mw19_optic_reticle_09.compactname"] = "D."

L["mw19_optic_reticle_10.printname"] = "Éclat"
L["mw19_optic_reticle_10.compactname"] = "É."

L["mw19_optic_reticle_24.printname"] = "Vert V"
L["mw19_optic_reticle_24.compactname"] = "V. V."

///////// ACOG Reticle, Scout Combat Optic
L["mw19_optic_reticle_14.printname"] = "Point en croix"
L["mw19_optic_reticle_14.compactname"] = "P. C."

L["mw19_optic_reticle_15.printname"] = "Œil angulaire"
L["mw19_optic_reticle_15.compactname"] = "Œ. A."

L["mw19_optic_reticle_16.printname"] = "Pose en T"
L["mw19_optic_reticle_16.compactname"] = "T"

L["mw19_optic_reticle_17.printname"] = "Double croix"
L["mw19_optic_reticle_17.compactname"] = "D. C."

L["mw19_optic_reticle_18.printname"] = "Vert Cross"
L["mw19_optic_reticle_18.compactname"] = "C. V."

L["mw19_optic_reticle_21.printname"] = "Œil rouge"
L["mw19_optic_reticle_21.compactname"] = "R."

L["mw19_optic_reticle_22.printname"] = "Bleu V"
L["mw19_optic_reticle_22.compactname"] = "V. B."

///////// Hybrid Reticle -- (alt. for non-flip hybrids)
L["mw19_optic_reticle_14_hybrid.printname"] = "Chevron Tactique"
L["mw19_optic_reticle_14_hybrid.compactname"] = "D. C."
-- alt. reticle_33

L["mw19_optic_reticle_15_hybrid.printname"] = "Enceinte"
L["mw19_optic_reticle_15_hybrid.compactname"] = "C."
-- alt. reticle_reflex_default3

L["mw19_optic_reticle_16_hybrid.printname"] = "Héroïque"
L["mw19_optic_reticle_16_hybrid.compactname"] = "H."
-- alt. reticle_04

L["mw19_optic_reticle_17_hybrid.printname"] = "Apothéose"
L["mw19_optic_reticle_17_hybrid.compactname"] = "A."
-- reticle_17_hybrid_a and b

L["mw19_optic_reticle_18_hybrid.printname"] = "Central Concentration"
L["mw19_optic_reticle_18_hybrid.compactname"] = "C. C."
-- alt. reticle_reflex_default3

L["mw19_optic_reticle_21_hybrid.printname"] = "Ligne de cible"
L["mw19_optic_reticle_21_hybrid.compactname"] = "L. C."
-- alt. reticle_reflex_default

L["mw19_optic_reticle_22_hybrid.printname"] = "Élégance"
L["mw19_optic_reticle_22_hybrid.compactname"] = "É."
-- alt. reticle_32

///////// Thermal Reticle
L["mw19_optic_reticle_19.printname"] = "Tissage"
L["mw19_optic_reticle_19.compactname"] = "S."

L["mw19_optic_reticle_20.printname"] = "Plate-forme"
L["mw19_optic_reticle_20.compactname"] = "P. F."

L["mw19_optic_reticle_27.printname"] = "Cerbère"
L["mw19_optic_reticle_27.compactname"] = "C."

L["mw19_optic_reticle_28.printname"] = "Plate-forme rapide"
L["mw19_optic_reticle_28.compactname"] = "P. R."

L["mw19_optic_reticle_29.printname"] = "Wright Viseur"
L["mw19_optic_reticle_29.compactname"] = "D. B."

L["mw19_optic_reticle_30.printname"] = "Illusion d'optique"
L["mw19_optic_reticle_30.compactname"] = "I. O."

L["mw19_optic_reticle_31.printname"] = "Prédateurs"
L["mw19_optic_reticle_31.compactname"] = "PRÉD."

///////// Sniper Reticle
L["mw19_optic_snp_reticle_01.printname"] = "Croisement"
L["mw19_optic_snp_reticle_01.compactname"] = "C."

L["mw19_optic_snp_reticle_02.printname"] = "Point précis"
L["mw19_optic_snp_reticle_02.compactname"] = "P."

L["mw19_optic_snp_reticle_03.printname"] = "Un souffle"
L["mw19_optic_snp_reticle_03.compactname"] = "U. S."

L["mw19_optic_snp_reticle_04.printname"] = "Le pendu"
L["mw19_optic_snp_reticle_04.compactname"] = "H."

L["mw19_optic_snp_reticle_05.printname"] = "Angle de chute"
L["mw19_optic_snp_reticle_05.compactname"] = "A. C."

L["mw19_optic_snp_reticle_06.printname"] = "Cercle"
L["mw19_optic_snp_reticle_06.compactname"] = "C."

L["mw19_optic_snp_reticle_07.printname"] = "Tir de couverture"
L["mw19_optic_snp_reticle_07.compactname"] = "T. C."

L["mw19_optic_snp_reticle_08.printname"] = "Excellence"
L["mw19_optic_snp_reticle_08.compactname"] = "EXC."

L["mw19_optic_snp_reticle_09.printname"] = "Tireur d'élite"
L["mw19_optic_snp_reticle_09.compactname"] = "M."

L["mw19_optic_snp_reticle_10.printname"] = "Grille"
L["mw19_optic_snp_reticle_10.compactname"] = "G."

L["mw19_optic_snp_reticle_11.printname"] = "Critique"
L["mw19_optic_snp_reticle_11.compactname"] = "C."

//////////////////// Muzzle
///////// Stats
L["mw19_muzzle_stat_muzzleflash"] = "Dissimulation de la flamme de bouche" -- Flash Guard
L["mw19_muzzle_stat_sound"] = "Réduction du bruit" -- Suppressors

///////// Muzzle Brakes
-- Flash Guard
L["cod2019_attach_flashhider01.printname"] = "Cache-flamme"
L["cod2019_attach_flashhider01.compactname"] = "Aveuglante"
L["cod2019_attach_flashhider01.description"] = "Réduit la flamme de bouche pour garder la cible visible et dissimuler votre position. Diminue légèrement la vitesse initiale des projectiles."

L["cod2019_attach_flashhider02.printname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.printname") or "Cache-flamme"
L["cod2019_attach_flashhider02.compactname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.compactname") or "Aveuglante"
L["cod2019_attach_flashhider02.description"] = ARC9:GetPhrase("cod2019_attach_flashhider01.description") or "Réduit la flamme de bouche pour garder la cible visible et dissimuler votre position. Diminue légèrement la vitesse initiale des projectiles."

L["cod2019_attach_flashhider03.printname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.printname") or "Cache-flamme"
L["cod2019_attach_flashhider03.compactname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.compactname") or "Aveuglante"
L["cod2019_attach_flashhider03.description"] = ARC9:GetPhrase("cod2019_attach_flashhider01.description") or "Réduit la flamme de bouche pour garder la cible visible et dissimuler votre position. Diminue légèrement la vitesse initiale des projectiles."

L["cod2019_attach_flashhider04.printname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.printname") or "Cache-flamme"
L["cod2019_attach_flashhider04.compactname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.compactname") or "Aveuglante"
L["cod2019_attach_flashhider04.description"] = ARC9:GetPhrase("cod2019_attach_flashhider01.description") or "Réduit la flamme de bouche pour garder la cible visible et dissimuler votre position. Diminue légèrement la vitesse initiale des projectiles."

L["cod2019_attach_flashhider_psl01.printname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.printname") or "Cache-flamme"
L["cod2019_attach_flashhider_psl01.compactname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.compactname") or "Aveuglante"
L["cod2019_attach_flashhider_psl01.description"] = ARC9:GetPhrase("cod2019_attach_flashhider01.description") or "Réduit la flamme de bouche pour garder la cible visible et dissimuler votre position. Diminue légèrement la vitesse initiale des projectiles."

L["cod2019_attach_flashhider_shtgn01.printname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.printname") or "Cache-flamme"
L["cod2019_attach_flashhider_shtgn01.compactname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.compactname") or "Aveuglante"
L["cod2019_attach_flashhider_shtgn01.description"] = ARC9:GetPhrase("cod2019_attach_flashhider01.description") or "Réduit la flamme de bouche pour garder la cible visible et dissimuler votre position. Diminue légèrement la vitesse initiale des projectiles."

L["cod2019_attach_muzzle_db_hider.printname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.printname") or "Cache-flamme"
L["cod2019_attach_muzzle_db_hider.compactname"] = ARC9:GetPhrase("cod2019_attach_flashhider01.compactname") or "Aveuglante"
L["cod2019_attach_muzzle_db_hider.description"] = ARC9:GetPhrase("cod2019_attach_flashhider01.description") or "Réduit la flamme de bouche pour garder la cible visible et dissimuler votre position. Diminue légèrement la vitesse initiale des projectiles."

-- Breacher Device
L["cod2019_attach_muzzlemelee01.printname"] = "Dispositif d'effraction"
L["cod2019_attach_muzzlemelee01.compactname"] = "Effraction"
L["cod2019_attach_muzzlemelee01.description"] = "Accessoire de bouche permettant d'éliminer un adversaire en un coup au corps à corps."

L["cod2019_attach_muzzlemelee02.printname"] = ARC9:GetPhrase("cod2019_attach_muzzlemelee01.printname") or "Dispositif d'effraction"
L["cod2019_attach_muzzlemelee02.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzlemelee01.compactname") or "Effraction"
L["cod2019_attach_muzzlemelee02.description"] = ARC9:GetPhrase("cod2019_attach_muzzlemelee01.description") or "Accessoire de bouche permettant d'éliminer un adversaire en un coup au corps à corps."

L["cod2019_attach_muzzlemelee_shgn01.printname"] = ARC9:GetPhrase("cod2019_attach_muzzlemelee01.printname") or "Dispositif d'effraction"
L["cod2019_attach_muzzlemelee_shgn01.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzlemelee01.compactname") or "Effraction"
L["cod2019_attach_muzzlemelee_shgn01.description"] = ARC9:GetPhrase("cod2019_attach_muzzlemelee01.description") or "Accessoire de bouche permettant d'éliminer un adversaire en un coup au corps à corps."

L["cod2019_attach_muzzle_db_melee.printname"] = ARC9:GetPhrase("cod2019_attach_muzzlemelee01.printname") or "Dispositif d'effraction"
L["cod2019_attach_muzzle_db_melee.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzlemelee01.compactname") or "Effraction"
L["cod2019_attach_muzzle_db_melee.description"] = ARC9:GetPhrase("cod2019_attach_muzzlemelee01.description") or "Accessoire de bouche permettant d'éliminer un adversaire en un coup au corps à corps."

-- Muzzle Brake
L["cod2019_attach_muzzlebrake01.printname"] = "Frein de bouche"
L["cod2019_attach_muzzlebrake01.compactname"] = "Frein"
L["cod2019_attach_muzzlebrake01.description"] = "Redirige les gaz vers l'extérieur pour stabiliser l'arme et mieux contrôler le tir soutenu."

L["cod2019_attach_muzzlebrake02.printname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.printname") or "Frein de bouche"
L["cod2019_attach_muzzlebrake02.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.compactname") or "Frein"
L["cod2019_attach_muzzlebrake02.description"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.description") or "Redirige les gaz vers l'extérieur pour stabiliser l'arme et mieux contrôler le tir soutenu."

L["cod2019_attach_muzzlebrake03.printname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.printname") or "Frein de bouche"
L["cod2019_attach_muzzlebrake03.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.compactname") or "Frein"
L["cod2019_attach_muzzlebrake03.description"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.description") or "Redirige les gaz vers l'extérieur pour stabiliser l'arme et mieux contrôler le tir soutenu."

L["cod2019_attach_muzzlebrake04.printname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.printname") or "Frein de bouche"
L["cod2019_attach_muzzlebrake04.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.compactname") or "Frein"
L["cod2019_attach_muzzlebrake04.description"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.description") or "Redirige les gaz vers l'extérieur pour stabiliser l'arme et mieux contrôler le tir soutenu."

L["cod2019_attach_muzzlebrake_pstl01.printname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.printname") or "Frein de bouche"
L["cod2019_attach_muzzlebrake_pstl01.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.compactname") or "Frein"
L["cod2019_attach_muzzlebrake_pstl01.description"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.description") or "Redirige les gaz vers l'extérieur pour stabiliser l'arme et mieux contrôler le tir soutenu."

L["cod2019_attach_muzzlebrake_shgn01.printname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.printname") or "Frein de bouche"
L["cod2019_attach_muzzlebrake_shgn01.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.compactname") or "Frein"
L["cod2019_attach_muzzlebrake_shgn01.description"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.description") or "Redirige les gaz vers l'extérieur pour stabiliser l'arme et mieux contrôler le tir soutenu."

L["cod2019_attach_muzzle_db_brake.printname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.printname") or "Frein de bouche"
L["cod2019_attach_muzzle_db_brake.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.compactname") or "Frein"
L["cod2019_attach_muzzle_db_brake.description"] = ARC9:GetPhrase("cod2019_attach_muzzlebrake01.description") or "Redirige les gaz vers l'extérieur pour stabiliser l'arme et mieux contrôler le tir soutenu."

-- Compensator
L["cod2019_muzzle_compensator.printname"] = "Compensateur"
L["cod2019_muzzle_compensator.compactname"] = "Compensateur"
L["cod2019_muzzle_compensator.description"] = "Évacue les gaz vers le haut pour réduire fortement le relèvement du canon."

L["cod2019_attach_compensator_pstl01.printname"] = ARC9:GetPhrase("cod2019_muzzle_compensator.printname") or "Compensateur"
L["cod2019_attach_compensator_pstl01.compactname"] = ARC9:GetPhrase("cod2019_muzzle_compensator.compactname") or "Compensateur"
L["cod2019_attach_compensator_pstl01.description"] = ARC9:GetPhrase("cod2019_muzzle_compensator.description") or "Évacue les gaz vers le haut pour réduire fortement le relèvement du canon."

L["cod2019_attach_compensator_shgn01.printname"] = ARC9:GetPhrase("cod2019_muzzle_compensator.printname") or "Compensateur"
L["cod2019_attach_compensator_shgn01.compactname"] = ARC9:GetPhrase("cod2019_muzzle_compensator.compactname") or "Compensateur"
L["cod2019_attach_compensator_shgn01.description"] = ARC9:GetPhrase("cod2019_muzzle_compensator.description") or "Évacue les gaz vers le haut pour réduire fortement le relèvement du canon."

L["cod2019_attach_muzzle_db_comp.printname"] = ARC9:GetPhrase("cod2019_muzzle_compensator.printname") or "Compensateur"
L["cod2019_attach_muzzle_db_comp.compactname"] = ARC9:GetPhrase("cod2019_muzzle_compensator.compactname") or "Compensateur"
L["cod2019_attach_muzzle_db_comp.description"] = ARC9:GetPhrase("cod2019_muzzle_compensator.description") or "Évacue les gaz vers le haut pour réduire fortement le relèvement du canon."

-- Choke"
L["cod2019_attach_romeo870_choke.printname"] = "Choke"
L["cod2019_attach_romeo870_choke.compactname"] = "Choke"
L["cod2019_attach_romeo870_choke.description"] = "Dispositif réduisant la dispersion des plombs du fusil à pompe."

L["cod2019_attach_muzzle_db_choke.printname"] = ARC9:GetPhrase("cod2019_attach_romeo870_choke.printname") or "Choke"
L["cod2019_attach_muzzle_db_choke.compactname"] = ARC9:GetPhrase("cod2019_attach_romeo870_choke.compactname") or "Choke"
L["cod2019_attach_muzzle_db_choke.description"] = ARC9:GetPhrase("cod2019_attach_romeo870_choke.description") or "Dispositif réduisant la dispersion des plombs du fusil à pompe."

///////// Suppressors
-- Tactical
L["cod2019_attach_muzzle_silencer04.printname"] = "Silencieux tactique"
L["cod2019_attach_muzzle_silencer04.compactname"] = "Tactique"
L["cod2019_attach_muzzle_silencer04.description"] = "Silencieux en titane à chicanes en acier inoxydable. Réduit le bruit de l'arme avec très peu de poids supplémentaire."

L["cod2019_attach_muzzle_silencer_shotgun_02.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer04.printname") or "Silencieux tactique"
L["cod2019_attach_muzzle_silencer_shotgun_02.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer04.compactname") or "Tactique"
L["cod2019_attach_muzzle_silencer_shotgun_02.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer04.description") or "Silencieux en titane à chicanes en acier inoxydable. Réduit le bruit de l'arme avec très peu de poids supplémentaire."

L["cod2019_attach_muzzle_sil_02.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer04.printname") or "Silencieux tactique"
L["cod2019_attach_muzzle_sil_02.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer04.compactname") or "Tactique"
L["cod2019_attach_muzzle_sil_02.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer04.description") or "Silencieux en titane à chicanes en acier inoxydable. Réduit le bruit de l'arme avec très peu de poids supplémentaire."

L["cod2019_attach_muzzle_silencer_pstl_02.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer04.printname") or "Silencieux tactique"
L["cod2019_attach_muzzle_silencer_pstl_02.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer04.compactname") or "Tactique"
L["cod2019_attach_muzzle_silencer_pstl_02.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer04.description") or "Silencieux en titane à chicanes en acier inoxydable. Réduit le bruit de l'arme avec très peu de poids supplémentaire."

-- Lightweight
L["cod2019_attach_muzzle_silencer03.printname"] = "Silencieux léger"
L["cod2019_attach_muzzle_silencer03.compactname"] = "Léger"
L["cod2019_attach_muzzle_silencer03.description"] = "Silencieux léger en aluminium sacrifiant de la portée pour améliorer la discrétion et l'agilité."

L["cod2019_attach_muzzle_silencer_east01.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.printname") or "Silencieux léger"
L["cod2019_attach_muzzle_silencer_east01.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.compactname") or "Léger"
L["cod2019_attach_muzzle_silencer_east01.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.description") or "Silencieux léger en aluminium sacrifiant de la portée pour améliorer la discrétion et l'agilité."

L["cod2019_attach_muzzle_silencer_east03.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.printname") or "Silencieux léger"
L["cod2019_attach_muzzle_silencer_east03.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.compactname") or "Léger"
L["cod2019_attach_muzzle_silencer_east03.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.description") or "Silencieux léger en aluminium sacrifiant de la portée pour améliorer la discrétion et l'agilité."

L["cod2019_attach_muzzle_sil_01.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.printname") or "Silencieux léger"
L["cod2019_attach_muzzle_sil_01.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.compactname") or "Léger"
L["cod2019_attach_muzzle_sil_01.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.description") or "Silencieux léger en aluminium sacrifiant de la portée pour améliorer la discrétion et l'agilité."

L["cod2019_attach_muzzle_silencer_pstl_01.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.printname") or "Silencieux léger"
L["cod2019_attach_muzzle_silencer_pstl_01.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.compactname") or "Léger"
L["cod2019_attach_muzzle_silencer_pstl_01.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.description") or "Silencieux léger en aluminium sacrifiant de la portée pour améliorer la discrétion et l'agilité."

-- Monolithic
L["cod2019_attach_muzzle_silencer02.printname"] = "Silencieux monolithique"
L["cod2019_attach_muzzle_silencer02.compactname"] = "Monolithique"
L["cod2019_attach_muzzle_silencer02.description"] = "Le noyau monolithique réduit davantage le bruit et augmente la portée. Son poids modéré réduit l'agilité."

L["cod2019_attach_muzzle_silencer_east02.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.printname") or "Silencieux monolithique"
L["cod2019_attach_muzzle_silencer_east02.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.compactname") or "Monolithique"
L["cod2019_attach_muzzle_silencer_east02.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.description") or "Le noyau monolithique réduit davantage le bruit et augmente la portée. Son poids modéré réduit l'agilité."

L["cod2019_attach_muzzle_silencer_shotgun_01.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.printname") or "Silencieux monolithique"
L["cod2019_attach_muzzle_silencer_shotgun_01.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.compactname") or "Monolithique"
L["cod2019_attach_muzzle_silencer_shotgun_01.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.description") or "Le noyau monolithique réduit davantage le bruit et augmente la portée. Son poids modéré réduit l'agilité."

L["cod2019_attach_muzzle_sil_03.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.printname") or "Silencieux monolithique"
L["cod2019_attach_muzzle_sil_03.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.compactname") or "Monolithique"
L["cod2019_attach_muzzle_sil_03.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.description") or "Le noyau monolithique réduit davantage le bruit et augmente la portée. Son poids modéré réduit l'agilité."

L["cod2019_attach_muzzle_silencer_pstl_03.printname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.printname") or "Silencieux monolithique"
L["cod2019_attach_muzzle_silencer_pstl_03.compactname"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.compactname") or "Monolithique"
L["cod2019_attach_muzzle_silencer_pstl_03.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.description") or "Le noyau monolithique réduit davantage le bruit et augmente la portée. Son poids modéré réduit l'agilité."

-- FORGE TAC, certain shotguns only
L["cod2019_attach_muzzle_silencer_shotgun_03.printname"] = "FORGE TACT. Maraudeur"
L["cod2019_attach_muzzle_silencer_shotgun_03.compactname"] = "Maraudeur"
L["cod2019_attach_muzzle_silencer_shotgun_03.description"] = "Ce silencieux ajoute un poids important au canon, mais resserre la dispersion des plombs et réduit le recul pour améliorer la précision à longue portée."

-- Oil Can, Handguns only
L["cod2019_attach_muzzle_silencer_oilcan.printname"] = "Oil Can Silencieux"
L["cod2019_attach_muzzle_silencer_oilcan.compactname"] = "Filtre à huile"
L["cod2019_attach_muzzle_silencer_oilcan.description"] = "Silencieux fabriqué à partir d'un filtre à huile. Réduit le bruit de l'arme, mais <color=255,100,100>obstrue la vue</color> avec les organes de visée mécaniques."

//////////////////// Underbarrel
///////// Stats
L["mw19_grip_stat_gl"] = "Sous-canon Grenade Launcher" -- Grenade Launcher

-- Weapon Name Alterations
L["mw19_weapon_att_m203"] = "M203 %s"
L["mw19_weapon_att_gp25"] = "GP25 %s"
--L["mw19_weapon_att_fn40gl"] = "%s FN 40GL" --FN SCAR

///////// Grips
L["cod2019_angled.printname"] = "Commando Poignée avant"
L["cod2019_angled.compactname"] = "Commando"
L["cod2019_angled.description"] = "Cette lourde poignée inclinée stabilise l'arme pendant la visée et facilite le contrôle du tir soutenu."

L["cod2019_grips_merc.printname"] = "Mercenaire Poignée avant"
L["cod2019_grips_merc.compactname"] = "Mercenaire"
L["cod2019_grips_merc.description"] = "La poignée avant allongée réduit le recul vertical et stabilise le tir au jugé pour les tactiques de guérilla rapides."

L["cod2019_angled_tactical.printname"] = "Tactique Poignée avant"
L["cod2019_angled_tactical.compactname"] = "Tactique"
L["cod2019_angled_tactical.description"] = "Poignée avant profilée offrant un excellent contrôle lors de l'acquisition des cibles."

L["cod2019_grips_ranger.printname"] = "Ranger Poignée avant"
L["cod2019_grips_ranger.compactname"] = "Ranger"
L["cod2019_grips_ranger.description"] = "Poignée avant standard réduisant le recul vertical et stabilisant la visée pour améliorer le combat à longue portée."

L["cod2019_grips_operator.printname"] = "Opérateur Poignée avant"
L["cod2019_grips_operator.compactname"] = "Opérateur"
L["cod2019_grips_operator.description"] = "Poignée avant simple réduisant le recul vertical pour enchaîner les tirs plus rapidement."

L["cod2019_grips_operator2.printname"] = "Opérateur Poignée avant"
L["cod2019_grips_operator2.compactname"] = "Opérateur"
L["cod2019_grips_operator2.description"] = "Poignée avant simple réduisant le recul vertical pour enchaîner les tirs plus rapidement."

L["cod2019_grips_bipod.printname"] = "Bipied Poignée avant"
L["cod2019_grips_bipod.compactname"] = "Bipied F"
L["cod2019_grips_bipod.description"] = "Aide à contrôler le recul, en particulier en position accroupie ou couchée."

L["cod2019_grips_bipod_alt.printname"] = "Bipied"
L["cod2019_grips_bipod_alt.compactname"] = "Bipied"
L["cod2019_grips_bipod_alt.description"] = "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

L["cod2019_grau_ub_shark.printname"] = "Cronen Requin II"
L["cod2019_grau_ub_shark.compactname"] = "Requin II"
L["cod2019_grau_ub_shark.description"] = "Poignée avant tactique offrant un contrôle exceptionnel lors de l'acquisition des cibles."

-- Side-mounted
L["cod2019_grips_side_merc.printname"] = ARC9:GetPhrase("cod2019_grips_merc.printname") or "Mercenaire Poignée avant"
L["cod2019_grips_side_merc.compactname"] = ARC9:GetPhrase("cod2019_grips_merc.compactname") or "Mercenaire"
L["cod2019_grips_side_merc.description"] = ARC9:GetPhrase("cod2019_grips_merc.description") or "La poignée avant allongée réduit le recul vertical et stabilise le tir au jugé pour les tactiques de guérilla rapides."

L["cod2019_grips_side_operator.printname"] = ARC9:GetPhrase("cod2019_grips_operator.printname") or "Opérateur Poignée avant"
L["cod2019_grips_side_operator.compactname"] = ARC9:GetPhrase("cod2019_grips_operator.compactname") or "Opérateur"
L["cod2019_grips_side_operator.description"] = ARC9:GetPhrase("cod2019_grips_operator.description") or "Poignée avant simple réduisant le recul vertical pour enchaîner les tirs plus rapidement."

///////// Weapons
L["cod2019_attach_m203_he.printname"] = "M203 40 mm hautement explosif"
L["cod2019_attach_m203_he.compactname"] = "M203 HE"
L["cod2019_attach_m203_he.description"] = "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>hautement explosifs</color>."

L["cod2019_attach_m203_fb.printname"] = "M203 40 mm aveuglant"
L["cod2019_attach_m203_fb.compactname"] = "M203 AV"
L["cod2019_attach_m203_fb.description"] = "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>aveuglants</color> non létaux conçus pour aveugler temporairement l'ennemi."

L["cod2019_attach_m203_sg.printname"] = "M203 40 MM Écran fumigène"
L["cod2019_attach_m203_sg.compactname"] = "M203 FUM"
L["cod2019_attach_m203_sg.description"] = "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>fumigènes</color> non létaux conçus pour dissimuler vos déplacements."

L["cod2019_attach_m203_fire.printname"] = "M203 40mm Incendiaire"
L["cod2019_attach_m203_fire.compactname"] = "M203 INC"
L["cod2019_attach_m203_fire.description"] = "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>incendiaires</color> létaux."

L["cod2019_attach_m203_stun.printname"] = "M203 40 MM Étourdissement"
L["cod2019_attach_m203_stun.compactname"] = "M203 Étourdissement"
L["cod2019_attach_m203_stun.description"] = "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>étourdissants</color> non létaux conçus pour désorienter l'ennemi."

L["cod2019_attach_m203_recon.printname"] = "M203 40mm Reconnaissance"
L["cod2019_attach_m203_recon.compactname"] = "M203 Reconnaissance"
L["cod2019_attach_m203_recon.description"] = "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>de détection</color>. Ce dispositif révèle brièvement à votre escouade les ennemis présents dans le rayon de l'explosion."

L["cod2019_attach_shotgun.printname"] = "Auxiliaire calibre 12"
L["cod2019_attach_shotgun.compactname"] = "Auxiliaire cal. 12"
L["cod2019_attach_shotgun.description"] = "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_attach_gp25_he.printname"] = "GP25 40 mm hautement explosif"
L["cod2019_attach_gp25_he.compactname"] = "GP25 HE"
L["cod2019_attach_gp25_he.description"] = ARC9:GetPhrase("cod2019_attach_m203_he.description") or "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>hautement explosifs</color>."

L["cod2019_attach_gp25_fb.printname"] = "GP25 40 MM Aveuglante"
L["cod2019_attach_gp25_fb.compactname"] = "GP25 AV"
L["cod2019_attach_gp25_fb.description"] = ARC9:GetPhrase("cod2019_attach_m203_fb.description") or "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>aveuglants</color> non létaux conçus pour aveugler temporairement l'ennemi."

L["cod2019_attach_gp25_sg.printname"] = "GP25 40 MM Écran fumigène"
L["cod2019_attach_gp25_sg.compactname"] = "GP25 FUM"
L["cod2019_attach_gp25_sg.description"] = ARC9:GetPhrase("cod2019_attach_m203_sg.description") or "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>fumigènes</color> non létaux conçus pour dissimuler vos déplacements."

L["cod2019_attach_gp25_fire.printname"] = "GP25 40mm Incendiaire"
L["cod2019_attach_gp25_fire.compactname"] = "GP25 INC"
L["cod2019_attach_gp25_fire.description"] = ARC9:GetPhrase("cod2019_attach_m203_fire.description") or "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>incendiaires</color> létaux."

L["cod2019_attach_gp25_stun.printname"] = "GP25 40 MM Étourdissement"
L["cod2019_attach_gp25_stun.compactname"] = "GP25 Étourdissement"
L["cod2019_attach_gp25_stun.description"] = ARC9:GetPhrase("cod2019_attach_m203_stun.description") or "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>étourdissants</color> non létaux conçus pour désorienter l'ennemi."

L["cod2019_attach_gp25_recon.printname"] = "GP25 40mm Reconnaissance"
L["cod2019_attach_gp25_recon.compactname"] = "GP25 Reconnaissance"
L["cod2019_attach_gp25_recon.description"] = ARC9:GetPhrase("cod2019_attach_m203_recon.description") or "Lance-grenades sous le canon chargé de projectiles <color=100,255,100>de détection</color>. Ce dispositif révèle brièvement à votre escouade les ennemis présents dans le rayon de l'explosion."

//////////////////// Lasers
L["cod2019_laser_01.printname"] = "Laser tactique"
L["cod2019_laser_01.compactname"] = "Tact."
L["cod2019_laser_01.description"] = "Laser tactique vert puissant de 5 mW. Améliore la précision en visée. Révèle votre position lorsqu'il est actif."

L["cod2019_laser_02.printname"] = "Laser 1 mW"
L["cod2019_laser_02.compactname"] = "1 mW"
L["cod2019_laser_02.description"] = "Laser rouge de faible puissance, 1 mW, accélérant légèrement l'acquisition des cibles après un sprint."

L["cod2019_laser_03.printname"] = "Laser 5 mW"
L["cod2019_laser_03.compactname"] = "5 mW"
L["cod2019_laser_03.description"] = "Laser vert très lumineux de 5 mW accélérant fortement l'acquisition des cibles après un sprint. Révèle votre position lorsqu'il est actif. Réservé aux joueurs agressifs qui ne comptent pas sur la discrétion."

L["cod2019_laser_cylinder_01.printname"] = ARC9:GetPhrase("cod2019_laser_01.printname") or "Laser tactique"
L["cod2019_laser_cylinder_01.compactname"] = ARC9:GetPhrase("cod2019_laser_01.compactname") or "Tact."
L["cod2019_laser_cylinder_01.description"] = ARC9:GetPhrase("cod2019_laser_01.description") or "Laser tactique vert puissant de 5 mW. Améliore la précision en visée. Révèle votre position lorsqu'il est actif."

L["cod2019_laser_cylinder_02.printname"] = ARC9:GetPhrase("cod2019_laser_02.printname") or "Laser 1 mW"
L["cod2019_laser_cylinder_02.compactname"] = ARC9:GetPhrase("cod2019_laser_02.compactname") or "1 mW"
L["cod2019_laser_cylinder_02.description"] = ARC9:GetPhrase("cod2019_laser_02.description") or "Laser rouge de faible puissance, 1 mW, accélérant légèrement l'acquisition des cibles après un sprint."

L["cod2019_laser_cylinder_03.printname"] = ARC9:GetPhrase("cod2019_laser_03.printname") or "Laser 5 mW"
L["cod2019_laser_cylinder_03.compactname"] = ARC9:GetPhrase("cod2019_laser_03.compactname") or "5 mW"
L["cod2019_laser_cylinder_03.description"] = ARC9:GetPhrase("cod2019_laser_03.description") or "Laser vert très lumineux de 5 mW accélérant fortement l'acquisition des cibles après un sprint. Révèle votre position lorsqu'il est actif. Réservé aux joueurs agressifs qui ne comptent pas sur la discrétion."

L["cod2019_laser_pstl_01.printname"] = ARC9:GetPhrase("cod2019_laser_01.printname") or "Laser tactique"
L["cod2019_laser_pstl_01.compactname"] = ARC9:GetPhrase("cod2019_laser_01.compactname") or "Tact."
L["cod2019_laser_pstl_01.description"] = ARC9:GetPhrase("cod2019_laser_01.description") or "Laser tactique vert puissant de 5 mW. Améliore la précision en visée. Révèle votre position lorsqu'il est actif."

L["cod2019_laser_pstl_02.printname"] = ARC9:GetPhrase("cod2019_laser_02.printname") or "Laser 1 mW"
L["cod2019_laser_pstl_02.compactname"] = ARC9:GetPhrase("cod2019_laser_02.compactname") or "1 mW"
L["cod2019_laser_pstl_02.description"] = ARC9:GetPhrase("cod2019_laser_02.description") or "Laser rouge de faible puissance, 1 mW, accélérant légèrement l'acquisition des cibles après un sprint."

L["cod2019_laser_pstl_03.printname"] = ARC9:GetPhrase("cod2019_laser_03.printname") or "Laser 5 mW"
L["cod2019_laser_pstl_03.compactname"] = ARC9:GetPhrase("cod2019_laser_03.compactname") or "5 mW"
L["cod2019_laser_pstl_03.description"] = ARC9:GetPhrase("cod2019_laser_03.description") or "Laser vert très lumineux de 5 mW accélérant fortement l'acquisition des cibles après un sprint. Révèle votre position lorsqu'il est actif. Réservé aux joueurs agressifs qui ne comptent pas sur la discrétion."

L["cod2019_laser_01_cylinde_alt.printname"] = ARC9:GetPhrase("cod2019_laser_01.printname") or "Laser tactique"
L["cod2019_laser_01_cylinde_alt.compactname"] = ARC9:GetPhrase("cod2019_laser_01.compactname") or "Tact."
L["cod2019_laser_01_cylinde_alt.description"] = ARC9:GetPhrase("cod2019_laser_01.description") or "Laser tactique vert puissant de 5 mW. Améliore la précision en visée. Révèle votre position lorsqu'il est actif."

L["cod2019_laser_02_cylinde_alt.printname"] = ARC9:GetPhrase("cod2019_laser_02.printname") or "Laser 1 mW"
L["cod2019_laser_02_cylinde_alt.compactname"] = ARC9:GetPhrase("cod2019_laser_02.compactname") or "1 mW"
L["cod2019_laser_02_cylinde_alt.description"] = ARC9:GetPhrase("cod2019_laser_02.description") or "Laser rouge de faible puissance, 1 mW, accélérant légèrement l'acquisition des cibles après un sprint."

L["cod2019_laser_03_cylinde_alt.printname"] = ARC9:GetPhrase("cod2019_laser_03.printname") or "Laser 5 mW"
L["cod2019_laser_03_cylinde_alt.compactname"] = ARC9:GetPhrase("cod2019_laser_03.compactname") or "5 mW"
L["cod2019_laser_03_cylinde_alt.description"] = ARC9:GetPhrase("cod2019_laser_03.description") or "Laser vert très lumineux de 5 mW accélérant fortement l'acquisition des cibles après un sprint. Révèle votre position lorsqu'il est actif. Réservé aux joueurs agressifs qui ne comptent pas sur la discrétion."

//////////////////// Stocks
L["mw19stockdesc.vlight"] = "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée." -- M4A1, Stock 2
L["mw19stockdesc.light"] = "Crosse conçue pour améliorer l'agilité pendant la visée." -- Kilo 141, Stock 1
L["mw19stockdesc.medium"] = "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement." -- Kilo 141, Stock 3
L["mw19stockdesc.heavy"] = "Crosse robuste stabilisant la visée pour les tirs de précision." -- FAL, Stock 3
L["mw19stockdesc.vheavy"] = "La crosse la plus stable disponible offre un contrôle exceptionnel en visée, au détriment de la mobilité." -- FN Scar 17, Stock 3
L["mw19stockdesc.none"] = "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Retirer la crosse augmente fortement la vitesse de déplacement." -- Kilo 141, Stock 3

L["cod2019_stock_none.printname"] = "Sans crosse" -- Kilo 141
L["cod2019_stock_none.compactname"] = "S.O." -- UO
L["cod2019_stock_none.description"] = ARC9:GetPhrase("mw19stockdesc.none") or "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Retirer la crosse augmente fortement la vitesse de déplacement."

//////////////////// Pistol Grip Tape
L["cod2019_griptape_01.printname"] = "Granulée Bande de poignée"
L["cod2019_griptape_01.compactname"] = "Granulée"
L["cod2019_griptape_01.description"] = "Revêtement lisse et granulé pour une prise détendue et maîtrisée. Stabilise l'arme et la visée."

L["cod2019_griptape_02.printname"] = "Texturée Bande de poignée"
L["cod2019_griptape_02.compactname"] = "Texturée"
L["cod2019_griptape_02.description"] = "Revêtement de poignée de pistolet texturé facilitant le contrôle lors des manœuvres rapides. Moins stable, mais très agile."

L["cod2019_griptape_03.printname"] = "Caoutchoutée Bande de poignée"
L["cod2019_griptape_03.compactname"] = "Caoutchoutée"
L["cod2019_griptape_03.description"] = "La poignée caoutchoutée maintient fermement l'arme en main. Moins stable en visée, mais facilite le contrôle du recul."

///////////////////////////// Weapon-specific Attachments
//////////////////////// Universal Strings
//////////////////// Magazines
local mw19ammotype = {
	["556"] = "5.56 NATO",
	["762"] = "7.62 NATO",
	["762soviet"] = "7,62 soviétique",
	["762mmr"] = "7,62 × 54 mm R",
	["792mauser"] = "7,92 Mauser",
	["545"] = "5.45×39mm",
	["127x55"] = "12.7×55mm",
	["127x108"] = "12.7×108mm",
	["939"] = "9×39mm",
	["919"] = "9 mm Parabellum",
	["57x28"] = "5.7×28mm",
	["918"] = "9 mm Makarov",
	["46x30"] = "4.6×30mm",
	["45acp"] = ".45 ACP",
	["12gauge"] = "Calibre 12",
	["338"] = ".338 Lapua Magnum",
	["45-70"] = ".45-70 Government",
	["bolt"] = "Carreau de 20 pouces",
	["300"] = ".300 Win Mag",
	["50bmg"] = ".50 BMG",
	["357"] = ".357 Magnum",
	["50p"] = ".50 pistolet",
}

local mw19magtext = {
	mag = "Chargeurs de %s cartouches", -- Kilo 141, Mag 1-2
	mags = "%s cart.", -- UO
	drum = "Tambours de %s cartouches", -- Kilo 141, Mag 3
	drummag = "Chargeurs à tambour de %s cartouches", -- AK-47, Mag 3
	belt = "Bande de %s cartouches", -- PKM, Mag 1
	
	desc = "Les chargeurs allongés contiennent <color=100,255,100>%s cartouches</color> de %s, avec une légère augmentation du poids.", -- Kilo 141, 50-Round Mag
	descl = "Les chargeurs de grande capacité contiennent <color=100,255,100>%s cartouches</color> de %s, avec une augmentation modérée du poids.", -- Kilo 141, 60-Round Mag
	descdrum = "Les chargeurs à tambour contiennent <color=100,255,100>%s cartouches</color> de %s, pour maximiser la capacité au détriment de la mobilité.", -- Kilo 141, 100-Round Drum
	
	descsmall = "Les chargeurs de <color=255,100,100>%s cartouches</color> de %s emportent moins de munitions, mais améliorent la mobilité et accélèrent le rechargement.", -- Holger-26, 30-Round Mag

	desc12 = "Les chargeurs allongés contiennent <color=100,255,100>%s cartouches</color>, avec une légère augmentation du poids.", -- Origin 12 Shotgun, 12-Round Mags
	descdrum12 = "Les chargeurs à tambour contiennent <color=100,255,100>%s cartouches</color> de calibre 12, pour maximiser la capacité au détriment de la mobilité.", -- Origin 12, 25-Round Drums
	
	descbelt = "Les bandes allongées contiennent <color=100,255,100>%s cartouches</color> de %s, avec une augmentation modérée du poids.", -- PKM, 150-Round Belt
	descbeltl = "Les bandes allongées contiennent <color=100,255,100>%s cartouches</color> de %s, pour maximiser la capacité au détriment de la mobilité.", -- PKM, 200-Round Belt
}

local changeammo = { -- UO
pistol = "\n" .. "Change le type de munitions en <color=255,255,100>munitions pour pistolet</color>.",
["357"] = "\n" .. "Change le type de munitions en <color=255,255,100>munitions Magnum</color>.",
smg1 = "\n" .. "Change le type de munitions en <color=255,255,100>munitions pour carabine</color>.",
ar2 = "\n" .. "Change le type de munitions en <color=255,255,100>munitions pour fusil d'assaut</color>.",
buckshot = "\n" .. "Change le type de munitions en <color=255,255,100>munitions pour fusil à pompe</color>.",
sniperpenetratedround = "\n" .. "Change le type de munitions en <color=255,255,100>munitions pour fusil de précision</color>.",
smg1_grenade = "\n" .. "Change le type de munitions en <color=255,255,100>grenades à fusil</color>.",
xbowbolt = "\n" .. "Change le type de munitions en <color=255,255,100>carreaux d'arbalète</color>.",
}

//////////////////////// Assault Rifles
//////////////////// Kilo 141
/////////////// Barrels
L["cod2019_kilo141_barrel_short.printname"] = "Singuard Arms 16.6\" SOCOM"
L["cod2019_kilo141_barrel_short.compactname"] = "SOCOM"
L["cod2019_kilo141_barrel_short.description"] = "Canon en alliage titane-cobalt avec garde-main allongé, augmentant la vitesse initiale et la portée. Son poids modéré stabilise les tirs, mais ralentit le maniement."

L["cod2019_kilo141_barrel_long.printname"] = "Singuard Arms 19.8\" Prowler"
L["cod2019_kilo141_barrel_long.compactname"] = "Rôdeur"
L["cod2019_kilo141_barrel_long.description"] = "Canon rayé polygonal en acier inoxydable avec garde-main allongé, augmentant fortement la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

L["cod2019_kilo141_barrel_supp.printname"] = "Singuard Arms Whisper"
L["cod2019_kilo141_barrel_supp.compactname"] = "Murmure"
L["cod2019_kilo141_barrel_supp.description"] = "Le <color=255,255,100>silencieux intégré</color> robuste à noyau monolithique augmente la vitesse initiale tout en conservant une faible signature sonore."

/////////////// Stock
L["cod2019_kilo141_stock_light.printname"] = "FORGE TAC Ultraléger"
L["cod2019_kilo141_stock_light.compactname"] = "Ultraléger"
L["cod2019_kilo141_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.light") or "Crosse conçue pour améliorer l'agilité pendant la visée."

L["cod2019_kilo141_stock_heavy.printname"] = "Singuard Arms Précision Pro"
L["cod2019_kilo141_stock_heavy.compactname"] = "Précision Pro"
L["cod2019_kilo141_stock_heavy.description"] = "Crosse robuste avec appui-joue réglable. Stabilise la visée pour les tirs de précision."

L["cod2019_kilo141_stock_medium.printname"] = "FSS Combat rapproché Crosse"
L["cod2019_kilo141_stock_medium.compactname"] = "CQS"
L["cod2019_kilo141_stock_medium.description"] = ARC9:GetPhrase("mw19stockdesc.medium") or "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement."

/////////////// Magazine
L["cod2019_kilo141_mag_drum.printname"] = string.format(mw19magtext.drum, "100")
L["cod2019_kilo141_mag_drum.compactname"] = string.format(mw19magtext.mags, "100")
L["cod2019_kilo141_mag_drum.description"] = string.format(mw19magtext.descdrum, "100", mw19ammotype["556"])

//////////////////// FAL
/////////////// Barrels
L["cod2019_fal_barrel_light.printname"] = "18.0\" Ultraléger"
L["cod2019_fal_barrel_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_fal_barrel_light.description"] = "Canon personnalisé à large alésage et évidements, réduisant le poids pour faciliter le maniement au détriment de la vitesse initiale."

L["cod2019_fal_barrel_long.printname"] = "XRK Tireur d'élite"
L["cod2019_fal_barrel_long.compactname"] = "Tireur d'élite"
L["cod2019_fal_barrel_long.description"] = "Canon de précision forgé à froid, augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

L["cod2019_fal_barrel_short.printname"] = "OSW Para 13,0 pouces"
L["cod2019_fal_barrel_short.compactname"] = "OSW Para"
L["cod2019_fal_barrel_short.description"] = "Canon compact à profil intermédiaire améliorant la vitesse et l'agilité, avec une légère diminution de la vitesse initiale et de la précision."

/////////////// Stock
L["cod2019_fal_stock_light.printname"] = "D'origine 18\" Aluminium Crosse"
L["cod2019_fal_stock_light.compactname"] = "D'origine"
L["cod2019_fal_stock_light.description"] = "Crosse légère en aluminium améliorant l'agilité pendant la visée."

L["cod2019_fal_stock_medium.printname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.printname") or "FSS Combat rapproché Crosse"
L["cod2019_fal_stock_medium.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.compactname") or "CQS"
L["cod2019_fal_stock_medium.description"] = ARC9:GetPhrase("mw19stockdesc.medium") or "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement."

L["cod2019_fal_stock_heavy.printname"] = "FORGE TAC Traqueur"
L["cod2019_fal_stock_heavy.compactname"] = "Traqueur"
L["cod2019_fal_stock_heavy.description"] = ARC9:GetPhrase("mw19stockdesc.heavy") or "Crosse robuste stabilisant la visée pour les tirs de précision."

/////////////// Magazine
L["cod2019_fal_mag_24.printname"] = string.format(mw19magtext.mag, "24")
L["cod2019_fal_mag_24.compactname"] = string.format(mw19magtext.mags, "24")
L["cod2019_fal_mag_24.description"] = string.format(mw19magtext.desc, "24", mw19ammotype["762"])

L["cod2019_fal_mag_30.printname"] = string.format(mw19magtext.mag, "30")
L["cod2019_fal_mag_30.compactname"] = string.format(mw19magtext.mags, "30")
L["cod2019_fal_mag_30.description"] = string.format(mw19magtext.descl, "30", mw19ammotype["762"])

//////////////////// M4A1
/////////////// Barrels
L["cod2019_m4a1_barrel_short.printname"] = "FSS Commando 11,5 pouces"
L["cod2019_m4a1_barrel_short.compactname"] = "Commando"
L["cod2019_m4a1_barrel_short.description"] = "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté au nettoyage des espaces confinés."

L["cod2019_m4a1_barrel_mid.printname"] = "Crosse M16 Grenadier"
L["cod2019_m4a1_barrel_mid.compactname"] = "Grenadier"
L["cod2019_m4a1_barrel_mid.description"] = "Canon robuste de 20 pouces augmentant fortement la vitesse initiale et la portée. Le garde-main M203 ajoute un poids important pour stabiliser le maniement."

L["cod2019_m4a1_barrel_v3.printname"] = "FSS 14.5\" Tact. Léger"
L["cod2019_m4a1_barrel_v3.compactname"] = "Tact. Léger"
L["cod2019_m4a1_barrel_v3.description"] = "Le manchon léger et le canon à large alésage réduisent le poids pour améliorer le maniement, au détriment de la vitesse initiale."

L["cod2019_m4a1_barrel_sniper.printname"] = "Corvus Personnalisé Tireur d'élite"
L["cod2019_m4a1_barrel_sniper.compactname"] = "Corvus"
L["cod2019_m4a1_barrel_sniper.description"] = "Canon personnalisé de 19 pouces de style M16A4, augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

L["cod2019_m4a1_barrel_sil.printname"] = "FSS 12.4\" Prédateur"
L["cod2019_m4a1_barrel_sil.compactname"] = "Prédateur"
L["cod2019_m4a1_barrel_sil.description"] = "Le <color=255,255,100>silencieux intégré</color> à chicanes légères en aluminium conserve une arme discrète et agile, mais réduit la vitesse initiale."

/////////////// Stock
L["cod2019_m4_stock_m16.printname"] = "M-16 Crosse"
L["cod2019_m4_stock_m16.compactname"] = "M-16"
L["cod2019_m4_stock_m16.description"] = "Crosse fixe robuste offrant une stabilité fiable en visée."

L["cod2019_m4_stock_none.printname"] = "Sans crosse"
L["cod2019_m4_stock_none.compactname"] = "S.O."
L["cod2019_m4_stock_none.description"] = ARC9:GetPhrase("mw19stockdesc.none") or "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Retirer la crosse augmente fortement la vitesse de déplacement."

L["cod2019_m4a1_stock_vlight.printname"] = "Singuard Arms Invader"
L["cod2019_m4a1_stock_vlight.compactname"] = "Envahisseur"
L["cod2019_m4a1_stock_vlight.description"] = ARC9:GetPhrase("mw19stockdesc.vlight") or "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée."

L["cod2019_m4a1_stock_medium.printname"] = "FORGE TACT. CQS"
L["cod2019_m4a1_stock_medium.compactname"] = "CQS"
L["cod2019_m4a1_stock_medium.description"] = ARC9:GetPhrase("mw19stockdesc.medium") or "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement."

/////////////// Magazine
L["cod2019_attach_xmag_50.printname"] = string.format(mw19magtext.mag, "50")
L["cod2019_attach_xmag_50.compactname"] = string.format(mw19magtext.mags, "50")
L["cod2019_attach_xmag_50.description"] = string.format(mw19magtext.desc, "50", mw19ammotype["556"])

L["cod2019_attach_xmag_60.printname"] = string.format(mw19magtext.mag, "60")
L["cod2019_attach_xmag_60.compactname"] = string.format(mw19magtext.mags, "60")
L["cod2019_attach_xmag_60.description"] = string.format(mw19magtext.descl, "60", mw19ammotype["556"])

L["cod2019_m4_mag_9mm.printname"] = "9mm Para 32-Chargeurs de cartouches"
L["cod2019_m4_mag_9mm.compactname"] = "32 cart. 9 mm"
L["cod2019_m4_mag_9mm.description"] = "Kit de conversion pour utiliser des munitions <color=255,255,100>9 mm Parabellum</color>. Augmente fortement la cadence de tir et réduit le recul." .. changeammo.smg1

L["cod2019_m4_mag_sniper.printname"] = ".458 SOCOM 10-Chargeurs de cartouches"
L["cod2019_m4_mag_sniper.compactname"] = "10 cart. SOCOM"
L["cod2019_m4_mag_sniper.description"] = "Kit de conversion pour utiliser les munitions de gros calibre <color=255,255,100>.458 SOCOM</color> et augmenter la puissance d'arrêt. La cadence réduite facilite le contrôle du recul."

//////////////////// FR 5.56
/////////////// Barrels
L["cod2019_famas_barrel_short.printname"] = "FR Commando 15,9 pouces"
L["cod2019_famas_barrel_short.compactname"] = "Commando"
L["cod2019_famas_barrel_short.description"] = "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Améliore le combat à courte portée."

L["cod2019_famas_barrel_long.printname"] = "FR 24.4\" Précision"
L["cod2019_famas_barrel_long.compactname"] = "Précision"
L["cod2019_famas_barrel_long.description"] = "Canon allongé augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise le groupement des tirs, mais réduit la mobilité."

L["cod2019_famas_barrel_light.printname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.printname") or "FORGE TAC Ultraléger"
L["cod2019_famas_barrel_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_famas_barrel_light.description"] = "Canon cannelé à alésage élargi, réduisant le poids pour améliorer le maniement au détriment de la vitesse initiale."

/////////////// Stock
L["cod2019_famas_stock_heavy.printname"] = "FORGE TACT. Lest"
L["cod2019_famas_stock_heavy.compactname"] = "Lest"
L["cod2019_famas_stock_heavy.description"] = "Des masses supplémentaires stabilisent l'arme pendant la visée."

L["cod2019_famas_stock_light.printname"] = "FR Ultraléger Creuse"
L["cod2019_famas_stock_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_famas_stock_light.description"] = "Crosse personnalisée évidée avec plaque de couche légère, préservant l'agilité pendant la visée."

L["cod2019_famas_stock_tactical.printname"] = "FSS Tac-Revêtement"
L["cod2019_famas_stock_tactical.compactname"] = "Tac-Revêtement"
L["cod2019_famas_stock_tactical.description"] = "Appui-joue tactique profilé pour le combat rapproché. Accélère l'acquisition des cibles."

//////////////////// Oden
/////////////// Barrels
L["cod2019_oden_barrel_long2.printname"] = "Oden D'origine 810mm"
L["cod2019_oden_barrel_long2.compactname"] = "810mm"
L["cod2019_oden_barrel_long2.description"] = "Le canon le plus long disponible augmente fortement la vitesse initiale et rend l'arme plus lourde et plus stable, au détriment de la mobilité."

L["cod2019_oden_barrel_long.printname"] = "Oden D'origine 730mm"
L["cod2019_oden_barrel_long.compactname"] = "730mm"
L["cod2019_oden_barrel_long.description"] = "Canon allongé augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit légèrement la mobilité."

L["cod2019_oden_barrel_short.printname"] = "Oden D'origine 420mm"
L["cod2019_oden_barrel_short.compactname"] = "420mm"
L["cod2019_oden_barrel_short.description"] = "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Lorsque la mobilité compte davantage que la précision."

/////////////// Muzzle
L["cod2019_oden_muzzle_big.printname"] = "Colossus Silencieux"
L["cod2019_oden_muzzle_big.compactname"] = "Colosse"
L["cod2019_oden_muzzle_big.description"] = "Ce silencieux allongé alourdit considérablement le canon, mais augmente fortement la vitesse initiale et réduit le recul pour améliorer la précision à longue portée."

/////////////// Stock
L["cod2019_oden_stock_heavy.printname"] = "FORGE TACT. Lest"
L["cod2019_oden_stock_heavy.compactname"] = "Lest"
L["cod2019_oden_stock_heavy.description"] = "Des masses supplémentaires stabilisent l'arme pendant la visée."

L["cod2019_oden_stock_light.printname"] = "Oden Ultraléger Creuse"
L["cod2019_oden_stock_light.compactname"] = "Ultraléger"
L["cod2019_oden_stock_light.description"] = "Crosse personnalisée évidée avec plaque de couche légère, préservant l'agilité pendant la visée."

L["cod2019_oden_stock_medium.printname"] = "FTAC XL Élite Appui-joue"
L["cod2019_oden_stock_medium.compactname"] = "XL Élite"
L["cod2019_oden_stock_medium.description"] = ARC9:GetPhrase("cod2019_famas_stock_tactical.description") or "Appui-joue tactique profilé pour le combat rapproché. Accélère l'acquisition des cibles."

/////////////// Magazine
L["cod2019_oden_mag_25.printname"] = string.format(mw19magtext.mag, "25")
L["cod2019_oden_mag_25.compactname"] = string.format(mw19magtext.mags, "25")
L["cod2019_oden_mag_25.description"] = string.format(mw19magtext.desc, "25", mw19ammotype["127x55"])

L["cod2019_oden_mag_30.printname"] = string.format(mw19magtext.mag, "30")
L["cod2019_oden_mag_30.compactname"] = string.format(mw19magtext.mags, "30")
L["cod2019_oden_mag_30.description"] = string.format(mw19magtext.descl, "30", mw19ammotype["127x55"])

//////////////////// M13
/////////////// Barrels
L["cod2019_m13_barrel_short.printname"] = "Tempus Mini"
L["cod2019_m13_barrel_short.compactname"] = "Mini"
L["cod2019_m13_barrel_short.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_short.description") or "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté au nettoyage des espaces confinés."

L["cod2019_m13_barrel_supp.printname"] = "Tempus Cyclone"
L["cod2019_m13_barrel_supp.compactname"] = "Cyclone"
L["cod2019_m13_barrel_supp.description"] = "Le <color=255,255,100>silencieux intégré</color> à noyau monolithique robuste augmente la vitesse initiale tout en conservant une faible signature sonore."

L["cod2019_m13_barrel_long.printname"] = "Tempus Tireur d'élite"
L["cod2019_m13_barrel_long.compactname"] = "Tireur d'élite"
L["cod2019_m13_barrel_long.description"] = "Ce canon de 16 pouces en acier chrome-molybdène, avec garde-main allongé, augmente la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs et en fait le canon le plus précis disponible."

/////////////// Stock
L["cod2019_m13_stock_light.printname"] = "M13 Squelettique Crosse"
L["cod2019_m13_stock_light.compactname"] = "Squelettique"
L["cod2019_m13_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.vlight") or "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée."

/////////////// Magazine
L["cod2019_m13_mag_blackout.printname"] = ".300 Blackout 30-Chargeurs de cartouches"
L["cod2019_m13_mag_blackout.compactname"] = "30 cart. .300"
L["cod2019_m13_mag_blackout.description"] = "Kit de conversion pour utiliser des munitions <color=255,255,100>.300 Blackout</color>. Ces projectiles subsoniques de calibre supérieur et à vitesse initiale réduite conservent davantage d'énergie à longue distance."

//////////////////// FN Scar 17
/////////////// Barrels
L["cod2019_scar_barrel_mid.printname"] = "FORGE TACT. 17.2\" LB"
L["cod2019_scar_barrel_mid.compactname"] = "17,2 pouces LB"
L["cod2019_scar_barrel_mid.description"] = "Canon de 17,2 pouces avec garde-main allongé, augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs avec une légère perte de mobilité."

L["cod2019_scar_barrel_long.printname"] = "FORGE TACT. 20.0\" LB"
L["cod2019_scar_barrel_long.compactname"] = "20,0 pouces LB"
L["cod2019_scar_barrel_long.description"] = "Canon rayé polygonal de 20 pouces avec garde-main allongé, maximisant la vitesse initiale et la portée. Cette précision élevée réduit l'agilité."

L["cod2019_scar_barrel_short.printname"] = "FORGE TACT. CQC Pro"
L["cod2019_scar_barrel_short.compactname"] = "CQC Pro"
L["cod2019_scar_barrel_short.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_short.description") or "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté au nettoyage des espaces confinés."

/////////////// Stock
L["cod2019_scar_stock_heavy.printname"] = "FTAC Chasseur"
L["cod2019_scar_stock_heavy.compactname"] = "Chasseur"
L["cod2019_scar_stock_heavy.description"] = ARC9:GetPhrase("mw19stockdesc.heavy") or "Crosse robuste stabilisant la visée pour les tirs de précision."

L["cod2019_scar_stock_light.printname"] = "FTAC Rétractable"
L["cod2019_scar_stock_light.compactname"] = "Rétractable"
L["cod2019_scar_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.none") or "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Retirer la crosse augmente fortement la vitesse de déplacement."

L["cod2019_scar_stock_dmr.printname"] = "XRK Obélisque Pro"
L["cod2019_scar_stock_dmr.compactname"] = "Obélisque Pro"
L["cod2019_scar_stock_dmr.description"] = ARC9:GetPhrase("mw19stockdesc.vheavy") or "La crosse la plus stable disponible offre un contrôle exceptionnel en visée, au détriment de la mobilité."

/////////////// Magazine
L["cod2019_scar_mag_ext.printname"] = string.format(mw19magtext.mag, "25")
L["cod2019_scar_mag_ext.compactname"] = string.format(mw19magtext.mags, "25")
L["cod2019_scar_mag_ext.description"] = string.format(mw19magtext.desc, "25", mw19ammotype["762"])

L["cod2019_scar_mag_30.printname"] = string.format(mw19magtext.mag, "30")
L["cod2019_scar_mag_30.compactname"] = string.format(mw19magtext.mags, "30")
L["cod2019_scar_mag_30.description"] = string.format(mw19magtext.descl, "30", mw19ammotype["762"])

//////////////////// AK-47
/////////////// Barrels
L["cod2019_akilo47_barrel_custom.printname"] = "Spetsnaz Élite"
L["cod2019_akilo47_barrel_custom.compactname"] = "Spetsnaz"
L["cod2019_akilo47_barrel_custom.description"] = "Canon lourd utilisé par les forces spéciales, augmentant la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_akilo47_barrel_lmg.printname"] = "23.0\" RPK Canon"
L["cod2019_akilo47_barrel_lmg.compactname"] = "RPK"
L["cod2019_akilo47_barrel_lmg.description"] = "Canon robuste de 23 pouces augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

L["cod2019_akilo47_barrel_smg.printname"] = "8.1\" Compact Canon"
L["cod2019_akilo47_barrel_smg.compactname"] = "Compact"
L["cod2019_akilo47_barrel_smg.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_short.description") or "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté au nettoyage des espaces confinés."

L["cod2019_akilo47_barrel_lmg_grip.printname"] = "23.0\" Roumain"
L["cod2019_akilo47_barrel_lmg_grip.compactname"] = "Roumain"
L["cod2019_akilo47_barrel_lmg_grip.description"] = "Ce canon de 23 pouces avec poignée intégrée en bois massif est le plus stable et le plus précis disponible. Son poids important ralentit les déplacements et le maniement."

/////////////// Muzzle
L["cod2019_akilo47_bayonet.printname"] = "Baïonnette"
L["cod2019_akilo47_bayonet.compactname"] = "Baïonnette"
L["cod2019_akilo47_bayonet.description"] = "Attaque létale au corps à corps"

/////////////// Stock
L["cod2019_ak47_stock_heavy.printname"] = "Field LMG Crosse"
L["cod2019_ak47_stock_heavy.compactname"] = "Mitrailleuse de campagne"
L["cod2019_ak47_stock_heavy.description"] = ARC9:GetPhrase("mw19stockdesc.heavy") or "Crosse robuste stabilisant la visée pour les tirs de précision."

L["cod2019_akilo47_stockskel.printname"] = "Squelettique Crosse"
L["cod2019_akilo47_stockskel.compactname"] = ARC9:GetPhrase("cod2019_m13_stock_light.compactname") or "Squelettique"
L["cod2019_akilo47_stockskel.description"] = ARC9:GetPhrase("mw19stockdesc.vlight") or "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée."

L["cod2019_ak47_stock_none.printname"] = ARC9:GetPhrase("cod2019_stock_none.printname") or "Sans crosse"
L["cod2019_ak47_stock_none.compactname"] = ARC9:GetPhrase("cod2019_stock_none.compactname") or "S.O."
L["cod2019_ak47_stock_none.description"] = ARC9:GetPhrase("mw19stockdesc.none") or "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Retirer la crosse augmente fortement la vitesse de déplacement."

/////////////// Magazine
L["cod2019_ak47_mag_40.printname"] = string.format(mw19magtext.mag, "40")
L["cod2019_ak47_mag_40.compactname"] = string.format(mw19magtext.mags, "40")
L["cod2019_ak47_mag_40.description"] = string.format(mw19magtext.desc, "40", mw19ammotype["762soviet"])

L["cod2019_akilo47_mag_smg.printname"] = "5.45x39mm 30-Chargeurs de cartouches"
L["cod2019_akilo47_mag_smg.compactname"] = "30 cart. 5,45"
L["cod2019_akilo47_mag_smg.description"] = "Kit de conversion pour utiliser les munitions de plus petit calibre <color=255,255,100>5.45x39mm</color>. Portée réduite, cadence accrue et recul plus faible pour dominer les affrontements rapprochés."

L["cod2019_akilo47_mag_drum.printname"] = string.format(mw19magtext.drummag, "75")
L["cod2019_akilo47_mag_drum.compactname"] = string.format(mw19magtext.mags, "75")
L["cod2019_akilo47_mag_drum.description"] = string.format(mw19magtext.descdrum, "75", mw19ammotype["762soviet"])

//////////////////// RAM-7
/////////////// Barrels
L["cod2019_ram7_barrel_short.printname"] = "FTAC Compact 13,5 pouces"
L["cod2019_ram7_barrel_short.compactname"] = "Compact"
L["cod2019_ram7_barrel_short.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_short.description") or "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté au nettoyage des espaces confinés."

L["cod2019_ram7_barrel_mid.printname"] = "FORGE TACT. Éclipse"
L["cod2019_ram7_barrel_mid.compactname"] = "Éclipse"
L["cod2019_ram7_barrel_mid.description"] = "Le garde-main allongé léger abrite un canon rayé polygonal de 16 pouces, augmentant la portée et la vitesse initiale."

L["cod2019_ram7_barrel_long.printname"] = "FSS Ranger"
L["cod2019_ram7_barrel_long.compactname"] = "Ranger"
L["cod2019_ram7_barrel_long.description"] = "Canon de 460 mm entièrement caréné, offrant la portée et la précision maximales de cette arme. Son poids supplémentaire réduit la mobilité."

/////////////// Stock
L["cod2019_ram7_stock_heavy.printname"] = "FTAC Équilibre"
L["cod2019_ram7_stock_heavy.compactname"] = "Équilibre"
L["cod2019_ram7_stock_heavy.description"] = "Crosse lestée avec plaque de couche rembourrée, stabilisant la visée pour les tirs de précision."

L["cod2019_ram7_stock_light.printname"] = "XRK Ultraléger Creuse"
L["cod2019_ram7_stock_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_ram7_stock_light.description"] = "Crosse synthétique à âme en aluminium conçue pour améliorer l'agilité en visée."

L["cod2019_ram7_stock_tactical.printname"] = "XRK Combat rapproché Crosse"
L["cod2019_ram7_stock_tactical.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.compactname") or "CQS"
L["cod2019_ram7_stock_tactical.description"] = ARC9:GetPhrase("mw19stockdesc.medium") or "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement."

//////////////////// Grau 5.56
/////////////// Barrels
L["cod2019_grau556_barrel_short.printname"] = "ZLR Vagabond A-08"
L["cod2019_grau556_barrel_short.compactname"] = "Vagabond"
L["cod2019_grau556_barrel_short.description"] = "Canon très court de 5,3 pouces avec poignée avant intégrée, offrant une excellente agilité et maniabilité sans sacrifier le contrôle du recul."

L["cod2019_grau556_barrel_barxlong.printname"] = "Tempus 26.4\" Archange"
L["cod2019_grau556_barrel_barxlong.compactname"] = "Archange"
L["cod2019_grau556_barrel_barxlong.description"] = "Le canon FSS de 26,4 pouces partiellement caréné offre une portée et une précision maximales. Ce canon lourd est idéal pour les tirs de précision à longue distance."

L["cod2019_grau556_barrel_heavy.printname"] = "ZRK CZEN Mk2"
L["cod2019_grau556_barrel_heavy.compactname"] = "CZEN"
L["cod2019_grau556_barrel_heavy.description"] = "Le manchon en alliage d'aluminium et le canon rayé polygonal en acier chrome-molybdène équilibrent parfaitement la portée et la mobilité."

L["cod2019_grau556_barrel_long.printname"] = "FSS Nexus 20,8 pouces"
L["cod2019_grau556_barrel_long.compactname"] = "Nexus"
L["cod2019_grau556_barrel_long.description"] = "Canon de 20,8 pouces en acier inoxydable augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

L["cod2019_grau556_barrel_light.printname"] = "FSS 11.8\" Bourrasque"
L["cod2019_grau556_barrel_light.compactname"] = "Bourrasque"
L["cod2019_grau556_barrel_light.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_v3.description") or "Le manchon léger et le canon à large alésage réduisent le poids pour améliorer le maniement, au détriment de la vitesse initiale."

/////////////// Stock
L["cod2019_grau556_stock_heavy.printname"] = "FSS Matraque"
L["cod2019_grau556_stock_heavy.compactname"] = "Matraque"
L["cod2019_grau556_stock_heavy.description"] = ARC9:GetPhrase("cod2019_m4_stock_m16.description") or "Crosse fixe robuste offrant une stabilité fiable en visée."

L["cod2019_grau556_stock_light.printname"] = "XRK Frappe légère III"
L["cod2019_grau556_stock_light.compactname"] = "Frappe légère III"
L["cod2019_grau556_stock_light.description"] = "Crosse synthétique à âme en aluminium conçue pour améliorer l'agilité en visée."

L["cod2019_grau556_stock_none.printname"] = ARC9:GetPhrase("cod2019_stock_none.printname") or "Sans crosse"
L["cod2019_grau556_stock_none.compactname"] = ARC9:GetPhrase("cod2019_stock_none.compactname") or "S.O."
L["cod2019_grau556_stock_none.description"] = ARC9:GetPhrase("mw19stockdesc.none") or "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Retirer la crosse augmente fortement la vitesse de déplacement."

/////////////// Magazine
L["cod2019_grau556_mag_m13.printname"] = ARC9:GetPhrase("cod2019_m13_mag_blackout.printname") or ".300 Blackout 30-Chargeurs de cartouches"
L["cod2019_grau556_mag_m13.compactname"] = ARC9:GetPhrase("cod2019_m13_mag_blackout.compactname") or "30 cart. .300"
L["cod2019_grau556_mag_m13.description"] = ARC9:GetPhrase("cod2019_m13_mag_blackout.description") or "Kit de conversion pour utiliser des munitions <color=255,255,100>.300 Blackout</color>. Ces projectiles subsoniques de calibre supérieur et à vitesse initiale réduite conservent davantage d'énergie à longue distance."

/////////////// Pistol Grips
L["cod2019_grau556_pistgrip_light.printname"] = "XRK Vide II"
L["cod2019_grau556_pistgrip_light.compactname"] = "Vide"
L["cod2019_grau556_pistgrip_light.description"] = "Poignée squelettique offrant une maniabilité maximale lors des manœuvres rapides."

L["cod2019_grau556_pistgrip_custom.printname"] = "Cronen Précision Élite"
L["cod2019_grau556_pistgrip_custom.compactname"] = ARC9:GetPhrase("cod2019_optic_minireddot2.compactname") or "Cronen"
L["cod2019_grau556_pistgrip_custom.description"] = "Le polymère texturé et l'appui-paume réglable rendent l'arme particulièrement stable pendant la visée."

L["cod2019_grau556_pistgrip_heavy.printname"] = "FTAC R-89 Caoutchouc"
L["cod2019_grau556_pistgrip_heavy.compactname"] = ARC9:GetPhrase("cod2019_griptape_03.compactname") or "Caoutchoutée"
L["cod2019_grau556_pistgrip_heavy.description"] = "La poignée antidérapante caoutchoutée maintient l'arme fermement en main. Moins stable en visée, mais facilite le contrôle du recul."

//////////////////// CR-56 AMAX
/////////////// Barrels
L["cod2019_cr56_barrel_short.printname"] = "FSS 8.3\" Intrus"
L["cod2019_cr56_barrel_short.compactname"] = "Intrus"
L["cod2019_cr56_barrel_short.description"] = "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Excelle dans le combat rapproché et le nettoyage de pièces."

L["cod2019_cr56_barrel_long.printname"] = "XRK Zodiaque S440"
L["cod2019_cr56_barrel_long.compactname"] = "Zodiaque"
L["cod2019_cr56_barrel_long.description"] = "Ce canon de précision XRK offre une portée maximale. Vitesse initiale et stabilité supérieures, au détriment de l'agilité."

L["cod2019_cr56_barrel_light.printname"] = ARC9:GetPhrase("cod2019_grau_barrel_05.printname") or "FSS 11.8\" Bourrasque"
L["cod2019_cr56_barrel_light.compactname"] = ARC9:GetPhrase("cod2019_grau_barrel_05.compactname") or "Bourrasque"
L["cod2019_cr56_barrel_light.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_v3.description") or "Le manchon léger et le canon à large alésage réduisent le poids pour améliorer le maniement, au détriment de la vitesse initiale."

/////////////// Stock
L["cod2019_cr56_stock_light.printname"] = "FTAC Spartiate"
L["cod2019_cr56_stock_light.compactname"] = "Spartiate"
L["cod2019_cr56_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.light") or "Crosse conçue pour améliorer l'agilité pendant la visée."

L["cod2019_cr56_stock_sniper.printname"] = "XRK Gardien"
L["cod2019_cr56_stock_sniper.compactname"] = "Gardien"
L["cod2019_cr56_stock_sniper.description"] = ARC9:GetPhrase("mw19stockdesc.vheavy") or "La crosse la plus stable disponible offre un contrôle exceptionnel en visée, au détriment de la mobilité."

L["cod2019_cr56_stock_vlight.printname"] = "CR-56 EXO"
L["cod2019_cr56_stock_vlight.compactname"] = "EXO"
L["cod2019_cr56_stock_vlight.description"] = ARC9:GetPhrase("mw19stockdesc.vlight") or "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée."

L["cod2019_cr56_stock_none.printname"] = ARC9:GetPhrase("cod2019_stock_none.printname") or "Sans crosse"
L["cod2019_cr56_stock_none.compactname"] = ARC9:GetPhrase("cod2019_stock_none.compactname") or "S.O."
L["cod2019_cr56_stock_none.description"] = ARC9:GetPhrase("mw19stockdesc.none") or "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Retirer la crosse augmente fortement la vitesse de déplacement."

/////////////// Magazine
L["cod2019_cr56_mag_xmag.printname"] = string.format(mw19magtext.mag, "45")
L["cod2019_cr56_mag_xmag.compactname"] = string.format(mw19magtext.mags, "45")
L["cod2019_cr56_mag_xmag.description"] = string.format(mw19magtext.desc, "45", mw19ammotype["762soviet"])

L["cod2019_cr56_mag_m67.printname"] = "M67 10-R Chargeurs"
L["cod2019_cr56_mag_m67.compactname"] = "M67 10 cart."
L["cod2019_cr56_mag_m67.description"] = "<color=255,100,100>10 cartouches</color> de <color=255,255,100>7.62 M67</color>, conçues pour augmenter la vitesse initiale, la précision et les dégâts. L'arme passe par défaut en <color=100,255,100>semi-automatique</color>."

/////////////// Pistol Grips
L["cod2019_cr56_griptape_01.printname"] = "XRK CR-56 Granulée Revêtement"
L["cod2019_cr56_griptape_01.compactname"] = ARC9:GetPhrase("cod2019_griptape_01.compactname") or "Granulée"
L["cod2019_cr56_griptape_01.description"] = ARC9:GetPhrase("cod2019_griptape_01.description") or "Revêtement lisse et granulé pour une prise détendue et maîtrisée. Stabilise l'arme et la visée."

L["cod2019_cr56_griptape_02.printname"] = "XRK CR-56 Caoutchoutée Revêtement"
L["cod2019_cr56_griptape_02.compactname"] = ARC9:GetPhrase("cod2019_griptape_02.compactname") or "Caoutchoutée"
L["cod2019_cr56_griptape_02.description"] = ARC9:GetPhrase("cod2019_griptape_02.description") or "La poignée caoutchoutée maintient fermement l'arme en main. Moins stable en visée, mais facilite le contrôle du recul."

L["cod2019_cr56_griptape_03.printname"] = "XRK CR-56 Texturée Revêtement"
L["cod2019_cr56_griptape_03.compactname"] = ARC9:GetPhrase("cod2019_griptape_03.compactname") or "Texturée"
L["cod2019_cr56_griptape_03.description"] = ARC9:GetPhrase("cod2019_griptape_03.description") or "Revêtement de poignée de pistolet texturé facilitant le contrôle lors des manœuvres rapides. Moins stable, mais très agile."

//////////////////// AN-94
/////////////// Optics
L["cod2019_an94_optic_thermal.printname"] = "POS-M3 Thermique Lunette"
L["cod2019_an94_optic_thermal.compactname"] = "POS-M3"
L["cod2019_an94_optic_thermal.description"] = ARC9:GetPhrase("cod2019_optic_thermal_west_01.description") or "Vision nocturne avancée de génération 3 à grossissement <color=100,255,100>3.25x</color>, avec superposition thermique pour mieux observer l'environnement. <color=255,100,100>Incompatible avec les lunettes de vision nocturne.</color>"

/////////////// Barrels
L["cod2019_an94_barrel_short.printname"] = "AN-94 D'origine 330mm"
L["cod2019_an94_barrel_short.compactname"] = "D'origine"
L["cod2019_an94_barrel_short.description"] = "Canon d'origine de 330 mm doté d'un ressort plus tendu pour compenser la course réduite du système d'amortissement du recul. Conçu pour les affrontements rapprochés."

L["cod2019_an94_barrel_long.printname"] = "AN-94 D'origine X-438mm"
L["cod2019_an94_barrel_long.compactname"] = "X-438mm"
L["cod2019_an94_barrel_long.description"] = "Ce canon expérimental allongé de 438 mm repousse les limites de l'arme grâce à des ressorts à raideur progressive et un alésage durci en acier chrome-molybdène."

L["cod2019_an94_barrel_heavy.printname"] = "VLK AN-94 Sila"
L["cod2019_an94_barrel_heavy.compactname"] = "Sila"
L["cod2019_an94_barrel_heavy.description"] = "Canon rayé polygonal robuste de remplacement, augmentant la portée et la vitesse des projectiles. Le garde-main renforcé empêche le poids supplémentaire d'endommager le logement des ressorts."

/////////////// Muzzle
L["cod2019_an94_muzzle_sonic.printname"] = "AN-94 Frein sonique"
L["cod2019_an94_muzzle_sonic.compactname"] = "Sonique"
L["cod2019_an94_muzzle_sonic.description"] = "Frein de bouche de pointe réduisant le recul de la rafale accélérée sans augmenter la signature sonore de l'arme."

/////////////// Stock
L["cod2019_an94_stock_heavy.printname"] = "AN-94 D'origine Lourd"
L["cod2019_an94_stock_heavy.compactname"] = "D'origine"
L["cod2019_an94_stock_heavy.description"] = "Crosse robuste avec appui-joue tactique. Stabilise la visée pour les tirs de précision."

L["cod2019_an94_stock_none.printname"] = "Folded Crosse"
L["cod2019_an94_stock_none.compactname"] = "Repliée"
L["cod2019_an94_stock_none.description"] = "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Replier la crosse augmente fortement la vitesse de déplacement."

L["cod2019_an94_stockskel.printname"] = "VLK PX-9 Pero"
L["cod2019_an94_stockskel.compactname"] = "Pero"
L["cod2019_an94_stockskel.description"] = ARC9:GetPhrase("mw19stockdesc.vlight") or "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée."

/////////////// Magazine
L["cod2019_an94_mag_45.printname"] = string.format(mw19magtext.mag, "45")
L["cod2019_an94_mag_45.compactname"] = string.format(mw19magtext.mags, "45")
L["cod2019_an94_mag_45.description"] = string.format(mw19magtext.desc, "45", mw19ammotype["545"])

L["cod2019_an94_mag_60.printname"] = "60 Cartouches Casket Chargeurs"
L["cod2019_an94_mag_60.compactname"] = string.format(mw19magtext.mags, "60")
L["cod2019_an94_mag_60.description"] = string.format(mw19magtext.descl, "60", mw19ammotype["545"])

//////////////////// AS VAL
/////////////// Optics
L["cod2019_optic_scope_svd.printname"] = "Dragunov Lunette"
L["cod2019_optic_scope_svd.compactname"] = "Dragunov"
L["cod2019_optic_scope_svd.description"] = "Lunette puissante à grossissement <color=100,255,100>5.5x</color> pour les affrontements à longue portée. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

/////////////// Barrels
L["cod2019_asval_barrel_short.printname"] = "Stovl SOF"
L["cod2019_asval_barrel_short.compactname"] = "Stovl"
L["cod2019_asval_barrel_short.description"] = "Conçu pour les raids et la reconnaissance des forces spéciales, ce noyau monobloc spécifique offre une bonne réduction du bruit dans un canon plus court."

L["cod2019_asval_barrel_light.printname"] = "VLK Sova 105 mm"
L["cod2019_asval_barrel_light.compactname"] = "Sova"
L["cod2019_asval_barrel_light.description"] = "Les chicanes en titane et le manchon en aluminium, légers et discrets, améliorent la maniabilité de l'arme."

L["cod2019_asval_barrel_heavy.printname"] = "VLK Osa 200 mm"
L["cod2019_asval_barrel_heavy.compactname"] = "Osa"
L["cod2019_asval_barrel_heavy.description"] = "Canon de remplacement à silencieux monolithique intégré et manchon alvéolé en aluminium, augmentant fortement la vitesse initiale et la portée."

/////////////// Stock
L["cod2019_asval_stock_heavy.printname"] = "VLK Vintazh"
L["cod2019_asval_stock_heavy.compactname"] = "Vintazh"
L["cod2019_asval_stock_heavy.description"] = "Crosse classique en bois réputée pour sa stabilité."

L["cod2019_asval_stock_medium.printname"] = "FSS Intl. Gén. 4 GRU"
L["cod2019_asval_stock_medium.compactname"] = "Gén. 4 GRU"
L["cod2019_asval_stock_medium.description"] = "Commandée à FSS International, cette crosse est conçue pour accélérer l'acquisition des cibles par les unités d'élite."

L["cod2019_asval_stock_vlight.printname"] = "Stovl 6P30 Squelette"
L["cod2019_asval_stock_vlight.compactname"] = "Squelette"
L["cod2019_asval_stock_vlight.description"] = ARC9:GetPhrase("mw19stockdesc.vlight") or "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée."

L["cod2019_asval_stock_sniper.printname"] = "VLK Strelok"
L["cod2019_asval_stock_sniper.compactname"] = "Strelok"
L["cod2019_asval_stock_sniper.description"] = "Crosse de précision offrant une excellente précision et un fort amortissement du recul, au détriment de l'agilité."

/////////////// Magazine
L["cod2019_asval_mag_30.printname"] = string.format(mw19magtext.mag, "30")
L["cod2019_asval_mag_30.compactname"] = string.format(mw19magtext.mags, "30")
L["cod2019_asval_mag_30.description"] = string.format(mw19magtext.desc, "30", mw19ammotype["939"])

L["cod2019_asval_mag_10.printname"] = "SPP 10-R Chargeurs"
L["cod2019_asval_mag_10.compactname"] = "SPP 10 cart."
L["cod2019_asval_mag_10.description"] = "<color=255,100,100>10 cartouches</color> perforantes de <color=255,255,100>9x39mm SPP</color>, conçues pour améliorer la pénétration, la précision et les dégâts. L'arme passe par défaut en <color=100,255,100>semi-automatique</color>."

//////////////////////// Submachine Guns
//////////////////// AUG
/////////////// Optics
L["cod2019_aug_optic.printname"] = "Intégrée 2.8x Optique"
L["cod2019_aug_optic.compactname"] = "Intégrée"
L["cod2019_aug_optic.description"] = "Lunette intégrée à grossissement <color=100,255,100>2.8x</color> pour une excellente acquisition des cibles."

/////////////// Barrels
L["cod2019_aug_barrel_ar_long.printname"] = "407mm Allongé Canon"
L["cod2019_aug_barrel_ar_long.compactname"] = "Allongé"
L["cod2019_aug_barrel_ar_long.description"] = "Rallonge de canon en acier inoxydable augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais ralentit le maniement."

L["cod2019_aug_barrel_ar_light.printname"] = "407mm Léger"
L["cod2019_aug_barrel_ar_light.compactname"] = "Léger"
L["cod2019_aug_barrel_ar_light.description"] = "Rallonge de canon évidée en alliage d'aluminium, augmentant la portée et la vitesse initiale avec très peu de poids supplémentaire."

L["cod2019_aug_barrel_lmg.printname"] = "622mm Long Canon"
L["cod2019_aug_barrel_lmg.compactname"] = "Long"
L["cod2019_aug_barrel_lmg.description"] = "La rallonge maximale du canon pousse la portée de l'arme à l'extrême. Poids élevé et maniement stable."

/////////////// Stock
L["cod2019_aug_stock_light.printname"] = "FTAC Ultraléger Creuse"
L["cod2019_aug_stock_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_aug_stock_light.description"] = ARC9:GetPhrase("cod2019_famas_stock_heavy.description") or "Crosse personnalisée évidée avec plaque de couche légère, préservant l'agilité pendant la visée."

L["cod2019_aug_stock_tactical.printname"] = "FORGE TAC CQB Appui-joue"
L["cod2019_aug_stock_tactical.compactname"] = "CQB Appui-joue"
L["cod2019_aug_stock_tactical.description"] = ARC9:GetPhrase("cod2019_famas_stock_tactical.description") or "Appui-joue tactique profilé pour le combat rapproché. Accélère l'acquisition des cibles."

L["cod2019_aug_stock_heavy.printname"] = "FSS Lourd Crosse Pro"
L["cod2019_aug_stock_heavy.compactname"] = "Lourd Pro"
L["cod2019_aug_stock_heavy.description"] = "Accessoire de crosse lourd stabilisant l'arme pendant la visée."

/////////////// Magazine
L["cod2019_aug_mag_32.printname"] = string.format(mw19magtext.mag, "32")
L["cod2019_aug_mag_32.compactname"] = string.format(mw19magtext.mags, "32")
L["cod2019_aug_mag_32.description"] = string.format(mw19magtext.desc, "32", mw19ammotype["919"])

L["cod2019_aug_mag_ar_30.printname"] = "5.56 NATO 30-Chargeurs de cartouches"
L["cod2019_aug_mag_ar_30.compactname"] = "30 cart. 5,56"
L["cod2019_aug_mag_ar_30.description"] = "Kit de conversion pour chargeurs de 30 cartouches <color=255,255,100>5.56 NATO</color>, augmentant la puissance d'arrêt. La cadence légèrement réduite facilite le contrôle du recul." .. changeammo.ar2

L["cod2019_aug_mag_ar_drum.printname"] = "5.56 NATO 60-Chargeurs de cartouches"
L["cod2019_aug_mag_ar_drum.compactname"] = "60 cart. 5,56"
L["cod2019_aug_mag_ar_drum.description"] = "Kit de conversion <color=255,255,100>5.56 NATO</color> avec tambours de <color=100,255,100>60 cartouches</color>. Mobilité réduite, capacité maximale." .. changeammo.ar2

//////////////////// P90
/////////////// Optics
L["cod2019_p90_optic.printname"] = "FSS Ring Viseur"
L["cod2019_p90_optic.compactname"] = "Anneau"
L["cod2019_p90_optic.description"] = "Viseur reflex intégré personnalisé améliorant la précision."

/////////////// Barrels
L["cod2019_p90_barrel_custom.printname"] = "FORGE TACT. Châtiment"
L["cod2019_p90_barrel_custom.compactname"] = "Châtiment"
L["cod2019_p90_barrel_custom.description"] = "Le garde-main allongé abrite un canon rayé polygonal de 16 pouces. Augmente fortement la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

L["cod2019_p90_barrel_long.printname"] = "FSS Pro 10,6 pouces"
L["cod2019_p90_barrel_long.compactname"] = "10,6 pouces Pro"
L["cod2019_p90_barrel_long.description"] = "Canon de 10,6 pouces en acier inoxydable à rayures polygonales, augmentant la vitesse initiale et la portée avec peu de poids supplémentaire."

/////////////// Stock
L["cod2019_p90_stock_tactical.printname"] = "FORGE TAC CQB Appui-joue"
L["cod2019_p90_stock_tactical.compactname"] = "CQB Appui-joue"
L["cod2019_p90_stock_tactical.description"] = ARC9:GetPhrase("cod2019_famas_stock_tactical.description") or "Appui-joue tactique profilé pour le combat rapproché. Accélère l'acquisition des cibles."

L["cod2019_p90_stock_sling.printname"] = "Sangle rapide"
L["cod2019_p90_stock_sling.compactname"] = "Sangle rapide"
L["cod2019_p90_stock_sling.description"] = "La sangle à clipser améliore le maniement rapide de l'arme."

L["cod2019_p90_stock_heavy.printname"] = "FSS Lourd Crosse Pro"
L["cod2019_p90_stock_heavy.compactname"] = "Lourd Pro"
L["cod2019_p90_stock_heavy.description"] = "Accessoire de crosse lourd stabilisant l'arme pendant la visée."

/////////////// Underbarrel
L["cod2019_griptape_front_01.printname"] = ARC9:GetPhrase("cod2019_griptape_01.printname") or "Granulée Bande de poignée"
L["cod2019_griptape_front_01.compactname"] = ARC9:GetPhrase("cod2019_griptape_01.compactname") or "Granulée"
L["cod2019_griptape_front_01.description"] = ARC9:GetPhrase("cod2019_griptape_01.description") or "Revêtement lisse et granulé pour une prise détendue et maîtrisée. Stabilise l'arme et la visée."

L["cod2019_griptape_front_02.printname"] = ARC9:GetPhrase("cod2019_griptape_02.printname") or "Caoutchoutée Bande de poignée"
L["cod2019_griptape_front_02.compactname"] = ARC9:GetPhrase("cod2019_griptape_02.compactname") or "Caoutchoutée"
L["cod2019_griptape_front_02.description"] = ARC9:GetPhrase("cod2019_griptape_02.description") or "La poignée caoutchoutée maintient fermement l'arme en main. Moins stable en visée, mais facilite le contrôle du recul."

L["cod2019_griptape_front_03.printname"] = ARC9:GetPhrase("cod2019_griptape_03.printname") or "Texturée Bande de poignée"
L["cod2019_griptape_front_03.compactname"] = ARC9:GetPhrase("cod2019_griptape_03.compactname") or "Texturée"
L["cod2019_griptape_front_03.description"] = ARC9:GetPhrase("cod2019_griptape_03.description") or "Revêtement de poignée de pistolet texturé facilitant le contrôle lors des manœuvres rapides. Moins stable, mais très agile."

//////////////////// MP5
/////////////// Misc
L["cod2019_mp5_sight_default_on.printname"] = "Force Viseur"
L["cod2019_mp5_sight_default_on.compactname"] = "Visée conservée"
L["cod2019_mp5_sight_default_on.description"] = "Conserve les organes de visée mécaniques d'origine même lorsqu'une optique est équipée."

/////////////// Barrels
L["cod2019_mp5_barrel_light.printname"] = "FSS Léger"
L["cod2019_mp5_barrel_light.compactname"] = "Léger"
L["cod2019_mp5_barrel_light.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_v3.description") or "Le manchon léger et le canon à large alésage réduisent le poids pour améliorer le maniement, au détriment de la vitesse initiale."

L["cod2019_mp5_barrel_suppshort.printname"] = "Monolithic Intégrée Silencieux"
L["cod2019_mp5_barrel_suppshort.compactname"] = "Monolithique"
L["cod2019_mp5_barrel_suppshort.description"] = ARC9:GetPhrase("cod2019_kilo141_barrel_supp.description") or "Le <color=255,255,100>silencieux intégré</color> robuste à noyau monolithique augmente la vitesse initiale tout en conservant une faible signature sonore."

L["cod2019_mp5_barrel_short.printname"] = "FSS Mini"
L["cod2019_mp5_barrel_short.compactname"] = "Mini"
L["cod2019_mp5_barrel_short.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_short.description") or "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté au nettoyage des espaces confinés."

L["cod2019_mp5_barrel_supp.printname"] = "Subsonic Intégrée Silencieux"
L["cod2019_mp5_barrel_supp.compactname"] = "Subsonique"
L["cod2019_mp5_barrel_supp.description"] = "Le <color=255,255,100>silencieux léger en aluminium</color> réduit la vitesse initiale jusqu'au régime subsonique, pour un recul doux, une faible signature sonore et aucun traceur visible."

L["cod2019_mp5_barrel_alt.printname"] = "D'origine (sans lampe)"
L["cod2019_mp5_barrel_alt.compactname"] = "Orig. (SL)"
L["cod2019_mp5_barrel_alt.description"] = "Garde-main standard sans la lampe avant.\nModification purement <color=255,255,100>esthétique</color>."

/////////////// Stock
L["cod2019_mp5_stock_light.printname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.printname") or "FSS Combat rapproché Crosse"
L["cod2019_mp5_stock_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.compactname") or "CQS"
L["cod2019_mp5_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.light") or "Crosse conçue pour améliorer l'agilité pendant la visée."

L["cod2019_mp5_stock_fullstock.printname"] = "Classic Straight-line Crosse"
L["cod2019_mp5_stock_fullstock.compactname"] = "Classique"
L["cod2019_mp5_stock_fullstock.description"] = "Crosse pleine offrant une visée plus stable."

L["cod2019_mp5_stock_medium.printname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.printname") or "FSS Combat rapproché Crosse"
L["cod2019_mp5_stock_medium.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.compactname") or "CQS"
L["cod2019_mp5_stock_medium.description"] = ARC9:GetPhrase("mw19stockdesc.medium") or "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement."

L["cod2019_mp5_stock_none.printname"] = ARC9:GetPhrase("cod2019_scar_stock_light.printname") or "FTAC Rétractable"
L["cod2019_mp5_stock_none.compactname"] = ARC9:GetPhrase("cod2019_scar_stock_light.compactname") or "Rétractable"
L["cod2019_mp5_stock_none.description"] = ARC9:GetPhrase("mw19stockdesc.none") or "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Retirer la crosse augmente fortement la vitesse de déplacement."

/////////////// Magazine
L["cod2019_mp5_mag_xmag.printname"] = string.format(mw19magtext.mag, "45")
L["cod2019_mp5_mag_xmag.compactname"] = string.format(mw19magtext.mags, "45")
L["cod2019_mp5_mag_xmag.description"] = string.format(mw19magtext.desc, "45", mw19ammotype["919"])

L["cod2019_mp5_mag_9mm.printname"] = "10mm Auto 30-Chargeurs de cartouches"
L["cod2019_mp5_mag_9mm.compactname"] = "30 cart. 10 mm"
L["cod2019_mp5_mag_9mm.description"] = "Kit de conversion pour les munitions de calibre supérieur <color=255,255,100>10mm Auto</color>, augmentant la puissance d'arrêt."

//////////////////// Uzi
/////////////// Barrels
L["cod2019_uzi_barrel_01.printname"] = "13.1\" Premier intervenant"
L["cod2019_uzi_barrel_01.compactname"] = "Intervenant"
L["cod2019_uzi_barrel_01.description"] = "Canon personnalisé légèrement allongé à rayures polygonales, augmentant la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_uzi_barrel_short.printname"] = "8.5\" D'origine Mini"
L["cod2019_uzi_barrel_short.compactname"] = "Mini"
L["cod2019_uzi_barrel_short.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_short.description") or "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté au nettoyage des espaces confinés."

L["cod2019_uzi_barrel_long.printname"] = "16.5\" D'origine Carabine"
L["cod2019_uzi_barrel_long.compactname"] = "Carabine"
L["cod2019_uzi_barrel_long.description"] = ARC9:GetPhrase("cod2019_famas_barrel_long.description") or "Canon allongé augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise le groupement des tirs, mais réduit la mobilité."

L["cod2019_uzi_barrel_custom.printname"] = "FSS Carabine Pro"
L["cod2019_uzi_barrel_custom.compactname"] = "Carabine Pro"
L["cod2019_uzi_barrel_custom.description"] = "Canon robuste en acier inoxydable à rayures polygonales, augmentant fortement la vitesse initiale et maximisant la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

/////////////// Stock
L["cod2019_uzi_stock_light.printname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.printname") or "FORGE TAC Ultraléger"
L["cod2019_uzi_stock_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_uzi_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.light") or "Crosse conçue pour améliorer l'agilité pendant la visée."

L["cod2019_uzi_stock_heavy.printname"] = "Standard-Issue Wood Crosse"
L["cod2019_uzi_stock_heavy.compactname"] = "Bois"
L["cod2019_uzi_stock_heavy.description"] = "La crosse d'origine en bois massif offre une excellente stabilité en visée."

L["cod2019_uzi_stock_medium.printname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.printname") or "FSS Combat rapproché Crosse"
L["cod2019_uzi_stock_medium.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.compactname") or "CQS"
L["cod2019_uzi_stock_medium.description"] = ARC9:GetPhrase("mw19stockdesc.medium") or "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement."

/////////////// Magazine
L["cod2019_uzi_mag_xmag.printname"] = string.format(mw19magtext.mag, "40")
L["cod2019_uzi_mag_xmag.compactname"] = string.format(mw19magtext.mags, "40")
L["cod2019_uzi_mag_xmag.description"] = string.format(mw19magtext.desc, "40", mw19ammotype["919"])

L["cod2019_uzi_mag_xmag2.printname"] = string.format(mw19magtext.mag, "50")
L["cod2019_uzi_mag_xmag2.compactname"] = string.format(mw19magtext.mags, "50")
L["cod2019_uzi_mag_xmag2.description"] = string.format(mw19magtext.descl, "50", mw19ammotype["919"])

L["cod2019_uzi_mag_cult.printname"] = ".41 AE 32-Chargeurs de cartouches"
L["cod2019_uzi_mag_cult.compactname"] = "32 cart. .41 AE"
L["cod2019_uzi_mag_cult.description"] = "Kit de conversion pour chargeurs de 32 cartouches de calibre supérieur <color=255,255,100>.41 AE</color>, augmentant la portée et la puissance d'arrêt."

//////////////////// PP19 Bizon
/////////////// Barrels
L["cod2019_bizon_barrel_mid.printname"] = "8.7\" Acier"
L["cod2019_bizon_barrel_mid.compactname"] = "Acier"
L["cod2019_bizon_barrel_mid.description"] = "Canon robuste en acier augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

L["cod2019_bizon_barrel_long.printname"] = "Polygonal 8,7 pouces"
L["cod2019_bizon_barrel_long.compactname"] = "Polygonal"
L["cod2019_bizon_barrel_long.description"] = "Le léger allongement du canon et les rayures polygonales améliorent la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_bizon_barrel_short.printname"] = "Aluminium 8,7 pouces"
L["cod2019_bizon_barrel_short.compactname"] = "Aluminium"
L["cod2019_bizon_barrel_short.description"] = "Canon évidé à large alésage réduisant le poids pour faciliter le maniement, au détriment de la vitesse initiale."

/////////////// Stock
L["cod2019_bizon_stock_light.printname"] = "D'origine Aluminium Crosse"
L["cod2019_bizon_stock_light.compactname"] = ARC9:GetPhrase("cod2019_fal_stock_light.compactname") or "D'origine"
L["cod2019_bizon_stock_light.description"] = ARC9:GetPhrase("cod2019_fal_stock_light.description") or "Crosse légère en aluminium améliorant l'agilité pendant la visée."

L["cod2019_bizon_stock_vlight.printname"] = "Corvus Squelettique Crosse"
L["cod2019_bizon_stock_vlight.compactname"] = "Corvus"
L["cod2019_bizon_stock_vlight.description"] = "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée."

L["cod2019_bizon_stock_medium.printname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.printname") or "FSS Combat rapproché Crosse"
L["cod2019_bizon_stock_medium.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.compactname") or "CQS"
L["cod2019_bizon_stock_medium.description"] = ARC9:GetPhrase("mw19stockdesc.medium") or "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement."

/////////////// Magazine
L["cod2019_bizon_mag_xmag.printname"] = "84 Cartouches Helical Chargeurs"
L["cod2019_bizon_mag_xmag.compactname"] = string.format(mw19magtext.mags, "84")
L["cod2019_bizon_mag_xmag.description"] = string.format(mw19magtext.desc, "84", mw19ammotype["918"])

//////////////////// MP7
/////////////// Barrels
L["cod2019_mp7_barrel_long2.printname"] = "FSS FRAPPE"
L["cod2019_mp7_barrel_long2.compactname"] = "FRAPPE"
L["cod2019_mp7_barrel_long2.description"] = "Conçu pour les opérations spéciales d'élite, ce canon allongé à rayures polygonales augmente la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_mp7_barrel_long.printname"] = "FSS RECONNAISSANCE"
L["cod2019_mp7_barrel_long.compactname"] = "RECONNAISSANCE"
L["cod2019_mp7_barrel_long.description"] = "Conçu pour la reconnaissance mobile, le canon de 10,5 pouces augmente la vitesse initiale et la portée, avec un poids modérément accru pour adoucir le recul."

L["cod2019_mp7_barrel_light.printname"] = "FSS SWAT"
L["cod2019_mp7_barrel_light.compactname"] = "SWAT"
L["cod2019_mp7_barrel_light.description"] = "Conçu pour les interventions de police, ce canon court à large alésage réduit le poids pour faciliter le maniement, au détriment de la vitesse initiale."

/////////////// Magazine
L["cod2019_mp7_mag_50.printname"] = string.format(mw19magtext.mag, "50")
L["cod2019_mp7_mag_50.compactname"] = string.format(mw19magtext.mags, "50")
L["cod2019_mp7_mag_50.description"] = string.format(mw19magtext.desc, "50", mw19ammotype["46x30"])

L["cod2019_mp7_mag_60.printname"] = string.format(mw19magtext.mag, "60")
L["cod2019_mp7_mag_60.compactname"] = string.format(mw19magtext.mags, "60")
L["cod2019_mp7_mag_60.description"] = string.format(mw19magtext.descl, "60", mw19ammotype["46x30"])

//////////////////// Striker 45
/////////////// Barrels
L["cod2019_striker45_barrel_mid.printname"] = "300mm Poly Canon"
L["cod2019_striker45_barrel_mid.compactname"] = "Polymère"
L["cod2019_striker45_barrel_mid.description"] = "Canon allongé léger à rayures polygonales, augmentant la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_striker45_barrel_long.printname"] = "400mm Stainless Acier"
L["cod2019_striker45_barrel_long.compactname"] = "400 mm SS"
L["cod2019_striker45_barrel_long.description"] = "Ce canon allongé robuste maximise la vitesse initiale et la portée, mais réduit la mobilité."

L["cod2019_striker45_barrel_short.printname"] = "150mm Stainless Acier"
L["cod2019_striker45_barrel_short.compactname"] = "150 mm SS"
L["cod2019_striker45_barrel_short.description"] = "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Améliore les performances dans les affrontements rapprochés."

/////////////// Stock
L["cod2019_striker45_stock_light.printname"] = "FSS Gardien"
L["cod2019_striker45_stock_light.compactname"] = "Gardien"
L["cod2019_striker45_stock_light.description"] = "La crosse personnalisée légère FSS associe mobilité et excellente stabilité."

L["cod2019_striker45_stock_heavy.printname"] = "FTAC Précision Fixed Crosse"
L["cod2019_striker45_stock_heavy.compactname"] = "Fixe"
L["cod2019_striker45_stock_heavy.description"] = ARC9:GetPhrase("mw19stockdesc.heavy") or "Crosse robuste stabilisant la visée pour les tirs de précision."

L["cod2019_striker45_stock_medium.printname"] = "XRK Gen III Survivaliste Série"
L["cod2019_striker45_stock_medium.compactname"] = "Gén. III"
L["cod2019_striker45_stock_medium.description"] = "Crosse tactique conçue pour une acquisition rapide des cibles, lorsque les réflexes font la différence entre la vie et la mort."

/////////////// Magazine
L["cod2019_striker45_mag_xmag.printname"] = string.format(mw19magtext.mag, "45")
L["cod2019_striker45_mag_xmag.compactname"] = string.format(mw19magtext.mags, "45")
L["cod2019_striker45_mag_xmag.description"] = string.format(mw19magtext.desc, "45", mw19ammotype["45acp"])

L["cod2019_striker45_mag_smag.printname"] = ".45 Pointe creuse 12-R Chargeurs"
L["cod2019_striker45_mag_smag.compactname"] = "12 cart. .45 PC"
L["cod2019_striker45_mag_smag.description"] = "Conversion pour chargeurs légers à simple colonne de <color=255,100,100>12 cartouches</color>. Ajoute un mode <color=100,255,100>rafale de 2 coups</color> et des munitions <color=255,255,100>.45 ACP à pointe creuse</color> pour que chaque tir compte."

L["cod2019_striker45_mag_xmag_9mm.printname"] = "45 Cartouches 9x19mm Chargeurs"
L["cod2019_striker45_mag_xmag_9mm.compactname"] = "45 cart. 9 × 19 mm"
L["cod2019_striker45_mag_xmag_9mm.description"] = string.format(mw19magtext.desc, "45", mw19ammotype["919"])

/////////////// Pistol Grips
L["cod2019_striker45_griptape_01.printname"] = "FTAC 60 Série Polymère"
L["cod2019_striker45_griptape_01.compactname"] = "Polymère"
L["cod2019_striker45_griptape_01.description"] = "Le polymère texturé avec empreinte pour le doigt procure une prise détendue et maîtrisée. Stabilise l'arme et la visée."

L["cod2019_striker45_griptape_02.printname"] = "FTAC G-5 EXO"
L["cod2019_striker45_griptape_02.compactname"] = "EXO"
L["cod2019_striker45_griptape_02.description"] = "Poignée squelettique enveloppée de paracorde, pour une maniabilité maximale lors des manœuvres rapides."

L["cod2019_striker45_griptape_03.printname"] = "FTAC 60 Series Caoutchouc"
L["cod2019_striker45_griptape_03.compactname"] = "Caoutchouc"
L["cod2019_striker45_griptape_03.description"] = "La poignée droite antidérapante caoutchoutée maintient l'arme fermement en main. Moins stable en visée, mais facilite le contrôle du recul."

//////////////////// Fennec
/////////////// Barrels
L["cod2019_vector_barrel_long.printname"] = "ZLR Apex 16 pouces"
L["cod2019_vector_barrel_long.compactname"] = "Apex"
L["cod2019_vector_barrel_long.description"] = ARC9:GetPhrase("cod2019_striker45_barrel_long.description") or "Ce canon allongé robuste maximise la vitesse initiale et la portée, mais réduit la mobilité."

L["cod2019_vector_barrel_02.printname"] = "ZLR 18\" Piège"
L["cod2019_vector_barrel_02.compactname"] = "Piège"
L["cod2019_vector_barrel_02.description"] = "Le <color=255,255,100>silencieux intégré</color> monolithique conserve la discrétion de l'arme et augmente la portée pour les assauts furtifs à longue distance."

/////////////// Muzzles
L["cod2019_vector_suppresor.printname"] = "ZLR Sabre"
L["cod2019_vector_suppresor.compactname"] = "Sabre"
L["cod2019_vector_suppresor.description"] = "Le silencieux allongé personnalisé ZLR augmente fortement la vitesse initiale et réduit le recul pour améliorer la précision à longue portée."

/////////////// Stock
L["cod2019_vector_stock_heavy.printname"] = "FTAC C6 Carabine PRO"
L["cod2019_vector_stock_heavy.compactname"] = "Carabine"
L["cod2019_vector_stock_heavy.description"] = ARC9:GetPhrase("mw19stockdesc.heavy") or "Crosse robuste stabilisant la visée pour les tirs de précision."

L["cod2019_vector_stock_stable.printname"] = "FORGE TACT. CQS"
L["cod2019_vector_stock_stable.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_medium.compactname") or "CQS"
L["cod2019_vector_stock_stable.description"] = ARC9:GetPhrase("mw19stockdesc.heavy") or "Crosse robuste stabilisant la visée pour les tirs de précision."

L["cod2019_vector_stock_sniper.printname"] = "ZLR Lame"
L["cod2019_vector_stock_sniper.compactname"] = "Lame"
L["cod2019_vector_stock_sniper.description"] = ARC9:GetPhrase("mw19stockdesc.vheavy") or "La crosse la plus stable disponible offre un contrôle exceptionnel en visée, au détriment de la mobilité."

/////////////// Magazine
L["cod2019_vector_mag_drum.printname"] = string.format(mw19magtext.drum, "40")
L["cod2019_vector_mag_drum.compactname"] = string.format(mw19magtext.mags, "40")
L["cod2019_vector_mag_drum.description"] = string.format(mw19magtext.descdrum, "40", mw19ammotype["45acp"])

L["cod2019_vector_mag_hp.printname"] = ARC9:GetPhrase("cod2019_striker45_mag_smag.printname") or ".45 Pointe creuse 12-R Chargeurs"
L["cod2019_vector_mag_hp.compactname"] = ARC9:GetPhrase("cod2019_striker45_mag_smag.compactname") or "12 cart. .45 PC"
L["cod2019_vector_mag_hp.description"] = ARC9:GetPhrase("cod2019_striker45_mag_smag.description") or "Conversion pour chargeurs légers à simple colonne de <color=255,100,100>12 cartouches</color>. Ajoute un mode <color=100,255,100>rafale de 2 coups</color> et des munitions <color=255,255,100>.45 ACP à pointe creuse</color> pour que chaque tir compte."

//////////////////// ISO
/////////////// Barrels
L["cod2019_iso_barrel_long.printname"] = "FSS Révolution"
L["cod2019_iso_barrel_long.compactname"] = "Révolution"
L["cod2019_iso_barrel_long.description"] = "Canon allongé de 280 mm en acier chrome-molybdène avec manchon étagé, augmentant la vitesse initiale et améliorant fortement la précision."

L["cod2019_iso_barrel_mid.printname"] = "FTAC 225mm Dominateur"
L["cod2019_iso_barrel_mid.compactname"] = "Dominateur"
L["cod2019_iso_barrel_mid.description"] = "Canon en acier massif à rayures polygonales avec rallonge de manchon ultralégère. Augmente la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_iso_barrel_short.printname"] = "ISO 140 MM CQB"
L["cod2019_iso_barrel_short.compactname"] = "CQB"
L["cod2019_iso_barrel_short.description"] = "Canon compact d'origine entièrement caréné, sacrifiant légèrement la précision et la portée pour améliorer le combat rapproché."

L["cod2019_iso_barrel_supp.printname"] = "FSS Belladone"
L["cod2019_iso_barrel_supp.compactname"] = "Belladone"
L["cod2019_iso_barrel_supp.description"] = ARC9:GetPhrase("cod2019_vector_barrel_02.description") or "Le <color=255,255,100>silencieux intégré</color> monolithique conserve la discrétion de l'arme et augmente la portée pour les assauts furtifs à longue distance."

/////////////// Stock
L["cod2019_iso_stock_medium.printname"] = "FTAC Vagabond"
L["cod2019_iso_stock_medium.compactname"] = "Vagabond"
L["cod2019_iso_stock_medium.description"] = ARC9:GetPhrase("mw19stockdesc.medium") or "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement."

L["cod2019_iso_stock_none.printname"] = "ISO Rétractable"
L["cod2019_iso_stock_none.compactname"] = "Rétractable"
L["cod2019_iso_stock_none.description"] = "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Rétracter la crosse augmente fortement la vitesse de déplacement."

/////////////// Magazine
L["cod2019_iso_mag_30.printname"] = string.format(mw19magtext.mag, "30")
L["cod2019_iso_mag_30.compactname"] = string.format(mw19magtext.mags, "30")
L["cod2019_iso_mag_30.description"] = string.format(mw19magtext.desc, "30", mw19ammotype["919"])

L["cod2019_iso_mag_drum.printname"] = string.format(mw19magtext.drum, "50")
L["cod2019_iso_mag_drum.compactname"] = string.format(mw19magtext.mags, "50")
L["cod2019_iso_mag_drum.description"] = string.format(mw19magtext.descdrum, "50", mw19ammotype["919"])

/////////////// Pistol Grips
L["cod2019_iso_griptape_01.printname"] = "FSS Vice ISO Poignée"
L["cod2019_iso_griptape_01.compactname"] = "Étau"
L["cod2019_iso_griptape_01.description"] = "Revêtement en polymère texturé avec empreinte pour le doigt, pour une prise détendue et maîtrisée. Stabilise l'arme et la visée."

L["cod2019_iso_griptape_02.printname"] = "FTAC Élite ISO Poignée"
L["cod2019_iso_griptape_02.compactname"] = "Élite"
L["cod2019_iso_griptape_02.description"] = "Poignée droite entièrement texturée pour conserver le contrôle pendant les manœuvres rapides. Moins stable, mais très agile."

L["cod2019_iso_griptape_03.printname"] = "ISO Forme tactique"
L["cod2019_iso_griptape_03.compactname"] = "Forme tactique"
L["cod2019_iso_griptape_03.description"] = "Poignée ergonomique lisse maintenant fermement l'arme en main. Moins stable en visée, mais facilite le contrôle du recul."

//////////////////// CX-9
/////////////// Barrels
L["cod2019_cx9_barrel_xlong.printname"] = "CX-38E"
L["cod2019_cx9_barrel_xlong.compactname"] = "CX-38E"
L["cod2019_cx9_barrel_xlong.description"] = "Canon lourd de 445 mm à rayures polygonales avec garde-main allongé, maximisant la vitesse initiale pour une portée supérieure."

L["cod2019_cx9_barrel_barsilshort.printname"] = "CX-23S"
L["cod2019_cx9_barrel_barsilshort.compactname"] = "CX-23S"
L["cod2019_cx9_barrel_barsilshort.description"] = "Canon compact en acier inoxydable à <color=255,255,100>silencieux monolithique</color>. La conception spécifique des chicanes offre une excellente réduction du bruit dans un format réduit."

L["cod2019_cx9_barrel_barshort.printname"] = "CX-23"
L["cod2019_cx9_barrel_barshort.compactname"] = "CX-23"
L["cod2019_cx9_barrel_barshort.description"] = "Canon court et compact avec <color=255,255,100>poignée inclinée intégrée</color>, sacrifiant la portée pour la vitesse et l'agilité. Adapté aux espaces confinés."

L["cod2019_cx9_barrel_long.printname"] = "CX-38"
L["cod2019_cx9_barrel_long.compactname"] = "CX-38"
L["cod2019_cx9_barrel_long.description"] = "Canon de 412 mm avec garde-main allongé, augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs avec une légère perte de mobilité."

L["cod2019_cx9_barrel_silenced.printname"] = "CX-38S"
L["cod2019_cx9_barrel_silenced.compactname"] = "CX-38S"
L["cod2019_cx9_barrel_silenced.description"] = "Le <color=255,255,100>silencieux intégré</color> monolithique entièrement caréné conserve la discrétion de l'arme et augmente la portée pour les assauts furtifs à longue distance."

/////////////// Stock
L["cod2019_cx9_stock_medium.printname"] = "CX-MM"
L["cod2019_cx9_stock_medium.compactname"] = "CX-MM"
L["cod2019_cx9_stock_medium.description"] = "Crosse de précision stabilisant l'arme en visée."

L["cod2019_cx9_stock_skeleton.printname"] = "CX-FA"
L["cod2019_cx9_stock_skeleton.compactname"] = "CX-FA"
L["cod2019_cx9_stock_skeleton.description"] = "La crosse d'assaut ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée."

L["cod2019_cx9_stock_no.printname"] = "CX-FR"
L["cod2019_cx9_stock_no.compactname"] = "CX-FR"
L["cod2019_cx9_stock_no.description"] = "Configuration de reconnaissance avancée : la modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision."

/////////////// Magazine
L["cod2019_cx9_mag_xmag.printname"] = string.format(mw19magtext.mag, "30")
L["cod2019_cx9_mag_xmag.compactname"] = string.format(mw19magtext.mags, "30")
L["cod2019_cx9_mag_xmag.description"] = string.format(mw19magtext.desc, "30", mw19ammotype["919"])

L["cod2019_cx9_mag_hp.printname"] = "9mm Pointe creuse 12-R Chargeurs"
L["cod2019_cx9_mag_hp.compactname"] = "12 cart. 9 mm PC"
L["cod2019_cx9_mag_hp.description"] = "Conversion pour chargeurs légers à simple colonne de <color=255,100,100>12 cartouches</color>. Ajoute un mode <color=100,255,100>rafale de 3 coups</color> et des munitions <color=255,255,100>9 mm à pointe creuse</color> pour que chaque tir compte."

L["cod2019_cx9_mag_drum.printname"] = string.format(mw19magtext.drum, "50")
L["cod2019_cx9_mag_drum.compactname"] = string.format(mw19magtext.mags, "50")
L["cod2019_cx9_mag_drum.description"] = string.format(mw19magtext.descdrum, "50", mw19ammotype["919"])

/////////////// Pistol Grips
L["cod2019_cx9_griptape_01.printname"] = "CX-9 Clutch Poignée"
L["cod2019_cx9_griptape_01.compactname"] = "Étreinte"
L["cod2019_cx9_griptape_01.description"] = "La forme de la poignée de pistolet maintient fermement l'arme en main. Moins stable en visée, mais réduit le recul. Bien équilibrée pour stabiliser le tir automatique."

L["cod2019_cx9_griptape_02.printname"] = "CX-9 Ace Poignée"
L["cod2019_cx9_griptape_02.compactname"] = "As"
L["cod2019_cx9_griptape_02.description"] = "La poignée moulée facilite le contrôle de l'arme pendant les manœuvres. Moins stable qu'une poignée standard."

L["cod2019_cx9_griptape_03.printname"] = "CX-9 Tac Poignée"
L["cod2019_cx9_griptape_03.compactname"] = "Tact."
L["cod2019_cx9_griptape_03.description"] = "Poignée synthétique ajourée profilée pour le combat rapproché. Accélère l'acquisition des cibles."

//////////////////////// Shotguns
//////////////////// Model 680
/////////////// Barrels
L["cod2019_model680_barrel_sawn.printname"] = "XRK SWAT 14,0 pouces"
L["cod2019_model680_barrel_sawn.compactname"] = "SWAT"
L["cod2019_model680_barrel_sawn.description"] = "Conçu pour les raids courts et rapides, ce canon compact possède un tube léger de <color=255,100,100>5 cartouches</color>. Sacrifie la portée et la capacité pour améliorer la vitesse et l'agilité."

L["cod2019_model680_barrel_short.printname"] = "XRK 18.0\" Libérateur"
L["cod2019_model680_barrel_short.compactname"] = "Libérateur"
L["cod2019_model680_barrel_short.description"] = "Conçu pour limiter les dégâts collatéraux et préserver la mobilité, ce canon conique resserre la dispersion des plombs et augmente légèrement la portée, avec peu de poids supplémentaire."

L["cod2019_model680_barrel_mid.printname"] = "XRK Sport 30,0 pouces"
L["cod2019_model680_barrel_mid.compactname"] = "Sport"
L["cod2019_model680_barrel_mid.description"] = "Canon allongé avec tube de <color=100,255,100>10 cartouches</color>. Resserre la dispersion des plombs, augmente la portée et emporte davantage de munitions, au détriment de l'agilité."

/////////////// Stock
L["cod2019_model680_stock_none.printname"] = ARC9:GetPhrase("cod2019_stock_none.printname") or "Sans crosse"
L["cod2019_model680_stock_none.compactname"] = ARC9:GetPhrase("cod2019_stock_none.compactname") or "S.O."
L["cod2019_model680_stock_none.description"] = ARC9:GetPhrase("mw19stockdesc.none") or "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Retirer la crosse augmente fortement la vitesse de déplacement."

L["cod2019_model680_stock_wood.printname"] = "Lockwood Précision Series"
L["cod2019_model680_stock_wood.compactname"] = "Lockwood"
L["cod2019_model680_stock_wood.description"] = "Crosse en bois massif offrant un excellent contrôle en visée, au détriment de la mobilité."

/////////////// Underbarrels
L["cod2019_model680_pump_wood.printname"] = ARC9:GetPhrase("cod2019_model680_stock_wood.printname") or "Lockwood Précision Series"
L["cod2019_model680_pump_wood.compactname"] = ARC9:GetPhrase("cod2019_model680_stock_wood.compactname") or "Lockwood"
L["cod2019_model680_pump_wood.description"] = "Garde-main artisanal en bois massif réduisant le recul vertical et stabilisant l'arme en visée pour améliorer le combat à longue portée."

L["cod2019_model680_pump_custom.printname"] = "XRK Truegrip Tactique"
L["cod2019_model680_pump_custom.compactname"] = "Prise ferme"
L["cod2019_model680_pump_custom.description"] = "Garde-main granulé avec poignée encastrée, facilitant le contrôle de l'arme pendant le tir et accélérant l'acquisition des cibles."

/////////////// Magazine
L["cod2019_model680_mag_ext.printname"] = "Rallonge de tube"
L["cod2019_model680_mag_ext.compactname"] = "Rallonge"
L["cod2019_model680_mag_ext.description"] = "La rallonge du tube ajoute <color=100,255,100>2 cartouches</color> de calibre 12, avec une très légère augmentation du poids."

L["cod2019_model680_mag_6.printname"] = "Calibre 12 6-R Chargeurs"
L["cod2019_model680_mag_6.compactname"] = "Cal. 12, 6 cart."
L["cod2019_model680_mag_6.description"] = "Boîtier personnalisé XRK Eagle's Claw avec puits de chargeur intégré, permettant l'emploi de chargeurs amovibles de <color=100,255,100>6 cartouches</color> pour recharger plus rapidement. <color=255,100,100>Incompatible avec les canons personnalisés.</color>"

//////////////////// R9-0
/////////////// Barrels
L["cod2019_r90_barrel_long.printname"] = "FORGE TACT. Sentinelle"
L["cod2019_r90_barrel_long.compactname"] = "Sentinelle"
L["cod2019_r90_barrel_long.description"] = "Canon conique robuste resserrant la dispersion des plombs et augmentant légèrement la portée, avec peu de poids supplémentaire."

L["cod2019_r90_barrel_short.printname"] = "FORGE TACT. Gémeaux"
L["cod2019_r90_barrel_short.compactname"] = "Gémeaux"
L["cod2019_r90_barrel_short.description"] = "Les deux canons lisses à parois fines élargissent la dispersion des plombs et améliorent l'agilité, avec une légère diminution de la portée."

/////////////// Underbarrels
L["cod2019_r90_pump_stable.printname"] = "FSS R9-0 Bulldog"
L["cod2019_r90_pump_stable.compactname"] = "Bulldog"
L["cod2019_r90_pump_stable.description"] = "Pompe personnalisée robuste stabilisant la visée."

L["cod2019_r90_pump_light.printname"] = "FTAC Ultraléger Pompe"
L["cod2019_r90_pump_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_r90_pump_light.description"] = "La pompe légère en matériau composite permet de se déplacer plus rapidement en gardant la cible en joue."

L["cod2019_r90_pump_tactical.printname"] = "FTAC Combat rapproché Pro"
L["cod2019_r90_pump_tactical.compactname"] = "CQR"
L["cod2019_r90_pump_tactical.description"] = "Pompe tactique conçue pour le combat rapproché. Accélère l'acquisition des cibles."

/////////////// Magazine
L["cod2019_r90_mag_ext.printname"] = "Rallonges de tube"
L["cod2019_r90_mag_ext.compactname"] = "Rallonges"
L["cod2019_r90_mag_ext.description"] = "La rallonge du tube ajoute <color=100,255,100>4 cartouches</color> de calibre 12, avec une très légère augmentation du poids."

//////////////////// 725
/////////////// Optics
L["cod2019_725_optic_brownlee.printname"] = "Brownlee 32mm Lunette"
L["cod2019_725_optic_brownlee.compactname"] = "Brownlee"
L["cod2019_725_optic_brownlee.description"] = "La lunette puissante à grossissement <color=100,255,100>4.0x</color> révèle le véritable potentiel de ce fusil à pompe. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

/////////////// Barrels
L["cod2019_725_barrel_mid.printname"] = "Tempus Âme lisse"
L["cod2019_725_barrel_mid.compactname"] = "Lisse"
L["cod2019_725_barrel_mid.description"] = "Canon léger à âme lisse élargissant la dispersion des plombs et améliorant l'agilité, avec une légère diminution de la portée."

L["cod2019_725_barrel_short.printname"] = "Scié Canon"
L["cod2019_725_barrel_short.compactname"] = "Scié"
L["cod2019_725_barrel_short.description"] = "Scier ce fusil à canon long réduit fortement sa portée efficace, mais libère sa puissance dévastatrice au combat rapproché."

L["cod2019_725_barrel_long.printname"] = "Tempus 32\" Compétition"
L["cod2019_725_barrel_long.compactname"] = "Compétition"
L["cod2019_725_barrel_long.description"] = "Canon allongé augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

/////////////// Stock
L["cod2019_725_stock_stable.printname"] = "Cronen Équilibre"
L["cod2019_725_stock_stable.compactname"] = "Équilibre"
L["cod2019_725_stock_stable.description"] = "Crosse de compétition avec appui-joue et plaque de couche réglables, offrant une excellente précision en visée."

L["cod2019_725_stock_tactical.printname"] = "Tempus Sport"
L["cod2019_725_stock_tactical.compactname"] = "Sport"
L["cod2019_725_stock_tactical.description"] = "Crosse de compétition conçue pour acquérir rapidement les cibles."

L["cod2019_725_stock_none.printname"] = "Scié Crosse"
L["cod2019_725_stock_none.compactname"] = "Scié"
L["cod2019_725_stock_none.description"] = ARC9:GetPhrase("mw19stockdesc.none") or "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Retirer la crosse augmente fortement la vitesse de déplacement."

L["cod2019_725_stock_medium.printname"] = "Cronen Pro Léger"
L["cod2019_725_stock_medium.compactname"] = "Pro"
L["cod2019_725_stock_medium.description"] = "Crosse réglable ultralégère configurée pour améliorer la mobilité en visée."

/////////////// Handguards
L["cod2019_725_foregrip_light.printname"] = "Tempus Poignée fine"
L["cod2019_725_foregrip_light.compactname"] = "Poignée fine"
L["cod2019_725_foregrip_light.description"] = "Les poignées avant ultralégères améliorent le contrôle pendant les manœuvres rapides."

L["cod2019_725_foregrip_stable.printname"] = "FORGE TAC Steady Poignée"
L["cod2019_725_foregrip_stable.compactname"] = "Stable"
L["cod2019_725_foregrip_stable.description"] = "Garde-main ergonomique robuste stabilisant l'arme pendant la visée."

L["cod2019_725_foregrip_tactical.printname"] = "FORGE TACT. Commandant"
L["cod2019_725_foregrip_tactical.compactname"] = "Commandant"
L["cod2019_725_foregrip_tactical.description"] = "Le garde-main synthétique à poignée profonde et surface nervurée maintient fermement l'arme en main pour faciliter le contrôle du recul."

//////////////////// Origin 12 Shotgun
/////////////// Barrels
L["cod2019_origin12_barrel_mid.printname"] = "FORGE TAC Précision"
L["cod2019_origin12_barrel_mid.compactname"] = "Précision"
L["cod2019_origin12_barrel_mid.description"] = ARC9:GetPhrase("cod2019_r90_barrel_long.description") or "Canon conique robuste resserrant la dispersion des plombs et augmentant légèrement la portée, avec peu de poids supplémentaire."

L["cod2019_origin12_barrel_small.printname"] = "FORGE TACT. Dispersion large"
L["cod2019_origin12_barrel_small.compactname"] = "Dispersion large"
L["cod2019_origin12_barrel_small.description"] = ARC9:GetPhrase("cod2019_725_barrel_mid.description") or "Canon léger à âme lisse élargissant la dispersion des plombs et améliorant l'agilité, avec une légère diminution de la portée."

L["cod2019_origin12_barrel_long.printname"] = "FORGE TACT. Empaleur"
L["cod2019_origin12_barrel_long.compactname"] = "Empaleur"
L["cod2019_origin12_barrel_long.description"] = "Canon allongé augmentant la vitesse initiale et la portée. Son poids et sa longueur supplémentaires stabilisent les tirs, mais réduisent la mobilité."

/////////////// Muzzle
L["cod2019_origin12_silencer.printname"] = "FSS Protector Silencieux"
L["cod2019_origin12_silencer.compactname"] = "Protecteur"
L["cod2019_origin12_silencer.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer03.description") or "Silencieux léger en aluminium sacrifiant de la portée pour améliorer la discrétion et l'agilité."

/////////////// Grips
L["cod2019_origin12_grip_side_com.printname"] = ARC9:GetPhrase("cod2019_angled.printname") or "Commando Poignée avant"
L["cod2019_origin12_grip_side_com.compactname"] = ARC9:GetPhrase("cod2019_angled.compactname") or "Commando"
L["cod2019_origin12_grip_side_com.description"] = ARC9:GetPhrase("cod2019_angled.description") or "Cette lourde poignée inclinée stabilise l'arme pendant la visée et facilite le contrôle du tir soutenu."

L["cod2019_origin12_grip_side_com_alt.printname"] = ARC9:GetPhrase("cod2019_angled.printname") or "Commando Poignée avant"
L["cod2019_origin12_grip_side_com_alt.compactname"] = ARC9:GetPhrase("cod2019_angled.compactname") or "Commando"
L["cod2019_origin12_grip_side_com_alt.description"] = ARC9:GetPhrase("cod2019_angled.description") or "Cette lourde poignée inclinée stabilise l'arme pendant la visée et facilite le contrôle du tir soutenu."

L["cod2019_origin12_grip_side_merc.printname"] = ARC9:GetPhrase("cod2019_grips_merc.printname") or "Mercenaire Poignée avant"
L["cod2019_origin12_grip_side_merc.compactname"] = ARC9:GetPhrase("cod2019_grips_merc.compactname") or "Mercenaire"
L["cod2019_origin12_grip_side_merc.description"] = ARC9:GetPhrase("cod2019_grips_merc.description") or "La poignée avant allongée réduit le recul vertical et stabilise le tir au jugé pour les tactiques de guérilla rapides."

/////////////// Stock
L["cod2019_origin12_stock_medium.printname"] = "FORGE TACT. Fléchette"
L["cod2019_origin12_stock_medium.compactname"] = "Fléchette"
L["cod2019_origin12_stock_medium.description"] = "Crosse tactique conçue pour acquérir rapidement les cibles."

/////////////// Magazine
L["cod2019_origin12_mag_slug.printname"] = "Chargeurs de 8 balles pleines"
L["cod2019_origin12_mag_slug.compactname"] = "8R Balle pleine"
L["cod2019_origin12_mag_slug.description"] = "<color=255,255,100>Balles pleines moulées dures de 437 grains</color>, à faible vitesse initiale et forte puissance d'arrêt. Visée réglée à 30 mètres pour compenser la chute du projectile."

L["cod2019_origin12_mag_xmag.printname"] = string.format(mw19magtext.mag, "12")
L["cod2019_origin12_mag_xmag.compactname"] = string.format(mw19magtext.mags, "12")
L["cod2019_origin12_mag_xmag.description"] = string.format(mw19magtext.desc12, "12")

L["cod2019_origin12_mag_drum.printname"] = string.format(mw19magtext.drummag, "25")
L["cod2019_origin12_mag_drum.compactname"] = string.format(mw19magtext.mags, "25")
L["cod2019_origin12_mag_drum.description"] = string.format(mw19magtext.descdrum12, "25")

//////////////////// VLK Rogue
/////////////// Barrels
L["cod2019_vlk_barrel_heavy.printname"] = "VLK Tsar"
L["cod2019_vlk_barrel_heavy.compactname"] = "Tsar"
L["cod2019_vlk_barrel_heavy.description"] = "Canon conique robuste resserrant la dispersion des plombs et augmentant la portée. Son poids et sa longueur supplémentaires stabilisent les tirs, mais réduisent la mobilité."

L["cod2019_vlk_barrel_short.printname"] = "6\" Révolte"
L["cod2019_vlk_barrel_short.compactname"] = "Révolte"
L["cod2019_vlk_barrel_short.description"] = "Canon court et compact sacrifiant la portée pour améliorer la vitesse et l'agilité. La dispersion accrue des plombs aide à nettoyer les espaces confinés."

L["cod2019_vlk_barrel_long.printname"] = "16\" Seigneur de guerre"
L["cod2019_vlk_barrel_long.compactname"] = "Seigneur de guerre"
L["cod2019_vlk_barrel_long.description"] = "Canon allongé augmentant la vitesse initiale et la portée. L'alliage léger limite le poids supplémentaire."

/////////////// Pumps
L["cod2019_vlk_pump_light.printname"] = "XRK Race Poignée"
L["cod2019_vlk_pump_light.compactname"] = "Course"
L["cod2019_vlk_pump_light.description"] = "La poignée de pompe tactique légère facilite le contrôle de l'arme pendant le tir et accélère l'acquisition des cibles."

L["cod2019_vlk_pump_heavy.printname"] = "VLK Prime Pompe Poignée"
L["cod2019_vlk_pump_heavy.compactname"] = "Premier"
L["cod2019_vlk_pump_heavy.description"] = "Poignée de pompe simple réduisant le recul vertical pour enchaîner les tirs plus rapidement."

L["cod2019_vlk_pump_03.printname"] = "XRK Prise fiable"
L["cod2019_vlk_pump_03.compactname"] = "Prise fiable"
L["cod2019_vlk_pump_03.description"] = "Poignée avant standard réduisant le recul vertical et stabilisant la visée pour améliorer le combat à longue portée."

/////////////// Magazine
L["cod2019_vlk_mag_xmag.printname"] = string.format(mw19magtext.mag, "12")
L["cod2019_vlk_mag_xmag.compactname"] = string.format(mw19magtext.mags, "12")
L["cod2019_vlk_mag_xmag.description"] = string.format(mw19magtext.desc12, "12")

L["cod2019_vlk_mag_4.printname"] = string.format(mw19magtext.mag, "4")
L["cod2019_vlk_mag_4.compactname"] = string.format(mw19magtext.mags, "4")
L["cod2019_vlk_mag_4.description"] = "Les chargeurs de <color=255,100,100>4 cartouches</color> emportent moins de munitions de calibre 12, mais améliorent la mobilité et accélèrent le rechargement."

//////////////////// JAK-12
/////////////// Barrels
L["cod2019_jak12_barrel_01.printname"] = "ZLR J-2800 Afflux"
L["cod2019_jak12_barrel_01.compactname"] = "Afflux"
L["cod2019_jak12_barrel_01.description"] = ARC9:GetPhrase("cod2019_vlk_barrel_long.description") or "Canon allongé augmentant la vitesse initiale et la portée. L'alliage léger limite le poids supplémentaire."

L["cod2019_jak12_barrel_short.printname"] = "JAK Urbain King"
L["cod2019_jak12_barrel_short.compactname"] = "Urbain"
L["cod2019_jak12_barrel_short.description"] = "Canon ultraléger rétracté dans le garde-main pour les attaques rapides à courte portée."

L["cod2019_jak12_barrel_long.printname"] = "ZLR J-3600 Torrent"
L["cod2019_jak12_barrel_long.compactname"] = "Torrent"
L["cod2019_jak12_barrel_long.description"] = "Le canon très long resserre la dispersion des plombs et augmente la portée. Son poids et sa longueur supplémentaires stabilisent les tirs, mais réduisent la mobilité."

/////////////// Stocks
L["cod2019_jak12_stock_medium.printname"] = "ZLR Tsunami"
L["cod2019_jak12_stock_medium.compactname"] = "Tsunami"
L["cod2019_jak12_stock_medium.description"] = "Revêtement d'appui-joue tactique accélérant l'acquisition des cibles."

L["cod2019_jak12_stock_light.printname"] = "JAK Rabbit Ultraléger"
L["cod2019_jak12_stock_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_jak12_stock_light.description"] = ARC9:GetPhrase("cod2019_famas_stock_heavy.description") or "Crosse personnalisée évidée avec plaque de couche légère, préservant l'agilité pendant la visée."

L["cod2019_jak12_stock_stable.printname"] = "Revêtement lesté FSS"
L["cod2019_jak12_stock_stable.compactname"] = "Puissance"
L["cod2019_jak12_stock_stable.description"] = "Le revêtement lesté doublé de plomb équilibre le centre de gravité pour stabiliser la visée."

/////////////// Magazine
L["cod2019_jak12_mag_20.printname"] = string.format(mw19magtext.drummag, "20")
L["cod2019_jak12_mag_20.compactname"] = string.format(mw19magtext.mags, "20")
L["cod2019_jak12_mag_20.description"] = "Les chargeurs à tambour contiennent <color=100,255,100>20 cartouches</color> de calibre 12, augmentant la capacité et le poids."

L["cod2019_jak12_mag_drum.printname"] = string.format(mw19magtext.drummag, "32")
L["cod2019_jak12_mag_drum.compactname"] = string.format(mw19magtext.mags, "32")
L["cod2019_jak12_mag_drum.description"] = "Les chargeurs à tambour contiennent <color=100,255,100>32 cartouches</color> de calibre 12, pour maximiser la capacité au détriment de la mobilité."

//////////////////////// LMGs
//////////////////// PKM
/////////////// Barrels
L["cod2019_pkm_barrel_short.printname"] = "18.2\" Compact Canon"
L["cod2019_pkm_barrel_short.compactname"] = "Compact"
L["cod2019_pkm_barrel_short.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_short.description") or "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté au nettoyage des espaces confinés."

L["cod2019_pkm_barrel_long.printname"] = "26.9\" Allongé Canon"
L["cod2019_pkm_barrel_long.compactname"] = "Allongé"
L["cod2019_pkm_barrel_long.description"] = ARC9:GetPhrase("cod2019_725_barrel_long.description") or "Canon allongé augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

L["cod2019_pkm_barrel_heavy.printname"] = "25.9\" Lourd Canon"
L["cod2019_pkm_barrel_heavy.compactname"] = "Lourd"
L["cod2019_pkm_barrel_heavy.description"] = "Canon lourd refroidi par air forcé, augmentant légèrement la vitesse initiale et la portée."

/////////////// Underbarrel
L["cod2019_pkm_grip_bipod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_pkm_grip_bipod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_pkm_grip_bipod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Magazine
L["cod2019_pkm_mag_150.printname"] = string.format(mw19magtext.belt, "150")
L["cod2019_pkm_mag_150.compactname"] = string.format(mw19magtext.mags, "150")
L["cod2019_pkm_mag_150.description"] = string.format(mw19magtext.descbelt, "150", mw19ammotype["762mmr"])

L["cod2019_pkm_mag_200.printname"] = string.format(mw19magtext.belt, "200")
L["cod2019_pkm_mag_200.compactname"] = string.format(mw19magtext.mags, "200")
L["cod2019_pkm_mag_200.description"] = string.format(mw19magtext.descbeltl, "200", mw19ammotype["762mmr"])

//////////////////// SA87
/////////////// Receiver
L["cod2019_sa86_reciever_v5.printname"] = "FTAC Boîtier"
L["cod2019_sa86_reciever_v5.compactname"] = "FTAC"
L["cod2019_sa86_reciever_v5.description"] = "Boîtier et organes de visée mécaniques modernisés et tactiques pour le SA87."

/////////////// Barrels
L["cod2019_sa86_barrel_mid.printname"] = "SA87 18.2\" D'origine"
L["cod2019_sa86_barrel_mid.compactname"] = "18.2\""
L["cod2019_sa86_barrel_mid.description"] = "Le canon raccourci améliore l'agilité, avec une légère réduction de la vitesse des projectiles et de la portée."

L["cod2019_sa86_barrel_long.printname"] = "SA87 25.4\" D'origine"
L["cod2019_sa86_barrel_long.compactname"] = "25.4\""
L["cod2019_sa86_barrel_long.description"] = ARC9:GetPhrase("cod2019_725_barrel_long.description") or "Canon allongé augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

L["cod2019_sa86_barrel_short.printname"] = "SA87 12.4\" D'origine"
L["cod2019_sa86_barrel_short.compactname"] = "12.4\""
L["cod2019_sa86_barrel_short.description"] = "Le canon le plus court disponible sacrifie la précision et la portée pour améliorer la vitesse et l'agilité."

/////////////// Underbarrel
L["cod2019_sa86_bipod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_sa86_bipod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_sa86_bipod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Mags
L["cod2019_sa87_mag_50.printname"] = string.format(mw19magtext.mag, "50")
L["cod2019_sa87_mag_50.compactname"] = string.format(mw19magtext.mags, "50")
L["cod2019_sa87_mag_50.description"] = string.format(mw19magtext.desc, "50", mw19ammotype["556"])

L["cod2019_sa87_mag_60.printname"] = string.format(mw19magtext.mag, "60")
L["cod2019_sa87_mag_60.compactname"] = string.format(mw19magtext.mags, "60")
L["cod2019_sa87_mag_60.description"] = string.format(mw19magtext.descl, "60", mw19ammotype["556"])

/////////////// Underbarrel
L["cod2019_sa86_grip_bipod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_sa86_grip_bipod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_sa86_grip_bipod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Stocks
L["cod2019_sa86_stock_tactical.printname"] = "XRK SA87 Lourd Crosse Pro"
L["cod2019_sa86_stock_tactical.compactname"] = "XRK Pro"
L["cod2019_sa86_stock_tactical.description"] = ARC9:GetPhrase("cod2019_aug_stock_heavy.description") or "Accessoire de crosse lourd stabilisant l'arme pendant la visée."

L["cod2019_sa86_stock_light.printname"] = "SA87 Ultraléger Creuse"
L["cod2019_sa86_stock_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_sa86_stock_light.description"] = ARC9:GetPhrase("cod2019_famas_stock_heavy.description") or "Crosse personnalisée évidée avec plaque de couche légère, préservant l'agilité pendant la visée."

L["cod2019_sa86_stock_stable.printname"] = "FORGE TAC CQB Appui-joue"
L["cod2019_sa86_stock_stable.compactname"] = "CQB Appui-joue"
L["cod2019_sa86_stock_stable.description"] = ARC9:GetPhrase("cod2019_famas_stock_tactical.description") or "Appui-joue tactique profilé pour le combat rapproché. Accélère l'acquisition des cibles."

//////////////////// M91
/////////////// Barrels
L["cod2019_m91_barrel_mid.printname"] = "M91 Forces spéciales"
L["cod2019_m91_barrel_mid.compactname"] = "FS"
L["cod2019_m91_barrel_mid.description"] = "Conçu pour améliorer la vitesse initiale et la portée avec le moins de poids supplémentaire possible."

L["cod2019_m91_barrel_short.printname"] = "M91 Infanterie"
L["cod2019_m91_barrel_short.compactname"] = "Infanterie"
L["cod2019_m91_barrel_short.description"] = "Conçu pour améliorer la mobilité, ce canon compact sacrifie la précision et la portée pour favoriser la vitesse et l'agilité."

L["cod2019_m91_barrel_long.printname"] = "M91 Lourd"
L["cod2019_m91_barrel_long.compactname"] = "Lourd"
L["cod2019_m91_barrel_long.description"] = "Conçu pour tenir une position, ce canon allongé améliore la vitesse initiale, la portée et la précision. Son poids supplémentaire réduit la mobilité."

/////////////// Underbarrel
L["cod2019_m91_grip_bipod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_m91_grip_bipod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_m91_grip_bipod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Magazine
L["cod2019_m91_mag_120.printname"] = string.format(mw19magtext.belt, "120")
L["cod2019_m91_mag_120.compactname"] = string.format(mw19magtext.mags, "120")
L["cod2019_m91_mag_120.description"] = string.format(mw19magtext.descbelt, "120", mw19ammotype["762"])

L["cod2019_m91_mag_150.printname"] = string.format(mw19magtext.belt, "150")
L["cod2019_m91_mag_150.compactname"] = string.format(mw19magtext.mags, "150")
L["cod2019_m91_mag_150.description"] = string.format(mw19magtext.descbeltl, "150", mw19ammotype["762"])

/////////////// Stocks
L["cod2019_m91_stock_medium.printname"] = "XRK Percuteur"
L["cod2019_m91_stock_medium.compactname"] = "Percuteur"
L["cod2019_m91_stock_medium.description"] = "Crosse hautes performances conçue pour engager rapidement les cibles."

//////////////////// MG34
/////////////// Barrels
L["cod2019_mg34_barrel_long.printname"] = "FSS Brute"
L["cod2019_mg34_barrel_long.compactname"] = "Brute"
L["cod2019_mg34_barrel_long.description"] = "Canon en acier massif à rayures polygonales, enveloppé d'acier chrome-molybdène-vanadium. Augmente la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_mg34_barrel_short.printname"] = "FSS Court"
L["cod2019_mg34_barrel_short.compactname"] = "Court"
L["cod2019_mg34_barrel_short.description"] = "Le canon modernisé le plus court du MG34 sacrifie la précision et la portée pour améliorer la vitesse et l'agilité."

L["cod2019_mg34_barrel_light.printname"] = "FSS Élite"
L["cod2019_mg34_barrel_light.compactname"] = "Élite"
L["cod2019_mg34_barrel_light.description"] = "Le canon léger à évidements usinés avec précision et alésage élargi supprime le poids superflu pour améliorer le maniement, avec une vitesse initiale réduite."

/////////////// Underbarrel
L["cod2019_mg34_grip_bipod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_mg34_grip_bipod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_mg34_grip_bipod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Magazine
L["cod2019_mg34_mag_75.printname"] = string.format(mw19magtext.belt, "75")
L["cod2019_mg34_mag_75.compactname"] = string.format(mw19magtext.mags, "75")
L["cod2019_mg34_mag_75.description"] = string.format(mw19magtext.descbelt, "75", mw19ammotype["792mauser"])

L["cod2019_mg34_mag_xmag.printname"] = string.format(mw19magtext.belt, "100")
L["cod2019_mg34_mag_xmag.compactname"] = string.format(mw19magtext.mags, "100")
L["cod2019_mg34_mag_xmag.description"] = string.format(mw19magtext.descbeltl, "100", mw19ammotype["792mauser"])

//////////////////// Holger-26
/////////////// Receiver
L["cod2019_holger_receiver_v2.printname"] = "Holger-556 Boîtier"
L["cod2019_holger_receiver_v2.compactname"] = "Holger-556"
L["cod2019_holger_receiver_v2.description"] = "Boîtier compact avec rail supérieur raccourci pour le Holger-26."

/////////////// Optics
L["cod2019_holger_scope_reflex.printname"] = "FSS Intégrée Reflex"
L["cod2019_holger_scope_reflex.compactname"] = "Reflex int."
L["cod2019_holger_scope_reflex.description"] = "Viseur reflex intégré personnalisé avec champ de vision dégagé pour rester concentré sur la cible."

L["cod2019_holger_scope_x4.printname"] = "Solozero K498 4.0x Intégrée"
L["cod2019_holger_scope_x4.compactname"] = "K498 int."
L["cod2019_holger_scope_x4.description"] = "Optique avancée à grossissement <color=100,255,100>4.0x</color> pour une excellente acquisition des cibles."

/////////////// Barrels
L["cod2019_holger_barrel_short.printname"] = "XRK Ultraléger"
L["cod2019_holger_barrel_short.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_holger_barrel_short.description"] = "Le canon raccourci et le garde-main léger réduisent le poids pour accélérer le maniement, avec une légère perte de portée."

L["cod2019_holger_barrel_spitfire.printname"] = "FTAC 8.98\" Crache-feu"
L["cod2019_holger_barrel_spitfire.compactname"] = "Crache-feu"
L["cod2019_holger_barrel_spitfire.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_short.description") or "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté au nettoyage des espaces confinés."

/////////////// Stocks
L["cod2019_holger_stock_heavy.printname"] = "FSS Ranger"
L["cod2019_holger_stock_heavy.compactname"] = "Ranger"
L["cod2019_holger_stock_heavy.description"] = ARC9:GetPhrase("mw19stockdesc.heavy") or "Crosse robuste stabilisant la visée pour les tirs de précision."

L["cod2019_holger_stock_light.printname"] = "FSS Infanterie"
L["cod2019_holger_stock_light.compactname"] = "Infanterie"
L["cod2019_holger_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.light") or "Crosse conçue pour améliorer l'agilité pendant la visée."

L["cod2019_holger_stock_tactical.printname"] = "XRK Axe"
L["cod2019_holger_stock_tactical.compactname"] = "Axe"
L["cod2019_holger_stock_tactical.description"] = "La base droite de cette crosse ergonomique équilibre parfaitement l'arme pour la lever et l'abaisser rapidement."

/////////////// Magazine
L["cod2019_holger_armag_30.printname"] = string.format(mw19magtext.mag, "30")
L["cod2019_holger_armag_30.compactname"] = string.format(mw19magtext.mags, "30")
L["cod2019_holger_armag_30.description"] = string.format(mw19magtext.descsmall, "30", mw19ammotype["556"])

//////////////////// Bruen Mk9
/////////////// Barrels
L["cod2019_bruenmk9_barrel_heavy.printname"] = "XRK Horizon 23,0 pouces"
L["cod2019_bruenmk9_barrel_heavy.compactname"] = "Horizon"
L["cod2019_bruenmk9_barrel_heavy.description"] = ARC9:GetPhrase("cod2019_m91_barrel_mid.description") or "Conçu pour améliorer la vitesse initiale et la portée avec le moins de poids supplémentaire possible."

L["cod2019_bruenmk9_barrel_long.printname"] = "XRK Sommet 26.8\""
L["cod2019_bruenmk9_barrel_long.compactname"] = "Sommet"
L["cod2019_bruenmk9_barrel_long.description"] = ARC9:GetPhrase("cod2019_bizon_barrel_mid.description") or "Canon robuste en acier augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

L["cod2019_bruenmk9_barrel_short.printname"] = "Bruen Para 18,0 pouces"
L["cod2019_bruenmk9_barrel_short.compactname"] = "Para"
L["cod2019_bruenmk9_barrel_short.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_short.description") or "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté au nettoyage des espaces confinés."

/////////////// Underbarrel
L["cod2019_bruenmk9_grip_bipod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_bruenmk9_grip_bipod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_bruenmk9_grip_bipod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Stocks
L["cod2019_bruenmk9_stock_vlight.printname"] = ARC9:GetPhrase("cod2019_akilo47_stockskel.printname") or "Squelettique Crosse"
L["cod2019_bruenmk9_stock_vlight.compactname"] = ARC9:GetPhrase("cod2019_m13_stock_light.compactname") or "Squelettique"
L["cod2019_bruenmk9_stock_vlight.description"] = ARC9:GetPhrase("mw19stockdesc.vlight") or "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée."

/////////////// Magazine
L["cod2019_bruenmk9_mag_200.printname"] = string.format(mw19magtext.belt, "200")
L["cod2019_bruenmk9_mag_200.compactname"] = string.format(mw19magtext.mags, "200")
L["cod2019_bruenmk9_mag_200.description"] = string.format(mw19magtext.descbeltl, "200", mw19ammotype["556"])

L["cod2019_bruenmk9_mag_60.printname"] = string.format(mw19magtext.mag, "60")
L["cod2019_bruenmk9_mag_60.compactname"] = string.format(mw19magtext.mags, "60")
L["cod2019_bruenmk9_mag_60.description"] = "Les chargeurs de <color=255,100,100>60 cartouches</color> de 5,56 OTAN emportent moins de munitions que les bandes standard, mais améliorent la mobilité et accélèrent fortement le rechargement."

//////////////////// FiNN LMG
/////////////// Barrels
L["cod2019_finn_heavy.printname"] = "XRK Pro Rayures"
L["cod2019_finn_heavy.compactname"] = "Rayures"
L["cod2019_finn_heavy.description"] = ARC9:GetPhrase("cod2019_grau556_barrel_heavy.description") or "Le manchon en alliage d'aluminium et le canon rayé polygonal en acier chrome-molybdène équilibrent parfaitement la portée et la mobilité."

L["cod2019_finn_barrel_default_adv.printname"] = "D'origine <color=189,225,169>Surcadencé</color>"
L["cod2019_finn_barrel_default_adv.compactname"] = "D'origine (A)"
L["cod2019_finn_barrel_default_adv.description"] = "Canon standard avec régulateur de gaz entièrement ouvert, maximisant la <color=255,255,100>cadence de tir</color>. Le tir soutenu peut rapidement surchauffer le canon."

L["cod2019_finn_barrel_long.printname"] = "XRK Longue portée Advantage"
L["cod2019_finn_barrel_long.compactname"] = "Longue portée"
L["cod2019_finn_barrel_long.description"] = "Canon entièrement caréné de 510 mm en acier chrome-molybdène, augmentant la vitesse initiale et améliorant fortement la précision."

L["cod2019_finn_heavy_adv.printname"] = "XRK Pro Twist <color=189,225,169>Surcadencé</color>"
L["cod2019_finn_heavy_adv.compactname"] = "Rayures (A)"
L["cod2019_finn_heavy_adv.description"] = "Le canon robuste XRK à rayures polygonales préserve la portée en mode surcadencé. Permet une <color=255,255,100>cadence de tir</color> maximale sans perdre d'efficacité à distance."

L["cod2019_finn_barrel_light.printname"] = "FTAC VC-8 Busard"
L["cod2019_finn_barrel_light.compactname"] = "Busard"
L["cod2019_finn_barrel_light.description"] = "Canon Forge Tac ultraléger avec manchon en aluminium usiné et alésage élargi, réduisant le poids pour améliorer le maniement au détriment de la vitesse initiale."

L["cod2019_finn_barrel_long_adv.printname"] = "XRK Longue portée <color=189,225,169>Surcadencé</color>"
L["cod2019_finn_barrel_long_adv.compactname"] = "Longue portée (A)"
L["cod2019_finn_barrel_long_adv.description"] = "Le canon le plus long disponible, réglé pour le mode surcadencé. Portée améliorée et <color=255,255,100>cadence de tir</color> exceptionnelle, avec une augmentation réduite du recul."

L["cod2019_finn_barrel_light_adv.printname"] = "FTAC VC-8 Harrier <color=189,225,169>Surcadencé</color>"
L["cod2019_finn_barrel_light_adv.compactname"] = "Busard (A)"
L["cod2019_finn_barrel_light_adv.description"] = "Canon léger et très maniable dont la <color=255,255,100>cadence de tir</color> est poussée à la limite par le réglage surcadencé du régulateur de gaz."

/////////////// Stocks
L["cod2019_finn_stock_heavy.printname"] = "XRK Citadelle"
L["cod2019_finn_stock_heavy.compactname"] = "Citadelle"
L["cod2019_finn_stock_heavy.description"] = ARC9:GetPhrase("mw19stockdesc.heavy") or "Crosse robuste stabilisant la visée pour les tirs de précision."

L["cod2019_finn_stock_light.printname"] = "XRK M309 Assaut avancé"
L["cod2019_finn_stock_light.compactname"] = "M309"
L["cod2019_finn_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.light") or "Crosse conçue pour améliorer l'agilité pendant la visée."

L["cod2019_finn_stock_saw.printname"] = "XRK Tronçonneuse"
L["cod2019_finn_stock_saw.compactname"] = "Tronçonneuse"
L["cod2019_finn_stock_saw.description"] = "Ces poignées combinées permettent des assauts très mobiles. Pour ceux qui privilégient une cadence élevée à la précision de chaque projectile."

/////////////// Magazine
L["cod2019_finn_mag_556_100.printname"] = "5.56 NATO 100-Bandes de cartouches"
L["cod2019_finn_mag_556_100.compactname"] = "5,56, 100 cart."
L["cod2019_finn_mag_556_100.description"] = string.format(mw19magtext.descbelt, "100", mw19ammotype["556"])

L["cod2019_finn_mag_ct.printname"] = "5.56 CT 75-Bandes de cartouches"
L["cod2019_finn_mag_ct.compactname"] = "5,56 CT, 75 cart."
L["cod2019_finn_mag_ct.description"] = "Les munitions légères <color=255,255,100>5,56 télescopées</color> accélèrent les déplacements et le maniement, au détriment de la vitesse des projectiles."

L["cod2019_finn_mag_ct_100.printname"] = "5.56 CT 100-Bandes de cartouches"
L["cod2019_finn_mag_ct_100.compactname"] = "5,56 CT, 100 cart."
L["cod2019_finn_mag_ct_100.description"] = "Les bandes allongées contiennent <color=100,255,100>100 cartouches</color> de <color=255,255,100>5,56 télescopées</color>, offrant davantage de munitions à portée réduite pour un poids plus faible."

//////////////////// RAAL MG
/////////////// Optics
L["cod2019_optic_raal_scope.printname"] = ARC9:GetPhrase("cod2019_holger_scope_x4.printname") or "Solozero K498 4.0x Intégrée"
L["cod2019_optic_raal_scope.compactname"] = ARC9:GetPhrase("cod2019_holger_scope_x4.compactname") or "K498 int."
L["cod2019_optic_raal_scope.description"] = ARC9:GetPhrase("cod2019_holger_scope_x4.description") or "Optique avancée à grossissement <color=100,255,100>4.0x</color> pour une excellente acquisition des cibles."

/////////////// Barrels
L["cod2019_raal_barrel_heavy.printname"] = "RAAL ArcForge 26,0 pouces"
L["cod2019_raal_barrel_heavy.compactname"] = "ArcForge"
L["cod2019_raal_barrel_heavy.description"] = "Canon robuste de 26 pouces en acier inoxydable à rayures polygonales, augmentant la vitesse initiale et la portée."

L["cod2019_raal_barrel_long.printname"] = "32.0\" RAAL Briseur de ligne"
L["cod2019_raal_barrel_long.compactname"] = "Bris. ligne"
L["cod2019_raal_barrel_long.description"] = "Ce puissant canon de 32 pouces augmente fortement la vitesse initiale et la portée."

L["cod2019_raal_barrel_light.printname"] = "25.0\" RAAL Triple pli léger"
L["cod2019_raal_barrel_light.compactname"] = "Triple pli"
L["cod2019_raal_barrel_light.description"] = "Canon de 25 pouces à enveloppe en aluminium, âme en titane et alésage doublé de chrome-molybdène, réduisant le poids et améliorant l'agilité."

/////////////// Muzzle
L["cod2019_raal_muzzle_mono.printname"] = "RAAL Monobloc"
L["cod2019_raal_muzzle_mono.compactname"] = "Monobloc"
L["cod2019_raal_muzzle_mono.description"] = ARC9:GetPhrase("cod2019_attach_muzzle_silencer02.description") or "Le noyau monolithique réduit davantage le bruit et augmente la portée. Son poids modéré réduit l'agilité."

/////////////// Stocks
L["cod2019_stock_raal_heavy.printname"] = "FSS Résistance"
L["cod2019_stock_raal_heavy.compactname"] = "Résistance"
L["cod2019_stock_raal_heavy.description"] = ARC9:GetPhrase("mw19stockdesc.heavy") or "Crosse robuste stabilisant la visée pour les tirs de précision."

L["cod2019_raal_stock_light.printname"] = "FTAC Bécasseau Pro"
L["cod2019_raal_stock_light.compactname"] = "Bécasseau"
L["cod2019_raal_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.light") or "Crosse conçue pour améliorer l'agilité pendant la visée."

L["cod2019_raal_stock_none.printname"] = "Folded Crosse"
L["cod2019_raal_stock_none.compactname"] = "Repliée"
L["cod2019_raal_stock_none.description"] = ARC9:GetPhrase("cod2019_an94_stock_none.description") or "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Replier la crosse augmente fortement la vitesse de déplacement."

L["cod2019_raal_stock_medium.printname"] = "FTAC Élévation"
L["cod2019_raal_stock_medium.compactname"] = "Élévation"
L["cod2019_raal_stock_medium.description"] = "Les multiples réglages permettent une personnalisation précise afin d'acquérir les cibles le plus rapidement possible."

/////////////// Underbarrel
L["cod2019_raal_grip_01.printname"] = "FFS Étreinte"
L["cod2019_raal_grip_01.compactname"] = "Étreinte"
L["cod2019_raal_grip_01.description"] = "Poignée latérale ergonomique offrant un excellent contrôle lors de l'acquisition des cibles."

L["cod2019_raal_grip_side_pmc.printname"] = "PMC Poignée"
L["cod2019_raal_grip_side_pmc.compactname"] = "PMC"
L["cod2019_raal_grip_side_pmc.description"] = "Poignée déportée conçue uniquement pour réduire le recul vertical et le relèvement du canon."

L["cod2019_raal_grip_side_fss.printname"] = "FFS Oblique"
L["cod2019_raal_grip_side_fss.compactname"] = "Oblique"
L["cod2019_raal_grip_side_fss.description"] = "La poignée avant déportée réduit le recul vertical et facilite la levée et l'abaissement de l'arme."

/////////////// Magazine
L["cod2019_raal_mag_xmag.printname"] = string.format(mw19magtext.belt, "150")
L["cod2019_raal_mag_xmag.compactname"] = string.format(mw19magtext.mags, "150")
L["cod2019_raal_mag_xmag.description"] = string.format(mw19magtext.descbelt, "150", mw19ammotype["338"])

L["cod2019_raal_mag_smag.printname"] = string.format(mw19magtext.belt, "50")
L["cod2019_raal_mag_smag.compactname"] = string.format(mw19magtext.mags, "50")
L["cod2019_raal_mag_smag.description"] = "Les courtes bandes de <color=255,100,100>50 cartouches</color> .338 Lapua Magnum avec boîtier de capacité réduite allègent l'arme pour améliorer la maniabilité."

//////////////////////// Marksman Rifles
//////////////////// EBR-14
/////////////// Barrels
L["cod2019_m14_barrel_mid.printname"] = "FORGE TAC Précision 20.0\""
L["cod2019_m14_barrel_mid.compactname"] = "20.0\""
L["cod2019_m14_barrel_mid.description"] = "Canon allongé augmentant la vitesse initiale et la portée, avec une légère augmentation du poids."

L["cod2019_m14_barrel_short.printname"] = "FORGE TAC Élite"
L["cod2019_m14_barrel_short.compactname"] = "Élite"
L["cod2019_m14_barrel_short.description"] = "L'acier de qualité militaire, les évidements usinés avec précision et l'alésage élargi réduisent le poids pour améliorer le maniement, au détriment de la vitesse initiale."

L["cod2019_m14_barrel_long.printname"] = "FORGE TAC Précision 22.0\""
L["cod2019_m14_barrel_long.compactname"] = "22.0\""
L["cod2019_m14_barrel_long.description"] = "Le canon le plus long disponible maximise la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

/////////////// Stocks
L["cod2019_ebr14_stock_heavy.printname"] = "FTAC Précision Appui-joue"
L["cod2019_ebr14_stock_heavy.compactname"] = "Précision"
L["cod2019_ebr14_stock_heavy.description"] = ARC9:GetPhrase("cod2019_aug_stock_heavy.description") or "Accessoire de crosse lourd stabilisant l'arme pendant la visée."

L["cod2019_ebr14_stock_vlight.printname"] = "FSS Pillard Châssis Pro"
L["cod2019_ebr14_stock_vlight.compactname"] = "Pro"
L["cod2019_ebr14_stock_vlight.description"] = "Le châssis modulaire avec poignée de pistolet Cronen et crosse tactique accélère l'acquisition des cibles et les déplacements."

L["cod2019_ebr14_stock_light.printname"] = "FTAC Léger Crosse"
L["cod2019_ebr14_stock_light.compactname"] = "Léger"
L["cod2019_ebr14_stock_light.description"] = "Crosse légère en matériau composite conçue pour améliorer l'agilité pendant la visée."

L["cod2019_m14_stock_ebr.printname"] = "FSS Raider Chassis Élite"
L["cod2019_m14_stock_ebr.compactname"] = "Élite"
L["cod2019_m14_stock_ebr.description"] = "Châssis modulaire avec poignée de pistolet Cronen et crosse ultralégère, améliorant la maniabilité au détriment de la stabilité."

/////////////// Magazine
L["cod2019_m14_mag_15.printname"] = string.format(mw19magtext.mag, "15")
L["cod2019_m14_mag_15.compactname"] = string.format(mw19magtext.mags, "15")
L["cod2019_m14_mag_15.description"] = string.format(mw19magtext.desc, "15", mw19ammotype["762"])

L["cod2019_m14_mag_20.printname"] = string.format(mw19magtext.mag, "20")
L["cod2019_m14_mag_20.compactname"] = string.format(mw19magtext.mags, "20")
L["cod2019_m14_mag_20.description"] = string.format(mw19magtext.descl, "20", mw19ammotype["762"])

//////////////////// MK2 Carbine
/////////////// Optics
L["cod2019_mk2_scope.printname"] = ARC9:GetPhrase("cod2019_optic_scope_mike14.printname") or "Lunette de précision"
L["cod2019_mk2_scope.compactname"] = ARC9:GetPhrase("cod2019_optic_scope_mike14.compactname") or "Précision"
L["cod2019_mk2_scope.description"] = ARC9:GetPhrase("cod2019_optic_scope_mike14.description") or "Lunette puissante à grossissement <color=100,255,100>4.4x</color> pour les affrontements à longue portée. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

/////////////// Barrels
L["cod2019_mk2_barrel_short.printname"] = "FSS 18.0\" D'origine"
L["cod2019_mk2_barrel_short.compactname"] = "18.0\""
L["cod2019_mk2_barrel_short.description"] = "Le canon de 18 pouces augmente légèrement la vitesse initiale et la portée avec très peu de poids supplémentaire."

L["cod2019_mk2_barrel_mid.printname"] = "FSS 20.0\" D'origine"
L["cod2019_mk2_barrel_mid.compactname"] = "20.0\""
L["cod2019_mk2_barrel_mid.description"] = "Le canon de 20 pouces équilibre l'augmentation de la vitesse initiale et du poids."

L["cod2019_mk2_barrel_long.printname"] = "FSS 24.0\" D'origine"
L["cod2019_mk2_barrel_long.compactname"] = "24.0\""
L["cod2019_mk2_barrel_long.description"] = "Le canon de 24 pouces maximise la vitesse initiale et la portée, mais réduit la mobilité."

/////////////// Stocks
L["cod2019_mk2_stock_heavy.printname"] = "Manchon à cartouches"
L["cod2019_mk2_stock_heavy.compactname"] = "Manchon"
L["cod2019_mk2_stock_heavy.description"] = "Emporte <color=100,255,100>6</color> cartouches supplémentaires. Le poids accru améliore légèrement la stabilité en visée."

L["cod2019_mk2_stock_medium.printname"] = "FSS MK2 Sport Appui-joue"
L["cod2019_mk2_stock_medium.compactname"] = "Sport"
L["cod2019_mk2_stock_medium.description"] = "Appui-joue réglable conçu pour accélérer l'acquisition des cibles."

L["cod2019_mk2_stock_tactical.printname"] = "FSS MK2 Précision Appui-joue"
L["cod2019_mk2_stock_tactical.compactname"] = "Précision"
L["cod2019_mk2_stock_tactical.description"] = "Appui-joue supplémentaire robuste offrant une excellente précision en visée."

L["cod2019_mk2_stock_light.printname"] = "MK2 Ultraléger Creuse"
L["cod2019_mk2_stock_light.compactname"] = ARC9:GetPhrase("cod2019_kilo141_stock_light.compactname") or "Ultraléger"
L["cod2019_mk2_stock_light.description"] = ARC9:GetPhrase("cod2019_famas_stock_heavy.description") or "Crosse personnalisée évidée avec plaque de couche légère, préservant l'agilité pendant la visée."

//////////////////// Kar98k
/////////////// Optics
L["cod2019_kar98k_scop.printname"] = ARC9:GetPhrase("cod2019_optic_scope_mike14.printname") or "Lunette de précision"
L["cod2019_kar98k_scop.compactname"] = ARC9:GetPhrase("cod2019_optic_scope_mike14.compactname") or "Précision"
L["cod2019_kar98k_scop.description"] = ARC9:GetPhrase("cod2019_optic_scope_mike14.description") or "Lunette puissante à grossissement <color=100,255,100>4.4x</color> pour les affrontements à longue portée. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

/////////////// Barrels
L["cod2019_kar98k_barrel_medium.printname"] = "Singuard Personnalisé 25.1\""
L["cod2019_kar98k_barrel_medium.compactname"] = "25.1\""
L["cod2019_kar98k_barrel_medium.description"] = "Canon lourd personnalisé de 25,1 pouces à rayures polygonales, équilibrant la vitesse initiale et le poids supplémentaires."

L["cod2019_kar98k_barrel_short.printname"] = "Singuard Personnalisé 21.2\""
L["cod2019_kar98k_barrel_short.compactname"] = "21.2\""
L["cod2019_kar98k_barrel_short.description"] = "Canon lourd personnalisé de 21,2 pouces à rayures polygonales, augmentant légèrement la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_kar98k_barrel_long.printname"] = "Singuard Personnalisé 27.6\""
L["cod2019_kar98k_barrel_long.compactname"] = "27.6\""
L["cod2019_kar98k_barrel_long.description"] = "Canon lourd personnalisé de 27,6 pouces à rayures polygonales, maximisant la vitesse initiale. Le poids supplémentaire réduit la mobilité."

/////////////// Underbarrel
L["cod2019_kar98k_grip_monopod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_kar98k_grip_monopod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_kar98k_grip_monopod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Stocks
L["cod2019_kar98k_stock_tactical.printname"] = "STVOL Précision Appui-joue"
L["cod2019_kar98k_stock_tactical.compactname"] = "Précision"
L["cod2019_kar98k_stock_tactical.description"] = ARC9:GetPhrase("cod2019_aug_stock_heavy.description") or "Accessoire de crosse lourd stabilisant l'arme pendant la visée."

L["cod2019_kar98k_stock_light.printname"] = "Creuse Crosse Mod"
L["cod2019_kar98k_stock_light.compactname"] = "Creuse"
L["cod2019_kar98k_stock_light.description"] = "Crosse évidée avec plaque de couche légère, préservant l'agilité du tireur pendant la visée."

L["cod2019_kar98k_stock_medium.printname"] = "FTAC Sport Appui-joue"
L["cod2019_kar98k_stock_medium.compactname"] = "Sport"
L["cod2019_kar98k_stock_medium.description"] = ARC9:GetPhrase("cod2019_famas_stock_tactical.description") or "Appui-joue tactique profilé pour le combat rapproché. Accélère l'acquisition des cibles."

//////////////////// Crossbow
/////////////// Optics
L["cod2019_crossbow_scope.printname"] = "XRK MidTrak 4.0x Lunette"
L["cod2019_crossbow_scope.compactname"] = "MidTrak"
L["cod2019_crossbow_scope.description"] = "La lunette puissante à grossissement <color=100,255,100>4.0x</color> transforme cette arbalète en arme précise à longue portée. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

L["cod2019_crossbow_scope_vz.printname"] = "XRK Maître de portée VZ"
L["cod2019_crossbow_scope_vz.compactname"] = "Maître de portée"
L["cod2019_crossbow_scope_vz.description"] = ARC9:GetPhrase("cod2019_optic_scope_vz.description") or "Lunette avancée à grossissement variable de <color=100,255,100>3.0x</color> à <color=100,255,100>6.1x</color> pour les longues distances. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

/////////////// Cables
L["cod2019_crossbow_wires_light.printname"] = "16-Strand Câble"
L["cod2019_crossbow_wires_light.compactname"] = "16S"
L["cod2019_crossbow_wires_light.description"] = "Le câble léger à tension réduite propulse les carreaux avec une excellente précision, à une vitesse plus faible."

L["cod2019_crossbow_wires_heavy.printname"] = "28-Strand Câble"
L["cod2019_crossbow_wires_heavy.compactname"] = "28S"
L["cod2019_crossbow_wires_heavy.description"] = "Le câble lourd à forte tension propulse les carreaux à une vitesse supérieure, mais avec moins de précision."

/////////////// Arms
L["cod2019_crossbow_limbs_heavy.printname"] = "XRK Tonnerre 200 Lb"
L["cod2019_crossbow_limbs_heavy.compactname"] = "Tonnerre"
L["cod2019_crossbow_limbs_heavy.description"] = "Branches de forte puissance, 200 livres, maximisant la vitesse des carreaux."

L["cod2019_crossbow_limbs_light.printname"] = "XRK Plume 100 Lb"
L["cod2019_crossbow_limbs_light.compactname"] = "Plume"
L["cod2019_crossbow_limbs_light.description"] = "Les branches légères propulsent les carreaux plus lentement, mais améliorent fortement l'agilité et le maniement."

L["cod2019_crossbow_limbs_tact.printname"] = "XRK Carbon Élite"
L["cod2019_crossbow_limbs_tact.compactname"] = "Carbone"
L["cod2019_crossbow_limbs_tact.description"] = "Les branches en fibre de carbone améliorent le maniement, avec une vitesse des carreaux légèrement réduite."

/////////////// Stocks
L["cod2019_crossbow_stock_heavy.printname"] = "FORGE TACT. Apex"
L["cod2019_crossbow_stock_heavy.compactname"] = "Apex"
L["cod2019_crossbow_stock_heavy.description"] = "Crosse lourde extrêmement stable, conçue spécialement pour les arbalètes."

L["cod2019_crossbow_stock_light.printname"] = "FORGE TACT. Fléchette CB"
L["cod2019_crossbow_stock_light.compactname"] = "Fléchette"
L["cod2019_crossbow_stock_light.description"] = "La crosse légère d'arbalète offre une excellente agilité en visée."

L["cod2019_crossbow_stock_tact.printname"] = "FORGE TACT. Trajectoire rapide"
L["cod2019_crossbow_stock_tact.compactname"] = "Trajectoire rapide"
L["cod2019_crossbow_stock_tact.description"] = "Crosse de compétition FSS conçue pour acquérir rapidement les cibles."

/////////////// Bolts
L["cod2019_ammo_crossbow_expl.printname"] = "FTAC Fury 20\" Carreaux"
L["cod2019_ammo_crossbow_expl.compactname"] = "Fureur"
-- L["cod2019_ammo_crossbow_expl.description"] = "Carbon bolts with <color=255,255,100>timed explosive tips</color>. Sticky tips deal less damage, but devastate targets on detonation. <color=255,100,100>Bolts can not be recovered</color>, and are undetectable by trophy systems."

L["cod2019_ammo_crossbow_gas.printname"] = "FTAC Venom 20\" Carreaux"
L["cod2019_ammo_crossbow_gas.compactname"] = "Venin"
L["cod2019_ammo_crossbow_gas.description"] = "Carreaux équipés de <color=255,255,100>cartouches de gaz lacrymogène sous pression</color> qui explosent à l'impact sur un corps. <color=255,100,100>Les carreaux déclenchés ne peuvent pas être récupérés</color> et ne sont pas détectés par les systèmes Trophy."

L["cod2019_ammo_crossbow_thermite.printname"] = "FTAC Backburn 20\" Carreaux"
L["cod2019_ammo_crossbow_thermite.compactname"] = "Brûlure"
L["cod2019_ammo_crossbow_thermite.description"] = "<color=255,255,100>Carreaux à pointe thermite</color> s'enflammant à l'impact, adhérant au métal et efficaces contre les véhicules. <color=255,100,100>Les carreaux ne peuvent pas être récupérés</color> et ne sont pas détectés par les systèmes Trophy."

//////////////////// SKS
/////////////// Optics
L["cod2019_optic_scope_sks.printname"] = "PU Lunette"
L["cod2019_optic_scope_sks.compactname"] = "PU"
L["cod2019_optic_scope_sks.description"] = ARC9:GetPhrase("cod2019_optic_scope_mike14.description") or "Lunette puissante à grossissement <color=100,255,100>4.4x</color> pour les affrontements à longue portée. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

/////////////// Barrels
L["cod2019_sks_barrel_heavy.printname"] = "FTAC Repère"
L["cod2019_sks_barrel_heavy.compactname"] = "Repère"
L["cod2019_sks_barrel_heavy.description"] = ARC9:GetPhrase("cod2019_grau556_barrel_heavy.description") or "Le manchon en alliage d'aluminium et le canon rayé polygonal en acier chrome-molybdène équilibrent parfaitement la portée et la mobilité."

L["cod2019_sks_barrel_short.printname"] = "FSS Para 16 pouces"
L["cod2019_sks_barrel_short.compactname"] = "Para"
L["cod2019_sks_barrel_short.description"] = "Ce canon compact FSS est une version personnalisée du canon classique de SKS parachutiste. Adapté aux tirs de précision en mouvement."

L["cod2019_sks_barrel_long.printname"] = "FSS M59/66 22 pouces"
L["cod2019_sks_barrel_long.compactname"] = "M59/66"
L["cod2019_sks_barrel_long.description"] = "Interprétation moderne FSS du canon de précision yougoslave classique. Ce canon de 22 pouces augmente fortement la vitesse initiale et la portée."

/////////////// Stocks
L["cod2019_sks_stock_heavy.printname"] = "Crosse de fusil SKS"
L["cod2019_sks_stock_heavy.compactname"] = "SKS"
L["cod2019_sks_stock_heavy.description"] = "Crosse traditionnelle offrant un excellent contrôle en visée, au détriment de la mobilité."

L["cod2019_sks_stock_medium.printname"] = "FTAC Chasseur-Reconnaissance"
L["cod2019_sks_stock_medium.compactname"] = "Chasseur-Reconnaissance"
L["cod2019_sks_stock_medium.description"] = "Adaptateur de crosse occidental conçu pour améliorer la précision en visée."

L["cod2019_sks_stock_none.printname"] = ARC9:GetPhrase("cod2019_725_stock_none.printname") or "Scié Crosse"
L["cod2019_sks_stock_none.compactname"] = ARC9:GetPhrase("cod2019_725_stock_none.compactname") or "Scié"
L["cod2019_sks_stock_none.description"] = "La modification idéale pour tirer en mouvement lorsque l'agilité compte davantage que la précision. Scier la crosse augmente fortement la vitesse de déplacement."

/////////////// Magazine
L["cod2019_sks_mag_30.printname"] = string.format(mw19magtext.mag, "30")
L["cod2019_sks_mag_30.compactname"] = string.format(mw19magtext.mags, "30")
L["cod2019_sks_mag_30.description"] = string.format(mw19magtext.desc, "30", mw19ammotype["762soviet"])

L["cod2019_sks_mag_10.printname"] = string.format(mw19magtext.mag, "10")
L["cod2019_sks_mag_10.compactname"] = string.format(mw19magtext.mags, "10")
L["cod2019_sks_mag_10.description"] = string.format(mw19magtext.descsmall, "10", mw19ammotype["762soviet"])

//////////////////// SP-R 208
/////////////// Optics
L["cod2019_optic_scope_spr208.printname"] = "Solozero SP-R 28 mm"
L["cod2019_optic_scope_spr208.compactname"] = "SP-R"
L["cod2019_optic_scope_spr208.description"] = ARC9:GetPhrase("cod2019_optic_scope_mike14.description") or "Lunette puissante à grossissement <color=100,255,100>4.4x</color> pour les affrontements à longue portée. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

/////////////// Barrels
L["cod2019_spr208_barrel_heavy.printname"] = "ZLR VeraTwist 9,6"
L["cod2019_spr208_barrel_heavy.compactname"] = "VeraTwist"
L["cod2019_spr208_barrel_heavy.description"] = "Canon en acier inoxydable à rayures polygonales chromées, avec un pas de 1:9,6 adapté aux projectiles lourds. Améliore fortement la vitesse initiale et la portée."

L["cod2019_spr208_barrel_short.printname"] = "ZLR Aspic"
L["cod2019_spr208_barrel_short.compactname"] = "Aspic"
L["cod2019_spr208_barrel_short.description"] = "Canon ZLR ultraléger de 16,5 pouces en fibre de carbone, pour les attaques rapides à courte portée."

L["cod2019_spr208_barrel_long.printname"] = "SP-R 26 pouces"
L["cod2019_spr208_barrel_long.compactname"] = "SP-R"
L["cod2019_spr208_barrel_long.description"] = "Le canon profilé de 26 pouces Sloan Precision améliore la vitesse initiale et la portée létale de l'arme."

L["cod2019_spr208_barrel_sil.printname"] = "XRK 208 Dragon"
L["cod2019_spr208_barrel_sil.compactname"] = "Dragon"
L["cod2019_spr208_barrel_sil.description"] = "Le <color=255,255,100>silencieux intégré</color> robuste à noyau monolithique augmente la vitesse initiale tout en conservant une faible signature sonore."

/////////////// Stocks
L["cod2019_spr208_stock_sniper.printname"] = "ZLR SP-R Superviseur"
L["cod2019_spr208_stock_sniper.compactname"] = "Superviseur"
L["cod2019_spr208_stock_sniper.description"] = "La répartition parfaitement équilibrée du poids offre la meilleure stabilité et le meilleur contrôle du recul disponibles."

L["cod2019_spr208_stock_tac.printname"] = "FSS Virtuose Pro"
L["cod2019_spr208_stock_tac.compactname"] = "Virtuose"
L["cod2019_spr208_stock_tac.description"] = "Le châssis entièrement en aluminium FSS et la crosse entièrement réglable offrent la précision et la robustesse nécessaires pour enchaîner des tirs précis en mouvement."

L["cod2019_spr208_stock_skel.printname"] = "XRK SP-LÉGER 208 Éclair"
L["cod2019_spr208_stock_skel.compactname"] = "Éclair"
L["cod2019_spr208_stock_skel.description"] = "Le châssis de remplacement XRK offre une mobilité maximale avec ce système de fusil de précision ultraléger, robuste et durable."

L["cod2019_spr208_stock_heavy.printname"] = "XRK SP-TACT. 208 Ultime"
L["cod2019_spr208_stock_heavy.compactname"] = "Ultime"
L["cod2019_spr208_stock_heavy.description"] = "Le corps en titane usiné, la crosse ergonomique de compétition et le manchon ajouré en aluminium permettent d'acquérir les cibles avec une vitesse et une précision remarquables."

/////////////// Magazine
L["cod2019_spr208_mag_10.printname"] = string.format(mw19magtext.mag, "10")
L["cod2019_spr208_mag_10.compactname"] = string.format(mw19magtext.mags, "10")
L["cod2019_spr208_mag_10.description"] = string.format(mw19magtext.desc, "10", mw19ammotype["300"])

L["cod2019_spr208_mag_norma.printname"] = ".300 Norma Mag 5-R Chargeurs"
L["cod2019_spr208_mag_norma.compactname"] = "5 cart. .300"
L["cod2019_spr208_mag_norma.description"] = "Chargeurs de 5 cartouches <color=255,255,100>.300 Norma Mag</color> aux performances balistiques supérieures, offrant une trajectoire plus tendue et une portée accrue."

L["cod2019_spr208_mag_lapua.printname"] = ".338 Lapua Mag 5-R Chargeurs"
L["cod2019_spr208_mag_lapua.compactname"] = "5 cart. .338"
L["cod2019_spr208_mag_lapua.description"] = "Les puissantes munitions de 250 grains <color=255,255,100>.338 Lapua Mag</color> infligent davantage de dégâts à toutes les distances."

/////////////// Bolt
L["cod2019_spr208_bolt_light.printname"] = "Sloan KR-600 Plume"
L["cod2019_spr208_bolt_light.compactname"] = "Plume"
L["cod2019_spr208_bolt_light.description"] = "Une âme en aluminium gainée de titane et un levier évidé rendent cette culasse extrêmement rapide."

L["cod2019_spr208_bolt_heavy.printname"] = "Sloan KR-800 Œil précis"
L["cod2019_spr208_bolt_heavy.compactname"] = "Œil précis"
L["cod2019_spr208_bolt_heavy.description"] = "Cet ensemble en chrome-molybdène usiné avec précision, doté d'une âme en tungstène, permet un réarmement très maîtrisé pour enchaîner des tirs précis."

L["mw19_bolt_stat_speed"] = "Rechamber Rapide"
L["mw19_bolt_stat_stability"] = "Rechamber Stabilité"

//////////////////////// Sniper Rifles
//////////////////// Dragunov
/////////////// Barrels
L["cod2019_svd_barrel_mid.printname"] = "510mm Compact Canon"
L["cod2019_svd_barrel_mid.compactname"] = "Compact"
L["cod2019_svd_barrel_mid.description"] = "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté aux tirs de précision en mouvement."

L["cod2019_svd_barrel_long.printname"] = "660m Allongé Canon"
L["cod2019_svd_barrel_long.compactname"] = "Allongé"
L["cod2019_svd_barrel_long.description"] = "Canon allongé améliorant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

/////////////// Underbarrel
L["cod2019_dragunov_grip_bipod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_dragunov_grip_bipod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_dragunov_grip_bipod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Stocks
L["cod2019_dragunov_stock_heavy.printname"] = "FTAC Chasseur-Reconnaissance"
L["cod2019_dragunov_stock_heavy.compactname"] = "Chasseur-Reconnaissance"
L["cod2019_dragunov_stock_heavy.description"] = ARC9:GetPhrase("cod2019_sks_stock_heavy.description") or "Crosse traditionnelle offrant un excellent contrôle en visée, au détriment de la mobilité."

L["cod2019_dragunov_stock_vlight.printname"] = ARC9:GetPhrase("cod2019_akilo47_stockskel.printname") or "Squelettique Crosse"
L["cod2019_dragunov_stock_vlight.compactname"] = ARC9:GetPhrase("cod2019_m13_stock_light.compactname") or "Squelettique"
L["cod2019_dragunov_stock_vlight.description"] = ARC9:GetPhrase("mw19stockdesc.vlight") or "La crosse ultralégère accélère le maniement de l'arme et les déplacements, au détriment de la stabilité en visée."

L["cod2019_dragunov_stock_light.printname"] = "VLK Léger Crosse"
L["cod2019_dragunov_stock_light.compactname"] = "Léger"
L["cod2019_dragunov_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.light") or "Crosse conçue pour améliorer l'agilité pendant la visée."

L["cod2019_dragunov_stock_medium.printname"] = "FTAC Traqueur-Reconnaissance"
L["cod2019_dragunov_stock_medium.compactname"] = "Traqueur-S."
L["cod2019_dragunov_stock_medium.description"] = "Adaptateur de crosse occidental conçu pour accélérer l'acquisition des cibles."

/////////////// Magazine
L["cod2019_svd_mag_15.printname"] = string.format(mw19magtext.mag, "15")
L["cod2019_svd_mag_15.compactname"] = string.format(mw19magtext.mags, "15")
L["cod2019_svd_mag_15.description"] = string.format(mw19magtext.desc, "15", mw19ammotype["762mmr"])

L["cod2019_svd_mag_20.printname"] = string.format(mw19magtext.mag, "20")
L["cod2019_svd_mag_20.compactname"] = string.format(mw19magtext.mags, "20")
L["cod2019_svd_mag_20.description"] = string.format(mw19magtext.descl, "20", mw19ammotype["762mmr"])

//////////////////// HDR
/////////////// Barrels
L["cod2019_hdr_barrel_long.printname"] = "HDR Pro 26,9 pouces"
L["cod2019_hdr_barrel_long.compactname"] = "26.9\""
L["cod2019_hdr_barrel_long.description"] = "Canon allongé augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, au détriment de l'agilité."

L["cod2019_hdr_barrel_mid.printname"] = "26.0\" Bull Canon"
L["cod2019_hdr_barrel_mid.compactname"] = "26.0\""
L["cod2019_hdr_barrel_mid.description"] = "Ce canon massif offre un contrôle du recul et une stabilité maximaux, au détriment de la mobilité et de la vitesse des projectiles."

L["cod2019_hdr_barrel_short.printname"] = "17.2\" Bull Canon"
L["cod2019_hdr_barrel_short.compactname"] = "17.2\""
L["cod2019_hdr_barrel_short.description"] = "Canon cylindrique renforcé robuste, réduisant le recul et stabilisant les tirs, au détriment de la vitesse des projectiles et de la mobilité."

/////////////// Underbarrel
L["cod2019_hdr_grip_bipod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_hdr_grip_bipod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_hdr_grip_bipod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Stocks
L["cod2019_hdr_stock_heavy.printname"] = ARC9:GetPhrase("cod2019_dragunov_stock_medium.printname") or "FTAC Traqueur-Reconnaissance"
L["cod2019_hdr_stock_heavy.compactname"] = ARC9:GetPhrase("cod2019_dragunov_stock_medium.compactname") or "Traqueur-S."
L["cod2019_hdr_stock_heavy.description"] = "Version de précision de la crosse Traqueur, conçue pour accélérer l'acquisition des cibles."

L["cod2019_hdr_stock_medium.printname"] = "FTAC Chasseur-Reconnaissance"
L["cod2019_hdr_stock_medium.compactname"] = "Chasseur-Reconnaissance"
L["cod2019_hdr_stock_medium.description"] = "Version de précision de la crosse Chasseur, conçue pour améliorer la précision en visée."

L["cod2019_hdr_stock_light.printname"] = "FSS Nomad Crosse"
L["cod2019_hdr_stock_light.compactname"] = "Nomade"
L["cod2019_hdr_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.light") or "Crosse conçue pour améliorer l'agilité pendant la visée."

L["cod2019_hdr_stock_vheavy.printname"] = "FTAC Champion"
L["cod2019_hdr_stock_vheavy.compactname"] = "Champion"
L["cod2019_hdr_stock_vheavy.description"] = ARC9:GetPhrase("mw19stockdesc.vheavy") or "La crosse la plus stable disponible offre un contrôle exceptionnel en visée, au détriment de la mobilité."

/////////////// Magazine
L["cod2019_hdr_mag_7.printname"] = string.format(mw19magtext.mag, "7")
L["cod2019_hdr_mag_7.compactname"] = string.format(mw19magtext.mags, "7")
L["cod2019_hdr_mag_7.description"] = string.format(mw19magtext.desc, "7", mw19ammotype["127x108"])

L["cod2019_hdr_mag_9.printname"] = string.format(mw19magtext.mag, "9")
L["cod2019_hdr_mag_9.compactname"] = string.format(mw19magtext.mags, "9")
L["cod2019_hdr_mag_9.description"] = string.format(mw19magtext.descl, "9", mw19ammotype["127x108"])

//////////////////// AX-50
/////////////// Barrels
L["cod2019_ax50_barrel_mid.printname"] = "Singuard Arms Pro"
L["cod2019_ax50_barrel_mid.compactname"] = "Pro"
L["cod2019_ax50_barrel_mid.description"] = "Canon personnalisé en vanadium à rayures polygonales, augmentant la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_ax50_barrel_short.printname"] = "17.0\" D'origine Canon"
L["cod2019_ax50_barrel_short.compactname"] = "17,0 pouces F"
L["cod2019_ax50_barrel_short.description"] = ARC9:GetPhrase("cod2019_svd_barrel_mid.description") or "Canon court et compact sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté aux tirs de précision en mouvement."

L["cod2019_ax50_barrel_long.printname"] = "32.0\" D'origine Canon"
L["cod2019_ax50_barrel_long.compactname"] = "32,0 pouces F"
L["cod2019_ax50_barrel_long.description"] = "Canon allongé augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

/////////////// Underbarrel
L["cod2019_ax50_bipod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_ax50_bipod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_ax50_bipod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Stocks
L["cod2019_ax50_stock_heavy.printname"] = "Singuard Arms Tireur d'élite"
L["cod2019_ax50_stock_heavy.compactname"] = "Tireur d'élite"
L["cod2019_ax50_stock_heavy.description"] = ARC9:GetPhrase("mw19stockdesc.heavy") or "Crosse robuste stabilisant la visée pour les tirs de précision."

L["cod2019_ax50_stock_light.printname"] = "Singuard Arms Evader"
L["cod2019_ax50_stock_light.compactname"] = "Esquive"
L["cod2019_ax50_stock_light.description"] = ARC9:GetPhrase("mw19stockdesc.light") or "Crosse conçue pour améliorer l'agilité pendant la visée."

L["cod2019_ax50_stock_medium.printname"] = "Singuard Arms Assassin"
L["cod2019_ax50_stock_medium.compactname"] = "Assassin"
L["cod2019_ax50_stock_medium.description"] = "Crosse tactique conçue pour acquérir et engager rapidement les cibles."

/////////////// Magazine
L["cod2019_ax50_mag_7.printname"] = string.format(mw19magtext.mag, "7")
L["cod2019_ax50_mag_7.compactname"] = string.format(mw19magtext.mags, "7")
L["cod2019_ax50_mag_7.description"] = string.format(mw19magtext.desc, "7", mw19ammotype["50bmg"])

L["cod2019_ax50_mag_9.printname"] = string.format(mw19magtext.mag, "9")
L["cod2019_ax50_mag_9.compactname"] = string.format(mw19magtext.mags, "9")
L["cod2019_ax50_mag_9.description"] = string.format(mw19magtext.descl, "9", mw19ammotype["50bmg"])

//////////////////// Rytec AMR
/////////////// Barrels
L["cod2019_rytec_barrel_long.printname"] = "FTAC Sept alignés"
L["cod2019_rytec_barrel_long.compactname"] = "Sept"
L["cod2019_rytec_barrel_long.description"] = "Canon allongé de 777 mm augmentant la vitesse initiale et la portée. Le canon lourd P7 en acier inoxydable doublé de chrome-molybdène stabilise les tirs, au détriment de l'agilité."

L["cod2019_rytec_barrel_short.printname"] = "FTAC 448mm Dictateur"
L["cod2019_rytec_barrel_short.compactname"] = "Dictateur"
L["cod2019_rytec_barrel_short.description"] = "Le canon FTAC de 448 mm en titane-cobalt sacrifie la précision et la portée pour améliorer la vitesse et l'agilité."

L["cod2019_rytec_barrel_heavy.printname"] = "XRK Messager"
L["cod2019_rytec_barrel_heavy.compactname"] = "Messager"
L["cod2019_rytec_barrel_heavy.description"] = ARC9:GetPhrase("cod2019_hdr_barrel_mid.description")

/////////////// Underbarrel
L["cod2019_rytec_bipod.printname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.printname") or "Bipied"
L["cod2019_rytec_bipod.compactname"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.compactname") or "Bipied"
L["cod2019_rytec_bipod.description"] = ARC9:GetPhrase("cod2019_grips_bipod_alt.description") or "Pieds stabilisateurs améliorant le contrôle de l'arme lors du tir depuis le sol."

/////////////// Muzzle
L["cod2019_rytec_muzzle_brake.printname"] = "XRK Frein lourd"
L["cod2019_rytec_muzzle_brake.compactname"] = "Lourd"
L["cod2019_rytec_muzzle_brake.description"] = "Les évents basse pression inclinés à 45 degrés dirigent les gaz vers l'arrière pour réduire fortement le recul extrême du Rytec."

L["cod2019_rytec_muzzle_silencer.printname"] = "Rytec AMR Silencieux"
L["cod2019_rytec_muzzle_silencer.compactname"] = "AMR S."
L["cod2019_rytec_muzzle_silencer.description"] = "Silencieux multicalibre réduisant fortement la signature sonore et augmentant la vitesse initiale. Son poids modérément accru réduit l'agilité."

/////////////// Stocks
L["cod2019_rytec_stock_heavy.printname"] = "XRK Mastodonte"
L["cod2019_rytec_stock_heavy.compactname"] = "Mastodonte"
L["cod2019_rytec_stock_heavy.description"] = "Crosse fixe robuste offrant une excellente stabilité en visée."

L["cod2019_rytec_stock_light.printname"] = "FTAC Randonneur"
L["cod2019_rytec_stock_light.compactname"] = "Randonneur"
L["cod2019_rytec_stock_light.description"] = "Crosse ultralégère en matériau composite améliorant les déplacements pendant la visée."

L["cod2019_rytec_stock_stable.printname"] = "STOVL Tac-Revêtement"
L["cod2019_rytec_stock_stable.compactname"] = "Tac-Revêtement"
L["cod2019_rytec_stock_stable.description"] = "Revêtement d'appui-joue tactique oriental profilé pour le combat rapproché. Accélère l'acquisition des cibles."

/////////////// Magazine
L["cod2019_rytec_mag_explosive.printname"] = "2.5x59mm Explosif 5-R Mag"
L["cod2019_rytec_mag_explosive.compactname"] = "5 cart. E."
L["cod2019_rytec_mag_explosive.description"] = "Kit de conversion pour projectiles <color=255,255,100>explosifs de 25x59mm</color>. Vitesse initiale réduite, mais suffisante pour échapper aux systèmes Trophy. La charge à faible puissance peut provoquer un <color=255,100,100>démembrement</color>."

L["cod2019_rytec_mag_thermite.printname"] = "Chargeur thermite 2.5x59mm, 5 cart."
L["cod2019_rytec_mag_thermite.compactname"] = "5 cart. T."
L["cod2019_rytec_mag_thermite.description"] = "Kit de conversion pour grenades <color=255,255,100>thermite de 25x59mm</color>. Lents mais précis, ces projectiles à fusée courte incinèrent la cible à environ 2 260 °C."

//////////////////////// Handguns
//////////////////// Universal
/////////////// Trigger
L["cod2019_trigger_light.printname"] = "Léger Détente"
L["cod2019_trigger_light.compactname"] = "Léger"
L["cod2019_trigger_light.description"] = "Détente très sensible offrant la cadence de tir maximale. Moins stable que la détente d'origine."

L["cod2019_trigger_heavy.printname"] = "Lourd Duty Détente"
L["cod2019_trigger_heavy.compactname"] = "Lourd"
L["cod2019_trigger_heavy.description"] = "Détente souple avec départ tardif, permettant des tirs stables à une cadence réduite."

L["cod2019_trigger_match.printname"] = "Qualité compétition Détente"
L["cod2019_trigger_match.compactname"] = "Compétition"
L["cod2019_trigger_match.description"] = "Détente de haute précision offrant une cadence accrue et des tirs stables en visée. Moins précise au jugé."

//////////////////// X16
/////////////// Barrels
L["cod2019_x16_slide_light.printname"] = "Singuard Arms Featherweight"
L["cod2019_x16_slide_light.compactname"] = "Poids plume"
L["cod2019_x16_slide_light.description"] = "La glissière ajourée et le canon à large alésage réduisent le poids pour accélérer le maniement, avec une légère perte de portée."

L["cod2019_x16_slide_heavy.printname"] = "Vanguard Élite"
L["cod2019_x16_slide_heavy.compactname"] = "Élite"
L["cod2019_x16_slide_heavy.description"] = "La glissière lourde de dotation militaire offre une excellente stabilité. Le canon allongé à rayures polygonales maximise la portée de l'arme."

L["cod2019_x16_slide_slong.printname"] = "Singuard Arms Advantage"
L["cod2019_x16_slide_slong.compactname"] = "Avantage"
L["cod2019_x16_slide_slong.description"] = "La glissière allongée augmente légèrement la vitesse initiale et la portée. Sa construction légère ajoute peu de poids."

/////////////// Magazine
L["cod2019_x16_mag_17.printname"] = string.format(mw19magtext.mag, "17")
L["cod2019_x16_mag_17.compactname"] = string.format(mw19magtext.mags, "17")
L["cod2019_x16_mag_17.description"] = string.format(mw19magtext.desc, "17", mw19ammotype["45acp"])

L["cod2019_x16_mag_xmag2.printname"] = string.format(mw19magtext.mag, "26")
L["cod2019_x16_mag_xmag2.compactname"] = string.format(mw19magtext.mags, "26")
L["cod2019_x16_mag_xmag2.description"] = string.format(mw19magtext.descl, "26", mw19ammotype["45acp"])

/////////////// Pistol Grips
L["cod2019_x16_stock.printname"] = "X16 Crosse"
L["cod2019_x16_stock.compactname"] = "Crosse"
L["cod2019_x16_stock.description"] = "La crosse stabilise la visée et facilite le contrôle du recul pendant la visée."

//////////////////// 1911
/////////////// Barrels
L["cod2019_m1911_slide_short.printname"] = ".45 Compact"
L["cod2019_m1911_slide_short.compactname"] = "Compact"
L["cod2019_m1911_slide_short.description"] = "La glissière compacte améliore légèrement la vitesse et l'agilité, avec une incidence minimale sur la stabilité."

L["cod2019_m1911_slide_long.printname"] = ".45 Qualité compétition"
L["cod2019_m1911_slide_long.compactname"] = "Compétition G."
L["cod2019_m1911_slide_long.description"] = "La glissière allongée améliore la vitesse initiale et la portée, avec une légère augmentation du poids."

L["cod2019_m1911_slide_heavy.printname"] = "1911 Traqueur"
L["cod2019_m1911_slide_heavy.compactname"] = "Traqueur"
L["cod2019_m1911_slide_heavy.description"] = "Canon lourd à rayures polygonales augmentant légèrement la vitesse initiale et la portée. La glissière évidée limite le poids supplémentaire."

/////////////// Muzzle
L["cod2019_1911_muzzle.printname"] = "Frein de bouche"
L["cod2019_1911_muzzle.compactname"] = "Frein"
L["cod2019_1911_muzzle.description"] = "Redirige les gaz vers l'extérieur pour stabiliser l'arme et mieux contrôler le tir soutenu."

/////////////// Magazine
L["cod2019_m1911_mag_10.printname"] = string.format(mw19magtext.mag, "10")
L["cod2019_m1911_mag_10.compactname"] = string.format(mw19magtext.mags, "10")
L["cod2019_m1911_mag_10.description"] = string.format(mw19magtext.desc, "10", mw19ammotype["45acp"])

L["cod2019_m1911_mag_15.printname"] = string.format(mw19magtext.mag, "15")
L["cod2019_m1911_mag_15.compactname"] = string.format(mw19magtext.mags, "15")
L["cod2019_m1911_mag_15.description"] = string.format(mw19magtext.descl, "15", mw19ammotype["45acp"])

//////////////////// .357
/////////////// Optics
L["cod2019_optic_scope_357.printname"] = "Lockwood Lunette pour pistolet"
L["cod2019_optic_scope_357.compactname"] = "Lockwood"
L["cod2019_optic_scope_357.description"] = "La lunette puissante à grossissement <color=100,255,100>4.0x</color> transforme ce pistolet en arme précise à longue portée. <color=255,100,100>Le reflet de la lunette est visible par les ennemis.</color>"

/////////////// Barrels
L["cod2019_357_barrel_01.printname"] = ".357 Canon court"
L["cod2019_357_barrel_01.compactname"] = "Canon court"
L["cod2019_357_barrel_01.description"] = "Canon de 3 pouces sacrifiant la précision et la portée pour améliorer la vitesse et l'agilité. Adapté aux affrontements rapprochés."

L["cod2019_357_barrel_02.printname"] = "Silverfield Ordnance .357"
L["cod2019_357_barrel_02.compactname"] = "Silverfield"
L["cod2019_357_barrel_02.description"] = "Canon lourd à rayures polygonales augmentant légèrement la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_357_barrel_long.printname"] = ".357 Long"
L["cod2019_357_barrel_long.compactname"] = "Long"
L["cod2019_357_barrel_long.description"] = ARC9:GetPhrase("cod2019_725_barrel_long.description") or "Canon allongé augmentant la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

/////////////// Magazine
L["cod2019_357_mag_snakeshot.printname"] = "Chevrotine"
L["cod2019_357_mag_snakeshot.compactname"] = "Chevrotine"
L["cod2019_357_mag_snakeshot.description"] = "Cartouches remplies de chevrotine."

L["cod2019_357_mag_snakeshot2.printname"] = ARC9:GetPhrase("cod2019_357_mag_snakeshot.printname") or "Chevrotine"
L["cod2019_357_mag_snakeshot2.compactname"] = ARC9:GetPhrase("cod2019_357_mag_snakeshot.compactname") or "Chevrotine"
L["cod2019_357_mag_snakeshot2.description"] = ARC9:GetPhrase("cod2019_357_mag_snakeshot.description") or "Cartouches remplies de chevrotine."

/////////////// Pistol Grip
L["cod2019_357_grip_stock.printname"] = "Lockwood .357 Personnalisé Crosse"
L["cod2019_357_grip_stock.compactname"] = ARC9:GetPhrase("cod2019_model680_stock_wood.compactname") or "Lockwood"
L["cod2019_357_grip_stock.description"] = "La crosse en bois massif offre un champ de visée supérieur et stable."

L["cod2019_357_grip_stock_light.printname"] = "FSS Raider Crosse"
L["cod2019_357_grip_stock_light.compactname"] = "Pillard"
L["cod2019_357_grip_stock_light.description"] = "La crosse en polymère fournit une plate-forme de visée stable sans trop réduire la mobilité."

//////////////////// M19
/////////////// Barrels
L["cod2019_m19_slide_ext.printname"] = "XRK L Super"
L["cod2019_m19_slide_ext.compactname"] = "Super"
L["cod2019_m19_slide_ext.description"] = "La glissière lourde offre une excellente stabilité. Le canon allongé à rayures polygonales maximise la portée de l'arme."

L["cod2019_m19_slide_light.printname"] = "XRK V Allongé"
L["cod2019_m19_slide_light.compactname"] = "Allongé"
L["cod2019_m19_slide_light.description"] = "La glissière allongée augmente légèrement la vitesse initiale et la portée. Sa construction légère ajoute peu de poids."

L["cod2019_m19_slide_vented.printname"] = "A9-16 Léger"
L["cod2019_m19_slide_vented.compactname"] = "A9-16"
L["cod2019_m19_slide_vented.description"] = "Le canon à large alésage et la glissière légère améliorent le maniement, au détriment de la vitesse initiale."

/////////////// Magazine
L["cod2019_m19_mag_21.printname"] = string.format(mw19magtext.mag, "21")
L["cod2019_m19_mag_21.compactname"] = string.format(mw19magtext.mags, "21")
L["cod2019_m19_mag_21.description"] = string.format(mw19magtext.desc, "21", mw19ammotype["919"])

L["cod2019_m19_mag_ext2.printname"] = string.format(mw19magtext.mag, "32")
L["cod2019_m19_mag_ext2.compactname"] = string.format(mw19magtext.mags, "32")
L["cod2019_m19_mag_ext2.description"] = string.format(mw19magtext.descl, "32", mw19ammotype["919"])

//////////////////// .50 GS
/////////////// Barrels
L["cod2019_50gs_barrel_ext.printname"] = "FORGE TAC Allongé"
L["cod2019_50gs_barrel_ext.compactname"] = "Allongé"
L["cod2019_50gs_barrel_ext.description"] = "Le canon légèrement allongé augmente la vitesse initiale et la portée avec peu de poids supplémentaire."

L["cod2019_50gs_barrel_ext2.printname"] = "FORGE TACT. Exécuteur"
L["cod2019_50gs_barrel_ext2.compactname"] = "Exécuteur"
L["cod2019_50gs_barrel_ext2.description"] = "La glissière très allongée maximise la vitesse initiale et la portée. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

/////////////// Magazine
L["cod2019_50gs_mag_10.printname"] = string.format(mw19magtext.mag, "10")
L["cod2019_50gs_mag_10.compactname"] = string.format(mw19magtext.mags, "10")
L["cod2019_50gs_mag_10.description"] = string.format(mw19magtext.desc, "10", mw19ammotype["50p"])

L["cod2019_50gs_mag_13.printname"] = string.format(mw19magtext.mag, "13")
L["cod2019_50gs_mag_13.compactname"] = string.format(mw19magtext.mags, "13")
L["cod2019_50gs_mag_13.description"] = string.format(mw19magtext.descl, "13", mw19ammotype["50p"])

//////////////////// Renetti
/////////////// Barrels
L["cod2019_renetti_slide_light.printname"] = "Mk1 Compétition"
L["cod2019_renetti_slide_light.compactname"] = "Compétition"
L["cod2019_renetti_slide_light.description"] = "La glissière ajourée, le large alésage et le canon cannelé réduisent le poids pour accélérer le maniement, avec une légère perte de portée."

L["cod2019_renetti_slide_long.printname"] = "Mk1 Allongé"
L["cod2019_renetti_slide_long.compactname"] = "Allongé"
L["cod2019_renetti_slide_long.description"] = ARC9:GetPhrase("cod2019_x16_slide_heavy.description") or "La glissière lourde de dotation militaire offre une excellente stabilité. Le canon allongé à rayures polygonales maximise la portée de l'arme."

L["cod2019_renetti_slide_auto.printname"] = "Mk3 Rafale Mod"
L["cod2019_renetti_slide_auto.compactname"] = "Rafale"
L["cod2019_renetti_slide_auto.description"] = "Cette conversion personnalisée comprend un canon robuste en acier inoxydable, une glissière Mk3 et un mécanisme de détente avancé permettant une rafale très rapide de 3 coups."

/////////////// Muzzle
L["cod2019_renetti_muzzle.printname"] = "Desperado Pro Compensateur"
L["cod2019_renetti_muzzle.compactname"] = "Desperado"
L["cod2019_renetti_muzzle.description"] = ARC9:GetPhrase("cod2019_muzzle_compensator.description") or "Évacue les gaz vers le haut pour réduire fortement le relèvement du canon."

/////////////// Stocks
L["cod2019_renetti_stock.printname"] = "FTAC SATUS CS-3"
L["cod2019_renetti_stock.compactname"] = "CS-3"
L["cod2019_renetti_stock.description"] = "La crosse tactique stabilise la visée et améliore le contrôle du recul sans trop réduire la mobilité."

L["cod2019_renetti_foregrip.printname"] = "FTAC G-X"
L["cod2019_renetti_foregrip.compactname"] = "G-X"
L["cod2019_renetti_foregrip.description"] = "La poignée avant seule facilite le contrôle du recul sans réduire la vitesse de déplacement ni la stabilité."

L["cod2019_renetti_stock_grip.printname"] = "FTAC SATUS CS-X"
L["cod2019_renetti_stock_grip.compactname"] = "CS-X"
L["cod2019_renetti_stock_grip.description"] = "La combinaison de crosse et poignée avant tactiques offre une plate-forme de tir extrêmement stable."

/////////////// Magazine
L["cod2019_renetti_mag_xmag.printname"] = string.format(mw19magtext.mag, "21")
L["cod2019_renetti_mag_xmag.compactname"] = string.format(mw19magtext.mags, "21")
L["cod2019_renetti_mag_xmag.description"] = string.format(mw19magtext.desc, "21", mw19ammotype["919"])

L["cod2019_renetti_mag_xmaglrg.printname"] = string.format(mw19magtext.mag, "27")
L["cod2019_renetti_mag_xmaglrg.compactname"] = string.format(mw19magtext.mags, "27")
L["cod2019_renetti_mag_xmaglrg.description"] = string.format(mw19magtext.descl, "27", mw19ammotype["919"])

/////////////// Pistol Grips
L["cod2019_renetti_rg_01.printname"] = "XRK Pro Poignée"
L["cod2019_renetti_rg_01.compactname"] = "Pro"
L["cod2019_renetti_rg_01.description"] = "La poignée de pistolet ergonomique maintient fermement l'arme en main. Excellent contrôle du recul, au détriment de la stabilité en visée."

L["cod2019_renetti_rg_02.printname"] = "XRK Rapide Poignée"
L["cod2019_renetti_rg_02.compactname"] = "Rapide"
L["cod2019_renetti_rg_02.description"] = "La poignée de pistolet tactique facilite le contrôle pendant les manœuvres rapides. Moins stable, mais très agile."

//////////////////// Sykov
/////////////// Barrels
L["cod2019_sykov_slide_light.printname"] = "SBB 105 mm"
L["cod2019_sykov_slide_light.compactname"] = "SBB"
L["cod2019_sykov_slide_light.description"] = "La glissière Svet Bochka du Sykov améliore le maniement, au détriment de la vitesse initiale."

L["cod2019_sykov_slide_silencer.printname"] = "SSL 308 mm"
L["cod2019_sykov_slide_silencer.compactname"] = "SSL"
L["cod2019_sykov_slide_silencer.description"] = "La glissière Skrytyy Lisa du Sykov, à <color=255,255,100>silencieux monolithique</color> intégré, conserve la discrétion de l'arme et augmente la portée pour les assauts furtifs à longue distance."

L["cod2019_sykov_slide_auto.printname"] = "Sorokin 140 mm auto"
L["cod2019_sykov_slide_auto.compactname"] = "Auto"
L["cod2019_sykov_slide_auto.description"] = "La glissière robuste en acier inoxydable et le mécanisme de détente modifié permettent le tir <color=255,255,100>entièrement automatique</color>."

/////////////// Trigger
L["cod2019_sykov_trigger_light.printname"] = "Léger Simple action"
L["cod2019_sykov_trigger_light.compactname"] = "Léger SA"
L["cod2019_sykov_trigger_light.description"] = "Détente légère réglée en <color=255,255,100>simple action</color> pour un tir extrêmement réactif. Ralentit légèrement le maniement de l'arme."

L["cod2019_sykov_trigger_heavy.printname"] = "Lourd Double action"
L["cod2019_sykov_trigger_heavy.compactname"] = "Lourd DA"
L["cod2019_sykov_trigger_heavy.description"] = "Le mode double action et la détente lourde permettent un maniement plus rapide de l'arme."

L["cod2019_sykov_trigger_match.printname"] = "Léger Double action"
L["cod2019_sykov_trigger_match.compactname"] = "Léger DA"
L["cod2019_sykov_trigger_match.description"] = "La détente légère de haute précision offre une cadence accrue et des tirs stables en double action. Moins précise au jugé."

/////////////// Stocks
L["cod2019_sykov_stock_light.printname"] = "PP-Squelette"
L["cod2019_sykov_stock_light.compactname"] = "Squelette"
L["cod2019_sykov_stock_light.description"] = "La crosse ultralégère Pistolet-Pulemet stabilise la visée et améliore le contrôle du recul sans trop réduire la mobilité."

L["cod2019_sykov_stock_heavy.printname"] = "PP-Karabin"
L["cod2019_sykov_stock_heavy.compactname"] = "Karabin"
L["cod2019_sykov_stock_heavy.description"] = "La crosse lourde Pistolet-Pulemet offre la meilleure stabilité en visée et le meilleur contrôle du recul disponibles."

/////////////// Magazine
L["cod2019_sykov_mag_xmag.printname"] = string.format(mw19magtext.mag, "20")
L["cod2019_sykov_mag_xmag.compactname"] = string.format(mw19magtext.mags, "20")
L["cod2019_sykov_mag_xmag.description"] = string.format(mw19magtext.desc, "20", mw19ammotype["918"])

L["cod2019_sykov_mag_drum.printname"] = string.format(mw19magtext.drum, "80")
L["cod2019_sykov_mag_drum.compactname"] = string.format(mw19magtext.mags, "80")
L["cod2019_sykov_mag_drum.description"] = string.format(mw19magtext.descdrum, "80", mw19ammotype["918"])

/////////////// Pistol Grips
L["cod2019_sykov_grip_01.printname"] = "VLK Spetznaz"
L["cod2019_sykov_grip_01.compactname"] = "Spetznaz"
L["cod2019_sykov_grip_01.description"] = "Poignée de qualité militaire équilibrée pour un maniement détendu et maîtrisé. Stabilise l'arme et la visée."

L["cod2019_sykov_grip_02.printname"] = "VLK Prizrak"
L["cod2019_sykov_grip_02.compactname"] = "Prizrak"
L["cod2019_sykov_grip_02.description"] = "Conçu pour faciliter le contrôle pendant les manœuvres rapides. Moins stable, mais très agile."

L["cod2019_sykov_grip_03.printname"] = "VLK Elita"
L["cod2019_sykov_grip_03.compactname"] = "Elita"
L["cod2019_sykov_grip_03.description"] = "La poignée de pistolet ergonomique maintient fermement l'arme en main. Excellent contrôle du recul, au détriment de la stabilité en visée."

//////////////////////// Knives
//////////////////// Combat Knife
/////////////// Models
L["cod2019_knifemodel"] = "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v2.printname"] = "Fendeur d'atomes"
L["cod2019_knife_model_v2.compactname"] = "Fend. atomes"
L["cod2019_knife_model_v2.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v3.printname"] = "Pointe noire"
-- L["cod2019_knife_model_v3.compactname"] = "Blackspike"
L["cod2019_knife_model_v3.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v4.printname"] = "Silence bleu"
L["cod2019_knife_model_v4.compactname"] = "Sil. bleu"
L["cod2019_knife_model_v4.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v5.printname"] = "Couteau de plongée"
L["cod2019_knife_model_v5.compactname"] = "Plongée"
L["cod2019_knife_model_v5.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v6.printname"] = "Haut les mains"
-- L["cod2019_knife_model_v6.compactname"] = "Hold Up"
L["cod2019_knife_model_v6.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v7.printname"] = "Fendeur d'atomes"
L["cod2019_knife_model_v7.compactname"] = "Fend. atomes"
L["cod2019_knife_model_v7.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v8.printname"] = "Acier neuf"
L["cod2019_knife_model_v8.compactname"] = "Acier neuf"
L["cod2019_knife_model_v8.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v9.printname"] = "Artériel"
-- L["cod2019_knife_model_v9.compactname"] = "Arterial"
L["cod2019_knife_model_v9.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v10.printname"] = "Stalactite"
-- L["cod2019_knife_model_v10.compactname"] = "Icicle"
L["cod2019_knife_model_v10.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v11.printname"] = "Tailleur de pierre"
L["cod2019_knife_model_v11.compactname"] = "Tail. pierre"
L["cod2019_knife_model_v11.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v12.printname"] = "Cutter"
-- L["cod2019_knife_model_v12.compactname"] = "Boxcutter"
L["cod2019_knife_model_v12.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v13.printname"] = "Négociation"
L["cod2019_knife_model_v13.compactname"] = "Négoc."
L["cod2019_knife_model_v13.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v14.printname"] = "Lettre de sang"
L["cod2019_knife_model_v14.compactname"] = "L. de sang"
L["cod2019_knife_model_v14.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v15.printname"] = "Conquistador"
L["cod2019_knife_model_v15.compactname"] = "Conquist."
L["cod2019_knife_model_v15.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v17.printname"] = "Phlébotome"
-- L["cod2019_knife_model_v17.compactname"] = "Sandfly"
L["cod2019_knife_model_v17.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v19.printname"] = "Le silencieux"
L["cod2019_knife_model_v19.compactname"] = "Silencieux"
L["cod2019_knife_model_v19.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v20.printname"] = "Faux"
-- L["cod2019_knife_model_v20.compactname"] = "Scythe"
L["cod2019_knife_model_v20.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v21.printname"] = "Dainsleif"
-- L["cod2019_knife_model_v21.compactname"] = "Dainsleif"
L["cod2019_knife_model_v21.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v22.printname"] = "Espionnage"
-- L["cod2019_knife_model_v22.compactname"] = "Espionage"
L["cod2019_knife_model_v22.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v23.printname"] = "Danse fantôme"
L["cod2019_knife_model_v23.compactname"] = "D. fantôme"
L["cod2019_knife_model_v23.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v24.printname"] = "Râpe"
-- L["cod2019_knife_model_v24.compactname"] = "Rasp"
L["cod2019_knife_model_v24.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v25.printname"] = "Serment tacite"
L["cod2019_knife_model_v25.compactname"] = "S. tacite"
L["cod2019_knife_model_v25.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v26.printname"] = "Chisholm"
-- L["cod2019_knife_model_v26.compactname"] = "Chisholm"
L["cod2019_knife_model_v26.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v27.printname"] = "Lame crânienne"
L["cod2019_knife_model_v27.compactname"] = "L. crânienne"
L["cod2019_knife_model_v27.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v28.printname"] = "Fendeur"
L["cod2019_knife_model_v28.compactname"] = "Fendeur"
L["cod2019_knife_model_v28.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v29.printname"] = "Vieux copain"
L["cod2019_knife_model_v29.compactname"] = "V. copain"
L["cod2019_knife_model_v29.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v30.printname"] = "Prééminence"
L["cod2019_knife_model_v30.compactname"] = "Préémin."
L["cod2019_knife_model_v30.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v31.printname"] = "Tondeuse"
L["cod2019_knife_model_v31.compactname"] = "Tondeuse"
L["cod2019_knife_model_v31.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v32.printname"] = "Cure-dent"
L["cod2019_knife_model_v32.compactname"] = "Cure-dent"
L["cod2019_knife_model_v32.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v33.printname"] = "Serment de sang"
L["cod2019_knife_model_v33.compactname"] = "S. de sang"
L["cod2019_knife_model_v33.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v34.printname"] = "Veilleuse"
L["cod2019_knife_model_v34.compactname"] = "Veilleuse"
L["cod2019_knife_model_v34.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v37.printname"] = "Rasage de près"
L["cod2019_knife_model_v37.compactname"] = "Rasage"
L["cod2019_knife_model_v37.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v39.printname"] = "Sacrifice"
-- L["cod2019_knife_model_v39.compactname"] = "Sacrifice"
L["cod2019_knife_model_v39.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v40.printname"] = "Affaires en suspens"
L["cod2019_knife_model_v40.compactname"] = "Suspens"
L["cod2019_knife_model_v40.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v41.printname"] = "Clou de cercueil"
L["cod2019_knife_model_v41.compactname"] = "Clou cerc."
L["cod2019_knife_model_v41.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v42.printname"] = "Traitement thermique"
L["cod2019_knife_model_v42.compactname"] = "Trait. therm."
L["cod2019_knife_model_v42.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v43.printname"] = "Renarde"
L["cod2019_knife_model_v43.compactname"] = "Renarde"
L["cod2019_knife_model_v43.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v44.printname"] = "Prisonnier 627"
L["cod2019_knife_model_v44.compactname"] = "P627"
L["cod2019_knife_model_v44.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v45.printname"] = "Ortie piquante"
L["cod2019_knife_model_v45.compactname"] = "Ortie"
L["cod2019_knife_model_v45.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v46.printname"] = "Pitoyable"
-- L["cod2019_knife_model_v46.compactname"] = "Pitiful"
L["cod2019_knife_model_v46.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v47.printname"] = "Radieux"
-- L["cod2019_knife_model_v47.compactname"] = "Beamish"
L["cod2019_knife_model_v47.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v48.printname"] = "Pétard"
L["cod2019_knife_model_v48.compactname"] = "Pétard"
L["cod2019_knife_model_v48.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v49.printname"] = "Surin"
-- L["cod2019_knife_model_v49.compactname"] = "Shivvie"
L["cod2019_knife_model_v49.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v54.printname"] = "Innocence perdue"
L["cod2019_knife_model_v54.compactname"] = "I. perdue"
L["cod2019_knife_model_v54.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v61.printname"] = "Solstice d'été"
L["cod2019_knife_model_v61.compactname"] = "Solstice"
L["cod2019_knife_model_v61.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v62.printname"] = "Cutter"
L["cod2019_knife_model_v62.compactname"] = "Cutter"
L["cod2019_knife_model_v62.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v63.printname"] = "Ciel nocturne"
L["cod2019_knife_model_v63.compactname"] = "C. nocturne"
L["cod2019_knife_model_v63.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v64.printname"] = "Péchés anciens"
L["cod2019_knife_model_v64.compactname"] = "P. anciens"
L["cod2019_knife_model_v64.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v65.printname"] = "Dandere"
-- L["cod2019_knife_model_v65.compactname"] = "Dandere"
L["cod2019_knife_model_v65.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v66.printname"] = "Thytistor"
-- L["cod2019_knife_model_v66.compactname"] = "Thytistor"
L["cod2019_knife_model_v66.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v67.printname"] = "Impasse"
-- L["cod2019_knife_model_v67.compactname"] = "Stalemate"
L["cod2019_knife_model_v67.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v68.printname"] = "Baiser de vipère"
L["cod2019_knife_model_v68.compactname"] = "B. de vipère"
L["cod2019_knife_model_v68.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v69.printname"] = "Bain de sang"
L["cod2019_knife_model_v69.compactname"] = "B. de sang"
L["cod2019_knife_model_v69.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v70.printname"] = "Phlébotomiste"
L["cod2019_knife_model_v70.compactname"] = "Phléb."
L["cod2019_knife_model_v70.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v71.printname"] = "Velorum"
-- L["cod2019_knife_model_v71.compactname"] = "Velorum"
L["cod2019_knife_model_v71.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

L["cod2019_knife_model_v72.printname"] = "Auxiliaire"
-- L["cod2019_knife_model_v72.compactname"] = "Auxiliary"
L["cod2019_knife_model_v72.description"] = ARC9:GetPhrase("cod2019_knifemodel") or "Modifie l'apparence de l'arme.\nModification purement <color=255,255,100>esthétique</color>."

