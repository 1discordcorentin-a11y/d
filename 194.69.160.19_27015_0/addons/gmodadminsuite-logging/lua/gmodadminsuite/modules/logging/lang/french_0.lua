-- oink.industries
-- lua source: addons/gmodadminsuite-logging/lua/gmodadminsuite/modules/logging/lang/french.lua
return {
	Name = "Français",
	Flag = "flags16/fr.png",
	Phrases = function() return {

		module_name = "Billy's Logs",

		no_data                     = "Aucune donnée",
		missing_data                = "Données manquantes",
		add_to_evidence_box         = "Ajouter à la boite à preuves",
		livelogs_show_logs_for      = "Afficher les Logs pour",
		background_color            = "Couleur d'arrière-plan",
		health_abbrieviated         = "%d PV",
		livelogs                    = "Logs en Direct",
		exit_deep_storage           = "Quitter le Stockage Interne",
		log_formatting              = "Formatage des logs",
		strings                     = "Variables",
		when                        = "Quand",
		copy_log                    = "Copier Log",
		evidence_box                = "Boîte à preuves",
		evidence_export_title       = "Export de la boîte à preuves",
		date_label                  = "Date",
		exported_by                 = "Exporté par",
		involved_players            = "Joueurs impliqués",
		export_columns              = "Catégorie / Module / ID / Horodatage / Log",
		livelogs_position_x         = "Position X (pixels)",
		width                       = "Largeur",
		color                       = "Couleur",
		help                        = "Aide",
		apply_filter                = "Appliquer le filtre",
		live_log_antispam           = "< journal en direct supprimé pour antispam >",
		settings                    = "Paramètres",
		loading_ellipsis            = "Chargement...",
		livelogs_enabled            = "Activer les logs en temps réel",
		armor_abbrieviated          = "%d ARM",
		deep_storage                = "Stockage Interne",
		all_logs                    = "Tous les logs",
		logs                        = "Logs",
		padding                     = "Bordure (pixels)",
		livelogs_position_y         = "Position Y (pixels)",
		livelogs_rows_help          = "Quel est le nombre maximal de logs devant être affichés ?",
		livelogs_rows               = "Rangées (Nombre de Logs)",
		livelogs_color_help         = "Les logs doivent-ils être affichés en couleur ?",
		export_to_clipboard         = "Exporter vers le presse-papiers",
		players                     = "Joueurs",
		script_page                 = "Page de Script",
		wiki                        = "Wiki",
		module                      = "Module",
		modules                     = "Modules",
		localization                = "Localisation",
		view_deep_storage           = "Afficher Stockage Interne",
		copied                      = "Copié !",
		operator                    = "Opérateur",
		log                         = "Log",
		reset_to_defaults           = "Réinitialiser",
		livelogs_show_logs_for_help = "Combien de secondes les logs doivent-ils être affichés ?\nMettez 0 pour toujours.",
		advanced_search             = "Recherche Avancée",
		quick_search                = "Recherche Rapide",
		quick_search_ellipsis       = "Recherche Rapide...",
		entities                    = "Entités",
		tutorial                    = "Tutoriel",
		clear_filters               = "Nettoyer Filtre",
		clear_filter                = "Effacer le filtre",
		manual_steamid_ellipsis     = "SteamID manuel...",
		no_results_found            = "Aucun résultat trouvé",
		add_player                  = "+ Ajouter Joueur",
		add_module                  = "+ Ajouter Module",
		add_entity                  = "+ Ajouter une entité",
		add_string                  = "+ Ajouter Variable",
		modules_search_tooltip      = "Quel(s) module(s) souhaitez-vous inclure ? (laissez blanc pour aucun module)",
		players_search_tooltip      = "Quel(s) joueur(s) cherchez-vous ? (laissez blanc pour n'importe quel joueur)",
		entities_search_tooltip     = "Quelle entité cherchez-vous ? (SWEPs, SENTs, véhicule, props, classes, etc.)",
		strings_search_tooltip      = "Recherchez-vous un texte spécifique ?",
		class_name_ellipsis         = "Nom de la classe...",
		add_string_popup_title      = "Ajouter Variable",
		add_string_popup_text       = "Entrez le texte que vous essayez de trouver.",
		text_ellipsis               = "Texte...",
		click_to_focus              = "Cliquez pour obtenir le focus",
		right_click_to_focus        = "Clic droit pour obtenir le focus",
		highlight_color             = "Couleur de surlignage",
		weapon_color                = "Couleur d'Armes",
		money_color                 = "Couleur d'Argent",
		vehicle_color               = "Couleur de Véhicules",
		entity_color                = "Couleur des entités",
		health_color                = "Couleur de Santé",
		armor_color                 = "Couleur d'Armure",
		usergroup_color             = "Couleur de Grade",
		unavailable_color           = "Couleur Indisponible/Inconnue",
		learn_more                  = "En savoir plus",
		player_combats              = "Combats de joueurs",
		took_damage                 = "[a pris %d dgts]",
		open_pvp_event_report       = "Ouvrir le rapport de l'évènement PvP",
		remove                      = "Retirer",
		greedy                      = "Gourmande",
		greedy_tip                  = "Si votre recherche est conséquente, le système tentera de faire correspondre le plus de logs possible. Si elle n'est pas conséquente, il tentera de faire correspondre le moins de logs possible.",
		log_colouring               = "Coloration des Logs",
		done_exclamation            = "Terminé !",
		module_settings             = "Paramètres des Modules",
		storage_settings            = "Paramètres du Stockage",
		third_party_addons          = "Addons Tiers",
		pvp_settings                = "Système de Log PvP",
		live_logs_settings          = "Paramètres de Logs en Direct",
		logging_settings            = "Paramètres de Logs",
		enabled_modules             = "Modules Activés",
		permissions                 = "Permissions",
		gamemode_modules            = "Modules de Mode de Jeu",
		saved_exclamation           = "Sauvegardé !",
		save_settings               = "Sauvegarder Paramètres",
		weapon_class                = "Classe d'Arme",
		enter_weapon_class          = "Entrez la classe de l'arme.\nVous ne la connaissez pas ? Ouvrez votre menu d'apparition, faites un clic droit sur une arme puis sélectionnez \"Copier dans le presse-papiers\".",
		save                        = "Sauvegarder",
		add_new                     = "+ Ajouter Nouveau",
		enabled                     = "Activé",
		website                     = "Site Web",
		name                        = "Nom",
		usergroups                  = "Groupes d'Utilisateurs",
		everyone                    = "Tout le monde",
		all_modules                 = "Tous les modules",
		all_teams                   = "Toutes les équipes",
		add_usergroup               = "Ajouter un groupe d'utilisateurs",
		cl_sv_tooltip               = [[cl représente le temps nécessaire à votre ordinateur pour demander les logs, les recevoir, les traiter et les afficher
		
		sv représente le temps nécessaire au serveur pour récupérer les logs depuis la mémoire ou la base de données, les traiter puis vous les envoyer

		Les serveurs utilisant MySQL auront une valeur sv supérieure en fonction de la latence entre le serveur MySQL et Garry's Mod]],
		deep_storage_help           = [[Le Stockage Interne est une fonctionnalité de bLogs qui améliore les performances en stockant les logs des sessions serveurs précédentes séparément de la session actuelle.

		Après avoir cliqué sur "Afficher Stockage Interne", vous verrez seulement les logs des sessions serveurs précédentes.
		Vous pouvez voir les logs de la session actuelle en cliquant sur le bouton ci-dessus de nouveau, ou en réouvrant le menu.

		NOTE : les logs de dégâts ne sont pas inclus dans le stockage interne et sont supprimés à chaque redémarrage du serveur pour économiser de l'espace disque]],

		damage = "Dégâts",

		class_type_other = "Autres",
		class_type_player = "Joueur",
		class_type_team = "Equipe",
		class_type_weapon = "Arme",
		class_type_vehicle = "Véhicule",
		class_type_damage = "Type de dégâts",
		class_type_usergroup = "Groupe d'utilisateurs",
		class_type_prop = "Prop",
		class_type_ragdoll = "Ragdoll",
		class_type_country = "Pays",
		class_type_ammo = "Munition",
		class_type_role = "Rôle",
		class_type_entity = "Entité",
		class_selector = "Sélecteur de classe",
		custom_class = "Classe Personnalisée",
		class_type = "Type de Classe",
		value = "Valeur",
		search = "Rechercher",
		check_all = "Tout Cocher",
		uncheck_all = "Tout Décocher",
		general = "Général",
		class_search_title = "Recherche de classe",
		class_search_text = "Entrez le nom ou une partie du nom de la classe que vous cherchez (insensibles aux majuscules/minuscules)",
		view_logs = "Voir Logs",
		open_menu = "Ouvrir Menu",
		licensed_to = "Licence accordée à %s",

		pvp_event_report = "Rapport d'évènement PvP",
		victim = "Victime",
		instigator = "Instigateur",
		victim_tag_tip = "Personne contre laquelle l'instigateur a commencé le combat",
		instigator_tag_tip = "Personne qui a commencé le combat",
		victim_abbr = "V",
		instigator_abbr = "I",
		time = "Temps",
		linked_events = "Évènements liés",

		log_type_chat = "Message de discussion",
		log_type_team_chat = "Message d'équipe",
		log_type_weapon_pickup = "Arme ramassée",
		log_type_weapon_drop = "Arme déposée",
		log_type_item_pickup = "Objet ramassé",
		log_type_spawnmenu = "Action du menu d'apparition",
		log_type_darkrp_purchase = "Achat DarkRP",
		log_type_disconnect = "Déconnexion",
		log_type_weapon_switched = "Changement d'arme",
		log_type_team_switched = "Changement d'équipe",
		log_type_silent_death = "Mort silencieuse",
		log_type_death_world = "Tué par la carte",
		log_type_death_player_wep = "Tué par un joueur avec une arme",
		log_type_death_player = "Tué par un joueur",
		log_type_death_ent = "Tué par une entité",
		log_type_death = "Mort",
		log_type_propkill_self = "Suicide avec un prop",
		log_type_propkill = "Mort causée par un prop",

		deleted_team = "(ÉQUIPE SUPPRIMÉE)",

		unknown = "Inconnu",
		cancel = "Annuler",

		deep_storage_advanced_search_warning = "ATTENTION : pour des raisons de performances, la recherche avancée utilise le stockage interne. Les logs créés récemment peuvent donc ne pas apparaître pendant un court instant.",

		Player_RecordTeam = "Afficher l'équipe du joueur dans les logs",
		Player_RecordUsergroup = "Afficher le grade du joueur dans les logs",
		Player_RecordHealth = "Afficher la santé du joueur dans les logs",
		Player_RecordArmor = "Afficher l'armure du joueur dans les logs",
		Player_RecordWeapon = "Afficher l'arme du joueur dans les logs",
		Player_RecordWeapon_DoNotRecord = "Filtre d'arme du joueur",
		Player_RecordWeapon_DoNotRecord_help = "Si vous souhaitez afficher les armes des joueurs dans les logs, utilisez cette option pour filtrer les armes non-désirées (comme le physgun, toolgun, etc.)",

		OverrideMoneyFormat = "Outrepasser le formatage de l'argent par défaut",
		OverrideMoneyFormat_help = "Lorsque cette option est désactivée, le formatage de l'argent du mode de jeu sera utilisé.\nLorsqu'elle est activée, vous pouvez utiliser l'option ci-dessous pour créer votre propre formatage de l'argent.",
		MoneyFormat = "Formatage de l'argent",
		MoneyFormat_help = "Entrez la façon dont vous souhaitez que l'argent apparaisse et insérez \"%s\" (sans guillemets) à l'endroit où vous souhaitez voir l'argent affiché.",

		DeepStorageEnabled = "Stockage interne activé",
		DeepStorageEnabled_help = "Désactiver le stockage interne peut améliorer sensiblement les performances des serveurs qui n'utilisent pas MySQL.",

		DeepStorageCommitOnShutdown = "Enregistrer le stockage interne à l'arrêt du serveur",
		DeepStorageCommitOnShutdown_help = "Si cette option est activée, les logs du stockage interne qui n'ont pas encore été enregistrés le seront à l'arrêt du serveur ou au changement de carte. Cette opération peut toutefois retarder l'arrêt.",

		DeepStorageCommitPeriod = "Intervalle d'enregistrement du stockage interne",
		DeepStorageCommitPeriod_help = "À quelle fréquence, en secondes, les logs du stockage interne doivent-ils être enregistrés dans la base de données ? Ce réglage n'a aucun effet sans MySQL.",

		DeepStorageTooOld = "Age max des logs du stockage interne",
		DeepStorageTooOld_help = "Combien de jours souhaitez-vous conserver les logs dans le stockage interne avant de les supprimer? (économise l'espace disque)\nDéfinissez sur 0 pour ne jamais supprimer les logs dans le stockage interne (Déconseillée).",

		LiveLogsEnabled = "Logs en Direct Activées",
		LiveLogsEnabled_help = "Les logs en direct peuvent nuire aux performances sur les gros serveurs; vous pouvez complètement désactiver cette fonctionnalité ici.",
		LiveLogsIn10Seconds = "Logs en Direct max en 10 secondes",
		LiveLogsIn10Seconds_help = "Combien de logs en direct peuvent être envoyés avant que les suivants ne soient bloqués par l'antispam ?",
		NotifyLiveLogsAntispam = "Notifier Antispam",
		NotifyLiveLogsAntispam_help = "Les utilisateurs doivent-ils être notifiés qu'un log en direct a été supprimé par l'antispam ?",

		TimeBetweenPvPEvents = "Temps entre les évènements PvP",
		TimeBetweenPvPEvents_help = "Quand un joueur commence un combat, un \"évènement PvP\" est créé. Si aucun autre affrontement n'a lieu pendant un certain nombre de secondes, l'évènement est terminé et enregistré. Combien de secondes bLogs doit-il attendre ?",
		NonPvPWeapons = "Filtre des Armes PvP",
		NonPvPWeapons_help = "Quelles armes ne doivent pas être considérées comme des armes PvP ?",

		server_restart_required = "NOTE : les modifications effectuées ici ne prendront effet qu'après un redémarrage du serveur.",

		gamemode_modules_tip = [[bLogs supporte un grand nombre de modes de jeu.
		Cependant, il peut arriver que bLogs ait des problèmes à détecter le mode de jeu utilisé sur votre serveur.
		Sur cet écran, vous pouvez forcer bLogs à détecter un certain mode de jeu.

		Décoché = Comportement par défaut
		Coché = Activation Forcée
		Coché avec une croix = Désactivé

		Certains modes de jeu dérivent de Sandbox et utilisent donc certaines de ses fonctionnalités.
		Pour les modes de jeu comme DarkRP qui dérivent du Sandbox, il est recommandé de laisser Sandbox comme mode jeu par défaut.]],

		third_party_addons_tip = [[bLogs supporte un grand nombre d'addons tiers.
		Cependant, il peut arriver que bLogs ait des problèmes à détecter certains addons tiers installés.
		Sur cet écran, vous pouvez forcer bLogs à détecter certains addons tiers.

		Décoché = Comportement par défaut
		Coché = Activation Forcée
		Coché avec une croix = Désactivé]],

		edit_discord_webhooks = "Modifier les Webhooks Discord",
		webhook_name = "Nom du Webhook",
		webhook_name_tip = "Entrez le nom de votre webhook.\nIl s'agit uniquement d'un identifiant ; vous saisirez son URL sur l'écran suivant.",
		webhook = "Webhook",
		webhook_url = "URL Webhook",
		webhook_url_tip = "Copiez l'URL du webhook Discord et collez-la ici.",
		copy_webhook = "Copier Webhook",

		can_access_module = "Peut accéder au module",
		can_access_all_modules = "Peut accéder à tous les modules",
		all_usergroups = "Tous les Grades",
		all_jobs_in_category = "Tous les métiers dans la catégorie",
		all_teams_in_category = "Toutes les équipes dans la catégorie",
		teams = "Équipes",
		permissions_tip = "Décoché = Hérité de \"%s\"\nCoché = Autorisé à utiliser le module\nCoché avec une croix = Interdit d'utiliser le module",
		all_modules_tip = "Les permissions sont héritées de cette section sauf en cas de substitution.",

		wipes_and_resets = "Nettoyage & Réinitialisations",
		disable_buttons = "Désactiver les Boutons",
		enable_buttons = "Activer les Boutons",
		wipe_deepstorage = "Nettoyer le Stockage Interne",
		wipe_session = "Nettoyer les logs de Session",
		wipe_all_logs = "Nettoyer toutes les logs",
		reset_config = "Réinitialiser configuration",

		vehicle_driver = "Conducteur :",
		data = "Données",
		weapons = "Armes",
		props = "Props",
		ragdolls = "Ragdolls",
		money = "Argent",
		countries = "Pays",
		ammo = "Munitions",
		roles = "Rôles",
		vehicles = "Véhicules",

		flag_ongoing = "Évènement en cours",
		flag_finished = "Évènement terminé",
		flag_superadmin = "Implique un super-administrateur",
		flag_admin = "Implique un administrateur",
		flag_friendly_fire = "Tir allié",
		flag_law_enforcement = "Implique les forces de l'ordre",
		flag_instigator_death = "Instigateur décédé",
		flag_victim_death = "Victime décédée",
		flag_vehicle = "Implique un ou plusieurs véhicules",
		flag_world = "Implique la carte",
		flag_props = "Implique des props",
		flag_team_switched = "Changement d'équipe",
		flag_disconnect = "Joueur déconnecté pendant le combat",
		flag_linked = "Lié à d'autres évènements PvP",

		event_start = "Début de l'évènement",
		event_end = "Fin de l'évènement",

		dead_tag = "[MORT]",

		DmgTooltip_Victim = "% des dégâts totaux de l'évènement PvP causés par la VICTIME",
		DmgTooltip_Instigator = "% des dégâts totaux de l'évènement PvP causés par l'INSTIGATEUR",
		DmgTooltip_Other = "% des dégâts totaux de l'évènement PvP provenant d'autres sources",

		Logs = {
			round_start     = "DEBUT DE MANCHE",
			round_preparing = "PREPARATION DE MANCHE",
			round_end       = "FIN DE MANCHE",

			connected                                     = "{1} se connecte",
			connected_from_country                        = "{1} se connecte depuis {2}",
			finished_connecting                           = "{1} a fini de se connecter",
			respawned                                     = "{1} est réapparu",
			disconnected                                  = "{1} s'est déconnecté ({2})",
			picked_up_weapon                              = "{1} a ramassé une arme {2}",
			picked_up_item                                = "{1} a ramassé un item {2}",
			prop_killed_self                              = "{1} s'est suicidé avec son prop {2}",
			prop_killed_other                             = "{1} a été tué par un prop posé par {2} ({3})",
			prop_killed_world                             = "{1} a été tué par un prop de map {2}",
			prop_damaged_self                             = "{1} s'est infligé {2} dégâts avec son prop {3}",
			prop_damaged_other                            = "{1} a subi {3} dégâts à cause du prop {4} créé par {2}",
			prop_damaged_world                            = "{1} a subi {3} dégâts à cause du prop de la carte {2}",
			toolgun_used_their_ent                        = "{1} a utilisé l'outil {2} sur son entité {3}",
			toolgun_used_other_ent                        = "{1} a utilisé l'outil {2} sur l'entité {3} créée par {4}",
			toolgun_used_world_ent                        = "{1} a utilisé l'outil {2} sur {3}",
			spawned_effect                                = "{1} a fait apparaître l'effet {2}",
			spawned_npc                                   = "{1} a fait apparaître le PNJ {2}",
			spawned_prop                                  = "{1} a fait apparaître le prop {2}",
			spawned_ragdoll                               = "{1} a fait apparaître le ragdoll {2}",
			spawned_sent                                  = "{1} a fait apparaître le SENT {2}",
			spawned_swep                                  = "{1} a fait apparaître le SWEP {2}",
			spawned_vehicle                               = "{1} a fait apparaître le véhicule {2}",
			steam_name_changed                            = "{1} a changé son nom Steam de {2} à {3}",
			weapon_switched                               = "{1} a changé d'arme, de {2} à {3}",

			murder_loot                                   = "{1} a ramassé du butin",

			cinema_video_queued                           = "[{1}] {2} fait la queue [{3}] \"{4}\" {5}",

			ttt_win_traitor                               = "Les traîtres ont gagné !",
			ttt_win_innocent                              = "Les Innocents ont gagné !",
			ttt_win_timelimit                             = "Les Innocents ont gagné - Limite de temps atteinte !",
			ttt_bought                                    = "{1} a acheté {2}",
			ttt_karma                                     = "{1} a été ÉJECTÉ pour faible karma",
			ttt_foundbody                                 = "{1} a trouvé le corps de {2}",
			ttt_founddna                                  = "{1} a trouvé l'ADN de {2} sur son {3}",
			ttt_founddna_corpse                           = "{1} a trouvé l'ADN de {2} sur son cadavre",

			darkrp_agenda_updated                         = "{1} a mis à jour l'agenda {2} pour: {3}",
			darkrp_agenda_removed                         = "{1} a supprimé le {2}",
			darkrp_arrest                                 = "{1} a arrêté {2}",
			darkrp_unarrest                               = "{1} a relâché {2}",
			darkrp_batteringram_owned_success             = "{1} a enfoncé le {2} de {3}",
			darkrp_batteringram_owned_door_success        = "{1} a enfoncé la porte de {2}",
			darkrp_batteringram_success                   = "{1} a enfoncé une {2} sans propriétaire",
			darkrp_batteringram_door_success              = "{1} a enfoncé une porte sans propriétaire",
			darkrp_batteringram_owned_failed              = "{1} n'a pas réussi à enfoncer le {2} de {3}",
			darkrp_batteringram_owned_door_failed         = "{1} n'a pas réussi à enfoncer la porte de {2}",
			darkrp_batteringram_failed                    = "{1} n'a pas réussi à enfoncer la {2} sans propriétaire",
			darkrp_batteringram_door_failed               = "{1} n'a pas réussi à enfoncer une porte sans propriétaire",
			darkrp_cheque_dropped                         = "{1} a posé un chèque de {2} pour {3}",
			darkrp_cheque_picked_up                       = "{1} a empoché un chèque de {2} fait par {3}",
			darkrp_cheque_tore_up                         = "{1} a dériché un chèque de {2} destiné à {3}",
			darkrp_demoted                                = "{1} a rétrogradé {2} pour {3}",
			darkrp_demoted_afk                            = "{1} a été rétrogradé pour avoir été AFK",
			darkrp_door_sold                              = "{1} a vendu une porte",
			darkrp_door_bought                            = "{1} a acheté une porte",
			darkrp_money_dropped                          = "{1} a posé {2}",
			darkrp_money_picked_up                        = "{1} a ramassé {2}",
			darkrp_money_picked_up_owned                  = "{1} a ramassé {2} posé par {3}",
			darkrp_job_changed                            = "{1} a changé de {2} pour {3}",
			darkrp_law_added                              = "{1} a ajouté la loi: {2}",
			darkrp_law_removed                            = "{1} a supprimé la loi: {2}",
			darkrp_purchase                               = "{1} a acheté {2} pour {3}",
			darkrp_purchase_ammo                          = "{1} a acheté {2} munitions pour {3}",
			darkrp_purchase_shipment                      = "{1} a acheté une caisse de x{2} {3} pour {4}",
			darkrp_purchase_food                          = "{1} a acheté {2} pour {3}",
			darkrp_weapons_checked                        = "{1} a vérifié l'arme de {2}",
			darkrp_weapons_confiscated                    = "{1} a confisqué les armes de {2}",
			darkrp_weapons_returned                       = "{1} a rendu les armes confisquées de {2}",
			darkrp_filed_warant                           = "{1} a déposé un mandat sur {2} pour: {3}",
			darkrp_warrant_cancelled                      = "{1} a annulé un mandat sur {2}",
			darkrp_set_wanted                             = "{1} recherche {2} pour {3}",
			darkrp_cancelled_wanted                       = "{1} a annulé l'avis de recherche de {2}",
			darkrp_auto_cancelled_wanted                  = "{1} n'est plus recherché",
			darkrp_starved                                = "{1} est mort affamé",
			darkrp_pocket_added                           = "{1} a mis {2} dans son sac",
			darkrp_pocket_dropped                         = "{1} a posé {2} depuis son sac",
			darkrp_rpname_change                          = "{1} a changé de nom rp de {2} pour {3}",
			darkrp_started_lockpick_owned_entity          = "{1} a commencé à crocheter {2} possédé par {3}",
			darkrp_started_lockpick_unowned_entity        = "{1} a commencé à crocheter une {2} sans propriétaire",
			darkrp_started_lockpick_owned_door            = "{1} a commencé à crocheter une porte appartenant à {2}",
			darkrp_started_lockpick_unowned_door          = "{1} a commencé à crocheter une porte sans propriétaire",
			darkrp_started_lockpick_own_entity            = "{1} a commencé à crocheter son {2}",
			darkrp_started_lockpick_own_door              = "{1} a commencé à crocheter l'une de ses portes",
			darkrp_successfully_lockpicked_owned_entity   = "{1} a crocheté {2} possédé par {3}",
			darkrp_successfully_lockpicked_unowned_entity = "{1} a crocheté une {2} sans propriétaire",
			darkrp_successfully_lockpicked_owned_door     = "{1} a crocheté une porte appartenant à {2}",
			darkrp_successfully_lockpicked_unowned_door   = "{1} a crocheté une porte sans propriétaire",
			darkrp_successfully_lockpicked_own_entity     = "{1} a crocheté sa {2}",
			darkrp_successfully_lockpicked_own_door       = "{1} a crocheté l'une de ses portes",
			darkrp_failed_lockpick_owned_entity           = "{1} n'a pas réussi à crocheter une {2} possédée par {3}",
			darkrp_failed_lockpick_unowned_entity         = "{1} n'a pas réussi à crocheter une {2} sans propriétaire",
			darkrp_failed_lockpick_owned_door             = "{1} n'a pas réussi à crocheter une porte possédée par {2}",
			darkrp_failed_lockpick_unowned_door           = "{1} n'a pas réussi à crocheter une porte sans propriétaire",
			darkrp_failed_lockpick_own_entity             = "{1} n'a pas réussi à crocheter sa {2}",
			darkrp_failed_lockpick_own_door               = "{1} n'a pas réussi à crocheter l'une de ses portes",
			darkrp_changed_job                            = "{1} a changé de métier de {2} pour {3}",
			darkrp_added_law                              = "{1} a ajouté la loi: {2}",
			darkrp_removed_law                            = "{1} a supprimé la loi: {2}",
			darkrp_hit_accepted                           = "{1} a accepté un contrat sur {2} donné par {3}",
			darkrp_hit_completed                          = "{1} a complété un contrat sur {2} ayant été donné par {3}",
			darkrp_hit_failed                             = "{1} a échoué sur un contrat contre {2} parce que {3}",
			darkrp_hit_requested                          = "{1} a donné un contrat sur {2} pendant {3} pour {4}",
			darkrp_sold_door                              = "{1} a vendu une porte",
			darkrp_bought_door                            = "{1} a acheté une porte",
			darkrp_dropped_money                          = "{1} a posé {2}",
			darkrp_picked_up_money                        = "{1} a ramassé {2}",
			darkrp_picked_up_money_dropped_by             = "{1} a ramassé {2}, déposé par {3}",
			darkrp_gave_money                             = "{1} a donné {2} à {3}",
			darkrp_afk_demoted                            = "{1} a été rétrogradé pour avoir été AFK",
			darkrp_lottery_started                        = "{1} a lancé une loterie avec un ticket à {2}",
			darkrp_lottery_ended                          = "{1} a remporté {2} à la loterie !",
			darkrp_lottery_fail                           = "La loterie n'a trouvé aucun gagnant",

			pvp_instigator_killed_noweapon                = "{1} {2} a fini un combat et a TUÉ {3} {4} après {5}",
			pvp_instigator_killed_weapon                  = "{1} {2} a fini un combat en utilisant {3} et a TUÉ {4} {5} après {6}",
			pvp_instigator_killed_weapons                 = "{1} {2} a fini un combat en utilisant plusieurs armes et a TUÉ {3} {4} après {5}",
			pvp_victim_killed_noweapon                    = "{1} {2} a fini un combat et a ÉTÉ TUÉ PAR {3} {4} après {5}",
			pvp_victim_killed_weapon                      = "{1} {2} a fini un combat en utilisant {3} et A ÉTÉ TUÉ PAR {4} {5} après {6}",
			pvp_victim_killed_weapons                     = "{1} {2} a fini un combat en utilisant plusieurs armes et A ÉTÉ TUÉ PAR {3} {4} après {5}",
			pvp_combat_noweapon                           = "{1} {2} a terminé un combat avec {3} {4} après {5}",
			pvp_combat_weapon                             = "{1} {2} a fini un combat en utilisant {3} avec {4} {5} après {6}",
			pvp_combat_weapons                            = "{1} {2} a fini un combat en utilisant plusieurs armes avec {3} {4} après {5}",
			pvp_log_noweapon                              = "{1} a touché {2} et lui a infligé {3} dégâts",
			pvp_log_weapon                                = "{1} a touché {2} et lui a infligé {3} dégâts avec {4}",
			pvp_killed                                    = "{1} a tué {2}",
			pvp_vehicle_owned_killed                      = "{1} a été touché et tué par un(e) {2} sans conducteur et appartenant à {3}",
			pvp_vehicle_owned_damaged                     = "{1} a subi {2} dégâts à cause de {3}, sans conducteur et appartenant à {4}",
			pvp_vehicle_killed                            = "{1} a été touché et tué par un(e) {2} sans conducteur et sans propriétaire",
			pvp_vehicle_damaged                           = "{1} a subi {2} dégâts à cause de {3}, sans conducteur ni propriétaire",
			pvp_killed_self                               = "{1} s'est suicidé",
			pvp_damaged_self                              = "{1} s'est infligé {2} dégâts",

			changed_team                                  = "{1} a changé d'équipe de {2} pour {3}",
			command_used                                  = "{1}: {2}",
			warned_reason                                 = "{1} a été averti par {2} pour {3}",
			warned_noreason                               = "{1} a été averti par {2}",
			warned_kicked                                 = "{1} a été ÉJECTÉ pour avoir dépassé le seuil maximal d'avertissements",
			warned_banned                                 = "{1} a été BANNI pour avoir dépassé le seuil maximal d'avertissements",
			handcuffed                                    = "{1} a menotté {2}",
			handcuffs_broken_by                           = "{1} a libéré {2} de ses menottes",
			handcuffs_broken                              = "{1} s'est libéré de ses menottes",
			npc_health_bought                             = "{1} a acheté de la santé à un PNJ pour {2}",
			npc_armor_bought                              = "{1} a acheté de l'armure à un PNJ pour {2}",
			pac_outfit                                    = "{1} a changé pour une tenue PAC {2}",
			party_chat                                    = "{1} ({2}): {3}",
			party_created                                 = "{1} a créé le groupe {2}",
			party_join                                    = "{1} a rejoint une partie {2}",
			party_join_request                            = "{1} a demandé à rejoindre une partie {2}",
			party_invite                                  = "{1} a invité {2} sur la partie {3}",
			party_leave                                   = "{1} a quitté la partie {2}",
			party_kick                                    = "{1} a éjecté {2} du groupe {3}",
			party_disbanded                               = "{1} a supprimé la partie {2}",
			party_abandoned                               = "{1} a quitté le serveur et a abandonné sa partie {2}",
			spraymesh                                     = "{1} a utilisé son spray {2}",
			starwarsvehicle_damage_owned_weapon           = "{1} a infligé {4} dégâts au véhicule Star Wars {2}, appartenant à {3}, avec {5}",
			starwarsvehicle_damage_owned                  = "{1} a infligé {4} dégâts au véhicule Star Wars {2}, appartenant à {3}",
			starwarsvehicle_damage_weapon                 = "{1} a infligé {3} dégâts au véhicule Star Wars {2} avec {4}",
			starwarsvehicle_damage                        = "{1} a infligé {3} dégâts au véhicule Star Wars {2}",
			wac_damage_owned_weapon                       = "{1} a infligé {4} dégâts à l'appareil WAC {2}, appartenant à {3}, avec {5}",
			wac_damage_owned                              = "{1} a infligé {4} dégâts à l'appareil WAC {2}, appartenant à {3}",
			wac_damage_weapon                             = "{1} a infligé {3} dégâts à l'appareil WAC {2} avec {4}",
			wac_damage                                    = "{1} a infligé {3} dégâts à l'appareil WAC {2}",
			wyozi_cinema_queued                           = "{1} a demandé la vidéo {2} ➞ {3} au cinéma {4}",
			wyozi_dj_queued                               = "{1} a ajouté en file d'attente {2} ➞ {3} sur le canal {4}",
			wyozi_dj_channel_rename                       = "{1} a renommé le canal en {2}",

			bwhitelist_whitelist_enabled_by                = "{1} a activé la liste blanche de {2}",
			bwhitelist_whitelist_enabled                   = "La liste blanche de {1} a été activée",
			bwhitelist_whitelist_disabled_by               = "{1} a désactivé la liste blanche de {2}",
			bwhitelist_whitelist_disabled                  = "La liste blanche de {1} a été désactivée",

			bwhitelist_blacklist_enabled_by                = "{1} a activé la liste noire de {2}",
			bwhitelist_blacklist_enabled                   = "La liste noire de {1} a été activée",
			bwhitelist_blacklist_disabled_by               = "{1} a désactivé la liste noire de {2}",
			bwhitelist_blacklist_disabled                  = "La liste noire de {1} a été désactivée",

			bwhitelist_added_to_whitelist_by               = "{1} a été ajouté à la liste blanche de {2} par {3}",
			bwhitelist_added_to_whitelist                  = "{1} a été ajouté à la liste blanche de {2}",
			bwhitelist_removed_from_whitelist_by           = "{1} a été retiré de la liste blanche de {2} par {3}",
			bwhitelist_removed_from_whitelist              = "{1} a été retiré de la liste blanche de {2}",
			bwhitelist_added_to_blacklist_by               = "{1} a été ajouté à la liste noire de {2} par {3}",
			bwhitelist_added_to_blacklist                  = "{1} a été ajouté à la liste noire de {2}",
			bwhitelist_removed_from_blacklist_by           = "{1} a été retiré de la liste noire de {2} par {3}",
			bwhitelist_removed_from_blacklist              = "{1} a été retiré de la liste noire de {2}",

			bwhitelist_added_to_whitelist_by_usergroup     = "Le groupe {1} a été ajouté à la liste blanche de {2} par {3}",
			bwhitelist_added_to_whitelist_usergroup        = "Le groupe {1} a été ajouté à la liste blanche de {2}",
			bwhitelist_removed_from_whitelist_by_usergroup = "Le groupe {1} a été retiré de la liste blanche de {2} par {3}",
			bwhitelist_removed_from_whitelist_usergroup    = "Le groupe {1} a été retiré de la liste blanche de {2}",
			bwhitelist_added_to_blacklist_by_usergroup     = "Le groupe {1} a été ajouté à la liste noire de {2} par {3}",
			bwhitelist_added_to_blacklist_usergroup        = "Le groupe {1} a été ajouté à la liste noire de {2}",
			bwhitelist_removed_from_blacklist_by_usergroup = "Le groupe {1} a été retiré de la liste noire de {2} par {3}",
			bwhitelist_removed_from_blacklist_usergroup    = "Le groupe {1} a été retiré de la liste noire de {2}",

			bwhitelist_added_to_whitelist_by_luafunc       = "La fonction Lua {1} a été ajoutée à la liste blanche de {2} par {3}",
			bwhitelist_added_to_whitelist_luafunc          = "La fonction Lua {1} a été ajoutée à la liste blanche de {2}",
			bwhitelist_removed_from_whitelist_by_luafunc   = "La fonction Lua {1} a été retirée de la liste blanche de {2} par {3}",
			bwhitelist_removed_from_whitelist_luafunc      = "La fonction Lua {1} a été retirée de la liste blanche de {2}",
			bwhitelist_added_to_blacklist_by_luafunc       = "La fonction Lua {1} a été ajoutée à la liste noire de {2} par {3}",
			bwhitelist_added_to_blacklist_luafunc          = "La fonction Lua {1} a été ajoutée à la liste noire de {2}",
			bwhitelist_removed_from_blacklist_by_luafunc   = "La fonction Lua {1} a été retirée de la liste noire de {2} par {3}",
			bwhitelist_removed_from_blacklist_luafunc      = "La fonction Lua {1} a été retirée de la liste noire de {2}",

			pvp_combat_begin                               = "{1} a engagé le combat contre {2}",
			pvp_combat_end                                 = "Le combat engagé par {1} contre {2} est terminé",

			pvp_player_damage_weapon                       = "{1} a blessé {2} avec {3}",
			pvp_player_damage                              = "{1} a blessé {2}",
			pvp_misc_dmg                                    = "{1} a subi des dégâts causés par {2}",
			pvp_fall_damage                                = "{1} a subi des dégâts de chute",
			pvp_world_crush_damage                         = "{1} a été écrasé contre la carte",
			pvp_world_damage                               = "{1} a été blessé par la carte",
			pvp_prop_self_damage                           = "{1} s'est blessé avec le prop {2}",
			pvp_prop_damage                                = "{1} a été blessé par le prop {2} créé par {3}",
			pvp_world_prop_damage                          = "{1} a été blessé par le prop de la carte {2}",
			pvp_dmg_self                                   = "{1} s'est blessé",
			pvp_vehicle_damage                             = "{1} a été blessé par le véhicule {2} conduit par {3}",
			pvp_driverless_vehicle_damage                  = "{1} a été blessé par le véhicule sans conducteur {2}",
			pvp_vehicle_damage_self                        = "{1} a été blessé en accidentant son véhicule {2}",

			pvp_player_silent_death                        = "{1} a été tué silencieusement",
			pvp_death_propkill_self                        = "{1} s'est tué avec son prop {2}",
			pvp_death_propkill_world                       = "{1} a été tué par le prop de la carte {2}",
			pvp_death_propkill                             = "{1} a été tué par {2} avec le prop {3}",
			pvp_death_player                               = "{1} a été tué par {2}",
			pvp_death_player_weapon                        = "{1} a été tué par {2} avec {3}",
			pvp_death_world                                = "{1} a été tué par la carte",
			pvp_death                                      = "{1} a été tué",

			pvp_misc_dmg_prop                              = "{1} a subi {2} à cause du prop de la carte {3}",
			pvp_misc_dmg_attacker                          = "{1} a subi {2} à cause de {3}",
			pvp_misc_dmg_other                             = "{1} a subi {2}",

			steamfam                                       = "{1} partage sa bibliothèque Steam avec {2}",
		},

		pvp_dmgtype_generic = "%u dégâts",
		pvp_dmgtype_burn = "%u dégâts de brûlure",
		pvp_dmgtype_crush = "%u dégâts d'écrasement",
		pvp_dmgtype_fall = "%u dégâts de chute",
		pvp_dmgtype_bullet = "%u dégâts de balle",
		pvp_dmgtype_slash = "%u dégâts tranchants",
		pvp_dmgtype_vehicle = "%u dégâts de véhicule",
		pvp_dmgtype_blast = "%u dégâts d'explosion",
		pvp_dmgtype_club = "%u dégâts contondants",
		pvp_dmgtype_shock = "%u dégâts électriques",
		pvp_dmgtype_sonic = "%u dégâts soniques",
		pvp_dmgtype_energybeam = "%u dégâts de laser",
		pvp_dmgtype_drown = "%u dégâts de noyade",
		pvp_dmgtype_nervegas = "%u dégâts de neurotoxine",
		pvp_dmgtype_poison = "%u dégâts de poison",
		pvp_dmgtype_radiation = "%u dégâts de radiation",
		pvp_dmgtype_acid = "%u dégâts chimiques",
		pvp_dmgtype_gravgun = "%u dégâts de pistolet à gravité",
		pvp_dmgtype_plasma = "%u dégâts de plasma",
		pvp_dmgtype_airboat = "%u dégâts de canon d'aéroglisseur",
		pvp_dmgtype_buckshot = "%u dégâts de chevrotine",
		pvp_dmgtype_sniper = "%u dégâts de fusil de précision",

} end }

