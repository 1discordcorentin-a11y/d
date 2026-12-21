-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/language/strings/law_government.lua
return {
	-- Admin things
	need_admin = {
		en = "You need admin privileges in order to be able to %s",
		ru = "Вам нужны права админа для %s",
		fr = "Vous devez être admin pour faire cela %s",
	},
	need_sadmin = {
		en = "You need super admin privileges in order to be able to %s",
		ru = "Вам нужны права суперадмина для %s",
		fr = "Vous devez être superadmin pour faire cela %s",
	},
	no_privilege = {
		en = "You don't have the right privileges to perform this action",
		ru = "У вас нет нужных прав для этого действия",
		fr = "Vous n'avez pas les bons privilèges pour faire cela",
	},
	no_jail_pos = {
		en = "No jail position",
		ru = "Позиция тюрьмы не установлена",
		fr = "Pas de prison",
	},

	-- Police
	policetape_name = {
		en = "Police Tape",
		ru = "Полицейская лента",
		fr = "Ruban de police",
	},
	policetape_remove = {
		en = "Remove tape",
		ru = "Снять ленту",
		fr = "Retirer le ruban",
	},
	policetape_help_place = {
		en = "Add point",
		ru = "Поставить точку",
		fr = "Ajouter un point",
	},
	policetape_help_finish = {
		en = "Secure the tape",
		ru = "Закрепить ленту",
		fr = "Fixer le ruban",
	},
	policetape_help_rmb = {
		en = "Remove last point / cancel",
		ru = "Убрать последнюю точку / отменить",
		fr = "Retirer le dernier point / annuler",
	},
	policetape_undo_hint = {
		en = "Remove point",
		ru = "Убрать точку",
		fr = "Retirer le point",
	},
	policetape_meter = {
		en = "%.1f / %.0f m   %d/%d",
		ru = "%.1f / %.0f м   %d/%d",
		fr = "%.1f / %.0f m   %d/%d",
	},
	policetape_err_far = {
		en = "Too far",
		ru = "Слишком далеко",
		fr = "Trop loin",
	},
	policetape_err_surface = {
		en = "Can't attach here",
		ru = "Сюда не закрепить",
		fr = "Impossible de fixer ici",
	},
	policetape_err_points = {
		en = "Point limit reached",
		ru = "Больше точек нельзя",
		fr = "Limite de points atteinte",
	},
	policetape_err_long = {
		en = "Out of tape",
		ru = "Лента кончилась",
		fr = "Plus de ruban",
	},
	policetape_err_los = {
		en = "The tape would go through a wall",
		ru = "Лента пройдёт сквозь стену",
		fr = "Le ruban traverserait un mur",
	},
	policetape_err_stake = {
		en = "No room for a stake",
		ru = "Штырю не хватает места",
		fr = "Pas de place pour un piquet",
	},
	policetape_err_two = {
		en = "Place at least two points",
		ru = "Нужно хотя бы две точки",
		fr = "Placez au moins deux points",
	},
	policetape_err_limit = {
		en = "Tape limit reached",
		ru = "Достигнут лимит лент",
		fr = "Limite de rubans atteinte",
	},
	policetape_replaced = {
		en = "Your oldest tape was removed",
		ru = "Ваша самая старая лента снята",
		fr = "Votre plus ancien ruban a été retiré",
	},
	Wanted_text = {
		en = "Wanted!",
		ru = "Разыскивается!",
		fr = "Recherché !",
	},
	he_wanted = {
		en = "Wanted by Police!\nReason: %s",
		ru = "Разыскивается полицией!\nПричина: %s",
		fr = "Recherché par la police !\nRaison : %s",
	},
	youre_unarrested_by = {
		en = "You were unarrested by %s.",
		ru = "%s выпустил вас.",
		fr = "Vous avez été libéré par %s.",
	},
	identify_player_first = {
		en = "Identify this person first",
		ru = "Сначала установите личность человека",
		fr = "Identifiez d’abord cette personne",
	},
	police_arrest_mercenary = {
		en = "%s, a mercenary,",
		ru = "%s, наёмник,",
		fr = "%s, mercenaire,",
	},
	police_arrest_bandit = {
		en = "%s, a bandit,",
		ru = "%s, бандит,",
		fr = "%s, un bandit,",
	},
	police_arrest_gang_member = {
		en = '%s, a member of the gang "%s",',
		ru = '%s, участник банды "%s",',
		fr = '%s, membre du gang « %s »,',
	},
	police_arrest_gang_boss = {
		en = '%s, leader of the gang "%s",',
		ru = '%s, глава банды "%s",',
		fr = '%s, chef du gang « %s »,',
	},
	hes_arrested = {
		en = "%s has been arrested for %d seconds!",
		ru = "%s был арестован на %d секунд!",
		fr = "%s a été arrêté pour %d secondes.",
	},
	hes_unarrested = {
		en = "%s has been released from jail!",
		ru = "%s был выпущен из тюрьмы!",
		fr = "%s a été libéré.",
	},
	warrant_request = {
		en = "%s requests a search warrant for %s\nReason: %s",
		ru = "%s запрашивает ордер на обыск %s\nПричина: %s",
		fr = "%s a demandé un mandat de perquisition pour %s\nRaison : %s",
	},
	warrant_request2 = {
		en = "Search warrant request sent to Mayor %s!",
		ru = "Запрос на ордер отправлен мэру %s!",
		fr = "Mandat de perquisition envoyé au maire %s !",
	},
	warrant_approved = {
		en = "Search warrant approved for %s!\nReason: %s\nOrdered by: %s",
		ru = "Запрос на обыск %s был одобрен!\nПричина: %s\nПриказ выдал: %s",
		fr = "Mandat de perquisition approuvé pour %s !\nRaison : %s\nOrdonné par : %s",
	},
	warrant_approved2 = {
		en = "You are now able to search his house.",
		ru = "Теперь вы можете обыскать его дом.",
		fr = "Vous avez maintenant l'autorisation de fouiller la maison de la personne.",
	},
	warrant_denied = {
		en = "Mayor %s has denied your search warrant request.",
		ru = "Мэр %s отклонил ваш запрос на ордер.",
		fr = "Le maire %s a refusé votre mandat de perquisition.",
	},
	warrant_expired = {
		en = "The search warrant for %s has expired!",
		ru = "Ордер на обыск %s истёк!",
		fr = "Le mandat de perquisition pour %s a expiré !",
	},
	warrant_required = {
		en = "You need a warrant in order to be able to open this door.",
		ru = "Вам нужен ордер на обыск чтобы взломать эту дверь.",
		fr = "Vous avez besoin d'un mandat pour pouvoir ouvrir cette porte.",
	},
	warrant_required_unfreeze = {
		en = "You need a warrant in order to be able to unfreeze this prop.",
		ru = "Вам нужен ордер на обыск чтобы разморозить эту пропу.",
		fr = "Vous avez besoin d'un mandat pour dégeler cet objet.",
	},
	warrant_required_unweld = {
		en = "You need a warrant in order to be able to unweld this prop.",
		ru = "Вам нужен ордер на обыск чтобы отсоединить эту пропу.",
		fr = "Vous avez besoin d'un mandat pour détruire cet objet.",
	},
	wanted_by_police = {
		en = "%s is wanted by the police!\nReason: %s\nOrdered by: %s",
		ru = "%s разыскивается полицией!\nПричина: %s\nПриказ выдал: %s",
		fr = "%s est recherché par la police !\nRaison : %s\nOrdonné par : %s",
	},
	wanted_by_police_noactor = {
		en = "%s is wanted by the police!\nReason: %s",
		ru = "%s разыскивается полицией!\nПричина: %s",
		fr = "%s est recherché par la police !\nRaison : %s",
	},
	wanted_expired = {
		en = "%s is no longer wanted by the Police.",
		ru = "%s больше не разыскивается полицией.",
		fr = "%s n'est plus recherché.",
	},
	wanted_revoked = {
		en = "%s is no longer wanted by the Police.\nRevoked by: %s",
		ru = "%s больше не разыскивается полицией.\nОтменил: %s",
		fr = "%s n'est plus recherché par la police.\nRévoqué par : %s",
	},
	cant_arrest_other_cp = {
		en = "You cannot arrest other cops!",
		ru = "Вы не можете арестовывать других копов!",
		fr = "Vous ne pouvez pas arrêter d'autres policiers !",
	},
	must_be_wanted_for_arrest = {
		en = "The player must be wanted in order to be able to arrest them.",
		ru = "Игрок должен быть в розыске чтобы вы могли арестовать его.",
		fr = "La personne doit être recherchée pour pouvoir l'arrêter.",
	},
	cant_arrest_no_jail_pos = {
		en = "You cannot arrest people since there are no jail positions set!",
		ru = "Вы не можете арестовывать людей так как нет позиций для тюрьмы!",
		fr = "Vous ne pouvez pas arrêter les gens car il n'y a aucune prison !",
	},
	cant_arrest_spawning_players = {
		en = "You cannot arrest players who are spawning.",
		ru = "Вы не можете арестовывать людей которые спавнятся.",
		fr = "Vous ne pouvez pas arrêter les personnes qui viennent d'apparaître.",
	},
	escape_from_jail = {
		en = "escape from jail",
		ru = "побег из тюрьмы",
		fr = "échappé de prison",
	},
	need_policeres = {
		en = "Need %d police tokens",
		ru = "Требуется %d монет полицейского",
		fr = "Vous avez besoin de %d points de police",
	},

	suspect_doesnt_exist = {
		en = "Suspect does not exist.",
		ru = "Подозреваемый отсутствует.",
		fr = "Le suspect n'existe pas.",
	},
	actor_doesnt_exist = {
		en = "Actor does not exist.",
		ru = "Действующее лицо отсутствует.",
		fr = "La personne n'existe pas.",
	},
	get_a_warrant = {
		en = "Get a warrant",
		ru = "Запросить ордер на обыск",
		fr = "Obtenir un mandat",
	},
	give_warrant = {
		en = "Give a warrant",
		ru = "Выдать ордер на обыск гражданина",
		fr = "Donner un mandat",
	},
	make_someone_wanted = {
		en = "Make someone wanted",
		ru = "Объявить в розыск",
		fr = "Émettre une recherche",
	},
	remove_wanted_status = {
		en = "Remove wanted status",
		ru = "Снять розыск",
		fr = "Enlever la recherche",
	},
	already_a_warrant = {
		en = "There already is a search warrant for this suspect.",
		ru = "Ордер на обыск подозреваемого всё ещё в силе.",
		fr = "Il existe déjà un mandat de perquisition pour cette personne.",
	},
	already_wanted = {
		en = "The suspect is already wanted.",
		ru = "Подозреваемый уже в розыске.",
		fr = "Le suspect est déjà recherché.",
	},
	not_wanted = {
		en = "The suspect is not wanted.",
		ru = "Подозреваемый не в розыске.",
		fr = "Le suspect n'est pas recherché.",
	},
	need_to_be_cp = {
		en = "You have to be a member of the police force.",
		ru = "Вы должны быть представителем полиции.",
		fr = "Vous devez être un membre des forces de l'ordre.",
	},
	suspect_must_be_alive_to_do_x = {
		en = "The suspect must be alive in order to %s.",
		ru = "Подозреваемый должен быть живым чтобы %s.",
		fr = "Le suspect doit être en vie pour %s.",
	},
	suspect_already_arrested = {
		en = "The suspect is already in jail.",
		ru = "Подозреваемый уже в тюрьме.",
		fr = "Le suspect est déjà en prison.",
	},

	-- Mayor
	curfew = {
		en = "Mayor has issued a curfew: ",
		ru = "Мэр объявил комендантский час: ",
		fr = "Le maire a lancé un couvre feu : ",
	},
	in_jail = {
		en = "In jail%s. Time left: %d seconds",
		ru = "В тюрьме%s. Осталось: %d секунд",
		fr = "En prison%s. Temps restant : %d secondes",
	},
	with_license = {
		en = "With license",
		ru = "Имеется лицензия",
		fr = "Avec licence",
	},
	wanted = {
		en = "Wanted: ",
		ru = "В розыске: ",
		fr = "Recherché : ",
	},

	bonus_destroying_entity = {
		en = "destroying this illegal entity.",
		ru = "уничтожение нелегального предмета.",
		fr = "Destruction de l'objet illégal.",
	},

	persons_weapons = {
		en = "%s's illegal weapons:",
		ru = "Нелегальное оружие у %s:",
		fr = "Les armes illégales que possède %s :",
	},
	returned_persons_weapons = {
		en = "Returned %s's confiscated weapons.",
		ru = "Вернул вещи конфискованные у %s.",
		fr = "Les armes confisquées ont été rendues à %s.",
	},
	no_weapons_confiscated = {
		en = "%s had no weapons confiscated!",
		ru = "%s не имеет конфискованных предметов!",
		fr = "%s n'a pas d'armes confisquées !",
	},
	no_illegal_weapons = {
		en = "%s had no illegal weapons.",
		ru = "%s не имеет нелегального оружия.",
		fr = "%s n'avait pas d'armes illégales.",
	},
	confiscated_these_weapons = {
		en = "Confiscated these weapons:",
		ru = "Конфисковал следующее оружие:",
		fr = "Confiscation de ces armes :",
	},
	checking_weapons = {
		en = "Checking weapons",
		ru = "Проверяем оружие",
		fr = "Vérification des armes",
	},

	created_first_jailpos = {
		en = "You have created the first jail position!",
		ru = "You have created the first jail position!",
		fr = "Vous avez créé la première position de prison",
	},
	added_jailpos = {
		en = "You have added one extra jail position!",
		ru = "You have added one extra jail position!",
		fr = "Vous avez ajouté une position de prison supplémentaire !",
	},
	reset_add_jailpos = {
		en = "You have removed all jail positions and you have added a new one here.",
		ru = "You have removed all jail positions and you have added a new one here.",
		fr = "Vous avez supprimé toutes les positions de prison et vous en avez ajouté une nouvelle.",
	},
	lockdown_citywide = {
		en = "Entire city",
		ru = "Весь город",
		fr = "Toute la ville",
	},
	lockdown_district = {
		en = "District on the map",
		ru = "Район на карте",
		fr = "Quartier sur la carte",
	},
	lockdown_pick_first = {
		en = "Click the first corner of the district. Drag to move the map, scroll to zoom.",
		ru = "Нажмите на первый угол района. Перетаскивайте карту мышью, меняйте масштаб колёсиком.",
		fr = "Cliquez sur le premier coin du quartier. Faites glisser la carte et zoomez avec la molette.",
	},
	lockdown_pick_second = {
		en = "Click the opposite corner to set the district’s width and height.",
		ru = "Нажмите на противоположный угол, чтобы задать ширину и высоту района.",
		fr = "Cliquez sur le coin opposé pour définir la largeur et la hauteur du quartier.",
	},
	lockdown_pick_ready = {
		en = "District selected. Enter a reason to announce the curfew, or click the map to select another district.",
		ru = "Район выбран. Укажите причину и объявите комендантский час. Чтобы выбрать другой район, нажмите на карту.",
		fr = "Quartier sélectionné. Indiquez le motif et annoncez le couvre-feu, ou cliquez sur la carte pour choisir un autre quartier.",
	},
	lockdown_reason_long = {
		en = "Shorten the reason (160 bytes maximum)",
		ru = "Сократите причину до 160 байт",
		fr = "Raccourcissez le motif (160 octets maximum)",
	},
	lockdown_district_started = {
		en = "The mayor has declared a curfew in the district marked on the map",
		ru = "Мэр объявил комендантский час в районе, отмеченном на карте",
		fr = "Le maire a décrété un couvre-feu dans le quartier indiqué sur la carte",
	},
	lockdown_district_hud = {
		en = "District curfew (see map): %s",
		ru = "Комендантский час в районе на карте: %s",
		fr = "Couvre-feu de quartier (voir carte) : %s",
	},
	lockdown_started = {
		en = "The mayor has initiated a Lockdown, please return to your homes!",
		ru = "Мэр объявил комендантский час, возвращайтесь по домам!",
		fr = "Le maire a lancé un couvre feu, merci de rentrer chez vous !",
	},
	lockdown_ended = {
		en = "The lockdown has ended",
		ru = "Комендатский час отменён",
		fr = "Le couvre feu est terminé",
	},
	gunlicense_requested = {
		en = "%s has requested %s a gun license",
		ru = "%s запросил лицензию у %s",
		fr = "%s a demandé à %s une licence d'armes",
	},
	gunlicense_granted = {
		en = "%s has granted %s a gun license",
		ru = "%s дал %s лицензию",
		fr = "%s a accordé à %s une licence d'armes",
	},
	gunlicense_denied = {
		en = "%s has denied %s a gun license",
		ru = "%s отказал %s в лицензии",
		fr = "%s a refusé une licence d'armes à %s",
	},
	gunlicense_question_text = {
		en = "Grant %s a gun license?",
		ru = "Дать %s лицензию?",
		fr = "Accorder une licence à %s ?",
	},
	gunlicense_remove_vote_text = {
		en = "%s has started a vote for the gun license removal of %s",
		ru = "%s начал голосование об отзыве лицензии у %s",
		fr = "%s a créé un vote pour le retrait de la licence d'armes de %s",
	},
	gunlicense_remove_vote_text2 = {
		en = "Revoke gunlicense:\n%s",
		ru = "Отозвать лицензию:\n%s",
		fr = "Révoquer la licence:\n%s",
	},
	gunlicense_removed = {
		en = "%s's license has been removed!",
		ru = "Лицензия %s не была отозвана!",
		fr = "La licence de %s a été retirée",
	},
	gunlicense_not_removed = {
		en = "%s's license has not been removed!",
		ru = "Лицензия %s была отозвана!",
		fr = "La licence de %s n'a pas été retirée !",
	},

	dead_in_jail = {
		en = "You now are dead until your jail time is up!",
		ru = "Вы мертвы до тех пор, пока с вас не снимут арест!",
		fr = "Vous êtes maintenant mort jusqu'à que votre peine de prison soit terminée !",
	},
	request_gunlicense = {
		en = "Request gunlicense",
		ru = "Запросить лицензию на оружие",
		fr = "Demander une licence d'arme",
	},


	searchwarrantbutton = {
		en = "Make a player wanted",
		ru = "Объявить в розыск",
		fr = "Émettre un avis de recherche",
	},
	unwarrantbutton = {
		en = "Remove the wanted status from a player",
		ru = "Снять розыск",
		fr = "Enlever un status de recherche",
	},
	noone_available = {
		en = "No one available",
		ru = "Никто не доступен",
		fr = "Personne n'est disponible",
	},
	request_warrant = {
		en = "Request a search warrant for a player",
		ru = "Запросить ордер на обыск",
		fr = "Faire un mandat de perquisition",
	},
	make_wanted = {
		en = "Make someone wanted",
		ru = "Объявить кого-либо в розыск",
		fr = "Émettre un avis de recherche",
	},
	make_unwanted = {
		en = "Make someone unwanted",
		ru = "Снять розыск с кого-либо",
		fr = "Retirer un avis de recherche",
	},
	set_jailpos = {
		en = "Set the jail position",
		ru = "Установить позицию тюрьмы (сброс)",
		fr = "Définir la position de la prison",
	},
	add_jailpos = {
		en = "Add a jail position",
		ru = "Добавить позицию тюрьмы",
		fr = "Ajouter une prison",
	},

	initiate_lockdown = {
		en = "Initiate a lockdown",
		ru = "Установить комендантский час",
		fr = "Démarrer un couvre feu",
	},
	stop_lockdown = {
		en = "Stop the lockdown",
		ru = "Отменить комендантский час",
		fr = "Arrêter le couvre feu",
	},
	give_license_lookingat = {
		en = "Give license",
		ru = "Дать лицензию",
		fr = "Donner une licence",
	},

	laws_of_the_land = {
		en = "LAWS OF THE LAND",
		ru = "ЗАКОНЫ ГОРОДА",
		fr = "LOIS DE LA VILLE",
	},
	law_added = {
		en = "Law added.",
		ru = "Закон добавлен.",
		fr = "Loi ajoutée.",
	},
	law_removed = {
		en = "Law removed.",
		ru = "Закон удалён.",
		fr = "Loi supprimée.",
	},
	law_reset = {
		en = "Laws reset.",
		ru = "Законы сброшены.",
		fr = "Réinitialisation des lois.",
	},
	laws_full = {
		en = "The laws are full.",
		ru = "Доска законов переполнена.",
		fr = "Il y a trop de lois.",
	},
	default_law_change_denied = {
		en = "You are not allowed to change the default laws.",
		ru = "Вам не разрешено менять основные законы.",
		fr = "Vous n'êtes pas autorisé à modifier les lois par défaut.",
	},

	-- Laws
	laws_title = {
		en = "Laws of the land",
		ru = "Законы города",
		fr = "Lois de la ville",
	},
	laws_speedlimit = {
		en = "Speed limit for vehicles: ",
		ru = "Ограничение скорости для транспортных средств: ",
		fr = "Limite de vitesse des véhicules : ",
	},
	laws_kmh = {
		en = " km/h",
		ru = " км/ч",
		fr = " km/h",
	},
	laws_legal = {
		en = "Legal",
		ru = "Легальное",
		fr = "Légal",
	},
	laws_license = {
		en = "Requires license",
		ru = "Требуется лицензия",
		fr = "Licence requise",
	},
	laws_illegal = {
		en = "Illegal",
		ru = "Нелегальное",
		fr = "Illégal",
	},
	laws_added = {
		en = "City Mayor added law no. ",
		ru = "Глава города добавил закон ",
		fr = "Le maire a ajouté la loi numéro ",
	},
	laws_edited = {
		en = "City Mayor edited law no. ",
		ru = "Глава города отредактировал закон ",
		fr = "Le maire a édité la loi numéro ",
	},
	laws_removed = {
		en = "City Mayor removed law no. ",
		ru = "Глава города удалил закон ",
		fr = "Le maire a supprimé la loi numéro ",
	},
	laws_set = {
		en = "Setting laws of ",
		ru = "Установлены законы мэра ",
		fr = "Définition des lois de ",
	},
	laws_clear = {
		en = "City Mayor cleared laws.",
		ru = "Глава города очистил законы.",
		fr = "Le maire a supprimé les anciennes lois.",
	},
	laws_reset = {
		en = "City Mayor reset laws.",
		ru = "Глава города сбросил законы.",
		fr = "Le maire a restauré les lois par défaut.",
	},
	laws_default = {
		en = "Default laws were restored.",
		ru = "Установлены стандартные законы.",
		fr = "Les lois par défaut ont été restaurées.",
	},

	-- City Management
	cc_cityman = {
		en = "City Management",
		ru = "Управление городом",
		fr = "Gestion de la ville",
	},
	cc_copman = {
		en = "Police Management",
		ru = "Управление полицией",
		fr = "Gestion de la police",
	},
	cc_laws = {
		en = "Laws",
		ru = "Законы",
		fr = "Lois",
	},
	cc_limits = {
		en = "Restrictions",
		ru = "Ограничения",
		fr = "Restrictions",
	},
	cc_orders = {
		en = "Orders",
		ru = "Указы",
		fr = "Ordres",
	},
	cc_upgrades = {
		en = "Upgrades",
		ru = "Улучшения",
		fr = "Améliorations",
	},
	cc_points = {
		en = "Government Credits: ",
		ru = "Очки власти: ",
		fr = "Crédits du gouvernement : ",
	},
	cc_anger_status = {
		en = "City anger: %s/100. Passive authority growth penalty: %s%%.\nGrowing or selling weed increases city anger.",
		ru = "Недовольство горожан: %s/100. Штраф к пассивному приросту очков власти: %s%%.\nВыращивание и продажа марихуаны усиливают недовольство.",
		fr = "Colère de la population : %s/100. Pénalité sur le gain passif de crédits du gouvernement : %s %%.\nCultiver ou vendre du cannabis augmente la colère de la population.",
	},
	cc_save = {
		en = "<Enter> - save changes",
		ru = "<Enter> - сохранить изменения",
		fr = "<Enter> - modifications effectuées",
	},
	cc_resetlaws = {
		en = "Reset laws to defaults",
		ru = "Сбросить законы на стандартные",
		fr = "Restaurer les lois par défaut",
	},
	cc_clearlaws = {
		en = "Clear all laws",
		ru = "Очистить законы",
		fr = "Supprimer toutes les lois",
	},
	cc_addlaw = {
		en = "Add a law",
		ru = "Добавить закон",
		fr = "Ajouter une loi",
	},
	cc_lawlimit = {
		en = "Law limit hit!",
		ru = "Достигнут лимит законов",
		fr = "La limite de lois a été atteinte !",
	},
	cc_lawtext = {
		en = "Text of law",
		ru = "Текст закона",
		fr = "Texte de loi",
	},
	cc_invitecop = {
		en = "Invite to the Police",
		ru = "Сделать полицейским",
		fr = "Inviter dans la police",
	},
	cc_kickcop = {
		en = "Kick from the Police",
		ru = "Выгнать из полиции",
		fr = "Éjecter de la police",
	},
	cc_assignchief = {
		en = "Promote to Chief of the Police",
		ru = "Назначить начальника полиции",
		fr = "Promouvoir un chef de police",
	},
	cc_helicopter = {
		en = "Purchase helicopter",
		ru = "Купить вертолёт",
		fr = "Acheter un hélicoptère",
	},
	helicopter = {
		en = "Helicopter",
		ru = "Вертолёт",
		fr = "Hélicoptère",
	},

	-- City Management SV
	cc_limitschanged = {
		en = "City Mayor has edited restrictions.",
		ru = "Глава города изменил ограничения.",
		fr = "Le maire a modifié les lois.",
	},
	cc_invitetext = {
		en = "%s asks you to join the Police",
		ru = "%s приглашает вступить в полицию",
		fr = "%s vous a invité à rejoindre la police",
	},
	cc_invited = {
		en = "City Mayor invited %s in the Police.",
		ru = "Глава города пригласил %s в полицию.",
		fr = "Le maire de la ville a invité %s dans la police.",
	},
	cc_invite_fail = {
		en = "%s is unable to become a police officer.",
		ru = "%s не можеть стать полицейским.",
		fr = "%s ne peut pas devenir agent de police.",
	},
	cc_nopoints = {
		en = "Insufficient Government Credits",
		ru = "Недостаточно очков власти",
		fr = "Crédits du gouvernement insuffisants",
	},
	cc_kicked = {
		en = "%s has relieved %s of duty. Reason: %s",
		ru = "%s освободил %s от должности.\nОснование: %s",
		fr = "Le %s de la ville a licencié %s. Raison: %s",
	},
	cc_chiefassigned = {
		en = "City Mayor promoted %s to Chief of the Police.",
		ru = "Глава города назначил %s Начальником Полиции!",
		fr = "Le maire a promu %s, et est maintenant chef de la police.",
	},
	cc_upgradedalready = {
		en = "Upgrade already bought",
		ru = "Улучшение уже приобретено",
		fr = "Amélioration déjà achetée",
	},
	cc_upgraded = {
		en = "You've bought '%s' upgrade",
		ru = "Улучшение '%s' приобретено",
		fr = "Vous avez acheté l'amélioration '%s'",
	},
	cc_mayor_upgraded = {
		en = "%s bought '%s' upgrade",
		ru = "%s приобрел улучшение '%s'",
		fr = "%s a acheté l'amélioration '%s'",
	},
	cc_helicopter_spawned = {
		en = "Helicopter delivered to helipad",
		ru = "Вертолёт доставлен на площадку",
		fr = "Hélicoptère livré à l'héliport",
	},
	cc_helicopter_obstructed = {
		en = "Helicopter pad is obstructed!",
		ru = "Вертолётная площадка занята!",
		fr = "L'héliport est obstrué !",
	},

	lockdown_reason = {
		en = "Reason: %s",
		ru = "Причина: %s",
		fr = "Raison : %s",
	},
	law_enforcement = {
		en = "Law Enforcement",
		ru = "Правоохранительные органы",
		fr = "Forces de l'ordre",
	},
	agenda_cp = {
		en = "Police Agenda",
		ru = "Повестка дня полиции",
		fr = "Agenda de la police",
	},

	police_halo = {
		en = "Police Radar",
		ru = "Радар полиции",
		fr = "Radar de la police",
	},
	police_halo_desc = {
		en = "Teammates receive green outline through walls. If teammate talks into radio, his outline becomes blue. If teammate gets hurt, his outline becomes red for a moment.",
		ru = "Союзников видно через стены зеленым цветом. Если союзник говорит в рацию, цвет сменится на синий. Если союзник получает урон, цвет сменится на красный.",
		fr = "Les collègues ont un contour vert à travers les murs. Si un collègue parle à la radio, son profil devient bleu. Si un coéquipier est blessé, son contour devient rouge pendant un moment.",
	},
	show_laws = {
		en = "Read laws",
		ru = "Свод законов",
		fr = "Lire les lois",
	},
	enter_reason_suspect = {
		en = "Suspect: %s\n\nEnter reason",
		ru = "Подозреваемый: %s\n\nВведите причину",
		fr = "Suspect : %s\n\nEntrer la raison",
	},
	stop_dna_scan = {
		en = "Stop DNA scan",
		ru = "Остановить сканирование ДНК",
		fr = "Arrêter l'analyse ADN",
	},
	unarrest_player = {
		en = "Unarrest from jail",
		ru = "Освободить из заключения",
		fr = "Libérer de la prison",
	},

	-- weplocker
	pwl_title = {
		en = "Police Weapon Locker",
		ru = "Оружейный шкаф полиции",
		fr = "Casier d'artillerie de la police",
	},
	pwl_count = {
		en = "Police arms taken: ",
		ru = "Взято полицейских оружий: ",
		fr = "Armes de police prises : ",
	},
	pwl_warn = {
		en = "You won't be able to take weapons, if you hurt other police officers.",
		ru = "Вы не сможете брать оружия, если нанесете урон другому полицейскому.",
		fr = "Vous n'êtes plus autorisé à prendre d'armes, vous attaquez vos collègues.",
	},
	pwl_wep = {
		en = "Weapon",
		ru = "Оружие",
		fr = "Arme",
	},
	pwl_avail_c = {
		en = "Availability",
		ru = "Доступность",
		fr = "Disponibilité",
	},
	pwl_taken = {
		en = "taken",
		ru = "занято",
		fr = "prise",
	},
	pwl_avail = {
		en = "available",
		ru = "доступно",
		fr = "disponible",
	},
	pwl_unavail = {
		en = "unavailable",
		ru = "не доступно",
		fr = "indisponible",
	},
	pwl_giveme = {
		en = "Take selected weapon",
		ru = "Получить выбранное оружие",
		fr = "Prendre l'arme sélectionnée",
	},
	pwl_timer = {
		en = "Time until next issue: ",
		ru = "До следующей выдачи: ",
		fr = "Délai avant la prochaine arme : ",
	},
	pwl_return = {
		en = "Return taken weapon",
		ru = "Сдать полученное оружие",
		fr = "Remettre l'arme",
	},
	pwl_close = {
		en = "Close locker",
		ru = "Закрыть шкаф",
		fr = "Fermer le casier",
	},

	pwl_fail_team = {
		en = "Only Police Officers can take weapons from locker.",
		ru = "Брать оружие из оружейного шкафа может только полиция.",
		fr = "Seuls les policiers peuvent prendre des armes dans ce casier.",
	},
	pwl_fail_already = {
		en = "You're already carrying weapon from locker.",
		ru = "У вас уже есть оружие из шкафа.",
		fr = "Vous avez déjà pris cette arme.",
	},
	pwl_fail_taken = {
		en = "This weapon is taken by another officer.",
		ru = "Это оружие уже взято другим полицейским.",
		fr = "Cette arme a déjà été prise par un autre officier.",
	},
	pwl_fail_limit = {
		en = "Limit of weapons taken from locker hit.",
		ru = "Достигнут лимит оружий из шкафа.",
		fr = "Vous avez atteint le nombre d'armes maximal que vous pouvez avoir sur vous.",
	},
	pwl_wait = {
		en = "Wait %d seconds.",
		ru = "Подождите %d секунд.",
		fr = "Patientez %d secondes.",
	},
	pwl_success = {
		en = "Weapon taken.",
		ru = "Оружие выдано.",
		fr = "Arme prise.",
	},
	pwl_returned = {
		en = "Weapon returned.",
		ru = "Оружие возвращено.",
		fr = "Arme retournée.",
	},

	pwl_unit_lightassault = {
		en = "Assault",
		ru = "Штурмовик",
		fr = "Assaut",
	},
	pwl_unit_heavyassault = {
		en = "Support",
		ru = "Поддержка",
		fr = "Support",
	},
	pwl_unit_sniper = {
		en = "Sniper",
		ru = "Снайпер",
		fr = "Tireur d'élite",
	},
	pwl_unit_demolition = {
		en = "Demolition",
		ru = "Подрывник",
		fr = "Démolition",
	},

	wepcheck_legal = {
		en = "Legal: ",
		ru = "Легальное: ",
		fr = "Légal : ",
	},
	wepcheck_illegal = {
		en = "Illegal: ",
		ru = "Нелегальное: ",
		fr = "Illégal : ",
	},
	wepcheck_noweps = {
		en = " doesn't have any weapons.",
		ru = " не имеет оружия.",
		fr = " n'a pas d'armes.",
	},
	wepcheck_report = {
		en = "Weapons in possession",
		ru = "Оружие у",
		fr = "Arme(s) possédée(s)",
	},
	wepcheck_inbag = {
		en = "In pocket:",
		ru = "В сумке:",
		fr = "Dans la poche :",
	},
	arrest_reason = {
		en = "Arrest reason",
		ru = "Причина ареста",
		fr = "La raison de l'arrestation",
	},
	arrested_x = {
		en = "Arrestee ",
		ru = "Арестованный ",
		fr = "L'appréhendé ",
	},

	-- Detective
	dna_crush = {
		en = "crushed by heavy object",
		ru = "удар тяжелым предметом",
		fr = "écrasé par un objet lourd",
	},
	dna_bullet = {
		en = "bullet wound",
		ru = "пулевое ранение",
		fr = "impacts de balles",
	},
	dna_fall = {
		en = "fall from height",
		ru = "падение с высоты",
		fr = "tombé de haut",
	},
	dna_blast = {
		en = "explosion",
		ru = "взрыв",
		fr = "explosion",
	},
	dna_club = {
		en = "hit with hard object",
		ru = "удар твердым предметом",
		fr = "collision avec un objet dur",
	},
	dna_drown = {
		en = "drowning",
		ru = "утопание",
		fr = "noyade",
	},
	dna_slash = {
		en = "knife wounds",
		ru = "ранение холодным оружием",
		fr = "blessures au couteau",
	},
	dna_burn = {
		en = "fire",
		ru = "огонь",
		fr = "brûlures mortelles",
	},
	dna_vehicle = {
		en = "car accident",
		ru = "ДТП",
		fr = "accident de voiture",
	},
	dna_unknown = {
		en = "unknown",
		ru = "неизвестно",
		fr = "inconnu",
	},
	dna_title = {
		en = "Victim",
		ru = "Убитый",
		fr = "Victime",
	},
	dna_inspection = {en = "Body examination", ru = "Осмотр тела", fr = "Examen du corps"},
	dna_bag_body = {en = "Register and bag", ru = "Оформить и упаковать", fr = "Enregistrer et mettre en housse"},
	forensics_title = {en = "Forensics", ru = "Криминалистика", fr = "Police scientifique"},
	forensics_case_scene = {en = "Case #%s · %s", ru = "Дело № %s · %s", fr = "Affaire n° %s · %s"},
	forensics_case_match = {en = "Match with case #%s · %s", ru = "Совпадение с делом № %s · %s", fr = "Correspondance avec l’affaire n° %s · %s"},
	forensics_case_closed = {en = "Case closed", ru = "Дело закрыто", fr = "Affaire classée"},
	forensics_more_matches = {en = "More matches: %s", ru = "Ещё совпадений: %s", fr = "Autres correspondances : %s"},
	forensics_scene_bank = {en = "Bank", ru = "Банк", fr = "Banque"},
	forensics_scene_parking = {en = "Parking lot", ru = "Парковка", fr = "Parking"},
	forensics_scene_unknown = {en = "Unmarked location", ru = "Место не обозначено", fr = "Lieu non répertorié"},
	forensics_sample_filed = {en = "Sample submitted", ru = "Образец передан", fr = "Échantillon transmis"},
	forensics_bulletin = {en = "Share last known position", ru = "Передать ориентировку", fr = "Transmettre la dernière position"},
	forensics_signal_age = {en = "Case #%d: signal received %d s ago", ru = "Дело №%d: сигнал получен %d сек. назад", fr = "Affaire n°%d : signal reçu il y a %d s"},
	forensics_empty = {en = "No DNA samples available", ru = "В базе нет образцов ДНК", fr = "Aucun échantillon d’ADN disponible"},
	forensics_select_hint = {en = "Click an unassigned sample to take the case", ru = "Нажмите на свободный образец, чтобы взять дело", fr = "Cliquez sur un échantillon libre pour prendre l’affaire"},
	forensics_lead = {en = "Lead officer: %s", ru = "Дело ведёт: %s", fr = "Enquêteur : %s"},
	forensics_handoff_hint = {en = "Click your sample to stop. Right-click to hand it over", ru = "Нажмите на свой образец ещё раз, чтобы остановить поиск. ПКМ: передать напарнику", fr = "Cliquez à nouveau pour arrêter. Clic droit pour passer le relais"},
	forensics_no_partner = {en = "No officers available", ru = "Нет свободных напарников", fr = "Aucun collègue disponible"},
	forensics_active = {en = "Tracking", ru = "Идёт поиск", fr = "Recherche en cours"},
	forensics_stop = {en = "Stop tracking", ru = "Остановить поиск", fr = "Arrêter la recherche"},
	dna_body_bag = {en = "Bagged body", ru = "Упакованное тело", fr = "Corps en housse mortuaire"},
	morgue_destination = {en = "Morgue intake", ru = "Пункт приёма тел", fr = "Accueil de la morgue"},
	morgue_delivered = {en = "Bodies delivered: %d. Payment: %s", ru = "Сдано тел: %d. Выплата: %s", fr = "Corps remis : %d. Paiement : %s"},
	dna_killer_label = {en = "Killer", ru = "Убийца", fr = "Auteur"},
	dna_police_officer = {en = "Police officer", ru = "Сотрудник полиции", fr = "Agent de police"},
	dna_circumstances = {en = "Circumstances", ru = "Обстоятельства", fr = "Circonstances"},
	dna_contract_kill = {en = "Contract killing", ru = "Заказное убийство", fr = "Meurtre commandité"},
	dna_time_label = {en = "Time of death", ru = "Время смерти", fr = "Heure du décès"},
	dna_elapsed = {en = "%d s ago", ru = "%d сек. назад", fr = "Il y a %d s"},
	dna_name = {
		en = "Name of victim: ",
		ru = "Имя убитого: ",
		fr = "Nom de la victime : ",
	},
	dna_job = {
		en = "Job of victim: ",
		ru = "Профессия убитого: ",
		fr = "Métier de la victime : ",
	},
	dna_time = {
		en = "Time of death: %d seconds ago",
		ru = "Время смерти: %d секунд назад",
		fr = "Heure du décès : il y a %d secondes",
	},
	dna_reason = {
		en = "Reason of death: ",
		ru = "Причина смерти: ",
		fr = "Raison de la mort : ",
	},
	dna_dist = {
		en = "Distance to killer: ",
		ru = "Расстояние до убийцы: ",
		fr = "Distance du tueur : ",
	},
	dna_weapon = {
		en = "Weapon: ",
		ru = "Орудие убийства: ",
		fr = "Arme du crime : ",
	},
	dna_nopoint = {
		en = "Killer is already dead or arrested",
		ru = "Убийца уже был убит или арестован",
		fr = "Le tueur est déjà arrêté ou mort",
	},
	dna_destroyed = {
		en = "DNA was destroyed by recent tests",
		ru = "ДНК уничтожено предыдущими пробами",
		fr = "L'ADN a été détruit par de récents tests",
	},
	dna_start = {
		en = "Start DNA search",
		ru = "Начать поиск по образцу ДНК",
		fr = "Lancer la recherche ADN",
	},
	dna_decoy = {
		en = "DNA sample of the killer has decayed",
		ru = "Образец ДНК распался",
		fr = "L'ADN du tueur a été détérioré",
	},
	dna_timeout = {
		en = "Body will disappear in %d seconds.",
		ru = "Тело исчезнет через %d секунд.",
		fr = "Disparition du corps dans %d secondes.",
	},
	dna_call = {
		en = "Call emergency services",
		ru = "Вызвать экстренные службы",
		fr = "Appeler les secours",
	},
	body_dispatch_call = {en = "Body found · #%s", ru = "Обнаружено тело · №%s", fr = "Corps découvert · n°%s"},
	dna_call_done = {
		en = "Emergency services notified",
		ru = "Экстренные службы вызваны",
		fr = "Les secours ont été prévenus",
	},
	dna_cr = {
		en = "Here's dead %s!",
		ru = "Здесь убитый %s!",
		fr = "Ici se trouve le corps de %s !",
	},
	dna_scanner = {
		en = "DNA scanner",
		ru = "Сканер ДНК",
		fr = "Analyse d'ADN",
	},
	dna_scan_name = {
		en = "Victim: ",
		ru = "Убитый: ",
		fr = "Victime : ",
	},
	dna_searching = {
		en = "Tracking the DNA source",
		ru = "Поиск источника ДНК",
		fr = "Recherche de la source de l’ADN",
	},
	dna_next = {
		en = "Time until next scan: ",
		ru = "До следующего сканирования: ",
		fr = "Temps avant la prochaine analyse : ",
	},
	dna_decoy_time = {
		en = "DNA will decay in ",
		ru = "ДНК распадется через ",
		fr = "L'ADN s'effacera dans ",
	},
	dna_killer = {
		en = "DNA signal · Victim: %s",
		ru = "Сигнал ДНК · Потерпевший: %s",
		fr = "Signal ADN · Victime : %s",
	},
	dna_killer_dead = {
		en = "Killer is dead",
		ru = "Убийца мертв",
		fr = "Le tueur est mort",
	},
	dna_arrest = {
		en = "Arrest was performed by results of DNA scan",
		ru = "Арест совершен по результату экспертизы ДНК",
		fr = "L'arrestation a été effectuée grâce aux analyses d'ADN",
	},
	dna_killer_arrested = {
		en = "Killer is arrested",
		ru = "Убийца арестован",
		fr = "Le tueur a été arrêté par la police",
	},
	dna_killer_leave = {
		en = "Killer has left the city",
		ru = "Убийца покинул город",
		fr = "Le tueur a quitté la ville",
	},
	dna_killer_cop = {
		en = "Killed by Police",
		ru = "Убит сотрудником Полиции",
		fr = "Tué par la Police",
	},
	dna_killer_hitman = {
		en = "Killed by Mercenary",
		ru = "Убит наёмником",
		fr = "Tué par un mercenaire",
	},

	--
	arrest_question = {
		en = [[Arrested %s
		Yes - specify arrest reason
		No - release from jail
		Arrestee will be released automatically, if no reason is specified]],

		ru = [[Арестован %s
		Да - указать причину ареста
		Нет - отпустить из тюрьмы
		Арестованный будет отпущен автоматически, если причина не будет указана]],

		fr = [[Arrêter %s
		Oui - spécifier la raison
		Non - relâcher de la prison
		L'accusé sera relâché si aucune raison ne sera spécifiée.]],
	},

	--
	mayor_overthrown = {
		en = "City Mayor was overthrown!",
		ru = "Глава города был свержен!",
		fr = "Le maire a été assassiné !",
	},
	mayor_danger = {
		en = "City Mayor in danger! If he gets killed within the next %d minutes, he loses his job.",
		ru = "Глава города в опасности! Если его убьют в течение %d минут, он потеряет должность.",
		fr = "Le maire est en danger ! Si il se fait tuer dans les %d prochaines minutes, il perdra son métier.",
	},
	mayor_nodanger = {
		en = "City Mayor is no longer in danger.",
		ru = "Глава города больше не в опасности.",
		fr = "Le maire de la ville n'est plus en danger.",
	},

	--
	warn_cops = {
		en = "Warn the Police",
		ru = "Сообщить в полицию",
		fr = "Avertir la police",
	},
	cr_phrase = {
		en = "Here's %s wanted by police!",
		ru = "Здесь разыскиваемый %s!",
		fr = "Ici se trouve %s, et il est recherché !",
	},

	police_is_near = {
		en = "Police is near",
		ru = "Полиция рядом",
		fr = "La police est proche",
	},

	lockdown_timeleft = {
		en = "You have %d seconds to get home",
		ru = "У вас есть %d секунд чтобы добраться домой",
		fr = "Vous avez %d secondes pour rentrer chez vous",
	},
	lockdown_timeout = {
		en = "Police may arrest you for being outside in lockdown time",
		ru = "Полиция может арестовать вас при нарушении ком. часа",
		fr = "La police pourrait vous arrêter pour un non respect d'un couvre feu",
	},
	lockdown_info_timeleft = {
		en = "Has %d seconds to get home",
		ru = "Есть %d секунд чтобы добраться домой",
		fr = "Vous avez %d secondes pour rentrer chez vous",
	},
	lockdown_info_timeout = {
		en = "Can be arrested for lockdown violation",
		ru = "Можно арестовать при нарушении ком. часа",
		fr = "Vous pouvez être arrêté pour un non respect d'un couvre feu",
	},

	pd_permit_give = {
		en = "Give/extend PD entrance permit (%d min)",
		ru = "Выдать/продлить пропуск в ПУ (%d мин)",
		fr = "Donner/extendre l'autorisation d'entrée commissariat (%d min)",
	},
	pd_permit_revoke = {
		en = "Revoke PD entrance permit",
		ru = "Отозвать пропуск в ПУ",
		fr = "Révoquer l'autorisation d'entrée",
	},
	pd_permit_timeleft = {
		en = "PD entrance permit: %s",
		ru = "Пропуск в ПУ: %s",
		fr = "Autorisation d'entrée commissariat : %s",
	},
	pd_permit_issued_actor = {
		en = "Issued a PD entrance permit for %s",
		ru = "Выдан пропуск в ПУ для %s",
		fr = "Vous avez donné une autorisation d'entrée dans le commissariat à %s",
	},
	pd_permit_issued_target = {
		en = "Got a PD entrance permit for %d min",
		ru = "Получен пропуск в ПУ на %d мин",
		fr = "Vous avez reçu une autorisation d'entrée dans le commissariat pour %d minutes",
	},
	pd_permit_revoked_actor = {
		en = "Revoked PD entrance permit for %s",
		ru = "Пропуск в ПУ для %s отозван",
		fr = "Retrait de l'autorisation d'entrée dans le commissariat à %s",
	},
	pd_permit_revoked_target = {
		en = "Your PD entrance permit has been revoked; please vacate the premises immediately",
		ru = "Ваш пропуск в ПУ отозван; срочно покиньте ПУ",
		fr = "Votre autorisation d'entrée dans le commissariat a été révoquée ; veuillez quitter les lieux",
	},

	pd_entrance_warning = {
		en = "Entrance without a permit is prohibited",
		ru = "Вход без пропуска воспрещён",
		fr = "Entrer ici sans autorisation est interdit",
	},
	ignore_cops = {
		en = "Ignore the Police",
		ru = "Игнорировать полицейских",
		fr = "Ignorer la police",
	},

	handcuffs = {
		en = "Handcuffs",
		ru = "Наручники",
		fr = "Menottes",
	},
	handcuffs_topocket = {
		en = "Handcuffs were put to the pocket",
		ru = "Наручники положены в сумку",
		fr = "Les menottes ont été rangées dans votre poche",
	},
	handcuffs_toinventory = {
		en = "Handcuffs were returned",
		ru = "Наручники возвращены",
		fr = "Les menottes ont été rangées",
	},
	handcuffs_arrest = {
		en = "arrest",
		ru = "арестовать",
		fr = "arrêter",
	},
	handcuffs_release = {
		en = "release",
		ru = "освободить",
		fr = "relâcher",
	},
	handcuffs_makefollow = {
		en = "make them follow",
		ru = "вести за собой",
		fr = "le faire vous suivre",
	},
	handcuffs_makestop = {
		en = "stop",
		ru = "остановить",
		fr = "stop",
	},
	handcuffs_incuffs = {
		en = "In handcuffs",
		ru = "В наручниках",
		fr = "Menotté",
	},
	handcuffs_escape_progress = {
		en = "Escape:",
		ru = "Освобождение:",
		fr = "S'échapper :",
	},
	handcuffs_escape = {
		en = "escape",
		ru = "освободиться",
		fr = "s'échapper",
	},
	handcuffs_emenynearby = {
		en = "enemy nearby",
		ru = "враг рядом",
		fr = "ennemi proche de vous",
	},
	handcuffs_immediate = {
		en = "This citizen has just been released and can't be cuffed immediately again",
		ru = "Этот гражданин только что был освобожён и не может быть тут же закован заново",
		fr = "Ce citoyen vient juste d'être libéré et ne peut être menotté immédiatement de nouveau.",
	},

	-- teamkill
	teamkill_kill = {
		en = "%s killed a teammate %s.",
		ru = "%s убил союзника %s.",
		fr = "%s a tué son collègue %s.",
	},
	teamkill_kill_warn = {
		en = "WARNING: You killed a teammate! You will be banned from Police if you kill %d more teammates!",
		ru = "ВНИМАНИЕ: Вы убили союзника! Вы будете забанены с полиции если вы убьёте еще %d союзников!",
		fr = "ATTENTION : Vous avez tué un collègue ! Vous allez être banni de la police si vous tuez encore %d agents !",
	},
	teamkill_hurt = {
		en = "%s attacked a teammate %s.",
		ru = "%s атаковал союзника %s.",
		fr = "%s a attaqué son collègue %s.",
	},
	teamkill_hurt_warn = {
		en = "WARNING: You attacked a teammate %s!",
		ru = "ВНИМАНИЕ: Вы атаковали союзника %s!",
		fr = "ATTENTION : Vous avez attaqué %s, un de vos collègues !",
	},

	admin_tp = {
		en = "You need to be more specific if you want to call an administrator.",
		ru = "При вызове администратора обязательно указывайте причину.",
		fr = "Vous devez être plus précis si vous voulez appeler un administrateur.",
	},

	cop_rdm_watch_warning = {
		en = "Police officer is not allowed to harm unarmed citizens; you will be banned if you continue",
		ru = "Полицейскому запрещено убивать невооруженных граждан; при повторных нарушениях будет выдан бан",
		fr = "L'agent de Police n'est pas autorisé à tuer des citoyens non-armés; vous allez être banni si vous continuez",
	},
	cop_rdm_watch_ban_reason = {
		en = "killing of unarmed citizen",
		ru = "убийство невооружённого гражданина",
		fr = "Tue des citoyens non-armés",
	},
}

