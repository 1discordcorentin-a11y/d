-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/language/strings/equipment_building.lua
return {
	spike_strip_name = {
		en = "Spike strip",
		ru = "Шиповая лента",
		fr = "Herse routière",
	},
	spike_strip_place_control = {
		en = "Place on the ground",
		ru = "Положить на землю",
		fr = "Poser au sol",
	},
	spike_strip_toggle_control = {
		en = "Unfold / fold",
		ru = "Разложить / сложить",
		fr = "Déplier / replier",
	},
	spike_strip_take_control = {
		en = "Pick up folded strip",
		ru = "Забрать сложенную ленту",
		fr = "Récupérer la herse repliée",
	},
	spike_strip_need_ground = {
		en = "Aim at level ground within reach",
		ru = "Посмотрите на ровный участок земли рядом с собой",
		fr = "Visez un sol plat à portée de main",
	},
	spike_strip_limit = {
		en = "Pick up your other spike strip first",
		ru = "Сначала заберите уже установленную ленту",
		fr = "Récupérez d’abord votre autre herse",
	},

	nxw_report_title = {
		en = "NXW weapon balance: client definitions",
		ru = "Баланс NXW: клиентские определения",
		fr = "Equilibrage NXW : definitions client",
	},
	nxw_report_combat = {en = "Damage and cadence", ru = "Урон и темп", fr = "Degats et cadence"},
	nxw_report_accuracy = {en = "Accuracy and recoil", ru = "Точность и отдача", fr = "Precision et recul"},
	nxw_report_handling = {en = "Handling and animations", ru = "Обращение и анимации", fr = "Maniement et animations"},
	nxw_report_economy = {en = "Economy and equipment", ru = "Экономика и оснащение", fr = "Economie et equipement"},
	nxw_report_refresh = {en = "Recalculate", ru = "Пересчитать", fr = "Recalculer"},
	nxw_report_copy = {en = "Copy CSV", ru = "Копировать CSV", fr = "Copier CSV"},
	nxw_report_hint_combat = {
		en = "Loaded client firearm definitions, not server instances. Full torso hits, no armor; TTK from first shot. * requires reloading: displayed TTK excludes reload. m/HP apply on Recalculate. Beyond bullet range: -. Charged weapons show configured maximum damage. No aggregate strength score.",
		ru = "Загруженные клиентские определения огнестрельного оружия, не серверные экземпляры. Полные попадания в корпус, без брони; TTK с первого выстрела. * нужна перезарядка: её время не включено. m/HP применяются кнопкой «Пересчитать». За пределами полёта пули: -. Для заряжаемого оружия указан максимум. Общего балла силы нет.",
		fr = "Definitions client des armes a feu, pas les instances serveur. Impacts complets au torse, sans armure ; TTK depuis le premier tir. * rechargement requis, exclu du TTK. m/PV appliques par Recalculer. Hors portee : -. Degats maximaux pour les armes a charge. Aucun score global.",
	},
	nxw_report_hint_accuracy = {
		en = "Cone values are directional slopes, not degrees. Still/moving, hip/ADS are separate floors. Bloom is added per shot; recovery starts after the shot-delay gate. Recoil uses Recoil, not Primary.Recoil. These settings do not measure hit probability.",
		ru = "Значения конуса — направляющие коэффициенты, не градусы. Стоя/в движении, от бедра/в ADS — отдельные минимумы. Bloom добавляется за выстрел; восстановление начинается после задержки выстрела. Отдача использует Recoil, не Primary.Recoil. Это не измеренная вероятность попадания.",
		fr = "Les cones sont des pentes directionnelles, pas des degres. Repos/mouvement et hanche/visee ont des minimums distincts. Dispersion ajoutee par tir ; recuperation apres le delai de tir. Recul : Recoil, pas Primary.Recoil. Ce ne sont pas des probabilites de toucher.",
	},
	nxw_report_hint_handling = {
		en = "Anim ranges are model sequence durations at rate 1, NOT measured reload/draw readiness. Select a row for reload sequences. Ammo insertion uses event 3018; special paths add rules/delays. Current base sprint lock: 0.2 s; holster is immediate. Movement/ADS speed and mass have no NXW knobs. Missing model data: -.",
		ru = "Диапазоны Anim — длительности последовательностей модели при скорости 1, НЕ измеренное время готовности после перезарядки/доставания. Выберите строку для списка перезарядок. Патроны поступают по событию 3018; специальные ветки добавляют условия/задержки. После бега в базе блокировка 0,2 с; убирание мгновенное. Настроек скорости движения/ADS и массы в NXW нет. Нет данных модели: -.",
		fr = "Anim : durees des sequences a vitesse 1, PAS le temps reel de disponibilite. Selectionnez une ligne pour les sequences de recharge. Munitions par evenement 3018 ; regles et delais speciaux possibles. Blocage apres sprint : 0,2 s ; rangement immediat. Aucun parametre NXW de vitesse ou masse. Modele absent : -.",
	},
	nxw_report_hint_economy = {
		en = "Current client shipment configuration. BaseMin/Max cover matching entries; Retail30%% and RES use BaseMin for one unit. Retail is an example, not an actual seller quote. Does not account for free job/arsenal issue, NPC offers, restrictions or production sales. Attachment names are configuration keys.",
		ru = "Текущая клиентская конфигурация поставок. BaseMin/Max учитывают подходящие записи; Retail30%% и RES рассчитаны по BaseMin за единицу. Розница примерная, не цена конкретного продавца. Бесплатная выдача профессиям/арсеналу, NPC, ограничения и продажи продакшена не учтены. Обвесы указаны ключами конфигурации.",
		fr = "Configuration client des livraisons. BaseMin/Max couvrent les entrees correspondantes ; Retail30%% et RES utilisent BaseMin pour une unite. Prix indicatif, pas celui d'un vendeur. Dotations gratuites, PNJ, restrictions et ventes de production non inclus. Accessoires : cles de configuration.",
	},
	nxw_breath_hold = {
		en = "%s: Hold breath",
		ru = "%s: Задержать дыхание",
		fr = "%s : Retenir son souffle",
	},
	nxw_chart_distance = {
		en = "Distance: %.1f m",
		ru = "Дистанция: %.1f м",
		fr = "Distance : %.1f m",
	},
	nxw_damage = {
		en = "Damage: %s",
		ru = "Урон: %s",
		fr = "Dégâts : %s",
	},
	nxw_damage_volley = {
		en = "Damage: %s * %s pellets = %s",
		ru = "Урон: %s * %s дробин = %s",
		fr = "Dégâts : %s * %s plombs = %s",
	},
	nxw_shots_to_kill = {
		en = "STK: %s",
		ru = "Выстрелов до убийства: %s",
		fr = "Tirs pour tuer : %s",
	},
	nxw_stats_hint = {
		en = "Maximum damage against 100 HP without armor, with a full hit to the torso. TTK starts at the first shot.",
		ru = "Максимальный урон по 100 HP без брони при полном попадании в корпус. Время убийства считается с первого выстрела.",
		fr = "Dégâts maximaux contre 100 PV sans armure, avec un impact complet au torse. Le temps commence au premier tir.",
	},
	nxw_fire_rate = {
		en = "Fire Rate: %s RPM",
		ru = "Темп стрельбы: %s выстр./мин",
		fr = "Cadence : %s tirs/min",
	},
	nxw_time_to_kill = {
		en = "TTK: %s s",
		ru = "Время убийства: %s с",
		fr = "Temps pour tuer : %s s",
	},
	nxw_pellets = {
		en = "Pellets: %s",
		ru = "Дробин: %s",
		fr = "Plombs : %s",
	},
	nxw_cone_hip = {
		en = "Spread: ±%s°",
		ru = "Разброс: ±%s°",
		fr = "Dispersion : ±%s°",
	},
	nxw_cone_aim = {
		en = "Spread (aim): ±%s°",
		ru = "Разброс (прицел): ±%s°",
		fr = "Dispersion (visée) : ±%s°",
	},
	nxw_bullet_range = {
		en = "Bullet range: %s m",
		ru = "Дальность полёта пули: %s м",
		fr = "Portée de la balle : %s m",
	},

	-- Keys, vehicles and doors
	keys_allowed_to_coown = {
		en = "You are allowed to co-own this\n(Press C to co-own)\n",
		ru = "Вам разрешено быть со-владельцем\n(Нажмите C чтобы стать со-владельцем)\n",
		fr = "Vous n'êtes pas autorisé à être co-propriétaire\n(Appuyez sur C pour être co-propriétaire)\n",
	},
	keys_other_allowed = {
		en = "Allowed to co-own:",
		ru = "Потенциальные со-владельцы:",
		fr = "Autre(s) personne(s) possédant les clés :",
	},
	keys_allow_ownership = {
		en = "(Press C to allow ownership)",
		ru = "(Нажмите C чтобы разрешить владение)",
		fr = "(Appuyez sur C pour activer la possession)",
	},
	keys_disallow_ownership = {
		en = "(Press C to disallow ownership)",
		ru = "(Нажмите C чтобы запретить владение)",
		fr = "(Appuyez sur C pour désactiver la possession)",
	},
	keys_owned_by = {
		en = "Owned by:",
		ru = "Владелец:",
		fr = "Propriétaire :",
	},
	keys_owner_and_allies = {
		en = "%s and allies",
		ru = "%s и союзники",
		fr = "%s et ses alliés",
	},
	keys_unowned = {
		en = "Unowned\n(Press C to own)",
		ru = "Свободно\n(Нажмите C чтобы стать владельцем)",
		fr = "Aucun propriétaire\n(Appuyez sur C pour vous approprier cela)",
	},
	keys_unowned_simple = {
		en = "Unowned",
		ru = "Свободно",
		fr = "Aucun propriétaire",
	},
	keys_own_act = {
		en = "Become owner",
		ru = "Стать владельцем",
		fr = "Devenez propriétaire",
	},
	keys_everyone = {
		en = "(Press C to enable for everyone)",
		ru = "(Нажмите C чтобы разрешить для всех)",
		fr = "(Appuyez sur C pour donner les clés à tout le monde)",
	},
	door_unown_arrested = {
		en = "You can not own or unown things while arrested!",
		ru = "You can not own or unown things while arrested!",
		fr = "Vous ne pouvez pas acheter/vendre des choses lorsque vous êtes arrêté !",
	},
	door_unownable = {
		en = "This door cannot be owned or unowned!",
		ru = "This door cannot be owned or unowned!",
		fr = "Cette propriété ne peut être attribuée/désattribuée !",
	},
	door_cannot_use = {
		en = "You cannot interact with this door or vehicle from here.",
		ru = "Отсюда нельзя взаимодействовать с этой дверью или машиной.",
		fr = "Vous ne pouvez pas interagir avec cette porte ou ce véhicule depuis ici.",
	},
	door_sold = {
		en = "You have sold this for %s",
		ru = "Вы продали это за %s",
		fr = "Vous avez vendu cette propriété pour %s",
	},
	door_already_owned = {
		en = "This door is already owned by someone!",
		ru = "Этой дверью уже кто-то владеет!",
		fr = "Cette propriété appartient déjà à quelqu'un !",
	},
	door_cannot_afford = {
		en = "You can not afford this door!",
		ru = "Недостаточно средств для покупки этой двери!",
		fr = "Vous n'avez pas assez d'argent pour acheter cette propriété !",
	},
	door_hobo_unable = {
		en = "You can not buy a door if you are a hobo!",
		ru = "Вы не можете купить дверь если вы бомж!",
		fr = "Vous ne pouvez pas acheter de propriété, vous êtes un sans abri !",
	},
	door_bought = {
		en = "You've bought this door for %s%s",
		ru = "Вы купили эту дверь за %s%s",
		fr = "Vous avez acheté cette propriété pour %s%s",
	},
	door_need_to_own = {
		en = "You need to own this door in order to be able to %s",
		ru = "Вам нужно владеть этой дверью чтобы %s",
		fr = "Vous devez être propriétaire de cette porte afin de pouvoir %s",
	},
	door_rem_owners_unownable = {
		en = "You can not remove owners if a door is non-ownable!",
		ru = "Вы не можете удалять владельцев если дверь неовладима!",
		fr = "Vous ne pouvez pas retirer les propriétaires de cette porte !",
	},
	door_add_owners_unownable = {
		en = "You can not add owners if a door is non-ownable!",
		ru = "Вы не можете добавлять владельцев если дверь неовладима!",
		fr = "Vous ne pouvez pas rajouter de propriétaires à cette porte !",
	},
	rp_addowner_already_owns_door = {
		en = "%s already owns (or is already allowed to own) this door!",
		ru = "%s уже (со-)владеет этой дверью!",
		fr = "%s possède déjà (ou possède déjà les clés) cette porte !",
	},
	add_owner = {
		en = "Add owner",
		ru = "Добавить владельца",
		fr = "Ajouter un propriétaire",
	},
	remove_owner = {
		en = "Remove owner",
		ru = "Удалить владельца",
		fr = "Retirer un propriétaire",
	},
	door_my_gang = {
		en = "My gang",
		ru = "Моя банда",
		fr = "Mon gang",
	},
	coown_x = {
		en = "Co-own %s",
		ru = "Со-владение %s",
		fr = "Co-propriétaire %s",
	},
	allow_ownership = {
		en = "Allow ownership",
		ru = "Разрешить владение",
		fr = "Activer la propriété",
	},
	disallow_ownership = {
		en = "Disallow ownership",
		ru = "Запретить владение",
		fr = "Désactiver la propriété",
	},
	edit_door_group = {
		en = "Edit door group",
		ru = "Редактировать группу двери",
		fr = "Éditer le groupe de portes",
	},
	door_groups = {
		en = "Door groups",
		ru = "Группы дверей",
		fr = "Groupe de porte",
	},
	door_group_doesnt_exist = {
		en = "Door group does not exist!",
		ru = "Группа дверей не существует!",
		fr = "Ce groupe de porte n'existe pas !",
	},
	door_group_set = {
		en = "Door group set successfully.",
		ru = "Группа двери успешно установлена.",
		fr = "Groupe de porte réglé avec succès.",
	},
	sold_x_doors_for_y = {
		en = "You have sold %d doors for %s%d!",
		ru = "Вы продали %d дверей за %s%d!",
		fr = "Vous avez vendu %d porte(s) pour %s%d !",
	},
	sold_x_doors = {
		en = "You have sold %d doors for %s!",
		ru = "Вы продали %d дверей за %s!",
		fr = "Vous avez vendu %d porte(s) pour %s !",
	},

	-- Entities
	gmod_camera = {
		en = "Camera",
		ru = "Камера",
		fr = "Caméra",
	},
	gmod_tool = {
		en = "Tool Gun",
		ru = "Тулган",
		fr = "Tool Gun",
	},
	weapon_bugbait = {
		en = "Pile of Trash",
		ru = "Комок грязи",
		fr = "Pile de déchêts",
	},
	weapon_physcannon = {
		en = "Gravity Gun",
		ru = "Гравипушка",
		fr = "Gravity Gun",
	},
	weapon_physgun = {
		en = "Physgun",
		ru = "Физган",
		fr = "Physgun",
	},

	drugs = {
		en = "Drugs",
		ru = "Наркотики",
		fr = "Drogues",
	},
	drug_lab = {
		en = "Drug Lab",
		ru = "Лаборатория наркотиков",
		fr = "Laboratoire de drogue",
	},
	gun_lab = {
		en = "Gun Lab",
		ru = "Лаборатория оружия",
		fr = "Laboratoire d'armes à feu",
	},
	gun = {
		en = "gun",
		ru = "Пушка",
		fr = "pistolet",
	},
	microwave = {
		en = "Microwave",
		ru = "Микроволновка",
		fr = "Micro-ondes",
	},
	food = {
		en = "Food",
		ru = "Еда",
		fr = "Nourriture",
	},

	previous_owner_nof = {
		en = "Previous: ",
		ru = "Прежний: ",
		fr = "Précédent : ",
	},
	microwave_steal = {
		en = "Press here to steal",
		ru = "Нажми здесь чтобы украсть",
		fr = "Appuyez ici pour voler",
	},
	microwave_hacking = {
		en = "Hacking...",
		ru = "Перепрошивание...",
		fr = "Piratage...",
	},
	microwave_alreadyown = {
		en = "You already own this microwave!",
		ru = "Вы уже владеете этой мирковолновкой!",
		fr = "Vous possedez déjà ce micro-ondes !",
	},
	microwave_alert = {
		en = "Your microwave is getting stolen!",
		ru = "Вашу микроволновку крадут!",
		fr = "Votre micro-ondes a été volé !",
	},

	camera_destroyed = {
		en = "Your camera was destroyed!",
		ru = "Ваша камера уничтожена!",
		fr = "Votre caméra a été détruite !",
	},

	contents = {
		en = "Contents: ",
		ru = "Содержит: ",
		fr = "Contenu : ",
	},
	amount = {
		en = "Amount: ",
		ru = "Количество: ",
		fr = "Montant : ",
	},

	picking_lock = {
		en = "Picking lock",
		ru = "Взламываем замок",
		fr = "Crochettage",
	},

	cannot_pocket_x = {
		en = "You cannot put this in your pocket!",
		ru = "Вы не можете положить это в пакет!",
		fr = "Vous ne pouvez pas mettre ceci dans votre poche !",
	},
	object_too_heavy = {
		en = "This object is too heavy.",
		ru = "Этот предмет слишком тяжёлый.",
		fr = "Cet objet est trop lourd.",
	},
	pocket_full = {
		en = "Your pocket is full!",
		ru = "Ваш пакет полон!",
		fr = "Votre poche est pleine !",
	},
	pocket_no_items = {
		en = "Your pocket contains no items.",
		ru = "Ваш пакет пуст.",
		fr = "Votre poche est vide.",
	},
	container = {
		en = "Container",
		ru = "Контейнер",
		fr = "Conteneur",
	},
	drop_item = {
		en = "Drop item",
		ru = "Выбросить предмет",
		fr = "Inventaire",
	},
	drop_ammo = {
		en = "Drop ammo/equipment",
		ru = "Выбросить патроны/снаряжение",
		fr = "Jeter des munitions/de l'équipement",
	},

	pickup_item = {
		en = "Pick up item",
		ru = "Подобрать предмет",
		fr = "Ramasser un objet",
	},
	put_item_in_pocket = {
		en = "Put item in pocket",
		ru = "Положить предмет в сумку",
		fr = "Mettre l'objet dans la poche",
	},
	drop_last_item = {
		en = "Drop last item",
		ru = "Выбросить последний предмет",
		fr = "Jeter le dernier objet ramassé",
	},
	inventory = {
		en = "Inventory",
		ru = "Инвентарь",
		fr = "Inventaire",
	},

	switched_burst = {
		en = "Switched to burst-fire mode.",
		ru = "Переключение на пакетный режим огня.",
		fr = "Mode rafale activé.",
	},
	switched_fully_auto = {
		en = "Switched to fully automatic fire mode.",
		ru = "Переключение на автоматический режим огня.",
		fr = "Mode automatique activé.",
	},
	switched_semi_auto = {
		en = "Switched to semi-automatic fire mode.",
		ru = "Переключение на полуавтоматический режим огня.",
		fr = "Mode semi-automatique activé.",
	},

	keypad_checker_shoot_keypad = {
		en = "Shoot a keypad to see what it controls.",
		ru = "Shoot a keypad to see what it controls.",
		fr = "Tirez sur un keypad pour savoir ce qu'il contrôle.",
	},
	keypad_checker_shoot_entity = {
		en = "Shoot an entity to see which keypads are connected to it",
		ru = "Shoot an entity to see which keypads are connected to it",
		fr = "Tirez sur une entité pour voir quels sont les keypads qui y sont connectés",
	},
	keypad_checker_click_to_clear = {
		en = "Right click to clear.",
		ru = "Right click to clear.",
		fr = "Clique droit pour remettre à zéro.",
	},
	keypad_checker_entering_right_pass = {
		en = "Entering the right password",
		ru = "Entering the right password",
		fr = "Saisie du bon mot de passe",
	},
	keypad_checker_entering_wrong_pass = {
		en = "Entering the wrong password",
		ru = "Entering the wrong password",
		fr = "Saisie du mauvais mot de passe",
	},
	keypad_checker_after_right_pass = {
		en = "after having entered the right password",
		ru = "after having entered the right password",
		fr = "après avoir entré le bon mot de passe",
	},
	keypad_checker_after_wrong_pass = {
		en = "after having entered the wrong password",
		ru = "after having entered the wrong password",
		fr = "après avoir entré le mot de passé erroné",
	},
	keypad_checker_right_pass_entered = {
		en = "Right password entered",
		ru = "Right password entered",
		fr = "Bon mot de passe",
	},
	keypad_checker_wrong_pass_entered = {
		en = "Wrong password entered",
		ru = "Wrong password entered",
		fr = "Mauvais mot de passe",
	},
	keypad_checker_controls_x_entities = {
		en = "This keypad controls %d entities",
		ru = "This keypad controls %d entities",
		fr = "Ce keypad contrôle l'entité %d",
	},
	keypad_checker_controlled_by_x_keypads = {
		en = "This entity is controlled by %d keypads",
		ru = "This entity is controlled by %d keypads",
		fr = "Cette entité est contrôlée par des keypads %d",
	},
	keypad_on = {
		en = "ON",
		ru = "ON",
		fr = "ON",
	},
	keypad_off = {
		en = "OFF",
		ru = "OFF",
		fr = "OFF",
	},

	shipment_antispam_wait = {
		en = "Please wait before spawning another shipment.",
		ru = "Подождите прежде чем спавнить другой ящик.",
		fr = "Merci d'attendre avant l'apparition d'une prochaine cargaison.",
	},
	shipment_cannot_split = {
		en = "Cannot split this shipment.",
		ru = "Нельзя разделить этот ящик.",
		fr = "Impossible de fractionner cette cargaison.",
	},
	do_not_own_ent = {
		en = "You do not own this entity!",
		ru = "Вы не владеете этим предметом!",
		fr = "Vous ne possédez pas cette entité",
	},
	cannot_drop_weapon = {
		en = "Can't drop this weapon!",
		ru = "Нельзя выбросить это оружие!",
		fr = "Impossible de jeter cette arme",
	},
	door = {
		en = "door",
		ru = "двери",
		fr = "porte",
	},
	door_or_vehicle = {
		en = "door/vehicle",
		ru = "дверь/транспорт",
		fr = "porte/véhicule",
	},
	lock = {
		en = "Lock",
		ru = "Закрыть",
		fr = "Fermer",
	},
	locked = {
		en = "Locked",
		ru = "Закрыто",
		fr = "Verrouillé",
	},
	unlock = {
		en = "Unlock",
		ru = "Открыть",
		fr = "Ouvrir",
	},
	knock = {
		en = "Knock",
		ru = "Стукнуть",
		fr = "Frapper",
	},
	unlocked = {
		en = "Unlocked",
		ru = "Открыто",
		fr = "Déverrouillé",
	},

	cant_spawn_weapons = {
		en = "You cannot spawn weapons.",
		ru = "Вы не можете спавнить оружие.",
		fr = "Vous ne pouvez pas faire apparaître d'armes.",
	},

	remove_current_ammo = {
		en = "Eject ammo",
		ru = "Извлечь патроны",
		fr = "Éjecter les munitions",
	},

	floor = {
		en = "Floor",
		ru = "Пол",
		fr = "Sol",
	},
	ground = {
		en = "Ground",
		ru = "Земля",
		fr = "Sol",
	},

	deployable = {
		en = "Deployable",
		ru = "С упаковкой",
		fr = "Déployable",
	},
	stackable = {
		en = "Stackable",
		ru = "Складывается",
		fr = "Stackable",
	},
	canpocket = {
		en = "Fits in pocket",
		ru = "Помещается в сумку",
		fr = "Rentre dans la poche",
	},

	no_place_excl = {
		en = "No space!",
		ru = "Нет места!",
		fr = "Pas assez d'espace !",
	},
	set_x_title = {
		en = "Set %s title",
		ru = "Задать название %s",
		fr = "Mettre un titre à %s",
	},
	set_x_title_long = {
		en = "Set the title of the %s you are looking at.",
		ru = "Задать название %s на которую вы смотрите.",
		fr = "Donnez un nom à l'objet %s que vous regardez.",
	},
	drop_weapon = {
		en = "Drop current weapon",
		ru = "Выбросить текущее оружие",
		fr = "Jeter l'arme",
	},
	drop_weapon_s = {
		en = "Drop",
		ru = "Выбросить",
		fr = "Jeter",
	},
	customize_weapon = {
		en = "Customize this weapon",
		ru = "Настроить текущее оружие",
		fr = "Personnaliser cette arme",
	},
	customize_weapon_s = {
		en = "Customize",
		ru = "Настроить",
		fr = "Personnaliser",
	},

	fire_marker_cluster = {en = "Fire", ru = "Пожар", fr = "Incendie"},
	fire_marker_pipe = {en = "Pipe fire", ru = "Горит труба", fr = "Feu de canalisation"},
	fire_marker_barrier = {en = "Barrier gate fire", ru = "Горит шлагбаум", fr = "Feu de barrière"},
	fire_marker_stove = {en = "Stove fire", ru = "Вызов к плите", fr = "Feu de cuisinière"},
	fire_marker_printer = {en = "Printer fire", ru = "Пожар у принтера", fr = "Feu d’imprimante"},
	fire_marker_trash = {en = "Trash fire", ru = "Горит мусорка", fr = "Feu de poubelle"},
	fire_call_trash = {
		en = "Fire dispatch: a trash bin is on fire (%s). Check the fire marker",
		ru = "Пожарная диспетчерская: горит мусорка (%s). Место отмечено на карте",
		fr = "Alerte incendie : une poubelle est en feu (%s). Suivez le repère",
	},
	fire_call_pipe = {
		en = "Fire dispatch: smoke from a street pipe (%s). Check the fire marker",
		ru = "Пожарная диспетчерская: дым из уличной трубы (%s). Место отмечено на карте",
		fr = "Alerte incendie : fumée sur une canalisation extérieure (%s). Suivez le repère",
	},
	fire_call_barrier = {
		en = "Fire dispatch: a barrier gate is on fire (%s). Check the fire marker",
		ru = "Пожарная диспетчерская: горит шлагбаум (%s). Место отмечено на карте",
		fr = "Alerte incendie : une barrière levante est en feu (%s). Suivez le repère",
	},
	fire_call_stove = {
		en = "Fire dispatch: stove fire in an occupied home (%s). Check the fire marker",
		ru = "Пожарная диспетчерская: горит плита, жильцы дома (%s). Место отмечено на карте",
		fr = "Alerte incendie : feu de cuisinière dans un logement occupé (%s). Suivez le repère",
	},
	extinguish_fire = {
		en = "%s for extinguishing a fire!",
		ru = "%s за тушение огня!",
		fr = "Vous avez reçu %s pour avoir éteint un feu !",
	},
	extinguish_prop = {
		en = "%s for extinguishing a prop!",
		ru = "%s за тушение пропы!",
		fr = "Vous avez reçu %s pour avoir éteint un prop !",
	},
	extinguish_player = {
		en = "%s for extinguishing a human!",
		ru = "%s за тушение человека!",
		fr = "Vous avez reçu %s pour avoir éteint un joueur !",
	},
	extinguish_vehicle = {
		en = "%s for extinguishing a vehicle!",
		ru = "%s за тушение транспорта!",
		fr = "Vous avez reçu %s pour avoir éteint un véhicule !",
	},

	-- Weapons
	wep_nx_c4 = {
		en = "C4 Charge",
		ru = "Бомба C4",
		fr = "Charge C4",
	},
	wep_nx_c4_alt = {
		en = "Electromagnetic bomb",
		ru = "Электромагнитная бомба",
		fr = "Bombe électromagnétique",
	},
	nx_c4_ammo = {
		en = "Bomb",
		ru = "Бомба",
		fr = "Bombe",
	},
	lockpick = {
		en = "Lockpick",
		ru = "Отмычка",
		fr = "Pied de biche",
	},
	weapon_hook = {
		en = "Grappling Hook",
		ru = "Крюк-кошка",
		fr = "Grappin",
	},
	weapon_extinguisher = {
		en = "Extinguisher",
		ru = "Огнетушитель",
		fr = "Extincteur",
	},
	nx_radio = {
		en = "Radio",
		ru = "Рация",
		fr = "Radio",
	},
	nx_fuel = {
		en = "Fuel Canister",
		ru = "Канистра бензина",
		fr = "Bidon d'essence",
	},
	nx_fuel_empty = {
		en = "Empty Fuel Canister",
		ru = "Пустая канистра для бензина",
		fr = "Bidon d'essence vide",
	},
	fuel_ammo = {
		en = "Fuel",
		ru = "Бензин",
		fr = "Carburant",
	},
	fas2_ifak = {
		en = "Infantry Healthkit",
		ru = "Пехотная аптечка",
		fr = "Trousse de santé",
	},
	stunstick = {
		en = "Stunstick",
		ru = "Дубинка",
		fr = "Matraque",
	},
	taser = {
		en = "Taser",
		ru = "Тазер",
		fr = "Taser",
	},
	fas2_dv2 = {
		en = "Combat Knife DV2",
		ru = "Боевой нож DV2",
		fr = "Couteau de combat DV2",
	},
	nxw_dv2 = {
		en = "Combat Knife DV2",
		ru = "Боевой нож DV2",
		fr = "Couteau de combat DV2",
	},
	fas2_machete = {
		en = "Machete",
		ru = "Мачете",
		fr = "Machette",
	},
	nxw_machete = {
		en = "Machete",
		ru = "Мачете",
		fr = "Machette",
	},
	nx_pickaxe = {
		en = "Pickaxe",
		ru = "Кирка",
		fr = "Pioche",
	},
	fas2_ots33 = {
		en = "OTs-33 \"Pernach\"",
		ru = "ОЦ-33 «Пернач»",
		fr = "OTs-33 \"Pernach\"",
	},
	weapon_rpg = {
		en = "RPG",
		ru = "RPG",
		fr = "RPG",
	},
	fas2_m67 = {
		en = "M67 Grenade",
		ru = "Граната M67",
		fr = "Grenade M67",
	},
	nx_frag = {
		en = "M26 Grenade",
		ru = "Граната M26",
		fr = "Grenade M26",
	},
	nx_flaregun = {
		en = "Flare Gun",
		ru = "Ракетница",
		fr = "Pistolet de détresse",
	},
	nx_flareround = {
		en = "Flare Round",
		ru = "Сигнальная ракета",
		fr = "Fusée de détresse",
	},
	teargas = {
		en = "Tear Gas Grenade",
		ru = "Слезоточивая граната",
		fr = "Grenade lacrymogène",
	},
	molotov = {
		en = "Molotov Cocktail",
		ru = "Коктейль Молотова",
		fr = "Cocktail Molotov",
	},

	-- Ammo
	nx_flare_ammo = {
		en = "Signal Flares",
		ru = "Сигнальные ракеты",
		fr = "Fusées de détresse",
	},
	frag_ammo = {
		en = "M26 Grenades",
		ru = "Гранаты M26",
		fr = "Grenades M26",
	},
	teargas_ammo = {
		en = "Tear Gas Grenades",
		ru = "Слезоточивые гранаты",
		fr = "Grenades lacrymogènes",
	},
	molotov_ammo = {
		en = "Molotov Cocktails",
		ru = "Коктейли Молотова",
		fr = "Cocktails Molotov",
	},
	ammo = {
		en = "Ammo",
		ru = "Патроны",
		fr = "Munitions",
	},
	RPG_Round = {
		en = "RPG Round",
		ru = "Ракета RPG",
		fr = "Roquette de RPG",
	},
	bandages = {
		en = "Bandages",
		ru = "Бинты",
		fr = "Bandages",
	},
	hemostats = {
		en = "Hemostats",
		ru = "Зажимы",
		fr = "Hemostats",
	},
	quikclots = {
		en = "Quikclots",
		ru = "Пластыри",
		fr = "Quikclots",
	},

	-- Categories
	devices = {
		en = "Devices",
		ru = "Оборудование",
		fr = "Objets divers",
	},
	other = {
		en = "Other",
		ru = "Другое",
		fr = "Armes spéciales",
	},
	pistols = {
		en = "Pistols",
		ru = "Пистолеты",
		fr = "Pistolets",
	},
	smg = {
		en = "Submachine guns",
		ru = "Пистолет-пулемёты",
		fr = "Mitraillettes",
	},
	rifles = {
		en = "Rifles",
		ru = "Винтовки",
		fr = "Fusils",
	},
	sniper_rifles = {
		en = "Sniper rifles",
		ru = "Снайперские винтовки",
		fr = "Snipers",
	},
	shotguns = {
		en = "Shotguns",
		ru = "Дробовики",
		fr = "Fusils à pompe",
	},

	-- Attachments
	sights = {
		en = "%s Sight",
		ru = "Прицел %s",
		fr = "Viseur %s",
	},
	tritium_sights = {
		en = "Tritium Sights",
		ru = "Тритиевый Прицел",
		fr = "Viseur en tritium",
	},
	foregrip = {
		en = "Foregrip",
		ru = "Рукоятка",
		fr = "Foregrip",
	},
	bipod = {
		en = "Bipod",
		ru = "Бипод",
		fr = "Bipod",
	},
	silencer = {
		en = "Silencer",
		ru = "Глушитель",
		fr = "Silencieux",
	},
	clip = {
		en = "%s Clip",
		ru = "Магазин %s",
		fr = "Attache %s",
	},

	-- Entities
	soccer_ball = {
		en = "Soccer Ball",
		ru = "Футбольный мяч",
		fr = "Balle de footbal",
	},
	piano = {
		en = "Piano",
		ru = "Рояль",
		fr = "Piano",
	},
	drums = {
		en = "Drums",
		ru = "Ударные",
		fr = "Batterie",
	},
	wepdetector = {
		en = "Weapon Detector",
		ru = "Детектор оружия",
		fr = "Détecteur de métaux",
	},
	turret = {
		en = "Turret",
		ru = "Турель",
		fr = "Tourelle",
	},
	nx_medcenter_charger = {
		en = "Medkit Charging Station",
		ru = "Станция зарядки медкита",
		fr = "Station de recharge du kit de soin",
	},
	nx_medcenter_charger_label = {
		en = "MEDKIT CHARGER",
		ru = "ЗАРЯДКА МЕДКИТОВ",
		fr = "RECHARGE SOINS",
	},
	nx_medcenter_charger_progress = {
		en = "CHARGING: %d%%",
		ru = "ЗАРЯДКА: %d%%",
		fr = "RECHARGE : %d%%",
	},
	charger_medkit = {
		en = "Health Charger",
		ru = "Раздатчик здоровья",
		fr = "Distributeur de santé",
	},
	charger_suit = {
		en = "Armor Charger",
		ru = "Раздатчик брони",
		fr = "Distributeur d'armure",
	},
	radar = {
		en = "Radar",
		ru = "Радар",
		fr = "Radar",
	},
	trampoline = {
		en = "Trampoline",
		ru = "Батут",
		fr = "Trampoline",
	},
	mediaplayer_small = {
		en = "Small TV",
		ru = "Маленький телевизор",
		fr = "Petit téléviseur",
	},
	mediaplayer_crt = {
		en = "Old TV",
		ru = "Старый телевизор",
		fr = "Vieux téléviseur",
	},
	mediaplayer_big = {
		en = "Big Screen TV",
		ru = "Большой телевизор",
		fr = "Grand téléviseur",
	},
	mediaplayer_billboard = {
		en = "Huge Billboard",
		ru = "Огромное ТВ-полотно",
		fr = "Écran TV géant",
	},
	lsd = {
		en = "LSD",
		ru = "ЛСД",
		fr = "LSD",
	},
	jail_keys = {
		en = "Jail keys",
		ru = "Ключи от тюрьмы",
		fr = "Clés de la prison",
	},

	-- Drugs
	beer = {
		en = "Beer",
		ru = "Пиво",
		fr = "Bière",
	},
	cigarettes = {
		en = "Cigarettes",
		ru = "Сигареты",
		fr = "Cigarettes",
	},
	weed = {
		en = "Weed",
		ru = "Марихуана",
		fr = "Cannabis",
	},

	-- SWEPs
	keys = {
		en = "Keys",
		ru = "Ключи",
		fr = "Clés",
	},
	pocket = {
		en = "Pocket",
		ru = "Сумка",
		fr = "Poche",
	},
	arrest_stick = {
		en = "Arrest Stick",
		ru = "Арестовывающая дубинка",
		fr = "Bâton d'arrestation",
	},
	weaponchecker = {
		en = "Weapon Checker",
		ru = "Проверка на оружие",
		fr = "Détecteur de métaux",
	},
	nx_speedmeter = {
		en = "Speedmeter",
		ru = "Радар-измеритель",
		fr = "Compteur de vitesse",
	},
	deployable_tool = {
		en = "Unpacker",
		ru = "Распаковщик",
		fr = "Déballer",
	},
	nx_repair = {
		en = "Repair Tool",
		ru = "Починка машины",
		fr = "Clé à molette",
	},
	door_ram = {
		en = "Door Ram",
		ru = "Дверной таран",
		fr = "Bélier",
	},
	binoculars = {
		en = "Binoculars",
		ru = "Бинокль",
		fr = "Jumelles",
	},
	weapon_popcorn = {
		en = "Popcorn",
		ru = "Попкорн",
		fr = "Pop-corn",
	},
	fireworks = {
		en = "Fireworks",
		ru = "Фейерверк",
		fr = "Feu d'artifice",
	},
	snowball = {
		en = "Snowball",
		ru = "Снежок",
		fr = "Boule de neige",
	},

	-- Hints
	bomb_instructions1 = {
		en = "Drop the bomb",
		ru = "Выбросить бомбу",
		fr = "Jeter la bombe",
	},
	bomb_instructions2 = {
		en = "Put bomb on the wall or car",
		ru = "Прикрепить бомбу к стене или машине",
		fr = "Coller la bombe au mur ou sur la voiture",
	},
	bomb_cant = {
		en = "Cannot be placed here",
		ru = "Нельзя разместить здесь",
		fr = "Ne peut pas être placé ici",
	},

	plug_connector = {
		en = "Plug Connector",
		ru = "Штекер подключения",
		fr = "Fiche de branchement",
	},
	rp_generator = {
		en = "Portable generator",
		ru = "Электрогенератор",
		fr = "Groupe électrogène",
	},
	generator_empty = {
		en = "Empty tank. Refuel with a fuel can (LMB)",
		ru = "Бак пуст. Заправьте из канистры (ЛКМ)",
		fr = "Réservoir vide. Remplissez-le avec un bidon (clic gauche)",
	},
	generator_off = {
		en = "Start the generator first",
		ru = "Сначала запустите генератор",
		fr = "Démarrez d'abord le groupe électrogène",
	},
	generator_start = {
		en = "Start generator · Fuel: %d%%",
		ru = "Запустить генератор · Топливо: %d%%",
		fr = "Démarrer le groupe · Carburant : %d%%",
	},
	generator_running = {
		en = "Fuel: %d%% · Connect (%d/%d) · Shift+E to stop",
		ru = "Топливо: %d%% · Подключить (%d/%d) · Shift+E: заглушить",
		fr = "Carburant : %d%% · Brancher (%d/%d) · Maj+E : arrêter",
	},
	generator_stop = {
		en = "Stop generator · Fuel: %d%%",
		ru = "Заглушить генератор · Топливо: %d%%",
		fr = "Arrêter le groupe · Carburant : %d%%",
	},
	rp_power_strip = {
		en = "Four-outlet power strip",
		ru = "Удлинитель на 4 гнезда",
		fr = "Multiprise à 4 prises",
	},
	power_strip_unplugged = {
		en = "Connect the power strip to a wall socket first",
		ru = "Сначала подключите удлинитель к настенной розетке",
		fr = "Branchez d'abord la multiprise à une prise murale",
	},
	power_socket = {
		en = "Power Socket",
		ru = "Розетка",
		fr = "Prise électrique",
	},
	plug_connector_instructions = {
		en = "Use a socket, then left-click a device to connect it. Right-click to cancel.",
		ru = "Возьмите штекер из розетки и нажмите ЛКМ по устройству для подключения. ПКМ отменяет подключение.",
		fr = "Utilisez une prise, puis faites un clic gauche sur un appareil pour le brancher. Clic droit pour annuler.",
	},
	electricity_socket_connect_tooltip = {
		en = "Connect device (%s/%s)",
		ru = "Подключить устройство (%s/%s)",
		fr = "Brancher un appareil (%s/%s)",
	},
	electricity_socket_full_tooltip = {
		en = "No free connections (%s/%s)",
		ru = "Нет свободных подключений (%s/%s)",
		fr = "Aucun branchement libre (%s/%s)",
	},
	electricity_use_socket_first = {
		en = "Use a power socket first.",
		ru = "Сначала возьмите штекер из розетки.",
		fr = "Utilisez d'abord une prise électrique.",
	},
	electricity_connection_denied = {
		en = "You cannot connect printers in your current state.",
		ru = "Сейчас вы не можете подключать принтеры.",
		fr = "Vous ne pouvez pas brancher d'imprimantes dans votre état actuel.",
	},
	electricity_incompatible_device = {
		en = "Aim at a compatible device.",
		ru = "Наведитесь на совместимое устройство.",
		fr = "Visez un appareil compatible.",
	},
	electricity_move_closer = {
		en = "Move closer to the device.",
		ru = "Подойдите ближе к устройству.",
		fr = "Rapprochez-vous de l'appareil.",
	},
	electricity_device_unavailable = {
		en = "This printer cannot be connected.",
		ru = "Этот принтер нельзя подключить.",
		fr = "Cette imprimante ne peut pas être branchée.",
	},
	electricity_socket_full = {
		en = "This socket has no free connections.",
		ru = "У этой розетки нет свободных подключений.",
		fr = "Cette prise n'a aucun branchement libre.",
	},
	electricity_cable_out_of_range = {
		en = "The device is beyond the socket's cable range.",
		ru = "Устройство слишком далеко от розетки: не хватает длины провода.",
		fr = "L'appareil est trop loin de la prise : le câble est trop court.",
	},
	electricity_device_burning = {
		en = "This printer is burning or destroyed.",
		ru = "Этот принтер горит или сломан.",
		fr = "Cette imprimante est en feu ou détruite.",
	},
	electricity_invalid_physics = {
		en = "The socket or device has no valid physics object.",
		ru = "Ошибка физики розетки или устройства.",
		fr = "La prise ou l'appareil n'a pas d'objet physique valide.",
	},
	electricity_cable_creation_failed = {
		en = "Could not create the cable entity.",
		ru = "Не удалось создать провод.",
		fr = "Impossible de créer le câble.",
	},
	electricity_constraint_creation_failed = {
		en = "Could not create the cable constraint.",
		ru = "Не удалось создать физическое крепление провода.",
		fr = "Impossible de créer la contrainte physique du câble.",
	},
	electricity_connect_device = {
		en = "Connect device",
		ru = "Подключить устройство",
		fr = "Brancher un appareil",
	},
	electricity_cancel_connection = {
		en = "Cancel connection",
		ru = "Отменить подключение",
		fr = "Annuler le branchement",
	},

	unpacker_instructions1 = {
		en = "Place item",
		ru = "Установить предмет",
		fr = "Placer l'objet",
	},
	unpacker_instructions2 = {
		en = "Rotate item",
		ru = "Повернуть предмет",
		fr = "Faire pivoter l'objet",
	},
	unpacker_instructions3 = {
		en = "Cancel",
		ru = "Отменить",
		fr = "Annuler",
	},
	door_upgrade = {
		en = "Enhanced Doors",
		ru = "Улучшенные двери",
		fr = "Portes renforcées",
	},

	charger_medkit_desc = {
		en = "Health Charger appears in Police Department.",
		ru = "В здании полиции появляется раздатчик здоровья.",
		fr = "Les distributeurs de santé sont apparus au poste de police.",
	},
	charger_suit_desc = {
		en = "Armor Charger appears in Police Department.",
		ru = "В здании полиции появляется раздатчик брони.",
		fr = "Les distributeurs d'armure sont apparus au poste de police.",
	},
	door_upgrade_desc = {
		en = "Government doors receive touch lock/unlock screen.",
		ru = "Государственные двери получают сенсорные панели для удобного открытия/закрытия с отображением статуса замка.",
		fr = "Les portes du gouvernement reçoivent la fonction 'verrouillage/déverrouillage'.",
	},
	microwave_desc = {
		en = "Microwave appears in Police Department.",
		ru = "В здании полиции появляется микроволновка.",
		fr = "Le micro-ondes est apparu au poste de police.",
	},
	buy_current_ammo = {
		en = "Buy ammo for current weapon",
		ru = "Купить патроны на текущее оружие",
		fr = "Acheter des munitions",
	},
	buy_current_ammo_s = {
		en = "Buy ammo",
		ru = "Купить патроны",
		fr = "Acheter des munitions",
	},
	sell_all_doors = {
		en = "Sell all doors",
		ru = "Продать все двери",
		fr = "Vendre toutes les portes",
	},
	sell_all_doors_confirm = {
		en = "All your doors will be sold and unlocked\nYou will receive a partial refund",
		ru = "Все ваши двери будут проданы и разблокированы\nВы получите часть их стоимости обратно",
		fr = "Toutes vos portes seront vendues et déverrouillées\nUne partie de leur prix vous sera remboursée",
	},
	enter_new_title = {
		en = "Enter new title",
		ru = "Введите новое название",
		fr = "Saisir un nouveau titre",
	},
	turret_control = {
		en = "Turret control",
		ru = "Управление турелями",
		fr = "Contrôle de la tourelle",
	},
	drop_item_hint = {
		en = "Click an item to drop",
		ru = "Нажмите на предмет чтобы выбросить",
		fr = "Cliquez sur un objet pour le jeter",
	},
	pack = {
		en = "Pack",
		ru = "Упаковать",
		fr = "Emballer",
	},

	-- bomb
	bomb_code = {
		en = "Code:",
		ru = "Код:",
		fr = "Code :",
	},
	timer_until = {
		en = "Timer (seconds):",
		ru = "До взрыва (секунд):",
		fr = "Chronomètre (secondes) :",
	},
	start_timer = {
		en = "Start timer",
		ru = "Запустить отсчет",
		fr = "Démarrer le chronomètre",
	},
	take_bomb = {
		en = "Take bomb",
		ru = "Забрать бомбу",
		fr = "Prendre la bombe",
	},
	stop_timer = {
		en = "Stop timer",
		ru = "Остановить отсчет",
		fr = "Arrêter le chronomètre",
	},
	wrong_code = {
		en = "Wrong code",
		ru = "Неверный код",
		fr = "Mauvais code",
	},
	letter_code = {
		en = "Bomb code is ",
		ru = "Код бомбы: ",
		fr = "Le code de la bombe est ",
	},
	disarm = {
		en = "Disarm",
		ru = "Разминировать",
		fr = "Désarmer",
	},

	--
	radar_already = {
		en = "You already have a radar.",
		ru = "У вас уже есть радар.",
		fr = "Vous possédez déjà un radar.",
	},
	c4_defuser = {
		en = "Defuse Kit",
		ru = "Набор для обезвреживания",
		fr = "Kit de désamorçage",
	},

	unpacker_packed = {
		en = "Item packed back into box",
		ru = "Предмет возвращён в коробку",
		fr = "Les objets emballés ont été remis dans la boîte",
	},
	unpacker_toofar = {
		en = "You're too far from the box",
		ru = "Слишком далеко от коробки",
		fr = "Vous êtes trop loin de la boîte",
	},

	radio_instructions1 = {
		en = "Talk into radio",
		ru = "Говорить в рацию",
		fr = "Parler dans la radio",
	},
	radio_instructions2 = {
		en = "Selecting radio SWEP won't do anything",
		ru = "Само по себе доставание рации ничего не делает",
		fr = "Sélectionnez la radio et ne faites rien",
	},
	radio_instructions3 = {
		en = "as its sole purpose is giving you ability to drop it",
		ru = "и нужно только для возможности выбросить рацию",
		fr = "sa seule utilitée est de la mettre par terre",
	},

	-- Food
	pumpkin = {
		en = "Pumpkin",
		ru = "Тыква",
		fr = "Citrouille",
	},
	burger = {
		en = "Cheeseburger",
		ru = "Чизбургер",
		fr = "Cheeseburger",
	},
	hotdog = {
		en = "Hot-Dog",
		ru = "Хот-дог",
		fr = "Hot-Dog",
	},
	watermelon = {
		en = "Watermelon",
		ru = "Арбуз",
		fr = "Pastèque",
	},
	soda = {
		en = "Soda",
		ru = "Содовая",
		fr = "Soda",
	},
	milk = {
		en = "Milk",
		ru = "Молоко",
		fr = "Lait",
	},
	orange = {
		en = "Orange",
		ru = "Апельсин",
		fr = "Orange",
	},
	water_bottle = {
		en = "Water Bottle",
		ru = "Бутылка воды",
		fr = "Bouteille d'eau",
	},

	elevator_title = {
		en = "TURBOLIFT",
		ru = "ЛИФТ",
		fr = "ASCENSEUR TURBO",
	},
	elevator_hall = {
		en = "Hall",
		ru = "Зал",
		fr = "Entrée",
	},
	elevator_office = {
		en = "Offices",
		ru = "Офисы",
		fr = "Bureaux",
	},

	deployable_onlylast = {
		en = "Only person who last carried this box can unpack item",
		ru = "Распаковать ящик может только последний державший",
		fr = "Seulement la dernière personne à avoir transporté cette boîte peut l'ouvrir",
	},
	deployable_wait = {
		en = "Please wait %d seconds",
		ru = "Подождите %d секунд",
		fr = " %d seconde(s)",
	},

	enemy = {
		en = "Enemy",
		ru = "Враг",
		fr = "Enemmi",
	},
	neutral = {
		en = "Neutral",
		ru = "Нейтрал",
		fr = "Neutre",
	},
	friend = {
		en = "Friend",
		ru = "Друг",
		fr = "Ami",
	},
	turret_default = {
		en = "Defaults:",
		ru = "По умолчанию:",
		fr = "Par défaut :",
	},
	steam_friends = {
		en = "Steam friends",
		ru = "Друзья Steam",
		fr = "Amis Steam",
	},
	gang_or_police = {
		en = "gang / police",
		ru = "банда / полиция",
		fr = "gang/police",
	},
	cant_pack_turret = {
		en = "Can't pack broken turret",
		ru = "Нельзя упаковать сломанную турель",
		fr = "Vous ne pouvez pas emballer une tourelle cassée",
	},
	turret_already_repair = {
		en = "Turret is already repairing",
		ru = "Турель уже чинится",
		fr = "La tourelle est déjà en train de se faire réparer",
	},
	turret_repairing = {
		en = "Repairing turret...",
		ru = "Ремонт начался",
		fr = "Réparation de la tourelle...",
	},
	turret_attacked = {
		en = "Turret is under attack!",
		ru = "Турель атакована!",
		fr = "La tourelle se fait attaquer !",
	},
	turret_lockpicker = {
		en = "Lockpicker!",
		ru = "Взломщик!",
		fr = "Crochetteur !",
	},
	turret_owner = {
		en = "Owner: %s",
		ru = "Владелец: %s",
		fr = "Propriétaire : %s",
	},
	turret_state = {
		en = "Health: %d%% (%d)",
		ru = "Состояние: %d%% (%d)",
		fr = "Santé : %d%% (%d)",
	},

	heatmap = {
		en = "Heatmap",
		ru = "Теплокарта",
		fr = "Carte de chaleur",
	},
	heatmap_desc = {
		en = "Displays heat, produced by money printers, microwaves and other electrical devices on map",
		ru = "Отображает выделяемое принтерами, микроволновками и прочими электроприборами тепло на карте",
		fr = "Afficher la chaleur produite par les imprimantes à argent et d'autres objets sur la carte",
	},
	heatmap_already = {
		en = "You already have a heatmap",
		ru = "У вас уже есть теплокарта",
		fr = "Vous possédez déjà une carte de chaleur",
	},

	charger_battery = {
		en = "Battery with 100 charge",
		ru = "Батарея на 100 заряда",
		fr = "Batterie d'armure chargée à 100%%",
	},
	weapon_vape = {
		en = "Vaporizer",
		ru = "Вапорайзер",
		fr = "Vaporisateur",
	},
	door_single = {
		en = "Door",
		ru = "Дверь",
		fr = "Porte",
	},

	pot = {
		en = "Flower pot",
		ru = "Садовый горшок",
		fr = "Pot de fleur",
	},
	cant_pack_planter = {
		en = "Can't pack a planter while a crop is growing in it",
		ru = "Нельзя упаковать грядку с растениями",
		fr = "Impossible d'emballer une jardinière contenant des plantes",
	},

	harvest_crop = {
		en = "Harvest crop",
		ru = "Собрать урожай",
		fr = "Récolter",
	},

	rp_planter_3x1 = {
		en = "Planter (3×1)",
		ru = "Грядка (3×1)",
		fr = "Jardinière (3×1)",
	},
	rp_planter_3x3 = {
		en = "Planter (3×3)",
		ru = "Грядка (3×3)",
		fr = "Jardinière (3×3)",
	},
	seedbag_weed = {
		en = "Weed seeds",
		ru = "Семена марихуаны",
		fr = "Graines de cannabis",
	},
	seedbag_orange = {
		en = "Orange seeds",
		ru = "Семена апельсина",
		fr = "Graines d'oranger",
	},
	fertilizer = {
		en = "Fertilizer",
		ru = "Удобрение",
		fr = "Engrais",
	},
	drug_weed = {
		en = "Weed",
		ru = "Марихуана",
		fr = "Cannabis",
	},

	-- Entity
	elevator_button_up = {
		en = "Call elevator up",
		ru = "Вызвать лифт вверх",
		fr = "Appeler l'ascenseur",
	},
	elevator_button_down = {
		en = "Call elevator down",
		ru = "Вызвать лифт вниз",
		fr = "Appeler l'ascenseur",
	},
	elevator_button_level = {
		en = "Floor %d",
		ru = "Этаж %d",
		fr = "Étage %d",
	},
	elevator_display_level = {
		en = "Floor:",
		ru = "Этаж:",
		fr = "Étage :",
	},
	-- TOOL:
	["undone_elevator"] = {
		en = "Undone elevator",
		ru = "Отмена: лифт",
		fr = "Ascenseur retiré",
	},
	["tool.nx_elevator.name"] = {
		en = "Elevator",
		ru = "Лифт",
		fr = "Ascenseur",
	},
	["tool.nx_elevator.desc"] = {
		en = "Easy multilevel elevator tool",
		ru = "Инструмент для создания многоэтажных лифтов",
		fr = "Utiliser l'outil de création d'ascenseur",
	},
	["tool.nx_elevator.material"] = {
		en = "Chamber material:",
		ru = "Материал шахты:",
		fr = "Matériau :",
	},
	["tool.nx_elevator.model"] = {
		en = "Model:",
		ru = "Модель лифта:",
		fr = "Modèle :",
	},
	["tool.nx_elevator.dupehint"] = {
		en = "In order to use Duplicator tool with elevator you must create elevator on prop",
		ru = "Чтобы использовать Дубликатор на лифте, вы должны разместить лифт на пропе",
		fr = "Pour utiliser l'outil duplicateur avec l'ascenseur vous devez créer un ascenseur",
	},
	["tool.nx_elevator.1_left"] = {
		en = "Click anywhere to create new elevator or click on existing one to edit",
		ru = "Нажмите где угодно для создания лифта или нажмите на существующий для редактирования",
		fr = "Cliquez n'importe où pour créer un ascenseur ou cliquez sur un ascenseur existant pour le modifier",
	},
	["tool.nx_elevator.2_left"] = {
		en = "Add floor",
		ru = "Добавить этаж",
		fr = "Ajouter un étage",
	},
	["tool.nx_elevator.2_right"] = {
		en = "Remove floor",
		ru = "Убрать этаж",
		fr = "Retirer l'étage",
	},
	["tool.nx_elevator.2_reload"] = {
		en = "Apply",
		ru = "Применить изменения",
		fr = "Appliquer",
	},
	["sboxlimit_elevator_floors"] = {
		en = "Maximum floors limit reached",
		ru = "Достигнут лимит этажей",
		fr = "La limite maximum d'étages a été atteinte",
	},
	["sboxlimit_elevator_near_level"] = {
		en = "You need to be on desired floor level and stay close to the chamber",
		ru = "Вам нужно быть на желаемом этаже и быть близко к камере",
		fr = "Vous devez être sur l'étage désiré et rester prêt de la chambre d'ascenseur",
	},
	["sboxlimit_elevator_blocked"] = {
		en = "Something is blocking elevator chamber",
		ru = "Что-то блокирует камеру лифта",
		fr = "Quelque chose bloque la chambre d'ascenseur",
	},
	["sboxlimit_elevator_cant_see"] = {
		en = "New elevator floor must be in line of your sight",
		ru = "Новая камера лифта должна быть в зоне видимости",
		fr = "Le sol de votre nouvel ascenseur doit être au milieu de votre viseur",
	},

	tool_link_name = {
		en = "Link",
		ru = "Соединение",
		fr = "Liaison",
	},
	tool_link_desc = {
		en = "Links objects into a contraption to be saved into Duplicator",
		ru = "Соединяет объекты в постройку для сохранения в Duplicator",
		fr = "Lie des objets dans un ensemble afin de le sauvegarder dans le Duplicateur.",
	},
	tool_link_left = {
		en = "select one object or contraption",
		ru = "выбрать один объект или постройку",
		fr = "sélectionner un objet ou un ensemble de props",
	},
	tool_link_left_shift = {
		en = "+ Shift   select all nearby objects",
		ru = "+ Shift   выбрать все объекты рядом",
		fr = "+ Shift   sélectionner tous les objets à proximité",
	},
	tool_link_right = {
		en = "link / unlink",
		ru = "соединить / разъединить",
		fr = "lier / dissocier",
	},
	tool_link_reload = {
		en = "reset selection",
		ru = "сбросить выбор",
		fr = "annuler la sélection",
	},
	tool_link_dist = {
		en = "Search distance",
		ru = "Дальность поиска",
		fr = "Distance de recherche",
	},
	tool_link_screen_separate = {
		en = "Separate:",
		ru = "Отдельных:",
		fr = "Objets seuls :",
	},
	tool_link_screen_contraptions = {
		en = "Contraptions:",
		ru = "Построек:",
		fr = "Ensembles :",
	},

	build_unable_area = {
		en = "Unable to build here",
		ru = "Здесь нельзя строить",
		fr = "Impossible de construire ici",
	},

	wire_ranger_restricted = {
		en = "Use of wire ranger is restricted due to unjustified server & client performance strain. Use wire trigger instead. It can be used for the same purpose as ranger.",
		ru = "Использование wire ranger ограничено из-за неоправданной нагрузки на сервер и клиенты. Используйте wire trigger. Его можно использовать для тех же целей, что и ranger.",
		fr = "L'utilisation du Wire Ranger est désactivée dû à des performances ralenties injustifiées côté serveur et client. Utilisez le Wire Trigger à la place. Il peut être utilisé de la même façon que le Ranger.",
	},
	wire_e2say_alert = {
		en = "You have placed a Wire Expression 2 chip that just wrote a chat message on your behalf.\nIf you want to prevent the chip from sending messages, then click on this button.",
		ru = "Вы разместили чип Wire Expression 2 который только что написал сообщение от вашего лица в чат.\nЕсли вы хотите заблокировать отправление сообщений, то нажмите на эту кнопку.",
		fr = "Vous avez placé une puce Wire Expression 2 qui vient d'écrire un message en votre nom dans le chat.\nSi vous souhaitez empêcher la puce d'envoyer des messages, cliquez sur ce bouton.",
	},

	prop_hp = {
		en = "Strength",
		ru = "Прочность",
		fr = "Durabilité",
	},
	prop_stability = {
		en = "Stability",
		ru = "Стабильность",
		fr = "Stabilité",
	},
	inventory_equipment_package = {
		en = "Packaged Equipment",
		ru = "Упакованное оборудование",
		fr = "Équipement emballé",
	},
	inventory_printer_package = {
		en = "Packaged Money Printer",
		ru = "Упакованный денежный принтер",
		fr = "Imprimante à argent emballée",
	},
}

