-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/language/strings/character_jobs.lua
return {

	-- Players
	health = {
		en = "Health: %s",
		ru = "Здоровье: %s",
		fr = "Santé : %s",
	},
	job = {
		en = "Job: %s",
		ru = "Работа: %s",
		fr = "Métier : %s",
	},
	job_s = {
		en = "Job",
		ru = "Работа",
		fr = "Métier",
	},
	salary = {
		en = "Salary: %s%s",
		ru = "Зарплата: %s%s",
		fr = "Salaire : %s%s",
	},
	wallet = {
		en = "Wallet: %s%s",
		ru = "Кошелёк: %s%s",
		fr = "Portefeuille : %s%s",
	},
	weapon = {
		en = "Weapon: %s",
		ru = "Оружие: %s",
		fr = "Arme : %s",
	},
	kills = {
		en = "Kills: %s",
		ru = "Убийств: %s",
		fr = "Tués : %s",
	},
	deaths = {
		en = "Deaths: %s",
		ru = "Смертей: %s",
		fr = "Morts : %s",
	},
	rpname_changed = {
		en = "%s changed their RPName to: %s",
		ru = "%s сменил ролевое имя на %s",
		fr = "%s a changé son nom RP, il se nomme désormais : %s",
	},
	disconnected_player = {
		en = "Disconnected player",
		ru = "Отсоединившийся игрок",
		fr = "Joueur déconnecté",
	},
	hunger = {
		en = "Hunger: ",
		ru = "Голод: ",
		fr = "Faim : ",
	},
	starving = {
		en = "STARVING",
		ru = "ГОЛОДАНИЕ",
		fr = "AFFAMÉ",
	},
	armor = {
		en = "Armor: ",
		ru = "Броня: ",
		fr = "Armure : ",
	},

	-- Teams
	need_to_be_before = {
		en = "You need to be %s first in order to be able to become %s",
		ru = "Вы должны быть %s чтобы стать %s",
		fr = "Vous devez d'abord être %s avant de demander d'être %s",
	},
	need_to_make_vote = {
		en = "You need to make a vote to become a %s!",
		ru = "Вы должны провести голосование чтобы стать %s!",
		fr = "Vous devez créer un vote pour devenir %s !",
	},
	team_limit_reached = {
		en = "Can not become %s as the limit is reached",
		ru = "Нельзя стать %s, лимит исчерпан",
		fr = "Vous ne pouvez pas exercer le métier %s la limite est atteinte",
	},
	wants_to_be = {
		en = "%s\nwants to be\n%s",
		ru = "%s желает стать %s",
		fr = "%s\nveut être\n%s",
	},
	has_not_been_made_team = {
		en = "%s has not been made %s!",
		ru = "%s не стал %s!",
		fr = "%s n'est pas devenu %s !",
	},
	job_private_selected = {
		en = "Your new occupation: %s",
		ru = "Твоё новое занятие: %s",
		fr = "Votre nouvelle activité : %s",
	},
	job_has_become = {
		en = "%s has been made a %s!",
		ru = "%s стал %s!",
		fr = "%s est devenu %s !",
	},
	incorrect_job = {
		en = "You do not have the right job to %s",
		ru = "Неправильная работа для %s",
		fr = "Vous n'avez pas le métier correspondant pour faire cela %s",
	},
	created_spawnpos = {
		en = "%s's spawn position created.",
		ru = "%s's spawn position created.",
		fr = "La position d'appartion de %s a été créée.",
	},
	updated_spawnpos = {
		en = "%s's spawn position updated.",
		ru = "%s's spawn position updated.",
		fr = "La position d'apparition de %s a été mise à jour.",
	},
	job_switch = {
		en = "Jobs switched successfully!",
		ru = "Профессии были успешно обменены!",
		fr = "Le changement de métier a été effectué avec succès !",
	},
	job_switch_question = {
		en = "Switch jobs with %s?",
		ru = "Поменяться профессиями с %s?",
		fr = "Changer de métier pour devenir %s ?",
	},
	job_switch_requested = {
		en = "Job switch requested.",
		ru = "Запрос об обмене профессиями отправлен.",
		fr = "Demande de changement de métier demandé.",
	},

	cooks_only = {
		en = "Cooks only.",
		ru = "Только поварам.",
		fr = "Cuisiniers seulement.",
	},
	job_doesnt_exist = {
		en = "Job does not exist!",
		ru = "Профессия не существует!",
		fr = "Ce métier n'existe pas !",
	},
	unable_demoted = {
		en = "Demoted",
		ru = "Уволены",
		fr = "Vous êtes rétrogradé de métier",
	},
	nlr = {
		en = "New Life Rule: Do Not Revenge Arrest/Kill.",
		ru = "Правило новой жизни (NLR): Не убивайте/арестовывайте в отместку.",
		fr = "New Life Rule : ne pas vous venger, tuer/arrêter.",
	},
	must_be_x = {
		en = "You must be a %s in order to be able to %s.",
		ru = "Вы должны быть %s чтобы сделать %s.",
		fr = "Vous devez être %s afin de pouvoir %s.",
	},
	agenda_updated = {
		en = "The agenda has been updated",
		ru = "Повестка дня обновлена",
		fr = "L'agenda a été mis à jour",
	},
	job_set = {
		en = "%s has set his/her job to '%s'",
		ru = "%s сменил свою работу на '%s'",
		fr = "%s a changé son métier pour devenir '%s'",
	},
	demoted = {
		en = "%s has been demoted",
		ru = "%s был уволен",
		fr = "%s a été rétrogradé",
	},
	demoted_not = {
		en = "%s has not been demoted",
		ru = "%s не был уволен",
		fr = "%s n'a pas été rétrogradé",
	},
	demoted_not_quorum = {
		en = "%s has not been demoted (no quorum)",
		ru = "%s не был уволен (не набрался кворум)",
		fr = "%s n'a pas été rétrogradé (pas de quorum)",
	},
	demote_vote_started = {
		en = "%s has started a vote for the demotion of %s",
		ru = "%s запустил голосование об увольнении %s",
		fr = "%s a créé un vote pour la rétrogradation de %s",
	},
	demote_vote_text = {
		en = "Demotion nominee:\n%s",
		ru = "Причина увольнения:\n%s",
		fr = "Rétrogradation :\n%s",
	},
	cant_demote_self = {
		en = "You cannot demote yourself.",
		ru = "Вы не можете уволить себя же.",
		fr = "Vous ne pouvez pas vous rétrograder vous même.",
	},
	i_want_to_demote_you = {
		en = "I want to demote you. Reason: %s",
		ru = "Я желаю уволить тебя с работы. Причина: %s",
		fr = "Je veux vous rétrograder. Raison : %s",
	},
	x_wants_to_demote_you_for_x = {
		en = "wants to demote you for",
		ru = "желает уволить вас по причине",
		fr = "veut vous rétrograder pour",
	},
	tried_to_avoid_demotion = {
		en = "You tried to escape demotion. You failed and have been demoted.",
		ru = "Вы попытались избежать увольнения. Хорошая попытка, но вы всё равно были уволены.",
		fr = "Vous avez essayé d'éviter la rétrogradation. Vous avez échoué et vous avez été rétrogradé.",
	},
	jail_punishment = {
		en = "Punishment for disconnecting! Jailed for: %d seconds.",
		ru = "Наказание за отсоединение! Арестован на: %d секунд.",
		fr = "Punition pour avoir déconnecté ! Vous êtes emprisonné pour %d secondes.",
	},
	frozen = {
		en = "Frozen.",
		ru = "Заморожено.",
		fr = "Gelé.",
	},
	yes_demote = {
		en = "Yes, demote them",
		ru = "Да, уволить",
		fr = "Oui, je veux qu'il soit rétrogradé",
	},
	no_demote = {
		en = "No, don't demote",
		ru = "Нет, не увольнять",
		fr = "Non, je ne veux pas qu'il soit rétrogradé ",
	},
	demote_rule = {
		en = [[Vote wisely, don't randomly press "yes" or "no" in votes. If you're unsure - press "not voting".]],
		ru = [[Голосуйте с умом, не нажимайте на "да" или "нет" в голосованиях просто так.]],
		fr = [[Votez judicieusement, n'appuyez pas aléatoirement sur "oui" ou "non" lors des votes. Si vous êtes incertain - appuyez sur "ne pas voter".]],
	},

	-- Vote Restrictions
	hobos_no_rights = {
		en = "Hobos have no voting rights!",
		ru = "Бездомные не имеют права голоса!",
		fr = "Les sans abri n'ont pas le droit de vote",
	},
	gangsters_cant_vote_for_government = {
		en = "Gangsters cannot vote for government things!",
		ru = "Бандиты не могут голосовать по правительственным делам!",
		fr = "Les gangsters ne peuvent voter pour des affaires gouvernementales.",
	},
	government_cant_vote_for_gangsters = {
		en = "Government officials cannot vote for gangster things!",
		ru = "Представители правительства не могут голосовать по делам криминалов!",
		fr = "Les fonctionnaires du gouvernement ne peuvent pas voter pour des affaires illégales.",
	},
	jobs = {
		en = "Jobs",
		ru = "Профессии",
		fr = "Métiers",
	},

	-- F4menu
	no_extra_weapons = {
		en = "This job has no extra weapons.",
		ru = "Эта профессия не даёт дополнительного оружия.",
		fr = "Ce métier n'a pas d'armes additionnelles.",
	},
	become_job = {
		en = "Become job",
		ru = "Занять профессию",
		fr = "Choisir ce métier",
	},
	create_vote_for_job = {
		en = "Create vote",
		ru = "Создать голосование",
		fr = "Créer un vote",
	},
	participate_in_elections = {
		en = "Participate in election",
		ru = "Участвовать в выборах",
		fr = "Participer à l'élection",
	},
	change_name = {
		en = "Change your roleplay name",
		ru = "Сменить ролевое имя",
		fr = "Changer de nom rôleplay",
	},
	go_to_sleep = {
		en = "Go to sleep/wake up",
		ru = "Уснуть или проснуться",
		fr = "Dormir/se reveiller",
	},
	buy_health = {
		en = "Buy health(%s)",
		ru = "Купить излечение за %s",
		fr = "Achat de santé (%s)",
	},
	demote_player_menu = {
		en = "Demote a player",
		ru = "Уволить игрока с работы",
		fr = "Rétrograder un joueur",
	},

	set_custom_job = {
		en = "Set a custom job",
		ru = "Установить название профессии",
		fr = "Changer le nom de votre métier",
	},

	set_agenda = {
		en = "Set the agenda",
		ru = "Установить агенду",
		fr = "Mettre à jour l'agenda",
	},

	-- Second tab
	job_name = {
		en = "Name: ",
		ru = "Название: ",
		fr = "Nom : ",
	},
	job_description = {
		en = "Description: ",
		ru = "Описание: ",
		fr = "Description : ",
	},
	job_weapons = {
		en = "Weapons: ",
		ru = "Оружие: ",
		fr = "Armes : ",
	},

	-- Jobs
	citizens = {
		en = "Citizens",
		ru = "Граждане",
		fr = "Citoyens",
	},
	law_enforcement_jobs = {
		en = "Law Enforcement",
		ru = "Правопорядок",
		fr = "Forces de l'ordre",
	},
	score_gangster_one = {en = "%d bandit", ru = "%d бандит", fr = "%d bandit"},
	score_gangster_few = {en = "%d bandits", ru = "%d бандита", fr = "%d bandits"},
	score_gangster_many = {en = "%d bandits", ru = "%d бандитов", fr = "%d bandits"},
	score_merc_one = {en = "%d mercenary", ru = "%d наёмник", fr = "%d mercenaire"},
	score_merc_few = {en = "%d mercenaries", ru = "%d наёмника", fr = "%d mercenaires"},
	score_merc_many = {en = "%d mercenaries", ru = "%d наёмников", fr = "%d mercenaires"},
	job_premium_slots = {
		en = "Premium: slot limit waived",
		ru = "Premium: без лимита мест",
		fr = "Premium : sans limite de places",
	},
	job_free_slots = {
		en = "Slots available: %s",
		ru = "Свободно мест: %s",
		fr = "Places libres : %s",
	},
	job_gang_founder = {
		en = "Create a gang to lead it",
		ru = "Становится главой при создании банды",
		fr = "Fondez un gang pour le diriger",
	},
	criminal = {
		en = "Criminal Elements",
		ru = "Криминал",
		fr = "Criminels",
	},
	criminal_business = {
		en = "Criminal Business",
		ru = "Криминальный бизнес",
		fr = "Affaires criminelles",
	},
	city_service = {
		en = "City Services",
		ru = "Городские службы",
		fr = "Services de la ville",
	},
	business = {
		en = "Business",
		ru = "Бизнес",
		fr = "Affaires",
	},

	citizen = {
		en = "Citizen",
		ru = "Гражданин",
		fr = "Citoyen",
	},
	citizen_desc = {
		en = [[Citizen is the most basic social level which you can occupy.
		You don't have specific role in city life.
		You can think of your own job and do your own business.]],

		ru = [[Гражданин — основа городского общества.
		У вас нет предопределенной роли в жизни города.
		Вы можете придумать себе свою собственную профессию и заниматься своими делами.]],

		fr = [[Le citoyen a un statut social normal.
		Vous n'avez pas de rôle spécifique dans la vie.
		Vous pouvez faire le métier que vous souhaitez et faire votre propre entreprise.]],
	},

	hobo = {
		en = "Homeless",
		ru = "Бездомный",
		fr = "Sans abri",
	},
	hobo_desc = {
		en = [[Homeless is the lowest member of society. Everyone laughs at you.
		You don't have a home, you're obliged to ask for food and money.
		Build your house out of cardboards and trash, to save yourself from cold.]],

		ru = [[Бездомные находятся в самом низу общественного строя. Над ними все смеются.
		У них нет домов.
		Они вынуждены просить еду и деньги.

		Постройте дом из дощечек и мусора, чтобы укрыться от холода.
		Вы можете поставить ведро и написать на нём просьбу дать пожертвование.
		Проявите фантазию, устройте цирковое представление, спойте, станцуйте, постойте на одной ноге.
		Развлекая людей, вы получаете больше денег.]],

		fr = [[Le sans abri est la personne la moins importante de la société. Tout le monde se moque de vous.
		Vous n'avez pas de maison, vous demandez même de l'argent et de la nourriture aux passants.
		Construisez votre maison avec des briques et des cartons, pour vous sauver du froid.]],
	},

	fishman = {
		en = "Fishman",
		ru = "Рыбак",
		fr = "Pêcheur",
	},
	fishman_desc = {
		en = [[Use your skills to catch loot for sale.
		Buy baits and upgrade your rod to get more loot.

		Press B, while holding Fishing Rod, to open Fishing Mod menu.]],

		ru = [[Используйте свои умения для добычи улова на продажу.
		Покупайте снасти и улучшайте свою удочку чтобы получать больше и больше улова.

		Нажмите B, держа удочку, чтобы открыть меню.]],

		fr = [[Utilisez vos compétences pour pêcher des objets et ensuite les revendre.
		Achetez des appâts et améliorez votre canne pour obtenir plus de butin.

		Appuyez sur la touche B pour ouvrir le menu du pêcheur.]],
	},

	miner = {
		en = "Miner",
		ru = "Шахтёр",
		fr = "Mineur"
	},
	miner_desc = {
		en = [[A hard worker who extracts valuable resources from mines for sale or processing.
		Armed with a pickaxe, the miner explores the depths in search of ore, coal and precious minerals, avoiding cave-ins and other dangers.
		This work is the backbone of the city's economy, and earnings depend on persistence and the ability to find rare materials.]],
		ru = [[Работяга, добывающий ценные ресурсы из шахт для продажи или переработки.
		Вооружившись киркой, он исследует глубины шахт в поисках руды, угля и драгоценных минералов, избегая обвалов и других опасностей.
		Его труд – основа экономики города, а заработок зависит от упорства и умения находить редкие материалы.]],
		fr = [[Un travailleur qui extrait des ressources précieuses des mines pour les vendre ou les transformer.
		Armé d'une pioche, le mineur explore les profondeurs à la recherche de minerais, de charbon et de minéraux précieux, tout en évitant les éboulements et autres dangers.
		Son travail est à la base de l'économie de la ville, et ses revenus dépendent de sa persévérance et de sa capacité à trouver des matériaux rares.]],
	},

	courier = {
		en = "Courier",
		ru = "Курьер",
		fr = "Courier",
	},
	courier_desc = {
		en = [[The courier is an essential intermediary who delivers important parcels, documents and cargo between players or organizations.
		Their task is to complete deliveries quickly, safely and accurately, navigating the city's chaos while avoiding dangers such as robberies or interception by competitors.
		A successful courier is always quick to respond, knows the city well and handles vehicles skillfully.]],
		ru = [[Курьер — это незаменимый посредник, обеспечивающий доставку важных посылок, документов и грузов между игроками или организациями.
		Его задача — быстро, безопасно и точно выполнять заказы, лавируя в городском хаосе и избегая возможных опасностей, таких как ограбления или перехват конкурентов.
		Успешный курьер всегда оперативен, хорошо знает город и обладает умением обращаться с транспортом.]],
		fr = [[Le coursier est un intermédiaire indispensable qui assure la livraison de colis importants, de documents et de marchandises entre les joueurs ou les organisations.
		Sa mission est d'effectuer les livraisons rapidement, avec précision et en toute sécurité, en se frayant un chemin dans le chaos de la ville tout en évitant les dangers comme les braquages ou les interceptions par des concurrents.
		Un bon coursier est toujours réactif, connaît bien la ville et maîtrise la conduite de véhicules.]],
	},


	cp = {
		en = "Police Officer",
		ru = "Офицер Полиции",
		fr = "Agent de police",
	},
	cp_desc = {
		en = [[Police Officer protects every citizen in the city.
		You have the power to arrest criminals and protect innocents.
		Crush offenders with your StunStick to make them behave.
		Battering Ram can break any door, with appropriate warrant.
		Battering Ram also unfreezes any props.
		Press F to use your abilities.

		Respect the law and be a good example for other citizens.]],

		ru = [[Полицейский является защитником каждого, кто живет в городе.
		Вы можете арестовывать людей, нарушающих законы, участвовать в штурмах, либо патрулировать улицы.
		Хотим напомнить, что вы обязательно должны выполнять поручения Начальника Полиции и Главы города.
		Используйте дубинку, чтобы привести в чувство нарушителей порядка.
		Дверной таран способен выломать любую дверь и выгнать всех из транспорта, если у вас есть соответствующее разрешение.
		Таран также может ломать любые постройки.
		В F-меню вы сможете найти дополнительные функции Полиции.

		Соблюдайте законы, подавайте другим гражданам хороший пример.]],

		fr = [[L'agent de police protège et défend n'importe quel citoyen de la ville.
		Vous avez le pouvoir d'arrêter les malfrats et de protéger les innocents.
		Utilisez votre matraque pour montrer votre autorité.
		Le bélier peut démolir n'importe quelle porte, avec le mandat correspondant.
		Le bélier peut aussi démolir les props.
		Maintenez la touche F pour effectuer certaines tâches.

		Respectez la loi et soyez un bon exemple pour les autres citoyens.]],
	},

	cp_msg_pos = {
		en = "Visit Police Department to become a Police Officer.",
		ru = "Вам нужно быть в Полицейском Участке (ПУ), чтобы стать полицейским!",
		fr = "Allez au poste de police pour devenir agent de police.",
	},
	cp_msg_wanted = {
		en = "Can't become a Police Officer while being wanted.",
		ru = "Нельзя стать полицейским будучи в розыске!",
		fr = "Vous ne pouvez pas devenir agent de la police lorsque vous êtes recherché.",
	},

	chief = {
		en = "Chief of Police",
		ru = "Начальник Полиции",
		fr = "Chef de la police",
	},
	chief_desc = {
		en = [[Chief is the head of Police.
		Coordinate your teammates to enforce law in the city.
		Crush offenders with your StunStick to make them behave.
		Battering Ram can break any door, with appropriate warrant.
		Battering Ram also unfreezes any props.
		Press F to use your abilities.

		Respect the law and be a good example for other citizens.]],

		ru = [[Начальник Полиции является главным среди полицейских.
		Координируйте действия сотрудников Полиции, наводите порядок в городе.

		В F-меню вы сможете найти дополнительные функции Начальника Полиции.

		Соблюдайте законы, подавайте другим Полицейским и гражданам хороший пример.]],

		fr = [[Le Chef de la police dirige ses hommes.
		Coordonnez vos hommes pour faire respecter les lois de la ville.
		Utilisez votre matraque pour montrer votre autorité et votre importance dans la police.
		Le bélier peut démolir n'importe quelle porte, avec le mandat correspondant.
		Le bélier peut aussi démolir les props.
		Maintenez la touche F pour diriger la police.

		Respectez la loi et soyez un bon exemple pour les autres citoyens.]],
	},


	mayor = {
		en = "City Mayor",
		ru = "Глава города",
		fr = "Maire",
	},
	mayor_desc = {
		en = [[City Mayor makes laws to improve life of citizens living in this city.
		While you're a mayor, you can create and accept search warrants.
		Press F to use your mayor abilities.

		Write laws in such manner that they don't violate the rules.

		Term of office: 45 minutes]],

		ru = [[Глава города создает законы, чтобы улучшить жизнь людей в городе.
		Будучи Главой города, вы можете создавать и принимать ордера на обыск игроков.
		В F-меню вы сможете найти дополнительные функции Главы города.

		Пишите законы так, чтобы они не нарушали правила.

		Срок полномочий: 45 минут]],

		-- Lorsqu'un couvre feu est actif, tous les citoyens doivent rester dans leurs maisons ou dans un lieu sécurisé, et les policiers sont tenus de patrouiller dans les rues de la ville pour pouvoir faire respecter le couvre feu.
		fr = [[Le maire de la ville rédige des lois pour améliorer la vie des citoyens et garantir leur sécurité.
		Lorsque vous êtes maire, vous pouvez créer et accepter des mandats de perquisition.
		Maintenez la touche F pour pouvoir exercer votre pouvoir.

		Rédiger des lois pour qu'ils n'enfreignent pas les règles.

		Durée du mandat : 45 minutes]],
	},



	gangster = {
		en = "Mobster",
		ru = "Бандит",
		fr = "Gangster",
	},
	gangster_desc = {
		en = [[Default class in criminal hierarchy.
		Mobster usually works on Mob Boss, who rules their business.
		Steal, rob, kill for money and follow Boss agenda, or otherwise you'll get punished, probably.]],

		ru = [[Бандиты — основа криминалитета города.
		Бандит обычно работает на главу банды, который заправляет всеми делами.
		Воруйте, убивайте на заказ и следуйте агенде от босса, или вы, возможно, будете наказаны.]],

		fr = [[Grade le plus bas de la hiérarchie criminelle.
		Le gangster travaille généralement avec le chef de gang, qui dirige les gangsters.
		Vous pouvez faire des vols, des hold-up, tuer des citoyens pour de l'argent, mais n'oubliez pas de respecter votre chef de gang, ou autrement il vous punira, probablement.]],
	},

	mobboss = {
		en = "Mob Boss",
		ru = "Глава банды",
		fr = "Chef de gang",
	},
	mobboss_desc = {
		en = [[Mob Boss is the main criminal in the city.
		He leads his mobsters and forms effective criminal groups.
		He's able to ransack appartments and unarrest people.]],

		ru = [[Глава банды является одним из главных преступников в городе.
		Он даёт задания своим подчинённым бандитам и формирует эффективные преступные группировки.
		Он обладает способностью взламывать квартиры и выпускать из тюрем людей.]],

		fr = [[Le chef de gang est le principal criminel dans la ville.
		Il dirige ses gangsters et fait des groupes de criminels efficaces.
		Il est capable de saccager des appartements et de libérer des gens.]],
	},
	mobboss_msg = {
		en = "Become a mobster and create your gang through F-Menu to get this job.",
		ru = "Станьте бандитом и создайте свою банду (F-меню) чтобы получить эту профессию.",
		fr = "Devenez un chef de gang et créez votre gang via le menu C.",
	},

	merc = {
		en = "Mercenary",
		ru = "Наёмник",
		fr = "Mercenaire",
	},
	merc_desc = {
		en = [[Mercenary does various job for determined price.
		Your job can be anything: assassination, robbery, scouting and etc.
		Everyone can use your services, including Police, regular citizens and gangsters.]],

		ru = [[Наемник выполняет различные заказы за определенную плату.
		Заказы могут быть какими угодно: убийство, кража, разведка и любые другие.
		Покупать услуги наемника могут как бандиты, так и полиция и другие граждане.]],

		fr = [[Le mercenaire effectue différentes tâches.
		Il peut faire plein de choses tel que : des assassinats, des hold-up, de la reconnaissance etc.
		Tout le monde peut profiter de vos services, incluant la police, les citoyens et les gangsters.]],
	},

	medic = {
		en = "Medic",
		ru = "Медик",
		fr = "Médecin",
	},
	medic_desc = {
		en = [[Medic is able to use his medical skills to heal people.
		Use the medkit to heal patients' health and repair broken bones.]],

		ru = [[Доктор способен исцелить игроков с помощью своих медицинских знаний.
		Используйте медкит, чтобы лечить пациентов и восстанавливать сломанные кости.]],

		fr = [[Le médecin peut soigner les habitants de la ville.
		Utilisez le kit de soin pour guérir la santé des patients et réparer les fractures.]],
	},

	gundealer = {
		en = "Gun Dealer",
		ru = "Продавец оружия",
		fr = "Vendeur d'armes",
	},
	gundealer_desc = {
		en = [[Gun Dealer is the only person who can legally sell weapons.
		Make sure than you're not selling illegal weaponry in public, so you don't get arrested!]],

		ru = [[Продавец оружия является единственным человеком, который может легально продавать оружие другим людям.
		Удостовертесь в том, что вы не продаёте нелегальные виды вооружения в открытую, иначе вас могут арестовать!]],

		fr = [[Le vendeur d'armes est la seule personne qui peut vendre des armes légalement.
		Ne vendez pas d'armes illégales sous les yeux des policiers, ou ils pourront vous arrêter !]],
	},

	trader = {
		en = "Trader",
		ru = "Торговец",
		fr = "Commerçant",
	},
	trader_desc = {
		en = [[Trader sells variety of useful things like Lockpicks, Chargers and etc.
		Outbid items and weapons. Open your shop and start selling your loot.]],

		ru = [[Продавайте различные полезные приспособления (телевизоры, отмычки, раздатчики и др.).
		Перекупайте вещи, оружие. Откройте магазин и начните продажу товаров.]],

		fr = [[Le commerçant vend des choses utiles, comme des pieds de biche, des batteries etc.
		Ouvrez votre commerce et vendez des objets à vos clients.]],
	},

	bar = {
		en = "Bartender",
		ru = "Бармен",
		fr = "Barman",
	},
	bar_desc = {
		en = [[Bartender sells food, drinks and drugs to citizens.
		Open a bar and serve clients. Hire Security to kick off drunk clients.]],

		ru = [[Бармен продаёт гражданам еду, напитки, алкоголь и другие психоактивные вещества.
		Вам предстоит открыть свой бар и принимать клиентов. Вы также можете продавать продукты, если кто придёт к вам с пустым желудком.
		Также наймите обязательно охрану от буйных посетителей.]],

		fr = [[Le barman sert de la nourriture et des boissons à vos clients.
		Ouvrez un bar et servez vos clients. Engagez un agent de sécurité pour faire dégager les personnes ivres.]],
	},

	carmaster = {
		en = "Car Mechanic",
		ru = "Автомеханик",
		fr = "Mécanicien",
	},
	carmaster_desc = {
		en = [[You have skills to fix any car.
		Open a garage, where you will offer services to car owners.
		You can also refuel cars.]],

		ru = [[Вы обладаете умениями починки автомобилей.
		Сделайте гараж, где вы будете оказывать услуги владельцам авто.
		Вы также можете заправлять машины.]],

		fr = [[Tu as les compétences pour réparer n'importe quelle voiture.
		Ouvrez un garage, où vous proposerez des services aux propriétaires de voitures.
		Vous pouvez également faire le plein des voitures.]],
	},

	security = {
		en = "Security",
		ru = "Охранник",
		fr = "Agent de sécurité",
	},
	security_desc = {
		en = [[Become a securiry guard of local shop or bank. You can also service as bodyguard.
		You must protect establishments from bullies and noob stealers.
		If situation escalates: call the police.
		You're given stunstick by default, so don't risk and thread lightly.]],

		ru = [[Нанимайтесь в охрану магазина, банка или телохранителем.
		Вы должны защищать заведение от хулиганов и мелких воров.
		При сложной ситуации вызывайте полицию.
		По умолчанию вам даётся только дубинка, так что не рискуйте особо, действуйте осторожно.]],

		fr = [[Devenez un agent de la sécurité d'une boutique locale ou de la banque. Vous pouvez aussi être garde du corps.
		Vous devez protéger les établissements des intimidateurs et des voleurs.
		Si la situation s'aggrave : appelez la police.
		On ne vous donne qu'une matraque par défaut, donc ne prenez pas de risques inutiles.]],
	},

	taxidriver = {
		en = "Taxi Driver",
		ru = "Таксист",
		fr = "Chauffeur de taxi",
	},
	taxidriver_desc = {
		en = [[Lift people on car and get money from it.
		Answer taxi calls and transport passengers at a fixed fare.

		Don't ram into other people's cars or you will be arrested!]],

		ru = [[Используйте свою или бесплатную машину для частного извоза пассажиров.
		Отвечайте на вызовы и перевозите пассажиров по установленному тарифу.

		Не тараньте чужие автомобили, иначе вы будете арестованы!]],

		fr = [[Conduisez des personnes à leur destination et recevez de l'argent.
		Répondez aux appels de taxi et transportez les passagers à un tarif fixe.

		Ne détruisez pas les voitures des autres ou vous serez arrêté !]],
	},

	fireman = {
		en = "Firefighter",
		ru = "Пожарный",
		fr = "Pompier",
	},
	fireman_desc = {
		en = [[Responsible and very dangerous job.
		Without you our town would be burnt to ashes.
		You get money rewards for extinguishing fires.

		You must be inside the fire station to take this job.]],

		ru = [[Ответственная и очень опасная работа. Без вас город может просто сгореть до тла.
		За тушение пожаров вы получаете вознаграждение.

		Чтобы стать пожарным, зайдите в пожарную часть.

		Не тараньте чужие автомобили, иначе вы будете арестованы!]],

		fr = [[Métier responsable et dangereux. Sans vous notre ville serait brûlée en cendres.
		Vous recevez de l'argent lorsque vous éteignez des feux.

		Vous devez être dans la caserne pour devenir pompier.]],
	},
	fireman_msg_pos = {
		en = "You must be inside the fire station to become a firefighter",
		ru = "Чтобы стать пожарным, зайдите в пожарную часть",
		fr = "Vous devez être dans la caserne pour devenir pompier",
	},

	busdriver = {
		en = "Bus Driver",
		ru = "Водитель автобуса",
		fr = "Chauffeur de bus",
	},
	busdriver_desc = {
		en = [[You will be driving a city bus.
		Pick a route from the list and follow it.
		Pick people at bus stops.
		Get rewarded for each completed point.

		Don't ram into other people's cars or you will be arrested!]],

		ru = [[Вы будете управлять городским автобусом.
		Выберите маршрут из списка предложенных и следуйте по нему.
		Подбирайте людей на остановках.
		Получайте вознаграждение за каждую пройденную остановку.

		Не тараньте чужие автомобили, иначе вы будете арестованы!]],

		fr = [[Vous piloterez un bus de ville.
		Sélectionnez un itinéraire dans la liste et suivez-le.
		Récupérez des passagers aux arrêts de bus.
		Obtenez de l'argent à chaque arrêt effectué.

		Ne détruisez pas les voitures des autres ou vous serez arrêté !]],
	},

	respawn_timer = {
		en = "%d seconds remaining until spawn",
		ru = "До возрождения осталось %d секунд",
		fr = "%d secondes restantes avant votre réapparition",
	},
	respawn_fee = {
		en = "You paid %s for medical service",
		ru = "Вы заплатили %s за медицинские услуги",
		fr = "Vous avez payé %s pour les services médicaux",
	},
	premium_only = {
		en = "This feature is Premium only!",
		ru = "Доступно только для владельцев Премиум",
		fr = "Cette fonctionnalité est uniquement reservée aux Premiums !",
	},
	upgrades = {
		en = "Upgrades",
		ru = "Улучшения",
		fr = "Améliorations",
	},
	demote_warn = {
		en = [[Use demote only if you're 100%% convinced of your rightness.

		Every demote vote should have an appropriate, truthful reason in accordance with rules, without insults.
		You are not allowed to initiate demote votes if there's no rule breaking.

		Demote abuse may lead to ban.]],

		ru = [[Используйте увольнение только когда вы стопроцентно уверенны в своей правоте.

		Причиной для голосования за увольнение может быть только нарушение правил сервера.
		Запускать увольнение по любой другой причине, либо с ложной причиной, запрещено.
		Причина не может содержать оскорбления.

		Некорректное использование увольнений грозит баном.]],

		fr = [[Utilisez la rétrogradation seulement si vous êtes sûr de vous.

		Tout vote de renvoi, doit avoir une raison appropriée et être en accord avec les règles et sans insultes.
		Le vote de renvoi ne doit être utilisé qu'en cas d'infraction aux règles.

		L'abus de la rétrogradation sera sanctionné.]],
	},
	demote_enter_reason = {
		en = "Enter reason:",
		ru = "Введите причину:",
		fr = "Entrez la raison :",
	},
	demote_prem = {
		en = "This feature is Premium only!\n\nDo you want to know more about Premium subscription?",
		ru = "Доступно только для владельцев Roleplay Premium\n\nХотите ли вы узнать больше о Премиум подписке?",
		fr = "Cette fonctionnalité est uniquement reservée aux Premiums !\n\nVous voulez en savoir plus sur L'abonnement Premium ?",
	},
	edit_model = {
		en = "Setup your model",
		ru = "Настроить модель",
		fr = "Choisissez votre apparence",
	},
	ballot_reopen = {
		en = "Open election ballot",
		ru = "Вернуться к голосованию на выборах",
		fr = "Participer à l'élection",
	},

	--
	demote_restriced = {
		en = "Demote votes can be started only by Premium users or Administrators",
		ru = "Голосование на увольнение могут запустить только премиумы и администраторы",
		fr = "Les votes de rétrogradations peuvent être effectués seulement par un premium ou un administrateur",
	},
	--
	coolmodel_enabled = {
		en = "Use Premium model",
		ru = "Использовать Премиум модель",
		fr = "Utiliser le modèle Premium",
	},
	coolmodel_skin = {
		en = "Skin:",
		ru = "Скин:",
		fr = "Skin :",
	},
	coolmodel_respawn = {
		en = "Changes will take effect after respawn.",
		ru = "Изменения вступят в силу после респавна.",
		fr = "Les changements seront effectués après votre réapparition",
	},
	coolmodel_nopremium = {
		en = "You don't own Premium, customizable\nmodels won't work.",
		ru = "У вас нет Премиума, настраиваемые\nмодели не будут работать.",
		fr = "Vous n'êtes pas Premium, vous ne pouvez donc pas faire cela.",
	},
	coolmodel_player_color = {
		en = "Player color",
		ru = "Цвет модели",
		fr = "Couleur du personnage",
	},
	coolmodel_weapon_color = {
		en = "Physgun color",
		ru = "Цвет физгана",
		fr = "Couleur du Physgun",
	},
	coolmodel_torso = {
		en = "Torso",
		ru = "Верхняя одежда",
		fr = "Torse",
	},
	coolmodel_legs = {
		en = "Legs",
		ru = "Брюки",
		fr = "Jambes",
	},
	coolmodel_hands = {
		en = "Hands",
		ru = "Руки",
		fr = "Mains",
	},
	coolmodel_glasses = {
		en = "Glasses",
		ru = "Очки",
		fr = "Lunettes",
	},
	coolmodel_hat = {
		en = "Headwear",
		ru = "Головной убор",
		fr = "Couvre-chef",
	},
	coolmodel_tie = {
		en = "Tie",
		ru = "Галстук",
		fr = "Cravate",
	},

	--
	he_wants_demote = {
		en = "%s (%s) wants to demote %s (%s):\n%s",
		ru = "%s (%s) желает уволить %s (%s):\n%s",
		fr = "%s (%s) veut rétrograder %s (%s) :\n%s",
	},
	he_wants_demote_vgui = {
		en = "wants to demote",
		ru = "желает уволить",
		fr = "veut rétrograder",
	},
	he_wants_demote_vgui_res = {
		en = "with reason:",
		ru = "с причиной:",
		fr = "pour la raison :",
	},
	wanna_vote_demote = {
		en = "%s (%s) wants to demote %s (%s):\n%s\nAre you willing to vote?",
		ru = "%s (%s) желает уволить %s (%s):\n%s\nЖелаете голосовать?",
		fr = "%s (%s) veut rétrograder %s (%s) :\n%s\nAllez vous voter ?",
	},

	-- Permaupgrades
	up_flashlight = {
		en = "Flashlight",
		ru = "Фонарь",
		fr = "Lampe torche",
	},
	up_flashlight_desc = {
		en = "Press H, to use flashlight.",
		ru = "Нажмите H, чтобы включить фонарь.",
		fr = "Débloque la lampe torche, appuyez sur H, pour l'utiliser.",
	},
	up_door_upgrade = {
		en = "Enhanced Doors",
		ru = "Улучшенные Двери",
		fr = "Portes améliorées",
	},
	up_door_upgrade_desc = {
		en = "All doors owned by you receive touch lock/unlock screen.",
		ru = "Все купленные вами двери получают сенсорную панель для удобного открытия/закрытия.",
		fr = "Toutes les portes que vous possédez accèdent à un écran tactile de verrouillage/déverrouillage.",
	},
	up_parkour = {
		en = "Parkour",
		ru = "Паркур",
		fr = "Parcours",
	},
	up_parkour_desc = {
		en = [[1 level: ability to dodge once from wall.
		2 level: ability to grab ledges.]],

		ru = [[1 уровень: возможность один раз прыгнуть от стены.
		2 уровень: возможность хвататься за уступы.]],

		fr = [[Premier niveau : vous pouvez grimper aux murs.
		Deuxième niveau : vous pouvez vous accrocher aux corniches]],
	},
	up_level = {
		en = " (level ",
		ru = " (уровень ",
		fr = " (niveau ",
	},
	up_bought = {
		en = "Purchased",
		ru = "Куплено",
		fr = "Acheté",
	},
	up_already = {
		en = "You already have this upgrade",
		ru = "Это улучшение у вас уже есть",
		fr = "Vous possédez déjà cette amélioration",
	},
	up_bought_msg = {
		en = "Purchased ",
		ru = "Приобретено улучшение ",
		fr = "Acheté ",
	},
	up_nomoney = {
		en = "Insufficient funds",
		ru = "Недостаточно денег",
		fr = "Fonds insuffisants",
	},
	ifak_nomoney = {
		en = "You're not getting money from healing this person, as you've damaged them",
		ru = "Вы не получите денег за лечение игрока, которому вы наносили урон",
		fr = "Vous ne receverez pas d'argent à soigner cette personne, car vous l'avez blessée auparavant",
	},

	rpname_info = {
		en = [[Think of your roleplay name.

		Your roleplay name should be realistic (no to Cat Meow, Crab Man),
		it shouldn't contain redundant punctuation
		and should follow general rules of word capitalization.]],

		ru = [[Выберите себе ролевое имя.

		Ваше ролевое имя должно быть реалистичным (никаких Котов Барсиков),
		не содержать лишних знаков пунктуации
		и соблюдать правильность использования регистра букв.]],

		fr = [[Réfléchissez bien à votre nom rôleplay.

		Il devra être réaliste (et non Chat Miaou, L'Homme Crabe),
		il ne devra pas contenir de ponctuation inutile
		et devra suivre les règles générales de capitalisation des mots (pas de noms tout en majuscules).]],
	},
	rpname_name = {
		en = "Name",
		ru = "Имя",
		fr = "Prénom",
	},
	rpname_surname = {
		en = "Surname",
		ru = "Фамилия",
		fr = "Nom de famille",
	},
	rpname_valid = {
		en = "Entered correctly",
		ru = "Набрано правильно",
		fr = "Saisie correcte",
	},
	rpname_fail_length_min = {
		en = "Needs to be no shorter than %d",
		ru = "Не меньше %d символов",
		fr = "Ne doit pas être plus court que %d",
	},
	rpname_fail_length_max = {
		en = "Needs to be no longer than %d",
		ru = "Не больше %d символов",
		fr = "Ne doit pas être plus long que %d",
	},
	rpname_fail_blocked = {
		en = "Bad name",
		ru = "Неподходящее имя",
		fr = "Nom incorrect",
	},
	rpname_fail_notallowed = {
		en = "Includes unallowed characters",
		ru = "Присутствуют неразрешённые символы",
		fr = "Inclu des caractères non-autorisés",
	},
	rpname_fail_exclusive = {
		en = "Characters from different alphabets cannot be used in one word",
		ru = "В одном слове нельзя сочетать символы из разных алфавитов",
		fr = "Les caractères de différents alphabets ne peuvent pas être utilisés dans le même mot",
	},
	rpname_fail_words = {
		en = "2 parts (name and surname) minimum",
		ru = "Должно состоять из хотя бы имени и фамилии",
		fr = "2 parties (prénom et nom de famille) requises",
	},
	rpname_fail_capital = {
		en = "Capital letters?",
		ru = "Заглавные буквы?",
		fr = "Lettres majuscules ?",
	},
	rpname_cooldown = {
		en = "You will be able to change your name after %s",
		ru = "Вы сможете поменять имя через %s",
		fr = "Vous pourrez changer de nom après %s",
	},
	rpname_you_are_changing_to = {
		en = "You are changing your name to",
		ru = "Вы меняете имя на",
		fr = "Vous changez votre nom en",
	},
	rpname_cooldown_alt = {
		en = "Next time you can change your name after %s",
		ru = "Снова изменить имя можно будет через %s",
		fr = "La prochaine fois,\nvous pourrez changer votre nom après %s",
	},

	-- elections
	elections_timer = {
		en = "Election with %d candidates in %s",
		ru = "Выборы с %d кандидатами через %s",
		fr = "L'élection de %d est dans %s",
	},

	quota = {
		en = "Quota: %d%% of current players",
		ru = "Квота: %d%% от текущих игроков",
		fr = "Quota : %d%% des joueurs connectés",
	},
	no_quota = {
		en = "No quota",
		ru = "Нет квоты",
		fr = "Pas de quota",
	},
	quota_one_man = {
		en = "One person only",
		ru = "Должность для одного человека",
		fr = "Une seule personne peut occuper ce métier à la fois",
	},
	quota_notice = {
		en = "Job limits are based on player amount. More players - more job slots.",
		ru = "Лимиты на профессиях зависят от количества игроков\nИгроки с Премиум подпиской могут занимать профессии в обход лимитов",
		fr = "Les limitations des métiers sont basées sur le nombre de joueurs. Plus de joueurs - plus de places pour les métiers.\nLes joueurs avec abonnement Premium peuvent contourner les limites.",
	},
	need_to_be_x = {
		en = "Need to be %s",
		ru = "Требуется быть %s",
		fr = "Vous devez d'abord être %s avant d'occuper ce métier",
	},
	joining_or = {
		en = " or ",
		ru = " или ",
		fr = " ou ",
	},
	job_singleman_occupied = {
		en = "Job is occupied",
		ru = "Профессия занята",
		fr = "Ce métier est déjà occupé",
	},
	job_already = {
		en = "This is your current job",
		ru = "Это ваша текущая профессия",
		fr = "Vous occupez déjà ce métier",
	},
	job_limit_hit_premium = {
		en = "Reached maximum amount of players on this job\nYou can surpass the limit, using Premium subscription",
		ru = "Достигнут лимит игроков на данной профессии\nВы можете обойти лимит, используя Премиум подписку",
		fr = "Nombre maximum de joueurs pour ce métier atteint\nVous pouvez contourner cette limite en utilisant l'abonnement Premium",
	},
	job_limit_hit_no_premium = {
		en = "Reached maximum amount of players on this job",
		ru = "Достигнут лимит игроков на данной профессии",
		fr = "Nombre maximum de joueurs pour ce métier atteint",
	},

	-- Player stats
	stat_stamina_low = {
		en = "Exhausted",
		ru = "Изнеможден",
		fr = "Épuisé",
	},
	stat_stamina_med = {
		en = "Tired",
		ru = "Устал",
		fr = "Essoufflé",
	},
	stat_stamina_hi = {
		en = "Tired",
		ru = "Утомился",
		fr = "Fatigué",
	},

	stat_break_low = {
		en = "Small fracture",
		ru = "Ушиб",
		fr = "Légère fracture",
	},
	stat_break_med = {
		en = "Medium fracture",
		ru = "Вывих",
		fr = "Fracture moyenne",
	},
	stat_break_hi = {
		en = "Major fracture",
		ru = "Перелом",
		fr = "Fracture majeure",
	},

	stat_starve_low = {
		en = "Hungry",
		ru = "Проголодался",
		fr = "Faim",
	},
	stat_starve_med = {
		en = "Very hungry",
		ru = "Голоден",
		fr = "Très faim",
	},
	stat_starve_hi = {
		en = "Starving",
		ru = "Смертельно голоден",
		fr = "Affamé",
	},

	stat_drowning = {
		en = "Low oxygen",
		ru = "Недостаточно кислорода",
		fr = "Peu d'oxygène",
	},

	stat_bleed_low = {
		en = "Bleeding",
		ru = "Кровотечение",
		fr = "Saignement",
	},
	stat_bleed_med = {
		en = "Heavy bleeding",
		ru = "Сильное кровотечение",
		fr = "Saignement abondant",
	},
	stat_bleed_hi = {
		en = "Fatal bleeding",
		ru = "Смертельная потеря крови",
		fr = "Saignement fatal",
	},

	stat_bone_left_quadricep = {
		en = "Left quadricep",
		ru = "Левая бедренная кость",
		fr = "Quadriceps gauche",
	},
	stat_bone_left_knee = {
		en = "Left knee",
		ru = "Левая коленная чашечка",
		fr = "Genou gauche",
	},
	stat_bone_left_shin = {
		en = "Left shin",
		ru = "Левая малоберцовая кость",
		fr = "Tibia gauche",
	},
	stat_bone_left_ankle = {
		en = "Left ankle",
		ru = "Левая таранная кость",
		fr = "Cheville gauche",
	},
	stat_bone_left_foot = {
		en = "Left foot",
		ru = "Левая ступня",
		fr = "Pied gauche",
	},
	stat_bone_left_toe = {
		en = "Left toe",
		ru = "Левая лодыжка",
		fr = "Orteil gauche",
	},

	stat_bone_right_quadricep = {
		en = "Right quadricep",
		ru = "Правая бедренная кость",
		fr = "Quadriceps droit",
	},
	stat_bone_right_knee = {
		en = "Right knee",
		ru = "Правая коленная чашечка",
		fr = "Genou droit",
	},
	stat_bone_right_shin = {
		en = "Right shin",
		ru = "Правая малоберцовая кость",
		fr = "Tibia droit",
	},
	stat_bone_right_ankle = {
		en = "Right ankle",
		ru = "Правая таранная кость",
		fr = "Cheville droite",
	},
	stat_bone_right_foot = {
		en = "Right foot",
		ru = "Правая ступня",
		fr = "Pied droit",
	},
	stat_bone_right_toe = {
		en = "Right toe",
		ru = "Правая лодыжка",
		fr = "Orteil droit",
	},

	stat_wellfed_low = {
		en = "Well fed",
		ru = "Сытость",
		fr = "Rassasié",
	},
	stat_wellfed_med = {
		en = "Full",
		ru = "Полный",
		fr = "Rempli",
	},
	stat_wellfed_hi = {
		en = "Fat",
		ru = "Жиробас",
		fr = "Gros",
	},

	nx_medcenter = {
		en = "Medkit",
		ru = "Медкит",
		fr = "Kit de soin",
	},
	nx_medcenter_energy = {
		en = "Medkit Batteries",
		ru = "Батарея медкита",
		fr = "Batterie du kit de soin",
	},
	medcenter_mode_heal = {
		en = "Common Healing",
		ru = "Общее лечение",
		fr = "Soins simples",
	},
	medcenter_mode_bones = {
		en = "X-Ray",
		ru = "Рентген",
		fr = "Rayons X",
	},
	medcenter_mode_desease = {
		en = "Common Analyze",
		ru = "Общий анализ",
		fr = "Analyse simple",
	},
	medcenter_skel_health = {
		en = "Skeleton health",
		ru = "Целостность скелета",
		fr = "État des os",
	},
	medcenter_skel_scanning = {
		en = "Scanning",
		ru = "Сканирование",
		fr = "Analyse",
	},
	medcenter_health = {
		en = "Health",
		ru = "Здоровье",
		fr = "Santé",
	},
	medcenter_ready = {
		en = "Ready",
		ru = "Готов",
		fr = "Prêt",
	},

	stat_weed1 = {
		en = "High",
		ru = "Высокий",
		fr = "Drogué",
	},
	stat_weed2 = {
		en = "Very high",
		ru = "Очень высокий",
		fr = "Défoncé",
	},
	stat_weed3 = {
		en = "THE HIGHEST ONE",
		ru = "НАИВЫСОЧАЙШИЙ",
		fr = "Irrécupérable",
	},

	disabled_dead = {
		en = "Dead are unable",
		ru = "Мертвые не могут",
		fr = "Impossible lorsque vous êtes mort",
	},
	disabled_arrested = {
		en = "Arrested are unable",
		ru = "Арестованные не могут",
		fr = "Impossible lorsque vous êtes arrêté",
	},
	disabled_tased = {
		en = "Tased are unable",
		ru = "Шокированные не могут",
		fr = "Impossible lorque vous êtes tasé",
	},
	disabled_cuffs = {
		en = "Cuffed are unable",
		ru = "Закованные не могут",
		fr = "Impossible lorsque vous êtes menotté",
	},
	disabled_car = {
		en = "Unable while in car",
		ru = "В машине нельзя",
		fr = "Impossible lorsque vous êtes en voiture",
	},

	-- lives
	lives_died = {
		en = "You have %d lives left. %d minutes until restoring one.",
		ru = "У вас осталось %d жизней. %d минут до восполнения одной.",
		fr = "Il vous reste %d vie(s). Encore %d minute(s) avant d'en récupérer une autre.",
	},
	lives_died_warn = {
		en = "If you have no life left, you will not be able to use weapons.",
		ru = "При отсутствующих жизнях вы не сможете использовать оружие.",
		fr = "Si il ne vous reste plus de vies, vous ne serez plus en mesure d'utiliser des armes.",
	},
	lives_restored = {
		en = "Restored one life. Lives amount: %d",
		ru = "Восстановлена одна жизнь. Количество жизней: %d",
		fr = "Vous venez de récupérer une vie. Nombre de vies : %d",
	},
	lives_hud1 = {
		en = "Lives: %d/2",
		ru = "Жизней: %d/2",
		fr = "Vies : %d/2",
	},
	lives_hud2 = {
		en = "Restoring in: %s minutes",
		ru = "До восполнения: %s минут",
		fr = "Récupération dans : %s minute(s)",
	},
	lives_hud = {
		en = "Lives: ",
		ru = "Жизней: ",
		fr = "Vies : ",
	},

	-- election
	election_start = {
		en = "Election is starting, accepting candidatures!",
		ru = "Выборы начинаются, идёт регистрация кандидатов!",
		fr = "L'inscription aux élections débute, envoyez vos candidatures !",
	},
	election_reg_over = {
		en = "Candidudature registration is over, vote has started!",
		ru = "Закончилась регистрация кандидатов, начинается голосование!",
		fr = "L'inscription aux élections est terminée, le vote a débuté !",
	},
	election_thanks_for_voting = {
		en = "Your vote has been registered",
		ru = "Ваш голос зарегистрирован",
		fr = "Votre vote a été enregistré",
	},
	election_over = {
		en = "Election is over. Winner — %s",
		ru = "Выборы закончились. Победитель — %s",
		fr = "Les élections sont terminées. Vainqueur — %s",
	},
	election_second_tour = {
		en = "No clear winner. Commencing additional vote tour!",
		ru = "Нет однозначного победителя. Объявляется дополнительный тур голосования!",
		fr = "Pas de vainqueur. Début du second tour !",
	},
	election_wanna = {
		en = "Do you want to vote on election?",
		ru = "Желаете проголосовать на выборах?",
		fr = "Souhaitez-vous voter aux élections ?",
	},
	election_results = {
		en = "Vote results:",
		ru = "Результаты голосования:",
		fr = "Résultats des votes :",
	},
	election_put_promise = {
		en = "Enter your pre-election promise:",
		ru = "Укажите ваше предвыборное обещание:",
		fr = "Entrez votre promesse de pré-élection :",
	},
	election_registered = {
		en = "Your candidature has been registered",
		ru = "Ваша кандидатура зарегистрирована",
		fr = "Votre candidature a bien été enregistrée",
	},
	election_already = {
		en = "Your candidature is already registered!",
		ru = "Ваша кандидатура уже зарегистрирована!",
		fr = "Votre candidature a déjà été enregistrée !",
	},
	election_too_late = {
		en = "Registration is closed",
		ru = "Регистрация в кандидаты закончена",
		fr = "L'inscription est terminée",
	},

	consuming_eat = {
		en = "Eat",
		ru = "Съесть",
		fr = "Manger",
	},
	consuming_spawn = {
		en = "Spawn",
		ru = "Достать",
		fr = "Sortir",
	},
	consuming_pickup = {
		en = "Pick up",
		ru = "Подобрать",
		fr = "Ramasser",
	},
	consuming_until_full = {
		en = "Consume until plenty",
		ru = "Наесться",
		fr = "Manger à sa faim",
	},

	-- Halloween
	zombies_start = {
		en = "The city gets covered in darkness, screams are heard, bloodthirsty monsters come out to harvest...",
		ru = "Город покрывается тьмой, слышутся вопли и крики, кровожадные монстры выходят собирать жатву...",
		fr = "L'obscurité arrive sur la ville, des cris sont entendus, des monstres assoiffés de sang sortent pour vous dévorer...",
	},
	zombies_end = {
		en = "The sun rises above city. Monsters retreat.",
		ru = "Солнце восходит над городом. Монстры отступают.",
		fr = "Le soleil se lève. Les monstres s'en vont.",
	},
}

