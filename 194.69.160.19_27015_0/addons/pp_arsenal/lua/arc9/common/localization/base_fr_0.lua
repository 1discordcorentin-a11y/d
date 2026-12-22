-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/common/localization/base_fr.lua
L = {}

/////////////////////////////////////// Font
////////////////////// See "font_en" file

/////////////////////////////////////// General
////////////////////// Translation
L["translation.name"] = false
L["translation.authors"] = " "

--[[
"translation.name" should be changed to "English Translation" but translated
		for example "Deutsche Übersetzung", "Svensk Översättning", etc.

If set to false, both of these will not show.

"translation.authors" should include the list of the translators. For example, "Moka" or "darsu".
--]]

////////////////////// Units of measurement
L["unit.second"] = "s"
L["unit.meter"] = "m"
L["unit.millimeter"] = "mm"
L["unit.meterpersecond"] = "m/s"
L["unit.hammerunit"] = "HU"
L["unit.decibel"] = "dB"
L["unit.rpm"] = "CPM"
L["unit.moa"] = "MOA"
L["unit.dmg"] = "DÉG"
L["unit.projectiles"] = "PROJ"

L["unit.inch"] = "po"
L["unit.foot"] = "pi"
L["unit.footpersecond"] = "pi/s"
L["unit.yard"] = "yd"

////////////////////// Ammo types
L["ammo.pistol"] = "Munitions pour pistolet"
L["ammo.357"] = "Munitions Magnum"
L["ammo.smg1"] = "Munitions pour carabine"
L["ammo.ar2"] = "Munitions pour fusil"
L["ammo.buckshot"] = "Munitions pour fusil à pompe"
L["ammo.sniperpenetratedround"] = "Munitions de précision"
L["ammo.smg1_grenade"] = "Grenades pour fusil"
L["ammo.xbowbolt"] = "Carreaux d'arbalète"
L["ammo.rpg_round"] = "Roquettes"
L["ammo.grenade"] = "Grenades"
L["ammo.slam"] = "SLAM"
L["ammo.alyxgun"] = "Munitions du pistolet d'Alyx"

/////////////////////////////////////// HUD
L["hud.version"] = "INTERFACE ARCTIC SYSTEMS v"
L["hud.jammed"] = "ENRAYÉE !"
L["hud.therm_deco"] = "TEMPÉRATURE DU CANON"

L["hud.firemode.single"] = "COUP PAR COUP"
L["hud.firemode.burst"] = "RAFALE"
L["hud.firemode.auto"] = "AUTO"
L["hud.firemode.safe"] = "SÉCURITÉ"

L["hud.hint.bash"] = "Coup de crosse"
L["hud.hint.bipod"] = "Déployer / replier le bipied"
L["hud.hint.breath"] = "Retenir son souffle"
L["hud.hint.customize"] = "Personnaliser"
L["hud.hint.cycle"] = "Réarmer"
L["hud.hint.firemode"] = "Changer de mode de tir"
L["hud.hint.inspect"] = "Inspecter"
L["hud.hint.lean"] = "S'incliner"
L["hud.hint.peek"] = "Dégager la visée"
L["hud.hint.reload"] = "Recharger"
L["hud.hint.safe"] = "Activer / désactiver la sécurité"
L["hud.hint.switchsights"] = "Changer de viseur"
L["hud.hint.toggleatts"] = "Changer le mode des accessoires"
L["hud.hint.togglecamos"] = "Changer d'emplacement de camouflage"
L["hud.hint.ubgl"] = "Basculer %s"
L["hud.hint.unjam"] = "Désenrayer"
L["hud.hint.zoom"] = "Changer le grossissement"
L["hud.hint.quicknade"] = "Lancer rapidement « %s »"
L["hud.hint.quickreload"] = "Rechargement rapide"

L["hud.hint.lowammo"] = "Munitions faibles"
L["hud.hint.noammo"] = "Plus de munitions"

L["hud.error.missingbind"] = "Aucune touche assignée à %s"
L["hud.error.missingbind_zoom"] = "Assignez une touche au « Zoom de la combinaison » dans les paramètres du jeu !"
L["hud.error.missingbind_context"] = "Assignez une touche à « Ouvrir le menu contextuel » dans les paramètres du jeu !"
L["hud.error.missingbind_flight"] = "Assignez une touche à la « Lampe torche » dans les paramètres du jeu !"
L["hud.error.missingbind_use"] = "Assignez une touche à « Utiliser » dans les paramètres du jeu !"
L["hud.error.missingbind_invnext"] = "Assignez une touche à « Arme suivante » dans les paramètres du jeu !"
L["hud.error.missingbind_invprev"] = "Assignez une touche à « Arme précédente » dans les paramètres du jeu !"

/////////////////////////////////////// Customization menu
L["customize.panel.customize"] = "MODIFIER"
L["customize.panel.personalize"] = "PERSONNALISER"
L["customize.panel.stats"] = "STATISTIQUES ET BALISTIQUE"
L["customize.panel.trivia"] = "INFORMATIONS"
L["customize.panel.inspect"] = "INSPECTER"
L["customize.panel.presets"] = "Configurations"

L["customize.stats.aimtime"] = "Temps de visée"
L["customize.stats.ammo"] = "Type de munitions"
L["customize.stats.armorpiercing"] = "Dégâts perforants"
L["customize.stats.burstdelay"] = "Délai entre les rafales"
L["customize.stats.capacity"] = "Capacité"
L["customize.stats.cyclic"] = "Cadence cyclique"
L["customize.stats.explosive"] = "Dégâts explosifs"
L["customize.stats.firemodes"] = "Modes de tir"
L["customize.stats.firepower"] = "Puissance de feu"
L["customize.stats.freeaim"] = "Amplitude de la visée libre"
L["customize.stats.shootentforce"] = "Vitesse initiale"
L["customize.stats.noise"] = "Bruit"
L["customize.stats.penetration"] = "Pénétration"
L["customize.stats.precision"] = "Précision"
L["customize.stats.range"] = "Portée"
L["customize.stats.ricochet"] = "Probabilité de ricochet"
L["customize.stats.rof"] = "Cadence de tir"
L["customize.stats.speed"] = "Vitesse de déplacement"
L["customize.stats.sprinttofire"] = "Reprise du tir après sprint"
L["customize.stats.supplylimit"] = "Limite de ravitaillement"
L["customize.stats.sway"] = "Oscillation"
L["customize.stats.triggerdelay"] = "Délai de détente"
L["customize.stats.fusetimer"] = "Temporisation de la fusée"

L["customize.hint.attach"] = "Installer"
L["customize.hint.controller"] = "Le mode manette est activé."
L["customize.hint.cursor"] = "Curseur"
L["customize.hint.cycle"] = "Changer d'emplacement"
L["customize.hint.delete"] = "Supprimer"
L["customize.hint.deselect"] = "Désélectionner"
L["customize.hint.expand"] = "Développer"
L["customize.hint.export"] = "Exporter"
L["customize.hint.favorite"] = "Ajouter aux favoris"
L["customize.hint.import"] = "Importer"
L["customize.hint.install"] = "Installer"
L["customize.hint.last"] = "Emplacement précédent"
L["customize.hint.lastmode"] = "Mode précédent"
L["customize.hint.nextmode"] = "Mode suivant"
L["customize.hint.open"] = "Ouvrir"
L["customize.hint.pan"] = "Déplacer la vue"
L["customize.hint.quicksave"] = "Sauvegarde rapide"
L["customize.hint.randomize"] = "Installer au hasard"
L["customize.hint.recalculate"] = "Recalculer"
L["customize.hint.recenter"] = "Recentrer"
L["customize.hint.rotate"] = "Faire pivoter"
L["customize.hint.save"] = "Enregistrer"
L["customize.hint.select"] = "Sélectionner"
L["customize.hint.unattach"] = "Retirer"
L["customize.hint.unfavorite"] = "Retirer des favoris"
L["customize.hint.zoom"] = "Grossissement"

L["customize.trivia.description"] = "Description"

L["customize.stats.explain.firepower"] = "Dégâts potentiels à bout portant."
L["customize.stats.explain.rof"] = "Cadence de tir de l'arme."
L["customize.stats.explain.cyclic"] = "Cadence cyclique de l'arme, sans tenir compte des délais entre les rafales ni des rechargements."
L["customize.stats.explain.capacity"] = "Nombre de cartouches que l'arme peut contenir dans le chargeur et la chambre."
L["customize.stats.explain.range"] = "Distance à partir de laquelle l'arme inflige ses dégâts minimaux."
L["customize.stats.explain.precision"] = "Précision de l'arme, exprimée en minutes d'angle (MOA)."
L["customize.stats.explain.shootentforce"] = "Vitesse initiale des projectiles tirés par cette arme."
L["customize.stats.explain.ammo"] = "Type de munitions utilisé par cette arme."
L["customize.stats.explain.penetration"] = "Épaisseur de matériau que les projectiles de cette arme peuvent traverser."
L["customize.stats.explain.ricochet"] = "Probabilité maximale de ricochet des projectiles de cette arme."
L["customize.stats.explain.armorpiercing"] = "Quantité de dégâts ignorant entièrement la plupart des résistances aux dégâts."
L["customize.stats.explain.explosive"] = "Quantité de dégâts explosifs infligés par cette arme."
L["customize.stats.explain.speed"] = "Vitesse de déplacement avec cette arme."
L["customize.stats.explain.aimtime"] = "Temps nécessaire pour passer du tir au jugé à la visée."
L["customize.stats.explain.sprinttofire"] = "Temps nécessaire pour arrêter le sprint et commencer à tirer."
L["customize.stats.explain.firemodes"] = "Modes de tir disponibles pour cette arme."
L["customize.stats.explain.burstdelay"] = "Délai à respecter après une rafale avant de pouvoir tirer de nouveau."
L["customize.stats.explain.triggerdelay"] = "Délai entre l'action sur la détente et le départ du tir."
L["customize.stats.explain.noise"] = "Niveau sonore des tirs de l'arme."
L["customize.stats.explain.sway"] = "Intensité des oscillations de l'arme."
L["customize.stats.explain.freeaim"] = "Angle maximal de visée libre. Une valeur plus faible est préférable."
L["customize.stats.explain.supplylimit"] = "Quantité maximale de munitions reçue depuis les sources de ravitaillement ARC9."
L["customize.stats.explain.fusetimer"] = "Délai avant l'explosion du projectile. Selon l'objet lancé, le compte à rebours commence au retrait de la goupille ou au lancer."

L["customize.bench.dummy"] = "ESSAI BALISTIQUE SUR MANNEQUIN"
L["customize.bench.effect"] = "EFFET SELON LA DISTANCE"
L["customize.bench.ballistics"] = "ÉVALUATION DE LA BALISTIQUE TERMINALE"
L["customize.bench.precision"] = "ESSAI DE PRÉCISION MÉCANIQUE"

 -- not many space for those strings, be careful
L["customize.bench.ttk"] = "Temps pour éliminer : " -- TTK, Time to kill
L["customize.bench.ttk.instant"] = "Instantané"
L["customize.bench.ttk.shots"] = "Tirs pour éliminer : " -- STK, Shots to kill, you can use just shots in your language
L["customize.bench.ttk.withoneheadshot"] = "Avec 1 tir à la tête :" -- TTK With One Headshot

L["customize.camoslot"] = "Emplacement de camouflage %s"
L["customize.camoslot.none"] = "Sans camouflage"
L["customize.camoslot.canpaint"] = "\n\nCet accessoire peut recevoir un <color=255,224,86>camouflage individuel</color>."
L["customize.camoslot.nosupport"] = "\n\nCet accessoire peut recevoir un <color=255,224,86>camouflage individuel</color>, mais l'arme <color=255,106,0>ne le prend pas en charge</color>."
L["customize.camoslot.eftextra"] = "\nUtilisez l'accessoire <color=114,255,86>Prise en charge du camouflage</color> d'<color=255,106,0>EFT Extras</color> pour appliquer des camouflages individuels."

L["folder.back"] = "Retour"
L["folder.deselect"] = "Désélectionner"
L["folder.favorites"] = "Favoris"
L["folder.select"] = "Sélectionner"

////////////////////// Automatic stats
L["autostat.enable.pre"] = "Active"
L["autostat.disable.pre"] = "Désactive"
L["autostat.enable.post"] = ""
L["autostat.disable.post"] = ""

L["autostat.aimdownsightstime"] = "Temps de mise en joue"
L["autostat.alwaysphysbullet"] = "Projectiles physiques permanents"
L["autostat.ammopershot"] = "Munitions par tir"
L["autostat.armdamage"] = "Dégâts aux bras"
L["autostat.armorpiercing"] = "Dégâts perforants"
L["autostat.autoburst"] = "Rafale automatique"
L["autostat.autoreload"] = "Rechargement au repos"
L["autostat.bash"] = "Attaques au corps à corps"
L["autostat.bashdamage"] = "Dégâts au corps à corps"
L["autostat.bashlungerange"] = "Portée de l'élan au corps à corps"
L["autostat.bashrange"] = "Portée au corps à corps"
L["autostat.bashspeed"] = "Vitesse des attaques au corps à corps"
L["autostat.bipod"] = "Bipied"
L["autostat.bottomlessclip"] = "Chargeur sans fond"
L["autostat.breathholdtime"] = "Durée de concentration"
L["autostat.bulletguidance"] = "Projectiles guidés"
L["autostat.bulletguidanceamount"] = "Intensité du guidage"
L["autostat.canfireunderwater"] = "Tir sous l'eau"
L["autostat.cantpeek"] = "Désactive la visée dégagée"
L["autostat.chambersize"] = "Capacité de la chambre"
L["autostat.chestdamage"] = "Dégâts au torse"
L["autostat.clipsize"] = "Capacité du chargeur"
L["autostat.cycletime"] = "Temps de réarmement"
L["autostat.damagemax"] = "Dégâts maximaux"
L["autostat.damagemin"] = "Dégâts minimaux"
L["autostat.damagerand"] = "Variation des dégâts"
L["autostat.deploytime"] = "Temps de sortie de l'arme"
L["autostat.distance"] = "Distance des projectiles"
L["autostat.shootentforce"] = "Vitesse initiale du projectile"
L["autostat.explosiondamage"] = "Dégâts de l'explosion"
L["autostat.explosionradius"] = "Rayon de l'explosion"
L["autostat.fixtime"] = "Temps de désenrayage"
L["autostat.freeaimradius"] = "Amplitude de la visée libre"
L["autostat.headshotdamage"] = "Dégâts à la tête"
L["autostat.heatcapacity"] = "Capacité thermique"
L["autostat.heatdissipation"] = "Dissipation thermique"
L["autostat.heatpershot"] = "Chaleur par tir"
L["autostat.hybridreload"] = "Rechargement individuel hybride"
L["autostat.impactforce"] = "Force d'impact"
L["autostat.infiniteammo"] = "Munitions infinies"
L["autostat.legdamage"] = "Dégâts aux jambes"
L["autostat.malfunction"] = "Enrayage"
L["autostat.malfunctionmeanshotstofail"] = "Nombre moyen de tirs entre deux incidents"
L["autostat.malfunctionwait"] = "Délai après un incident"
L["autostat.manualaction"] = "Réarmement manuel"
L["autostat.manualactionchamber"] = "Tirs par cycle de réarmement"
L["autostat.neverphysbullet"] = "Projectiles non physiques"
L["autostat.noflash"] = "Sans flamme de bouche"
L["autostat.num"] = "Nombre de projectiles"
L["autostat.overheat"] = "Surchauffe"
L["autostat.overheattime"] = "Temps de refroidissement"
L["autostat.dispersionspread"] = "Dispersion des groupes"
L["autostat.penetration"] = "Pénétration des matériaux"
L["autostat.penetrationdelta"] = "Dégâts après pénétration"
L["autostat.physbulletdrag"] = "Traînée des projectiles"
L["autostat.physbulletgravity"] = "Chute des projectiles"
L["autostat.physbulletmuzzlevelocity"] = "Vitesse initiale"
L["autostat.postburstdelay"] = "Délai entre les rafales"
L["autostat.pushbackforce"] = "Force de poussée"
L["autostat.rangemax"] = "Portée maximale"
L["autostat.rangemin"] = "Portée minimale"
L["autostat.recoil"] = "Recul"
L["autostat.recoilautocontrol"] = "Contrôle du recul"
L["autostat.recoildissipationrate"] = "Vitesse de dissipation du recul"
L["autostat.recoilkick"] = "Recul ressenti"
L["autostat.recoilmodifiercap"] = "Recul cumulé maximal"
L["autostat.recoilpatterndrift"] = "Dérive du recul"
L["autostat.recoilpershot"] = "Recul par tir"
L["autostat.recoilrandomside"] = "Dispersion horizontale du recul"
L["autostat.recoilrandomup"] = "Dispersion verticale du recul"
L["autostat.recoilresettime"] = "Délai de retour du recul"
L["autostat.recoilside"] = "Recul horizontal"
L["autostat.recoilup"] = "Recul vertical"
L["autostat.reloadtime"] = "Temps de rechargement"
L["autostat.ricochetanglemax"] = "Angle de ricochet"
L["autostat.ricochetchance"] = "Probabilité de ricochet"
L["autostat.ricochetseeking"] = "Ricochet chercheur"
L["autostat.ricochetseekingangle"] = "Angle du ricochet chercheur"
L["autostat.rpm"] = "Cadence de tir"
L["autostat.runawayburst"] = "Rafale impossible à interrompre"
L["autostat.secondarysupplylimit"] = "Munitions secondaires en réserve"
L["autostat.shootvolume"] = "Volume des tirs"
L["autostat.shootwhilesprint"] = "Tir pendant le sprint"
L["autostat.shotgunreload"] = "Rechargement individuel"
L["autostat.speed"] = "Vitesse de déplacement"
L["autostat.spread"] = "Dispersion"
L["autostat.sprinttofiretime"] = "Reprise du tir après sprint"
L["autostat.stomachdamage"] = "Dégâts à l'abdomen"
L["autostat.supplylimit"] = "Chargeurs en réserve"
L["autostat.sway"] = "Oscillation"
L["autostat.triggerdelay"] = "Délai de détente"
L["autostat.triggerdelaytime"] = "Délai de détente"
L["autostat.visualrecoil"] = "Recul visuel"
L["autostat.visualrecoilpunch"] = "Impulsion du recul visuel"
L["autostat.visualrecoilroll"] = "Roulis du recul visuel"
L["autostat.visualrecoilside"] = "Recul visuel horizontal"
L["autostat.visualrecoilup"] = "Recul visuel vertical"
L["autostat.rtscopemagnification"] = "Grossissement de la lunette"
L["autostat.rtscopenew_fpslock"] = "Fréquence de l'affichage"
L["autostat.rtscopenew_pixelation"] = "Résolution de l'affichage"

--[[
Secondary autostats are now controlled by string.format.
This means that the above stats are displayed where the "%s" is located.
For example, "%s on Bipod" results in "Spread on Bipod".
Alternatively, "On Bipod: %s" results in "On Bipod: Spread".
]]--

L["autostat.secondary.bipod"] = "%s sur bipied"
L["autostat.secondary.crouch"] = "%s en position accroupie"
L["autostat.secondary.empty"] = "%s à la dernière cartouche du chargeur"
L["autostat.secondary.evenreload"] = "%s tous les deux rechargements"
L["autostat.secondary.evenshot"] = "%s tous les deux tirs"
L["autostat.secondary.first"] = "%s au premier tir"
L["autostat.secondary.firstshot"] = "%s au premier tir"
L["autostat.secondary.heated"] = "%s lorsque l'arme est chaude"
L["autostat.secondary.hipfire"] = "%s au tir au jugé"
L["autostat.secondary.hot"] = "%s selon la chaleur"
L["autostat.secondary.last"] = "%s à la dernière cartouche du chargeur"
L["autostat.secondary.lastshot"] = "%s à la dernière cartouche du chargeur"
L["autostat.secondary.midair"] = "%s en l'air"
L["autostat.secondary.move"] = "%s en mouvement"
L["autostat.secondary.oddreload"] = "%s aux rechargements impairs"
L["autostat.secondary.oddshot"] = "%s aux tirs impairs"
L["autostat.secondary.recoil"] = "%s selon le recul" --"With Each Shot"
L["autostat.secondary.shooting"] = "%s pendant le tir"
L["autostat.secondary.sighted"] = "%s en visée"
L["autostat.secondary.sights"] = "%s en visée"
L["autostat.secondary.silenced"] = "%s avec silencieux"
L["autostat.secondary.sprint"] = "%s pendant le sprint"
L["autostat.secondary.true"] = "%s avec les noms réels activés"
L["autostat.secondary.ubgl"] = "%s en mode lance-grenades"

////////////////////// Blacklist menu
L["blacklist.title"] = "Accessoires interdits ARC9"
L["blacklist.desc"] = "Les accessoires cochés ici ne pourront pas être utilisés."
L["blacklist.blisted"] = "INTERDITS"
L["blacklist.all"] = "TOUS"
L["blacklist.id"] = "ID"
L["blacklist.name"] = "NOM"
L["blacklist.filter"] = "FILTRE"
L["blacklist.npc.title"] = "Gestionnaire de remplacement des armes ARC9"
L["blacklist.npc.deselect"] = "TOUT DÉSÉLECTIONNER"
L["blacklist.npc.select"] = "TOUT SÉLECTIONNER"
L["blacklist.npc.reset"] = "RÉINITIALISER"
L["blacklist.npc.notfornpc"] = " (incompatible PNJ)"
L["blacklist.npc.pistol"] = "Pistolet"
L["blacklist.npc.smg"] = "SMG"
L["blacklist.npc.ar"] = "Fusil d'assaut"
L["blacklist.npc.shotgun"] = "Fusil à pompe"
L["blacklist.npc.sniper"] = "Précision"
L["blacklist.npc.rpg"] = "Explosif"
L["blacklist.npc.frag"] = "Grenade"
L["blacklist.npc.melee"] = "Corps à corps"
L["blacklist.npc.misc"] = "Divers"

////////////////////// Incompatible addons
L["incompatible.title"] = "ARC9 : EXTENSIONS INCOMPATIBLES"
L["incompatible.line1"] = "Certaines extensions installées sont connues pour être incompatibles avec ARC9."
L["incompatible.line2"] = "Désactivez-les pour éviter les dysfonctionnements !"
L["incompatible.confirm"] = "Compris"
L["incompatible.wait"] = "Attendez {time}s"
L["incompatible.never"] = "Ne plus m'avertir"
L["incompatible.never.hover"] = "Êtes-vous certain de comprendre les conséquences ?"
L["incompatible.never.confirm"] = "Vous avez choisi de ne plus afficher les avertissements d'incompatibilité. Les erreurs et dysfonctionnements éventuels relèveront de votre responsabilité."

////////////////////// Warning panel
L["badconf.title"] = "ARC9 : PARAMÈTRES GMOD PROBLÉMATIQUES"
L["badconf.line1"] = "Certains paramètres de Garry's Mod semblent provoquer des problèmes."
L["badconf.line2"] = "Les problèmes détectés et les solutions correspondantes sont indiqués ci-dessous."
L["badconf.confirm"] = "Compris"
L["badconf.wait"] = "Attendez {time}s"

L["badconf.directx.title"] = "Version de DirectX obsolète"
L["badconf.directx.desc"] = "Vous utilisez DirectX 8 ou 8.1. Les versions modernes de GMod ne sont pas conçues pour ces modes : les modèles de nombreux packs d'armes peuvent être invisibles."
L["badconf.directx.solution"] = "Solution : ajoutez « -dxlevel 95 +mat_directx 95 » aux options de lancement de Garry's Mod. Retirez les paramètres « -dxlevel 70/80/85 » s'ils sont présents."

L["badconf.tickrate.title"] = "Fréquence de simulation du serveur trop faible"
L["badconf.tickrate.desc"] = "Le serveur utilise une fréquence de simulation très faible. ARC9 fonctionne mieux à partir de 20 mises à jour par seconde ; 66 ou plus sont recommandées."
L["badconf.tickrate.solution"] = "Solution : si vous gérez le serveur, ajoutez « -tickrate 33 », ou la valeur souhaitée, à sa configuration de lancement."

L["badconf.matbumpmap.title"] = "mat_bumpmap est désactivé"
L["badconf.matbumpmap.desc"] = "Les reliefs des textures sont désactivés, ce qui dégrade l'apparence des armes et perturbe certaines optiques ARC9."
L["badconf.matbumpmap.solution"] = "Solution : saisissez « mat_bumpmap 1 » dans la console. Si vous utilisez une configuration de performances, retirez la ligne « mat_bumpmap 0 » de « autoexec.cfg »."

L["badconf.addons.title"] = "Trop d'extensions : limite de fichiers Lua dépassée !"
L["badconf.addons.desc"] = "Le nombre d'extensions installées dépasse la limite de fichiers Lua. ARC9 n'a pas pu s'initialiser correctement et les accessoires peuvent ne pas fonctionner."
L["badconf.addons.solution"] = "Solution : désinstallez les extensions lourdes depuis le menu Extensions du jeu ou le Workshop Steam, par exemple les autres bases d'armes, JMod ou les packs d'entités."

L["badconf.warning"] = "Performances non optimales : survolez ce message pour afficher les détails."
L["badconf.warning.desc"] = "Une fréquence d'images élevée est utile, particulièrement avec une base d'armes.\n\nSurvolez les éléments ci-dessous pour afficher les solutions."

L["badconf.x64.title"] = "► Version 32 bits détectée"
L["badconf.x64.desc"] = "Garry's Mod fonctionne actuellement en 32 bits, ce qui limite fortement les performances disponibles.\n\nSolution : dans les propriétés Steam du jeu, ouvrez « Bêtas » et choisissez « x86-64 - Chromium + 64-bit binaries ».\n\nRecherchez « gmod x64 » pour trouver un guide."

L["badconf.multicore.title"] = "► Rendu multicœur non activé"
L["badconf.multicore.desc"] = "Certains paramètres de rendu multicœur sont désactivés, ce qui peut réduire les performances en jeu.\n\nSolution : ajoutez les commandes appropriées à autoexec.cfg.\n\nRecherchez « gmod multicore » pour trouver un guide.\n\nCommandes proposées par ARC9 :\ngmod_mcore_test 1\nmat_queue_mode 2\ncl_threaded_bone_setup 1\nr_threaded_client_shadow_manager 1\nr_threaded_renderables 1"

////////////////////// Presets
L["customize.presets.atts"] = " accessoires"
L["customize.presets.back"] = "Retour"
L["customize.presets.cancel"] = "Annuler"
L["customize.presets.code"] = "Code de configuration copié dans le presse-papiers"
L["customize.presets.default"] = "D'origine"
L["customize.presets.default.long"] = "Configuration d'origine"
L["customize.presets.dumb"] = "Saisissez un code de configuration"
L["customize.presets.import"] = "Importer"
L["customize.presets.invalid"] = "Code invalide !"
L["customize.presets.new"] = "Nom de la nouvelle configuration"
L["customize.presets.paste"] = "Collez le code de configuration ici"
L["customize.presets.random"] = "Aléatoire"
L["customize.presets.save"] = "Enregistrer"
L["customize.presets.unnamed"] = "Sans nom"

L["customize.presets.deldef"] = "Voulez-vous vraiment supprimer la configuration d'origine « {name} » ?"
L["customize.presets.deldef2"] = "Pour la récupérer, vous devrez réinitialiser l'arme dans les paramètres de développement."
L["customize.presets.yes"] = "Oui"

////////////////////// Tips
L["tips.arc-9"] = "Le nom s'écrit ARC9, et non ARC-9 ou Arc9."
L["tips.bugs"] = "Signalez les problèmes sur le serveur Discord officiel ou ouvrez un ticket GitHub."
L["tips.custombinds"] = "Les combinaisons de touches ARC9 peuvent être remplacées par des assignations personnalisées. Saisissez +arc9_ pour afficher les commandes disponibles."
L["tips.cyberdemon"] = "Pour neutraliser une cible, tirez jusqu'à son élimination."
L["tips.description"] = "Lisez la description des extensions avant de laisser un commentaire."
L["tips.development"] = "Vous souhaitez créer du contenu ARC9 ? Le serveur Discord officiel propose de nombreuses ressources pour vous aider."
L["tips.discord"] = "Rejoignez Doves International sur Discord. Le lien figure dans la description ARC9 et en haut des paramètres."
L["tips.external"] = "Si vous utilisez la version GitHub d'ARC9, pensez à la mettre à jour régulièrement."
L["tips.hints"] = "Les indications essentielles affichent l'enrayage, la surchauffe, le mode de tir et le bipied."
L["tips.lean"] = "Pour vous incliner manuellement, assignez des touches à +alt1 et +alt2."
L["tips.love"] = "N'hésitez pas à remercier les développeurs : vos encouragements les motivent à continuer."
L["tips.m9k"] = "Découvrez les armes M9K !"
L["tips.official"] = "Téléchargez ARC9 uniquement depuis les sources officielles. Les copies provenant de tiers peuvent être obsolètes ou malveillantes."
L["tips.presets"] = "Partagez vos configurations préférées avec vos amis en les exportant."
L["tips.settings"] = "Vous pouvez désactiver ces conseils et modifier de nombreuses options dans les paramètres ARC9. Cliquez sur le bouton en haut à gauche."
L["tips.tips"] = "Les conseils suivent un ordre fixe. Continuez à lire pour tous les découvrir."
L["tips.tolerance"] = "Les bases d'armes peuvent cohabiter : inutile de choisir un camp."
L["tips.togglehold"] = "Vous pouvez modifier les accessoires de votre arme depuis le menu de personnalisation."

////////////////////// Other
L["atts.favourites"] = "Favoris"
L["atts.filter"] = "Filtre"

////////////////////// Spawnmenu
////////// Fancy
L["spawnmenu.spawnpreset"] = "Faire apparaître avec une configuration"
L["spawnmenu.spawnpreset.default"] = "Faire apparaître avec la configuration d'origine"
L["spawnmenu.spawnpreset.random"] = "Faire apparaître avec une configuration aléatoire"
L["spawnmenu.giveammo"] = "Donner toutes les munitions"
L["spawnmenu.adminonly"] = "Administrateurs uniquement"

L["spawnmenu.resetpreset"] = "Réinitialiser les configurations de l'arme"
L["spawnmenu.resetpreset.rmb"] = "Confirmer avec un clic droit"

////////// Options
L["spawnmenu.settings"] = "Paramètres ARC9"
L["spawnmenu.settings.open"] = "Ouvrir les paramètres ARC9"

L["spawnmenu.controller.input"] = "Entrée"
L["spawnmenu.controller.output"] = "Sortie"
L["spawnmenu.controller.glyphreplace"] = "Indiquez la commande à remplacer par le symbole."
L["spawnmenu.controller.glyphappear"] = "Choisissez le symbole à afficher en cliquant sur une icône ci-dessous."
L["spawnmenu.controller.addapply"] = "Ajouter et appliquer"
L["spawnmenu.controller.remove"] = "Retirer la sélection"
L["spawnmenu.controller.filter"] = "Filtrer par type de manette"
L["spawnmenu.controller.displayall"] = "Afficher tous les symboles"

L["spawnmenu.supermod.info"] = "Ajoutez un modificateur et les conditions particulières de votre choix."
L["spawnmenu.supermod.stat"] = "Statistique"
L["spawnmenu.supermod.modifier"] = "Modificateur"
L["spawnmenu.supermod.selectstat"] = "Sélectionnez une statistique à modifier."
L["spawnmenu.supermod.selectmod"] = "Ajoutez un type de modification ; certaines statistiques n'en proposent pas."
L["spawnmenu.supermod.selectspec"] = "Condition particulière, par exemple en position accroupie."
L["spawnmenu.supermod.selectval"] = "Saisissez une valeur numérique, ou « true » / « false »."
L["spawnmenu.supermod.result"] = "Le résultat s'affiche ici."
L["spawnmenu.supermod.examples"] = "Exemples :\n∟ « Overheat » « true » pour désactiver la surchauffe\n∟ « BottomlessClip » « true » pour activer le chargeur sans fond\n∟ « RecoilMultCrouch » « 0.1 » pour réduire le recul à 10 % en position accroupie\n∟ « RPMMultOddShot » « 0.5 » pour diviser par deux la cadence d'un tir sur deux\n"

/////////////////////////////////////// Settings menu
////////////////////// Universal
-- Use this method to localize convars in settings menu:
-- settings.convar.title = "Convar Title"
-- settings.convar.desc = "Convar Description"

L["settings.title"] = "Paramètres ARC9"
L["settings.desc"] = "Description"

L["settings.default_convar"] = "Valeur par défaut"
L["settings.convar_server"] = "Variable serveur"
L["settings.convar_client"] = "Variable client"

L["settings.disabled"] = "(Désactivé) "
L["settings.disabled.desc"] = "Désactivé par l'administrateur du serveur !\n\n"
L["settings.server"] = "\n\nVariable serveur."

////////////////////// Quick Access
L["settings.tabname.quick"] = "Accès rapide"
L["settings.tabname.quick.desc"] = "Accédez rapidement aux paramètres les plus utiles."

L["settings.quick.lang.title"] = "Langue ARC9"
L["settings.quick.lang.desc"] = "Ce pack ARC9 est affiché en français."

L["settings.hud_game.hud_arc9.desc2"] = "Réglage dans « Interface du jeu ».\n\nActive l'affichage LCD personnalisé des armes ARC9."

L["settings.tpik.desc2"] = "Réglage dans « Affichage ».\n\nActive la cinématique inverse en troisième personne (TPIK).\n\nPeut réduire les performances."


////////////////////// Reset Settings
L["settings.tabname.reset"] = "Réinitialiser les paramètres"
L["settings.tabname.reset.desc"] = "Cliquez sur « Réinitialiser » pour rétablir les valeurs par défaut de tous les paramètres ARC9."

L["settings.client.reset.title"] = "Réinitialiser les paramètres client"
L["settings.client.reset.desc"] = "Réinitialise entièrement les paramètres client ARC9.\n\nAttention : cette opération est irréversible."

L["settings.server.reset.title"] = "Réinitialiser les paramètres serveur"
L["settings.server.reset.desc"] = "Réinitialise entièrement les paramètres serveur ARC9.\n\nAttention : cette opération est irréversible."

L["settings.reset"] = "RÉINITIALISER"

////////////////////// Game HUD
L["settings.tabname.hud_game"] = "Interface du jeu"

////////// ARC9 HUD

L["settings.tabname.arc9_hud"] = "Interface ARC9"
L["settings.tabname.arc9_hud.desc"] = "Paramètres de l'interface personnalisée ARC9 et de ses éléments."

L["settings.hud_game.hud_arc9.title"] = "Activer l'interface ARC9"
L["settings.hud_game.hud_arc9.desc"] = "Active l'affichage LCD personnalisé des armes ARC9."
L["settings.hud_game.hud_compact.title"] = "Mode compact"
L["settings.hud_game.hud_compact.desc"] = "Masque certains éléments de l'interface ARC9 pour un affichage plus compact."
L["settings.hud_game.hud_always.title"] = "Afficher avec les armes non ARC9"
L["settings.hud_game.hud_always.desc"] = "Active l'interface personnalisée avec les armes qui n'utilisent pas ARC9."

L["settings.hud_game.hints.title"] = "Affichage des conseils de commande"
L["settings.hud_game.hints.desc"] = "Affiche les conseils en permanence, les masque progressivement ou les désactive."

L["settings.hud_game.hints.off"] = "Toujours désactivé"
L["settings.hud_game.hints.fade"] = "Disparition progressive"
L["settings.hud_game.hints.on"] = "Toujours activé"

L["settings.hud_game.killfeed_enable.title"] = "Générer les icônes d'élimination"
L["settings.hud_game.killfeed_enable.desc"] = "Génère automatiquement les icônes d'élimination des armes ARC9."
L["settings.hud_game.killfeed_dynamic.title"] = "Icônes dynamiques"
L["settings.hud_game.killfeed_dynamic.desc"] = "Régénère les icônes lors des éliminations ou des changements d'accessoires."
L["settings.hud_game.killfeed_colour.title"] = "Afficher en couleur"
L["settings.hud_game.killfeed_colour.desc"] = "Génère les icônes en couleur plutôt qu'en noir et blanc."

L["settings.hud_game.hud_scale.title"] = "Échelle de l'interface"
L["settings.hud_game.hud_scale.desc"] = "Modifie la taille de l'interface ARC9 et du menu de personnalisation.\n\nUne valeur inférieure à 1 désactive l'interface ARC9."

L["settings.hud_game.hud_deadzonex.title"] = "Marge horizontale de l'interface"
L["settings.hud_game.hud_deadzonex.desc"] = "Modifie la marge horizontale de l'interface et du menu de personnalisation. Une valeur plus élevée rapproche les éléments du centre.\n\nUtile pour les écrans ultralarges."

////////// Glyphs



////////// Display Tooltips
L["settings.tabname.centerhint"] = "Afficher les indications"
L["settings.tabname.centerhint.desc"] = "Affiche des indications à l'écran lorsque certaines conditions sont remplies."

L["settings.centerhint.reload.title"] = "Munitions faibles"
L["settings.centerhint.reload.desc"] = "Affiche une indication lorsque le chargeur atteint un certain pourcentage de remplissage.\n\nIndique également la touche à utiliser."
L["settings.centerhint.reload_percent.title"] = "Pourcentage"
L["settings.centerhint.reload_percent.desc"] = "Pourcentage de remplissage du chargeur déclenchant l'indication."

L["settings.centerhint.bipod.title"] = "Utilisation du bipied"
L["settings.centerhint.bipod.desc"] = "Affiche une indication lorsque le bipied peut être utilisé.\n\nIndique également la touche à utiliser."

L["settings.centerhint.jammed.title"] = "Arme enrayée"
L["settings.centerhint.jammed.desc"] = "Affiche une indication lorsque l'arme est enrayée.\n\nIndique également la touche à utiliser."

L["settings.centerhint.firemode.title"] = "Changement de mode de tir"
L["settings.centerhint.firemode.desc"] = "Affiche une indication lors du changement de mode de tir."


L["settings.centerhint.overheat.title"] = "Surchauffe"
L["settings.centerhint.overheat.desc"] = "Affiche une indication lorsque l'arme approche de la surchauffe."

////////////////////// Visuals
L["settings.tabname.visuals"] = "Affichage"

////////// TPIK
L["settings.tabname.tpik"] = "TPIK - Cinématique inverse en troisième personne"
L["settings.tabname.tpik.desc"] = "La cinématique inverse en troisième personne permet d'afficher la plupart des armes en troisième personne avec leurs animations et positions de première personne.\n\nCode original d'AWholeCream, amélioré par uzelezz123 ; optimisations et lissage par Onge.org."

L["settings.tpik.title"] = "Activer TPIK"
L["settings.tpik.desc"] = "Active la cinématique inverse en troisième personne.\n\nPeut réduire les performances."

L["settings.tpik_others.title"] = "TPIK des autres joueurs"
L["settings.tpik_others.desc"] = "Affiche la cinématique inverse des autres joueurs.\n\nPeut réduire les performances."

L["settings.tpik_framerate.title"] = "Fréquence TPIK des autres joueurs"
L["settings.tpik_framerate.desc"] = "Fréquence des calculs de cinématique inverse pour les autres joueurs du serveur.\n\nLes valeurs élevées peuvent réduire les performances."

L["settings.tpik_framerate_local.title"] = "Fréquence TPIK du joueur local"
L["settings.tpik_framerate_local.desc"] = "Fréquence des calculs de cinématique inverse pour votre personnage.\n\nLes valeurs élevées peuvent réduire les performances."

////////// Blur
L["settings.tabname.blur"] = "Flou"
L["settings.tabname.blur.desc"] = "Applique un effet de flou dans certaines situations."

L["settings.blur.cust_blur.title"] = "Flouter le monde pendant la personnalisation"
L["settings.blur.cust_blur.desc"] = "Floute l'arrière-plan lorsque le menu de personnalisation est ouvert."

L["settings.blur.fx_reloadblur.title"] = "Flouter le monde pendant le rechargement"
L["settings.blur.fx_reloadblur.desc"] = "Floute l'arrière-plan pendant le rechargement."

L["settings.blur.fx_animblur.title"] = "Flouter le monde à la sortie de l'arme"
L["settings.blur.fx_animblur.desc"] = "Floute l'arrière-plan lorsque vous sortez une arme."

L["settings.blur.fx_inspectblur.title"] = "Flouter le monde pendant l'inspection"
L["settings.blur.fx_inspectblur.desc"] = "Floute l'arrière-plan pendant l'inspection de l'arme."

L["settings.blur.fx_rtblur.title"] = "Flouter le monde avec les lunettes RT"
L["settings.blur.fx_rtblur.desc"] = "Floute l'arrière-plan pendant la visée avec une lunette à rendu séparé (RT)."

L["settings.blur.fx_adsblur.title"] = "Profondeur de champ de l'arme en visée"
L["settings.blur.fx_adsblur.desc"] = "Applique un effet de profondeur de champ au modèle de l'arme, floutant les hausses et les lunettes.\n\nUtilise le flou à disque de Poisson de github.com/spite/Wagner et le shader LightDoF de luluco250.\n\nPeut provoquer des plantages avec les processeurs graphiques Intel ARC/Iris modernes."
L["settings.blur.fx_adsblur.intel"] = "Profondeur de champ de l'arme (indisponible sur Intel)"

L["settings.blur.fx_adsblur_always.title"] = "Profondeur de champ permanente de l'arme"
L["settings.blur.fx_adsblur_always.desc"] = "Applique également l'effet hors visée, donnant un aspect flou à l'arrière de l'arme."

L["settings.blur.fx_adsblur_bleeding.title"] = "Fusion de l'arrière-plan"
L["settings.blur.fx_adsblur_bleeding.desc"] = "Effet de profondeur de champ avancé fusionnant doucement l'arrière-plan et l'arme pour un résultat plus réaliste.\n\nPeut avoir une incidence sur les performances."

L["settings.blur.fx_adsblur_bleeding_amount.title"] = "Intensité de la fusion"
L["settings.blur.fx_adsblur_bleeding_amount.desc"] = "Règle l'intensité de la fusion entre l'arrière-plan et l'arme."

////////// Effects
L["settings.tabname.effects"] = "Effets"
L["settings.tabname.effects.desc"] = "Réglez les différents effets visuels."

L["settings.effects.eject_fx.title"] = "Fumée à l'éjection des douilles"
L["settings.effects.eject_fx.desc"] = "Ajoute des étincelles et de la fumée lors de l'éjection des douilles.\n\nFaible incidence sur les performances."

L["settings.effects.eject_time.title"] = "Durée de vie des douilles"
L["settings.effects.eject_time.desc"] = "Durée, en secondes, pendant laquelle les douilles des armes ARC9 restent au sol.\n\nRéglez sur -1 pour les désactiver.\n\nL'incidence sur les performances dépend de la valeur choisie."

L["settings.effects.muzzle_light.title"] = "Lumière des tirs"
L["settings.effects.muzzle_light.desc"] = "Éclaire les alentours lors du tir avec une arme sans silencieux.\n\nFaible incidence sur les performances."

L["settings.effects.muzzle_others.title"] = "Effets de bouche des autres joueurs"
L["settings.effects.muzzle_others.desc"] = "Affiche les effets de bouche des armes ARC9 des autres joueurs.\n\nPeut légèrement réduire les performances."

L["settings.effects.allflash.title"] = "Lampes des autres joueurs"
L["settings.effects.allflash.desc"] = "Affiche les faisceaux des lampes de tous les joueurs.\n\nPeut réduire les performances."

L["settings.effects.lod.title"] = "Distance de changement du niveau de détail"
L["settings.effects.lod.desc"] = "Distance à partir de laquelle les modèles passent à une version moins détaillée, sans accessoires.\n\nLes valeurs faibles déclenchent ce changement plus près et peuvent améliorer les performances.\n\nLes valeurs élevées conservent les modèles détaillés plus loin, mais peuvent réduire les performances.\n\nLa distance TPIK est également concernée."

L["settings.effects.indoorsound.title"] = "Qualité des sons intérieurs"
L["settings.effects.indoorsound.desc"] = "Niveau de détail de la détection des environnements intérieurs.\n\nUne qualité réduite améliore les performances, mais peut rendre les sons intérieurs moins précis."

L["settings.effects.drawprojectedlights.title"] = "Lumières projetées sur l'arme"
L["settings.effects.drawprojectedlights.desc"] = "EXPÉRIMENTAL\n\nAffiche les lumières projetées, les lampes et les ombres en cascade sur l'arme et ses accessoires.\n\nPeut réduire les performances.\n\nActivé automatiquement avec l'extension « Real CSM »."

////////// Viewmodel Settings
L["settings.tabname.vm"] = "Arme en vue subjective"
L["settings.tabname.vm.desc"] = "Réglez l'affichage de l'arme en vue subjective."

L["settings.vm.vm_bobstyle.title"] = "Style de balancement"
L["settings.vm.vm_bobstyle.desc"] = "Choisissez parmi les styles de balancement proposés par l'équipe ARC9 et Valve."

L["settings.vm.fov.title"] = "Décalage du champ de vision"
L["settings.vm.fov.desc"] = "Ajoute cette valeur au champ de vision du modèle de l'arme.\n\nDes valeurs trop élevées ou trop faibles peuvent provoquer des défauts visuels."

L["settings.vm.vm_addx.title"] = "Position de l'arme - axe X"
L["settings.vm.vm_addx.desc"] = "Déplace le modèle de l'arme vers la gauche ou la droite."

L["settings.vm.vm_addy.title"] = "Position de l'arme - axe Y"
L["settings.vm.vm_addy.desc"] = "Déplace le modèle de l'arme vers le haut ou le bas."

L["settings.vm.vm_addz.title"] = "Position de l'arme - axe Z"
L["settings.vm.vm_addz.desc"] = "Avance ou recule le modèle de l'arme."

L["settings.vm.vm_cambob.title"] = "Balancement pendant le sprint"
L["settings.vm.vm_cambob.desc"] = "Fait bouger la caméra pendant le sprint."

L["settings.vm.vm_cambobwalk.title"] = "Balancement pendant la marche"
L["settings.vm.vm_cambobwalk.desc"] = "Fait bouger la caméra pendant la marche."

L["settings.vm.vm_cambobintensity.title"] = "Intensité"
L["settings.vm.vm_cambobintensity.desc"] = "Intensité du balancement pendant la marche et le sprint."

L["settings.vm.vm_camstrength.title"] = "Intensité de la caméra de l'arme"
L["settings.vm.vm_camstrength.desc"] = "Règle les mouvements de caméra des animations de l'arme, par exemple pendant le rechargement ou l'inspection.\n\nPeut atténuer ou accentuer le mal des transports.\n\nPeut perturber le comportement de certains packs d'armes."

L["settings.vm.vm_camrollstrength.title"] = "Intensité du roulis de la caméra"
L["settings.vm.vm_camrollstrength.desc"] = "Règle le roulis de caméra des animations de l'arme, par exemple pendant le rechargement ou l'inspection.\n\nPeut atténuer ou accentuer le mal des transports."

////////////////////// Crosshair & Scopes
L["settings.tabname.crosshairscopes"] = "Réticule et lunettes"
L["settings.tabname.crosshairscopes.desc"] = "Réglez les paramètres du réticule et des lunettes."

////////// Crosshair
L["settings.tabname.crosshair"] = "Réticule central"
L["settings.tabname.crosshair.desc"] = "Réglez les paramètres du réticule central."

L["settings.crosshair.cross_enable.title"] = "Activer le réticule central"
L["settings.crosshair.cross_enable.desc"] = "Active le réticule central."

L["settings.crosshair.crosshair_force.title"] = "Forcer le réticule central"
L["settings.crosshair.crosshair_force.desc"] = "Affiche le réticule même avec les armes qui le désactivent normalement."

L["settings.crosshair.crosshair_static.title"] = "Réticule fixe"
L["settings.crosshair.crosshair_static.desc"] = "Empêche le réticule de bouger pendant le tir.\n\nPeut manquer de précision avec les armes dont le réticule est décentré."

L["settings.crosshair.crosshair_target.title"] = "Réticule rouge sur une cible"
L["settings.crosshair.crosshair_target.desc"] = "Colore le réticule en rouge lorsqu'il survole un joueur ou un PNJ."

L["settings.crosshair.crosshair_peeking.title"] = "Réticule en visée dégagée"
L["settings.crosshair.crosshair_peeking.desc"] = "Affiche le réticule lorsque vous dégagez la visée."

L["settings.crosshair.crosshair_sgstyle.title"] = "Style du réticule de fusil à pompe"
L["settings.crosshair.crosshair_sgstyle.desc"] = "Modifie le réticule des armes tirant plusieurs projectiles simultanément.\n\nLa dernière option affiche autant de points que de projectiles tirés."

L["settings.crosshair.crosshair_sgstyle_fullcircle"] = "Cercle fermé"
L["settings.crosshair.crosshair_sgstyle_four"] = "4 demi-cercles"
L["settings.crosshair.crosshair_sgstyle_two"] = "2 demi-cercles"
L["settings.crosshair.crosshair_sgstyle_dots"] = "Points classiques"
L["settings.crosshair.crosshair_sgstyle_dots_accurate"] = "Un point par projectile"

L["settings.crosshair.cross.title"] = "Couleur du réticule"
L["settings.crosshair.cross.desc"] = "Couleur du réticule central."

L["settings.crosshair.cross_size_mult.title"] = "Taille du réticule"
L["settings.crosshair.cross_size_mult.desc"] = "Multiplie la taille du réticule par cette valeur."

L["settings.crosshair.cross_size_dot.title"] = "Taille du point central"
L["settings.crosshair.cross_size_dot.desc"] = "Multiplie la taille du point central du réticule par cette valeur."

L["settings.crosshair.cross_size_prong.title"] = "Largeur des branches du réticule"
L["settings.crosshair.cross_size_prong.desc"] = "Multiplie la largeur des branches du réticule par cette valeur."

////////// Optics
L["settings.tabname.optics"] = "Optiques"
L["settings.tabname.optics.desc"] = "Réglez les optiques et leur fonctionnement."

L["settings.gameplay.toggleads.title"] = "Visée à bascule"
L["settings.gameplay.toggleads.desc"] = "Une pression sur la touche de visée active ou désactive la visée."

L["settings.gameplay.cheapscopes.title"] = "Lunettes RT économes"
L["settings.gameplay.cheapscopes.desc"] = "Méthode de visée économe grossissant toute la vue au lieu de calculer un rendu séparé du monde dans la lunette.\n\nPeut améliorer les performances selon la taille de la carte.\n\nIncompatible avec « Afficher l'arme dans la lunette RT »."

L["settings.gameplay.fx_rtvm.title"] = "Afficher l'arme dans la lunette RT"
L["settings.gameplay.fx_rtvm.desc"] = "EXPÉRIMENTAL\n\nAffiche l'arme et ses accessoires dans les lunettes à rendu séparé.\n\nPeut fortement réduire les performances.\n\nIncompatible avec « Lunettes RT économes »."

L["settings.gameplay.compensate_sens.title"] = "Sensibilité de visée dynamique"
L["settings.gameplay.compensate_sens.desc"] = "Adapte automatiquement la sensibilité de visée au grossissement de l'arme et de l'optique."

L["settings.gameplay.sensmult.title"] = "Multiplicateur de sensibilité de visée"
L["settings.gameplay.sensmult.desc"] = "Multiplie globalement la sensibilité de visée par cette valeur.\n\nUne valeur plus faible ralentit la sensibilité."

L["settings.gameplay.gradualsens.title"] = "Sensibilité de visée progressive"
L["settings.gameplay.gradualsens.desc"] = "Adapte progressivement la sensibilité lors de l'entrée et de la sortie de visée."

L["settings.gameplay.color.reflex.title"] = "Couleur du viseur reflex"
L["settings.gameplay.color.reflex.desc"] = "Couleur du réticule des viseurs reflex et holographiques.\n\nCertaines optiques ne prennent pas ce réglage en charge."

L["settings.gameplay.color.scope.title"] = "Couleur du réticule de lunette"
L["settings.gameplay.color.scope.desc"] = "Couleur du réticule des lunettes à rendu séparé.\n\nCertaines optiques ne prennent pas ce réglage en charge."

L["settings.gameplay.fx_rt_alwaysdraw.title"] = "Aperçu des lunettes RT"
L["settings.gameplay.fx_rt_alwaysdraw.desc"] = "Affiche un aperçu de la lunette et de son réticule lorsqu'elle pointe vers le centre de l'écran hors visée.\n\nUtilise la méthode des lunettes économes et a peu d'incidence sur les performances."

L["settings.gameplay.fx_rt_shader.title"] = "Effets avancés des lunettes RT"
L["settings.gameplay.fx_rt_shader.desc"] = "Ajoute une aberration chromatique, une déformation des lentilles et une parallaxe avancée dans les lunettes RT.\n\nL'incidence sur les performances n'est pas connue.\n\nEffet basé sur shadertoy.com/view/WX2cRd de science6uru2."

L["settings.gameplay.fx_rt_fxaa.title"] = "Anticrénelage FXAA des lunettes RT"
L["settings.gameplay.fx_rt_fxaa.desc"] = "Applique un anticrénelage approximatif rapide (FXAA) pour adoucir l'image des lunettes, car l'anticrénelage MSAA de Source ne fonctionne pas sur les rendus séparés.\n\nAdaptation d'Evgeny Akabenko, utilisée avec autorisation."

////////////////////// Gameplay
L["settings.tabname.gameplay"] = "Jouabilité"

////////// General
L["settings.tabname.general"] = "Général"
L["settings.tabname.general.desc"] = "Paramètres généraux de jouabilité."

L["settings.gameplay.dtap_sights.title"] = "Double pression sur Utiliser pour changer de viseur"
L["settings.gameplay.dtap_sights.desc"] = "Permet de changer d'optique en appuyant deux fois sur la touche Utiliser."

L["settings.gameplay.autoreload.title"] = "Rechargement automatique"
L["settings.gameplay.autoreload.desc"] = "Recharge automatiquement l'arme lorsqu'elle est vide."

L["settings.server.gameplay.recoilshake.title"] = "Variation du champ de vision au recul"
L["settings.server.gameplay.recoilshake.desc"] = "Fait varier brièvement le champ de vision pendant le tir."

L["settings.server.gameplay.recoilcamshake.title"] = "Secousse de caméra au recul"
L["settings.server.gameplay.recoilcamshake.desc"] = "Fait varier le roulis de la caméra pendant le tir."

////////// Functionality
L["settings.tabname.features"] = "Fonctionnalités"
L["settings.tabname.features.desc"] = "Réglez les différentes fonctionnalités ARC9."

L["settings.server.gameplay.mod_sway.title"] = "Activer les oscillations de l'arme"
L["settings.server.gameplay.mod_sway.desc"] = "Active les oscillations si l'arme les prend en charge.\n\nLes mouvements de l'arme décentrent son modèle et le réticule."


L["settings.server.gameplay.breath_infinite.title"] = "Souffle illimité"
L["settings.server.gameplay.breath_infinite.desc"] = "Retenir son souffle ne vide plus la jauge de souffle."

L["settings.gameplay.togglebreath.title"] = "Souffle à bascule"
L["settings.gameplay.togglebreath.desc"] = "Une pression sur la touche de sprint active ou désactive la retenue du souffle."

L["settings.centerhint.breath_hud.title"] = "Indication de souffle"
L["settings.centerhint.breath_hud.desc"] = "Affiche une jauge de souffle lorsque vous retenez votre respiration."

L["settings.centerhint.breath_pp.title"] = "Effets visuels du souffle"

L["settings.server.gameplay.mod_peek.title"] = "Activer la visée dégagée"
L["settings.server.gameplay.mod_peek.desc"] = "Active la visée dégagée si l'arme la prend en charge.\n\nPermet d'abaisser l'arme pendant la visée tout en conservant les avantages de la visée."

L["settings.gameplay.togglepeek.title"] = "Visée dégagée à bascule"
L["settings.gameplay.togglepeek.desc"] = "Une pression sur la touche correspondante active ou désactive la visée dégagée."

L["settings.gameplay.togglepeek_reset.title"] = "Réinitialiser la visée dégagée"
L["settings.gameplay.togglepeek_reset.desc"] = "Désactive la visée dégagée lorsque vous quittez la visée."






L["settings.server.aimassist.heads.title"] = "Viser la tête"
L["settings.server.aimassist.heads.desc"] = "Dirige l'aide à la visée vers la tête plutôt que vers le torse de la cible."

L["settings.server.gameplay.manualbolt.title"] = "Exiger le réarmement manuel"
L["settings.server.gameplay.manualbolt.desc"] = "Les armes à réarmement manuel doivent être réarmées en appuyant sur la touche de rechargement."

L["settings.server.gameplay.lean.title"] = "Autoriser l'inclinaison"
L["settings.server.gameplay.lean.desc"] = "Autorise les joueurs à s'incliner vers la gauche ou la droite. Concerne également l'inclinaison automatique."

L["settings.gameplay.autolean.title"] = "Inclinaison automatique"
L["settings.gameplay.autolean.desc"] = "Tente de s'incliner automatiquement à proximité d'un couvert."

L["settings.gameplay.togglelean.title"] = "Inclinaison à bascule"
L["settings.gameplay.togglelean.desc"] = "Une pression sur la touche d'inclinaison gauche ou droite active ou désactive l'inclinaison."


L["settings.server.gameplay.never_ready.title"] = "Désactiver les animations de préparation"
L["settings.server.gameplay.never_ready.desc"] = "Supprime l'animation de préparation jouée lorsque vous sortez une arme pour la première fois."



L["settings.server.gameplay.equipment_generate_ammo.title"] = "Créer des munitions propres aux équipements"
L["settings.server.gameplay.equipment_generate_ammo.desc"] = "Le moteur Source est limité à 255 types de munitions. Désactiver cette option peut résoudre des erreurs lorsque de nombreuses extensions sont installées.\n\nUn redémarrage est nécessaire."

L["settings.server.gameplay.realrecoil.title"] = "Activer le recul visuel physique"
L["settings.server.gameplay.realrecoil.desc"] = "Certaines armes utilisent un relèvement physique du canon : elles tirent dans la direction de leur modèle plutôt qu'au centre de l'écran.\n\nCe réglage est essentiel à l'équilibrage de certains packs d'armes."

L["settings.server.gameplay.mod_bodydamagecancel.title"] = "Neutraliser les multiplicateurs corporels"
L["settings.server.gameplay.mod_bodydamagecancel.desc"] = "Neutralise les multiplicateurs de dégâts corporels par défaut.\n\nDésactivez uniquement si une autre extension remplit cette fonction."

////////////////////// Customization
L["settings.tabname.customization"] = "Personnalisation"

////////// Customization Menu
L["settings.tabname.custmenu"] = "Menu de personnalisation"
L["settings.tabname.custmenu.desc"] = "Réglez les paramètres du menu de personnalisation."

L["settings.custmenu.hud_color.title"] = "Couleur d'accentuation du menu"
L["settings.custmenu.hud_color.desc"] = "Modifie la couleur d'accentuation du menu de personnalisation."

L["settings.custmenu.hud_lightmode.title"] = "Thème clair"
L["settings.custmenu.hud_lightmode.desc"] = "Utilise des couleurs plus claires dans le menu de personnalisation.\n\nIl s'agit du thème ARC9 d'origine."

L["settings.custmenu.hud_holiday.title"] = "Thème festif"
L["settings.custmenu.hud_holiday.desc"] = "Adapte les couleurs du menu de personnalisation à certaines fêtes.\n\nRemplace la couleur d'accentuation personnalisée."

L["settings.custmenu.cust_light.title"] = "Activer l'éclairage"
L["settings.custmenu.cust_light.desc"] = "Active une lumière facilitant l'observation de votre arme."

L["settings.custmenu.cust_light_brightness.title"] = "Luminosité de l'éclairage"
L["settings.custmenu.cust_light_brightness.desc"] = "Règle la luminosité de l'éclairage."

L["settings.custmenu.cust_hints.title"] = "Afficher les commandes"
L["settings.custmenu.cust_hints.desc"] = "Affiche les commandes en bas à droite du menu de personnalisation."

L["settings.custmenu.cust_tips.title"] = "Afficher les conseils généraux"
L["settings.custmenu.cust_tips.desc"] = "Affiche les conseils généraux en bas à gauche du menu de personnalisation."

L["settings.custmenu.cust_exit_reset_sel.title"] = "Réinitialiser l'emplacement actif à la fermeture"
L["settings.custmenu.cust_exit_reset_sel.desc"] = "Réinitialise l'emplacement de personnalisation actif lorsque le menu est rouvert."

L["settings.custmenu.autosave.title"] = "Enregistrer automatiquement les accessoires"
L["settings.custmenu.autosave.desc"] = "Enregistre automatiquement les accessoires équipés à la fermeture du menu. Les réinstalle lorsque vous faites réapparaître l'arme."


L["settings.fancyspawnmenu.title"] = "Menu d'apparition amélioré"
L["settings.fancyspawnmenu.desc"] = "Active le menu d'apparition amélioré dans les catégories d'armes ARC9.\n\nRechargez le menu pour appliquer le changement avec la commande « spawnmenu_reload »."



L["settings.gameplay.controller.title"] = "Mode manette"
L["settings.gameplay.controller.desc"] = "Active les éléments d'interface adaptés aux manettes."

L["settings.gameplay.controllerglyphs.title"] = "Symboles de manette"
L["settings.gameplay.controllerglyphs.desc"] = "Ouvre un menu permettant de modifier les symboles affichés en mode manette."

////////////////////// Attachments & NPCs

////////// Customization
L["settings.tabname.customization.desc"] = "Réglez la personnalisation des armes."

L["settings.server.custmenu.atts_nocustomize.title"] = "Désactiver la personnalisation"
L["settings.server.custmenu.atts_nocustomize.desc"] = "Empêche les joueurs d'ouvrir le menu de personnalisation.\n\nNe concerne pas les administrateurs."

L["settings.server.custmenu.blacklist.open"] = "OUVRIR LE MENU"






////////// NPC Settings









////////////////////// Bullet Physics
L["settings.tabname.bulletphysics"] = "Physique des projectiles"

////////// Bullet Physics
L["settings.tabname.bulletphysics.desc"] = "Réglez les paramètres des projectiles physiques."

L["settings.server.bulletphysics.bullet_physics.title"] = "Activer les projectiles physiques"
L["settings.server.bulletphysics.bullet_physics.desc"] = "Les armes compatibles tirent des projectiles physiques affectés par la gravité, la résistance de l'air et le temps de trajet."

L["settings.server.bulletphysics.bullet_gravity.title"] = "Gravité des projectiles"
L["settings.server.bulletphysics.bullet_gravity.desc"] = "Intensité de l'effet de la gravité sur les projectiles physiques."

L["settings.server.bulletphysics.bullet_drag.title"] = "Traînée des projectiles"
L["settings.server.bulletphysics.bullet_drag.desc"] = "Résistance de l'air appliquée aux projectiles physiques."

L["settings.server.bulletphysics.bullet_lifetime.title"] = "Durée de vie des projectiles"
L["settings.server.bulletphysics.bullet_lifetime.desc"] = "Durée, en secondes, avant la suppression d'un projectile physique."

L["settings.server.bulletphysics.bullet_physics_shotguns.title"] = "Projectiles physiques pour les fusils à pompe"
L["settings.server.bulletphysics.bullet_physics_shotguns.desc"] = "Utilise également des projectiles physiques pour les fusils à pompe ; sinon, ils utilisent des tirs instantanés."

L["settings.server.bulletphysics.ricochet.title"] = "Activer les ricochets"
L["settings.server.bulletphysics.ricochet.desc"] = "Permet aux projectiles de rebondir sur les surfaces dures et de toucher d'autres cibles.\n\nL'efficacité dépend de l'arme."

L["settings.server.bulletphysics.mod_penetration.title"] = "Activer la pénétration"
L["settings.server.bulletphysics.mod_penetration.desc"] = "Permet aux projectiles de traverser les couverts et de toucher les cibles cachées derrière.\n\nL'efficacité dépend de l'arme."

////////////////////// Modifiers

////////// Quick Stat Modifiers



L["settings.server.quickstat.mod_muzzlevelocity.desc"] = "Multiplie la vitesse des projectiles physiques."


L["settings.server.gameplay.mod_nearwall.title"] = "Activer la détection des murs proches"
L["settings.server.gameplay.mod_nearwall.desc"] = "Activer la détection des murs proches"


////////////////////// Developer
L["settings.tabname.developer"] = "Développement"

////////// Developer Settings
L["settings.tabname.developer.settings"] = "Paramètres de développement"
L["settings.tabname.developer.settings.desc"] = "Paramètres généraux destinés aux développeurs."

L["settings.server.developer.reloadlangs.title"] = "Recharger les langues"
L["settings.server.developer.reloadlangs.desc"] = "Recharge tous les fichiers de langue ARC9."

L["settings.server.developer.reloadatts.title"] = "Recharger les accessoires"
L["settings.server.developer.reloadatts.desc"] = "Recharge tous les accessoires ARC9."

L["settings.server.developer.dev_always_ready.title"] = "Préparation systématique"
L["settings.server.developer.dev_always_ready.desc"] = "Joue systématiquement l'animation de préparation des armes."

L["settings.server.developer.dev_benchgun.title"] = "Arme de banc d'essai"
L["settings.server.developer.dev_benchgun.desc"] = "Maintient le modèle de l'arme en place, indépendamment de la position du joueur."

L["settings.server.developer.dev_crosshair.title"] = "Réticule de développement"
L["settings.server.developer.dev_crosshair.desc"] = "Réticule indiquant le point visé exact et certaines variables utiles.\n\nRéservé aux administrateurs."

L["settings.server.developer.dev_show_affectors.title"] = "Afficher les facteurs actifs"
L["settings.server.developer.dev_show_affectors.desc"] = "Affiche dans le réticule de développement les facteurs de modification actuellement appliqués."

L["settings.server.developer.dev_show_shield.title"] = "Afficher le bouclier"
L["settings.server.developer.dev_show_shield.desc"] = "Affiche le modèle de protection du bouclier du joueur."

L["settings.server.developer.dev_greenscreen.title"] = "Fond vert"
L["settings.server.developer.dev_greenscreen.desc"] = "Applique un fond vert dans le menu de personnalisation.\n\nUtile pour les captures d'écran.\n\nAvec HDR, réglez « mat_bloom_scalefactor_scalar » sur 0."

L["settings.server.developer.presets_clear.title"] = "Effacer les données de l'arme"
L["settings.server.developer.presets_clear.desc"] = "Efface les configurations, les icônes et les configurations d'origine de l'arme tenue.\n\nSi aucune arme ARC9 n'est équipée, efface ces données pour toutes les armes ARC9."

L["settings.server.developer.reload"] = "RECHARGER"
L["settings.server.developer.clear"] = "EFFACER"

L["settings.developer.ignore_dx.title"] = "Ignorer l'avertissement DirectX"
L["settings.developer.ignore_dx.desc"] = "Ignore l'avertissement signalant une version de DirectX autre que 9, par exemple sous Linux."

////////// Asset Caching
L["settings.tabname.assetcache"] = "Mise en cache des ressources"
L["settings.tabname.assetcache.desc"] = "La mise en cache de certaines ressources peut réduire les saccades.\n\nAvec un disque dur ou de nombreuses extensions, ces options modifient le comportement du chargement initial."

L["settings.server.assetcache.precache_sounds_onfirsttake.title"] = "À l'équipement : précharger les sons"
L["settings.server.assetcache.precache_sounds_onfirsttake.desc"] = "Précharge les sons de tir de l'arme ARC9 équipée.\n\nPeut provoquer une courte pause lors du premier équipement d'une arme."

L["settings.server.assetcache.precache_attsmodels_onfirsttake.title"] = "À l'équipement : précharger les accessoires"
L["settings.server.assetcache.precache_attsmodels_onfirsttake.desc"] = "Précharge les modèles de tous les accessoires ARC9 lorsqu'une arme ARC9 est équipée.\n\nPeut provoquer une longue pause, selon la quantité de contenu ARC9."

L["settings.server.assetcache.precache_wepmodels_onfirsttake.title"] = "À l'équipement : précharger les armes"
L["settings.server.assetcache.precache_wepmodels_onfirsttake.desc"] = "Précharge tous les modèles d'armes en vue subjective lorsqu'une arme ARC9 est équipée.\n\nPeut provoquer une très longue pause, selon la quantité de contenu ARC9."

L["settings.server.assetcache.precache_allsounds_onstartup.title"] = "Au démarrage : précharger les sons"
L["settings.server.assetcache.precache_allsounds_onstartup.desc"] = "Précharge les sons de tir de toutes les armes ARC9 au démarrage du serveur.\n\nPeut provoquer une pause temporaire."

L["settings.server.assetcache.precache_attsmodels_onstartup.title"] = "Au démarrage : précharger les accessoires"
L["settings.server.assetcache.precache_attsmodels_onstartup.desc"] = "Précharge les modèles de tous les accessoires ARC9 au démarrage du serveur.\n\nPeut provoquer une longue pause, selon la quantité de contenu ARC9."

L["settings.server.assetcache.precache_wepmodels_onstartup.title"] = "Au démarrage : précharger les armes"
L["settings.server.assetcache.precache_wepmodels_onstartup.desc"] = "Précharge tous les modèles d'armes ARC9 en vue subjective au démarrage du serveur.\n\nPeut provoquer une très longue pause, selon la quantité de contenu ARC9."

L["settings.server.assetcache.precache_allsounds.title"] = "Mettre tous les sons en cache"
L["settings.server.assetcache.precache_allsounds.desc"] = "Précharge tous les sons de tir des armes ARC9.\n\nPeut provoquer une pause temporaire."

L["settings.server.assetcache.precache_attsmodels.title"] = "Mettre les modèles d'accessoires en cache"
L["settings.server.assetcache.precache_attsmodels.desc"] = "Précharge tous les modèles d'accessoires ARC9.\n\nPeut provoquer une longue pause, selon la quantité de contenu ARC9."

L["settings.server.assetcache.precache_wepmodels.title"] = "Mettre les modèles d'armes en cache"
L["settings.server.assetcache.precache_wepmodels.desc"] = "Précharge tous les modèles d'armes ARC9 en vue subjective.\n\nPeut provoquer une très longue pause, selon la quantité de contenu ARC9."

L["settings.server.assetcache"] = "METTRE EN CACHE"
L["settings.server.assetcache.all"] = "TOUT METTRE EN CACHE"

////////// Print to Console
L["settings.tabname.printconsole"] = "Afficher dans la console"
L["settings.tabname.printconsole.desc"] = "Cliquez sur « Afficher » pour envoyer les informations demandées dans la console de développement."

L["settings.server.printconsole.dev_listmyatts.title"] = "Afficher mes accessoires"
L["settings.server.printconsole.dev_listmyatts.desc"] = "Affiche les noms internes de tous les accessoires équipés."

L["settings.server.printconsole.dev_listanims.title"] = "Afficher les animations"
L["settings.server.printconsole.dev_listanims.desc"] = "Affiche la liste complète des animations internes et leur durée."

L["settings.server.printconsole.dev_listbones.title"] = "Afficher les os"
L["settings.server.printconsole.dev_listbones.desc"] = "Affiche la liste des os du squelette du modèle de l'arme."

L["settings.server.printconsole.dev_listbgs.title"] = "Afficher les groupes de corps"
L["settings.server.printconsole.dev_listbgs.desc"] = "Affiche la liste des groupes de corps du modèle de l'arme."

L["settings.server.printconsole.dev_listatts.title"] = "Afficher les attaches QC"
L["settings.server.printconsole.dev_listatts.desc"] = "Affiche toutes les attaches QC du modèle de l'arme."

L["settings.server.printconsole.dev_listmats.title"] = "Afficher les matériaux"
L["settings.server.printconsole.dev_listmats.desc"] = "Affiche la liste des matériaux utilisés par le modèle de l'arme."

L["settings.server.printconsole.dev_export.title"] = "Afficher le code d'exportation"
L["settings.server.printconsole.dev_export.desc"] = "Affiche le code d'exportation des accessoires équipés.\n\nCe code peut être conservé ou partagé pour charger rapidement une configuration."

L["settings.server.printconsole.dev_getjson.title"] = "Afficher le JSON de l'arme"
L["settings.server.printconsole.dev_getjson.desc"] = "Affiche les données JSON de l'arme."

L["settings.server.printconsole"] = "AFFICHER"

////////////////////// ARC9 Premium
L["premium.title"] = "ARC9 Premium"
L["premium.desc"] = "ARC9 Premium propose davantage de personnalisation pour remercier les personnes qui soutiennent financièrement l'extension."

L["premium.requires"] = "Nécessite <color=255,106,0>ARC9 Premium</color>."
L["premium.acquire"] = "Souscrire à <color=255,106,0>ARC9 Premium</color>"

L["premium.ownedno"] = "<color=255,106,0>ARC9 Premium</color> : <color=255,100,100>non possédé</color>"
L["premium.owned"] = "<color=255,106,0>ARC9 Premium</color> : <color=255,100,100>possédé</color>"

L["premium.help"] = "Présentation d'ARC9 Premium"
L["premium.help.header"] = "Guide d'ARC9 Premium"
L["premium.help.desc"] = "Créer des extensions demande du temps et des ressources. ARC9 est gratuit et le restera. Si vous souhaitez soutenir financièrement la base, vous pouvez le faire et recevoir des avantages en retour."

L["premium.help.ownedbutnoaccess"] = "Vous avez acheté ARC9 Premium récemment sans obtenir l'accès automatique ? Contactez le serveur Discord Doves International pour obtenir de l'aide.\nPréparez une preuve d'achat : une simple déclaration d'achat ne suffit pas."

L["premium.content"] = "Inclus dans <color=255,106,0>ARC9 Premium</color> :"
L["premium.content.list"] = "- Emplacements de personnalisation illimités, au lieu de 32\n- Configurations illimitées, au lieu de 10 par arme\n- Accès aux modificateurs avancés*\n- Mode d'interface RVB exclusif\n- Camouflages exclusifs disponibles dans la base\n- Salon d'assistance Discord exclusif**\n- Menu d'apparition amélioré et exclusif**\n- Performances et apparence TPIK améliorées**\n\n*Droits administrateur nécessaires sur un serveur\n**Indisponible avec l'<color=255,106,0>essai gratuit</color>\n"

L["premium.purchased"] = "Achat d'<color=255,106,0>ARC9 Premium</color> effectué !"
L["premium.purchased.desc"] = "Merci d'avoir acheté ARC9 Premium ! Vous avez rendu l'oiseau très heureux !\n\nUn reçu sera envoyé à votre adresse électronique associée.\n\nSi l'accès aux avantages n'est pas immédiat, reconnectez-vous au serveur ou redémarrez le jeu.\n\nSi le problème persiste, rendez-vous sur le serveur Discord Doves International avec une preuve d'achat valide pour obtenir de l'aide.\n"

L["premium.freetrial"] = "Vous avez reçu <color=255,106,0>ARC9 Premium (essai gratuit)</color> !"
L["premium.freetrial.desc"] = "Merci de soutenir ARC9 ! Vous avez rendu l'oiseau très heureux !\n\nPour vous remercier, nous vous offrons ARC9 Premium pendant <color=255,106,0>3 jours</color> !\n\nSi l'accès aux avantages n'est pas immédiat, reconnectez-vous au serveur ou redémarrez le jeu.\n\nSi le problème persiste, rendez-vous sur le serveur Discord Doves International avec une preuve d'achat valide pour obtenir de l'aide.\n"

L["premium.payment.info"] = "L'achat d'ARC9 Premium donne immédiatement accès aux avantages indiqués pour la durée choisie.\nUn nouvel achat prolonge cette durée automatiquement à l'expiration de la période précédente.\nUne fois la durée écoulée sans nouvel achat, l'accès à ARC9 Premium prend fin.\n\nLes personnalisations déjà créées, notamment les emplacements d'accessoires, les configurations et les réticules colorés, restent disponibles, mais ne peuvent plus être modifiées ou complétées.\n"

L["premium.payment.free.title"] = "ARC9 Premium (essai gratuit)"
L["premium.payment.free.desc"] = "Prix : <color=100,255,100>GRATUIT</color>\n\nARC9 Premium pendant <color=255,106,0>3 jours</color>.\n"

L["premium.payment.month.title"] = "ARC9 Premium (1 mois)"
L["premium.payment.month.desc"] = "Prix : <color=100,255,100>$5</color>\n\nARC9 Premium pendant <color=255,106,0>1 mois</color>.\n"

L["premium.payment.3mon.title"] = "ARC9 Premium (3 mois)"
L["premium.payment.3mon.desc"] = "Prix : <color=100,255,100>$15</color>\n\nARC9 Premium pendant <color=255,106,0>3 mois</color>.\n"

L["premium.payment.6mon.title"] = "ARC9 Premium (6 + 1 mois)"
L["premium.payment.6mon.desc"] = "Prix : <color=100,255,100>$30</color> [ OFFRE ]\n\nARC9 Premium pendant <color=255,106,0>6 mois</color>.\nAvec <color=100,255,100>un mois offert</color> !\n"

