-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/common/localization/mw19attsuo_fr.lua
L = {} -- English by Moka

//////////////////////////////////////////////////////////////////////
////////////////////////////////////////// Notes
--[[
Everything in this file contains localizations that are NOT from MW19. These can be translated via 
community contributions while the official ones are to strictly use strings from MW19, either
typed by hand or using an OCR.
--]]
//////////////////////////////////////////////////////////////////////
///////////////////////////// Attachments
//////////////////// Optics
-- Picatinny Rails
L["cod2019_optic_picatinny.printname"] = "Sur rail Support de viseur"
L["cod2019_optic_picatinny.compactname"] = "Viseur M."
L["cod2019_optic_picatinny.description"] = "Adaptateur sur rail conçu pour installer un viseur reflex de secours à profil bas."

L["cod2019_optic_riser.printname"] = "Rail plat Rehausse"
L["cod2019_optic_riser.compactname"] = "Rail plat"
L["cod2019_optic_riser.description"] = "Adaptateur rehausseur à rail plat permettant de monter un viseur plus haut."

L["cod2019_optic_riser2.printname"] = "Rail plat Rehausse (Profil bas)"
L["cod2019_optic_riser2.compactname"] = "Rail plat LP"
L["cod2019_optic_riser2.description"] = "Petite rehausse à rail plat conçue pour installer des optiques de taille réduite."

-- Reflex
L["cod2019_optic_reflex_west05.printname"] = "Cronen Élite Reflex"
L["cod2019_optic_reflex_west05.compactname"] = "Cronen Élite"
L["cod2019_optic_reflex_west05.description"] = ARC9:GetPhrase("cod2019_optic_aimop.description") or "Viseur reflex d'origine occidentale. Améliore la précision."

L["cod2019_optic_slima.printname"] = "Viseur reflex Solozero K498"
L["cod2019_optic_slima.compactname"] = "K498"
L["cod2019_optic_slima.description"] = ARC9:GetPhrase("cod2019_optic_reflex_west02.description") or "Viseur holographique avancé d'origine américaine."

L["cod2019_optic_flip_nydar.printname"] = "Viseur reflex Corp Defence"
L["cod2019_optic_flip_nydar.compactname"] = "Corp Def."
L["cod2019_optic_flip_nydar.description"] = ARC9:GetPhrase("cod2019_optic_aimop.description") or "Viseur reflex d'origine occidentale. Améliore la précision."

-- Scopes
L["cod2019_optic_hybrid_west02_thermal.printname"] = "4.0x Flip Thermique"
L["cod2019_optic_hybrid_west02_thermal.compactname"] = "Therm. basc."
L["cod2019_optic_hybrid_west02_thermal.description"] = "Lunette thermique longue portée <color=100,255,100>4.0x</color> basculant manuellement vers un viseur holographique pour les courtes distances." -- Part Merc Thermal Optic desc

//////////////////// Underbarrel
L["cod2019_grips_tactical.printname"] = "Force spéciale Poignée avant"
L["cod2019_grips_tactical.compactname"] = "Force spéciale"
L["cod2019_grips_tactical.description"] = ARC9:GetPhrase("cod2019_angled_tactical.description") or "Poignée avant profilée offrant un excellent contrôle lors de l'acquisition des cibles."

///////// Weapons
L["cod2019_attach_m203.printname"] = "M203 40 MM"
L["cod2019_attach_m203.compactname"] = "M203"
L["cod2019_attach_m203.description"] = "Lance-grenades monté sous le canon."

L["cod2019_kilo141_ubgl.printname"] = ARC9:GetPhrase("cod2019_attach_m203.printname") or "M203 40 MM"
L["cod2019_kilo141_ubgl.compactname"] = ARC9:GetPhrase("cod2019_attach_m203.compactname") or "M203"
L["cod2019_kilo141_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_fal_ubgl.printname"] = ARC9:GetPhrase("cod2019_attach_m203.printname") or "M203 40 MM"
L["cod2019_fal_ubgl.compactname"] = ARC9:GetPhrase("cod2019_attach_m203.compactname") or "M203"
L["cod2019_fal_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_m4a1_ubgl.printname"] = ARC9:GetPhrase("cod2019_attach_m203.printname") or "M203 40 MM"
L["cod2019_m4a1_ubgl.compactname"] = ARC9:GetPhrase("cod2019_attach_m203.compactname") or "M203"
L["cod2019_m4a1_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_famas_ubgl.printname"] = ARC9:GetPhrase("cod2019_attach_m203.printname") or "M203 40 MM"
L["cod2019_famas_ubgl.compactname"] = ARC9:GetPhrase("cod2019_attach_m203.compactname") or "M203"
L["cod2019_famas_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_oden_ubgl.printname"] = ARC9:GetPhrase("cod2019_attach_m203.printname") or "M203 40 MM"
L["cod2019_oden_ubgl.compactname"] = ARC9:GetPhrase("cod2019_attach_m203.compactname") or "M203"
L["cod2019_oden_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_m13_ubgl.printname"] = ARC9:GetPhrase("cod2019_attach_m203.printname") or "M203 40 MM"
L["cod2019_m13_ubgl.compactname"] = ARC9:GetPhrase("cod2019_attach_m203.compactname") or "M203"
L["cod2019_m13_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_scar_ubgl.printname"] = "FN 40GL 40 MM"
L["cod2019_scar_ubgl.compactname"] = "FN 40GL"
L["cod2019_scar_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_ak47_ubgl.printname"] = "GP25 40 MM"
L["cod2019_ak47_ubgl.compactname"] = "GP25"
L["cod2019_ak47_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_ram7_ubgl.printname"] = ARC9:GetPhrase("cod2019_attach_m203.printname") or "M203 40 MM"
L["cod2019_ram7_ubgl.compactname"] = ARC9:GetPhrase("cod2019_attach_m203.compactname") or "M203"
L["cod2019_ram7_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_grau_ubgl.printname"] = ARC9:GetPhrase("cod2019_attach_m203.printname") or "M203 40 MM"
L["cod2019_grau_ubgl.compactname"] = ARC9:GetPhrase("cod2019_attach_m203.compactname") or "M203"
L["cod2019_grau_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_cr56_ubgl.printname"] = ARC9:GetPhrase("cod2019_attach_m203.printname") or "M203 40 MM"
L["cod2019_cr56_ubgl.compactname"] = ARC9:GetPhrase("cod2019_attach_m203.compactname") or "M203"
L["cod2019_cr56_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

L["cod2019_an94_ubgl.printname"] = ARC9:GetPhrase("cod2019_attach_m203.printname") or "M203 40 MM"
L["cod2019_an94_ubgl.compactname"] = ARC9:GetPhrase("cod2019_attach_m203.compactname") or "M203"
L["cod2019_an94_ubgl.description"] = ARC9:GetPhrase("cod2019_attach_m203.description") or "Lance-grenades monté sous le canon."

-- Shotgun
L["cod2019_kilo141_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_kilo141_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_kilo141_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_fal_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_fal_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_fal_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_m4a1_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_m4a1_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_m4a1_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_famas_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_famas_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_famas_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_oden_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_oden_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_oden_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_m13_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_m13_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_m13_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_scar_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_scar_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_scar_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_ak47_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_ak47_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_ak47_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_ram7_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_ram7_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_ram7_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_grau_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_grau_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_grau_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_cr56_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_cr56_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_cr56_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

L["cod2019_an94_ubgl_shotgun.printname"] = ARC9:GetPhrase("cod2019_attach_shotgun.printname") or "Auxiliaire calibre 12"
L["cod2019_an94_ubgl_shotgun.compactname"] = ARC9:GetPhrase("cod2019_attach_shotgun.compactname") or "Auxiliaire cal. 12"
L["cod2019_an94_ubgl_shotgun.description"] = ARC9:GetPhrase("cod2019_attach_shotgun.description") or "Le <color=100,255,100>fusil à pompe</color> sous le canon, à tir unique, constitue une arme de secours fiable pour les affrontements rapprochés."

//////////////////// Stocks
L["cod2019_xm4_stock.printname"] = "Colt Type III"
L["cod2019_xm4_stock.compactname"] = "Type III"
L["cod2019_xm4_stock.description"] = ARC9:GetPhrase("mw19stockdesc.medium") or "Crosse tactique profilée pour le combat rapproché. Permet d'acquérir les cibles plus rapidement."

///////////////// Tubes
L["cod2019_stock_tube_light.printname"] = "Léger Tube de crosse"
L["cod2019_stock_tube_light.compactname"] = "Léger"
L["cod2019_stock_tube_light.description"] = "Tube de crosse léger en aluminium permettant l'installation de crosses de remplacement."

L["cod2019_stock_tube_medium.printname"] = "FSS CQ Tube de crosse"
L["cod2019_stock_tube_medium.compactname"] = "FSS CQ"
L["cod2019_stock_tube_medium.description"] = "Tube de crosse tactique profilé permettant l'installation de crosses de remplacement."

L["cod2019_stock_tube_singuard.printname"] = "Singuard Branches Tube de crosse"
L["cod2019_stock_tube_singuard.compactname"] = "Singuard"
L["cod2019_stock_tube_singuard.description"] = ARC9:GetPhrase("cod2019_stock_tube_light.description") or "Tube de crosse léger en aluminium permettant l'installation de crosses de remplacement."

L["cod2019_stock_tube_padded.printname"] = "Rembourré Tube de crosse"
L["cod2019_stock_tube_padded.compactname"] = "Rembourré"
L["cod2019_stock_tube_padded.description"] = "Tube de crosse léger avec rembourrage souple. <color=255,100,100>Ne permet pas l'installation d'une crosse</color>."

//////////////////// Charms
///////////////// Items
L["cod2019_cosmetic_killcounter.printname"] = "Gun Screen (Compteur d'éliminations)"
L["cod2019_cosmetic_killcounter.compactname"] = ARC9:GetPhrase("charm_gs_killcounter.compactname") or "ÉLIM."
L["cod2019_cosmetic_killcounter.description"] = ARC9:GetPhrase("charm_gs_killcounter.description") or "Dispositif comptabilisant les éliminations effectuées avec votre arme."

L["cod2019_cosmetic_clock.printname"] = "Gun Screen (Time HORLOGE)"
L["cod2019_cosmetic_clock.compactname"] = ARC9:GetPhrase("charm_gs_clock.compactname") or "HORLOGE"
L["cod2019_cosmetic_clock.description"] = ARC9:GetPhrase("charm_gs_clock.description") or "Dispositif affichant l'heure réelle."

L["cod2019_cosmetic_sticker.printname"] = "Gun Screen (Autocollant)"
L["cod2019_cosmetic_sticker.compactname"] = ARC9:GetPhrase("charm_gs_sticker.compactname") or "AUTOCOLLANT"
L["cod2019_cosmetic_sticker.description"] = ARC9:GetPhrase("charm_gs_sticker.description") or "Dispositif permettant d'appliquer un autocollant personnalisé sur son écran."

///////////////// Internal Strings
L["cod2019_killcounter_kills"] = "ÉLIMINATIONS"
L["cod2019_killcounter_none"] = "S.O."

///////////////////////////// Weapon-specific Attachments
-- Copied from original file
mw19ammotype = {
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

mw19magtext = {
	mag = "Chargeurs de %s cartouches", -- Kilo 141, Mag 1-2
	mags = "%s cart.",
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

//////////////////////// Assault Rifles
//////////////////// FAL
/////////////// Receivers
L["cod2019_fal_body_v2.printname"] = "Lisse Dominateur"
L["cod2019_fal_body_v2.compactname"] = "Dominateur"
L["cod2019_fal_body_v2.description"] = "Boîtier alternatif <color=255,255,100>esthétique</color> pour le FAL."

/////////////// Stock
L["cod2019_fal_stock_v2.printname"] = ARC9:GetPhrase("cod2019_fal_body_v2.printname") or "Lisse Dominateur"
L["cod2019_fal_stock_v2.compactname"] = ARC9:GetPhrase("cod2019_fal_body_v2.compactname") or "Dominateur"
L["cod2019_fal_stock_v2.description"] = "Crosse alternative <color=255,255,100>esthétique</color> pour le FAL."

//////////////////// M4A1
/////////////// Barrels
L["cod2019_m4a1_barrel_v4.printname"] = "XRK 14.5\" Manchon de carabine"
L["cod2019_m4a1_barrel_v4.compactname"] = "Carabine"
L["cod2019_m4a1_barrel_v4.description"] = ARC9:GetPhrase("cod2019_m4a1_barrel_v3.description") or "Le manchon léger et le canon à large alésage réduisent le poids pour améliorer le maniement, au détriment de la vitesse initiale."

/////////////// Optics
L["cod2019_m4_carryhandle.printname"] = "Vieux fidèle"
L["cod2019_m4_carryhandle.compactname"] = "V. fidèle"
L["cod2019_m4_carryhandle.description"] = "Poignée de transport de style M16, purement <color=175,175,255>esthétique</color>."

L["cod2019_m4_carryhandle_v2.printname"] = "Poignée classique"
L["cod2019_m4_carryhandle_v2.compactname"] = "Classique"
L["cod2019_m4_carryhandle_v2.description"] = ARC9:GetPhrase("cod2019_m4_carryhandle.description") or "Poignée de transport de style M16, purement <color=175,175,255>esthétique</color>."

/////////////// Magazine
L["cod2019_m4_mag_alt.printname"] = "Kilo 141 Chargeur"
L["cod2019_m4_mag_alt.compactname"] = "Kilo 141"
L["cod2019_m4_mag_alt.description"] = "Remplace l'apparence du chargeur d'origine par celle du Kilo 141.\nModification purement <color=255,255,100>esthétique</color>."

//////////////////// FR 5.56
/////////////// Receiver
L["cod2019_famas_upper_railcust.printname"] = "FR Avancer Boîtier"
L["cod2019_famas_upper_railcust.compactname"] = "Avancer"
L["cod2019_famas_upper_railcust.description"] = "Remplace le boîtier supérieur du FR 5.56 par celui du FR Avancer."

//////////////////// Oden
/////////////// Magazine
L["cod2019_oden_mag_50.printname"] = string.format(mw19magtext.mag, "50")
L["cod2019_oden_mag_50.compactname"] = string.format(mw19magtext.mags, "50")
L["cod2019_oden_mag_50.description"] = string.format(mw19magtext.descl, "50", mw19ammotype["127x55"])

L["cod2019_oden_mag_10.printname"] = "10 Cartouches TP Chargeurs"
L["cod2019_oden_mag_10.compactname"] = "10 cart. TP"
L["cod2019_oden_mag_10.description"] = "Kit de conversion pour chargeurs de 10 cartouches <color=255,255,100>12.7x55mm</color> à vitesse supérieure, augmentant la portée et la puissance d'arrêt."

//////////////////// FN Scar 17
/////////////// Magazine
L["cod2019_scar_mag_dmr.printname"] = "6.5mm Creedmoor 10R Chargeurs"
L["cod2019_scar_mag_dmr.compactname"] = "6,5 mm, 10 cart."
L["cod2019_scar_mag_dmr.description"] = "Kit de conversion pour les munitions de gros calibre <color=255,255,100>6.5mm Creedmoor</color>, augmentant la puissance d'arrêt. La cadence réduite facilite le contrôle du recul."

L["cod2019_scar_mag_ar.printname"] = "30R 5.56 Chargeurs"
L["cod2019_scar_mag_ar.compactname"] = "30 cart. 5,56"
L["cod2019_scar_mag_ar.description"] = "Kit de conversion pour les munitions de plus petit calibre <color=255,255,100>5.56mm NATO</color>, améliorant le contrôle du recul au détriment de la puissance d'arrêt."

L["cod2019_scar_mag_drum.printname"] = string.format(mw19magtext.drummag, "50")
L["cod2019_scar_mag_drum.compactname"] = string.format(mw19magtext.mags, "50")
L["cod2019_scar_mag_drum.description"] = string.format(mw19magtext.descdrum, "50", mw19ammotype["762"])

//////////////////// AK-47
/////////////// Optics
L["cod2019_akilo47_rail_sight.printname"] = "Upper Viseur Rail"
L["cod2019_akilo47_rail_sight.compactname"] = "U.S.R."
L["cod2019_akilo47_rail_sight.description"] = "Ajoute un rail RIS au-dessus du capot supérieur."

/////////////// Magazine
L["cod2019_akilo47_mag_origin12.printname"] = "12-Gauge 12 Chargeurs de cartouches"
L["cod2019_akilo47_mag_origin12.compactname"] = "12 cart. cal. 12"
L["cod2019_akilo47_mag_origin12.description"] = "Kit de conversion pour munitions de <color=255,255,100>calibre 12</color>. Portée réduite, cadence accrue et recul plus faible pour dominer les affrontements rapprochés."

L["cod2019_akilo47_smg_drum.printname"] = "5.45x39mm 80 Cartouches Casket Tambour"
L["cod2019_akilo47_smg_drum.compactname"] = "80 cart. 5,45"
L["cod2019_akilo47_smg_drum.description"] = string.format(mw19magtext.descdrum, "80", mw19ammotype["545"])

//////////////////// RAM-7
/////////////// Magazine
L["cod2019_ram7_mag_drum_9mm.printname"] = "9mm Para 60-Chargeurs de cartouches"
L["cod2019_ram7_mag_drum_9mm.compactname"] = "60 cart. 9 mm"
L["cod2019_ram7_mag_drum_9mm.description"] = "Kit de conversion <color=255,255,100>9mm Parabellum</color> avec tambours de <color=100,255,100>60 cartouches</color>. Cadence accrue et meilleur contrôle de l'arme pour le combat à courte portée."

//////////////////// CR-56 AMAX
/////////////// Magazine
L["cod2019_cr56_mag_fal.printname"] = "7,62 OTAN, 30 cart."
L["cod2019_cr56_mag_fal.compactname"] = "7,62, 30 cart."
L["cod2019_cr56_mag_fal.description"] = "Chargeur droit de FAL contenant 30 cartouches <color=255,255,100>7.62 NATO</color>."

L["cod2019_cr56_mag_grau552.printname"] = "5,56 OTAN, 30 cart."
L["cod2019_cr56_mag_grau552.compactname"] = "5,56, 30 cart."
L["cod2019_cr56_mag_grau552.description"] = "Kit de conversion pour munitions <color=255,255,100>5.56 NATO</color>. Augmente fortement la cadence de tir et réduit le recul."

//////////////////// AN-94
/////////////// Magazine
L["cod2019_an94_mag_45_ak47.printname"] = "5.45x39mm 45 Chargeurs de cartouches"
L["cod2019_an94_mag_45_ak47.compactname"] = string.format(mw19magtext.mags, "45")
L["cod2019_an94_mag_45_ak47.description"] = string.format(mw19magtext.desc, "45", mw19ammotype["545"])

L["cod2019_an94_mag_60_ak47.printname"] = "5.45x39mm 60 Cartouches Casket Chargeurs"
L["cod2019_an94_mag_60_ak47.compactname"] = string.format(mw19magtext.mags, "60")
L["cod2019_an94_mag_60_ak47.description"] = string.format(mw19magtext.descl, "60", mw19ammotype["545"])

//////////////////////// Submachine Guns
//////////////////// P90
/////////////// Optics
L["cod2019_p90_rail_custom.printname"] = "Rail surélevé FSS"
L["cod2019_p90_rail_custom.compactname"] = "Surélevé"
L["cod2019_p90_rail_custom.description"] = "Boîtier supérieur rehaussé permettant de monter les optiques plus haut."

/////////////// Barrels
L["cod2019_p90_barrel_long_rail.printname"] = "FTAC Série IX 14.5\""
L["cod2019_p90_barrel_long_rail.compactname"] = "14,5 pouces IX"
L["cod2019_p90_barrel_long_rail.description"] = "Canon de 14,5 pouces en acier inoxydable avec garde-main RIS métallique permettant l'installation de poignées avant. Le poids supplémentaire stabilise les tirs, mais réduit la mobilité."

//////////////////// Uzi
/////////////// Magazine
L["cod2019_uzi_mag_cult_9mm.printname"] = "9mm 32 Chargeurs de cartouches"
L["cod2019_uzi_mag_cult_9mm.compactname"] = "32 cart. 9 mm"
L["cod2019_uzi_mag_cult_9mm.description"] = "Convertit l'Uzi aux munitions <color=255,255,100>9mm parabellum</color>, améliorant la cadence et le contrôle du recul au détriment de la puissance d'arrêt."

//////////////////// Striker 45
/////////////// Receiver
L["cod2019_striker45_reciever_ump.printname"] = "Classic UMP Boîtier"
L["cod2019_striker45_reciever_ump.compactname"] = "Classique"
L["cod2019_striker45_reciever_ump.description"] = "Boîtier classique d'UMP pour le Striker 45."

/////////////// Stock
L["cod2019_striker45_stock_ump.printname"] = "Classic UMP Crosse"
L["cod2019_striker45_stock_ump.compactname"] = "Classique"
L["cod2019_striker45_stock_ump.description"] = "Crosse classique d'UMP pour le Striker 45."

/////////////// Magazine
L["cod2019_striker45_mag_ump.printname"] = "Classic UMP Chargeurs"
L["cod2019_striker45_mag_ump.compactname"] = "Classique"
L["cod2019_striker45_mag_ump.description"] = "Chargeurs classiques d'UMP pour le Striker 45."

//////////////////// ISO
/////////////// Magazine
L["cod2019_iso_mag_xmag_vector.printname"] = "30 Cartouches .45 ACP Chargeurs"
L["cod2019_iso_mag_xmag_vector.compactname"] = "30 cart. .45"
L["cod2019_iso_mag_xmag_vector.description"] = "Kit de conversion pour chargeurs de 30 cartouches de calibre supérieur <color=255,255,100>.45 ACP</color>, augmentant la portée et la puissance d'arrêt."

//////////////////////// Shotguns
//////////////////// Model 680
/////////////// Stock
L["cod2019_model680_stock_wood_poly.printname"] = "Lockwood Léger Series"
L["cod2019_model680_stock_wood_poly.compactname"] = "Lockwood L."
L["cod2019_model680_stock_wood_poly.description"] = "Donne à la série Lockwood Précision l'apparence d'une crosse en polymère.\nModification purement <color=255,255,100>esthétique</color>."

/////////////// Magazine
L["cod2019_model680_mag_8.printname"] = "Calibre 12 8-R Chargeurs"
L["cod2019_model680_mag_8.compactname"] = "Cal. 12, 8 cart."
L["cod2019_model680_mag_8.description"] = "Boîtier personnalisé XRK Eagle's Claw avec puits de chargeur intégré, permettant l'emploi de chargeurs amovibles de <color=100,255,100>8 cartouches</color> pour recharger plus rapidement. <color=255,100,100>Incompatible avec les canons personnalisés.</color>"

//////////////////// VLK Rogue
/////////////// Perk

//////////////////////// LMGs
//////////////////// Holger-26
/////////////// Stock
L["cod2019_holger_stock_sniper.printname"] = "DM56 Crosse"
L["cod2019_holger_stock_sniper.compactname"] = "DM56"
L["cod2019_holger_stock_sniper.description"] = "Crosse lourde personnalisée provenant du fusil semi-automatique civil DM56."

L["cod2019_holger_stock_v2.printname"] = "Nécrose"
L["cod2019_holger_stock_v2.compactname"] = "Nécrose"
L["cod2019_holger_stock_v2.description"] = "Crosse alternative <color=255,255,100>esthétique</color> pour le Holger-26."

/////////////// Magazine
L["cod2019_holger_armag_20.printname"] = string.format(mw19magtext.mag, "20")
L["cod2019_holger_armag_20.compactname"] = string.format(mw19magtext.mags, "20")
L["cod2019_holger_armag_20.description"] = string.format(mw19magtext.descsmall, "20", mw19ammotype["556"])

//////////////////////// Marksman Rifles
//////////////////// EBR-14
/////////////// Receivers
L["cod2019_m14_receiver_v2.printname"] = "Gardez votre sang-froid"
L["cod2019_m14_receiver_v2.compactname"] = "Sang-froid"
L["cod2019_m14_receiver_v2.description"] = "Boîtier alternatif <color=255,255,100>esthétique</color> pour l'EBR-14."

//////////////////// Crossbow
/////////////// Bolts
L["cod2019_ammo_crossbow_expl.description"] = "Carreaux à <color=255,255,100>pointe explosive</color> détonant au contact. <color=255,100,100>Les carreaux ne peuvent pas être récupérés</color> et ne sont pas détectés par les systèmes Trophy."

L["cod2019_ammo_crossbow_gasheal.printname"] = "FTAC Stim 20\" Carreaux"
L["cod2019_ammo_crossbow_gasheal.compactname"] = "Stimulant"
L["cod2019_ammo_crossbow_gasheal.description"] = "Carreaux équipés de <color=255,255,100>cartouches de gaz lacrymogène sous pression</color> détonant à l'impact. Les gaz libérés <color=100,255,100>soignent</color> l'utilisateur et ses coéquipiers. <color=255,100,100>Les carreaux déclenchés ne peuvent pas être récupérés</color> et ne sont pas détectés par les systèmes Trophy."

L["cod2019_ammo_crossbow_flash.printname"] = "FTAC Flash 20\" Carreaux"
L["cod2019_ammo_crossbow_flash.compactname"] = "Aveuglante"
L["cod2019_ammo_crossbow_flash.description"] = "Carreaux à <color=255,255,100>charge étourdissante</color> non létale, détonant à l'impact et aveuglant les ennemis qui la regardent. <color=255,100,100>Les carreaux déclenchés ne peuvent pas être récupérés</color> et ne sont pas détectés par les systèmes Trophy."

L["cod2019_ammo_crossbow_semtex.printname"] = "FTAC Semtex 20\" Carreaux"
L["cod2019_ammo_crossbow_semtex.compactname"] = "Semtex"
L["cod2019_ammo_crossbow_semtex.description"] = "Carreaux en carbone à <color=255,255,100>pointe explosive temporisée</color>. Les pointes adhésives infligent moins de dégâts à l'impact, mais dévastent les cibles à l'explosion. <color=255,100,100>Les carreaux ne peuvent pas être récupérés</color> et ne sont pas détectés par les systèmes Trophy." -- original from "cod2019_ammo_crossbow_expl.description"

L["cod2019_ammo_crossbow_hl2.printname"] = "Carreaux Résistance FTAC de 20 pouces"
L["cod2019_ammo_crossbow_hl2.compactname"] = "Résistance"
L["cod2019_ammo_crossbow_hl2.description"] = "Carreaux portés à une <color=255,255,100>température extrême</color>. Parfaits pour un certain scientifique devenu résistant. <color=255,100,100>Les carreaux ne peuvent pas être récupérés</color>."

L["cod2019_ammo_crossbow_mine.printname"] = "Carreaux de proximité FTAC de 20 pouces"
L["cod2019_ammo_crossbow_mine.compactname"] = "Proximité"
L["cod2019_ammo_crossbow_mine.description"] = "Carreaux à <color=255,255,100>charge déclenchée par proximité</color>, adhérant aux surfaces. <color=255,100,100>Les carreaux déclenchés ne peuvent pas être récupérés</color> et ne sont pas détectés par les systèmes Trophy."

L["cod2019_ammo_crossbow_smoke.printname"] = "FTAC Smokescreen 20\" Carreaux"
L["cod2019_ammo_crossbow_smoke.compactname"] = "Fumig."
L["cod2019_ammo_crossbow_smoke.description"] = "Carreaux à charge <color=100,255,100>fumigène</color> non létale, conçus pour dissimuler vos déplacements. <color=255,100,100>Les carreaux déclenchés ne peuvent pas être récupérés</color> et ne sont pas détectés par les systèmes Trophy."

L["cod2019_ammo_crossbow_locator.printname"] = "FTAC Snapshot 20\" Carreaux"
L["cod2019_ammo_crossbow_locator.compactname"] = "Détect."
L["cod2019_ammo_crossbow_locator.description"] = "Carreaux à charge <color=100,255,100>de détection</color> non létale, adhérant aux surfaces et révélant les cibles proches lors de l'explosion. <color=255,100,100>Les carreaux déclenchés ne peuvent pas être récupérés</color> et ne sont pas détectés par les systèmes Trophy."

L["cod2019_ammo_crossbow_locator_norm"] = "Détection"
L["cod2019_ammo_crossbow_locator_echo"] = "Écholocalisation"

//////////////////// SP-R 208
/////////////// Magazine
L["cod2019_spr208_mag_xmag_alt.printname"] = "FORGE TACT. 5-R Special"
L["cod2019_spr208_mag_xmag_alt.compactname"] = "5 cart. spéciales"
L["cod2019_spr208_mag_xmag_alt.description"] = "Chargeurs de 5 cartouches permettant d'utiliser des <color=255,255,100>munitions spéciales</color>."

//////////////////////// Sniper Rifles
//////////////////// AX-50
/////////////// Magazine
L["cod2019_ax50_mag_special.printname"] = ARC9:GetPhrase("cod2019_spr208_mag_xmag_alt.printname") or "FORGE TACT. 5-R Special"
L["cod2019_ax50_mag_special.compactname"] = ARC9:GetPhrase("cod2019_spr208_mag_xmag_alt.compactname") or "5 cart. spéciales"
L["cod2019_ax50_mag_special.description"] = ARC9:GetPhrase("cod2019_spr208_mag_xmag_alt.description") or "Chargeurs de 5 cartouches permettant d'utiliser des <color=255,255,100>munitions spéciales</color>."

//////////////////// HDR
/////////////// Magazine
L["cod2019_hdr_mag_special.printname"] = ARC9:GetPhrase("cod2019_spr208_mag_xmag_alt.printname") or "FORGE TACT. 5-R Special"
L["cod2019_hdr_mag_special.compactname"] = ARC9:GetPhrase("cod2019_spr208_mag_xmag_alt.compactname") or "5 cart. spéciales"
L["cod2019_hdr_mag_special.description"] = ARC9:GetPhrase("cod2019_spr208_mag_xmag_alt.description") or "Chargeurs de 5 cartouches permettant d'utiliser des <color=255,255,100>munitions spéciales</color>."

//////////////////// Rytec AMR
/////////////// Magazine
L["cod2019_rytec_mag_special.printname"] = ARC9:GetPhrase("cod2019_spr208_mag_xmag_alt.printname") or "FORGE TACT. 5-R Special"
L["cod2019_rytec_mag_special.compactname"] = ARC9:GetPhrase("cod2019_spr208_mag_xmag_alt.compactname") or "5 cart. spéciales"
L["cod2019_rytec_mag_special.description"] = ARC9:GetPhrase("cod2019_spr208_mag_xmag_alt.description") or "Chargeurs de 5 cartouches permettant d'utiliser des <color=255,255,100>munitions spéciales</color>."

//////////////////////// Handguns
//////////////////// M19
/////////////// Barrels

L["cod2019_m19_slide_alt_black.printname"] = "Noir Glissière"
L["cod2019_m19_slide_alt_black.compactname"] = "Noir Glissière"
L["cod2019_m19_slide_alt_black.description"] = "Glissière noire alternative.\nModification purement <color=255,255,100>esthétique</color>."

//////////////////////// Launchers
//////////////////// MGL-32
/////////////// Ammo
L["cod2019_ammo_gl_gasheal.printname"] = "40 MM Stim"
L["cod2019_ammo_gl_gasheal.compactname"] = "Stimulant"
L["cod2019_ammo_gl_gasheal.description"] = "Grenades personnalisées de 40 mm contenant du <color=100,255,100>gaz lacrymogène sous pression</color>, détonant à l'impact. Les gaz libérés <color=100,255,100>soignent</color> l'utilisateur et ses coéquipiers."

//////////////////////// Grenades
//////////////////// Gas Grenade
/////////////// Ammo
L["cod2019_gas_heal.printname"] = "Gaz de soin"
L["cod2019_gas_heal.compactname"] = "Stimulant"
L["cod2019_gas_heal.description"] = "Remplace le gaz lacrymogène par un <color=100,255,100>gaz de soin</color> qui <color=100,255,100>soigne</color> l'utilisateur et ses coéquipiers."

