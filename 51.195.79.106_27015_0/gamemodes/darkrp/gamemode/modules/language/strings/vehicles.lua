-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/language/strings/vehicles.lua
return {

	-- Vehicle orders
	vehicle_orders_title = {
		en = "Vehicle theft or recovery",
		ru = "Угон или возврат авто",
		fr = "Vol ou récupération de véhicule",
	},
	vehicle_order_steal = {
		en = "Steal: %s",
		ru = "Угон: %s",
		fr = "Vol : %s",
	},
	vehicle_order_return = {
		en = "Recover: %s",
		ru = "Возврат: %s",
		fr = "Récupération : %s",
	},
	vehicle_order_choose = {
		en = "Choose a car to steal or recover",
		ru = "Выберите машину для угона или возврата",
		fr = "Choisissez la voiture à voler ou à récupérer",
	},
	vehicle_order_empty = {
		en = "No eligible cars right now",
		ru = "Сейчас нет доступных машин",
		fr = "Aucune voiture disponible pour le moment",
	},
	vehicle_order_terms = {
		en = "Only personal cars with an empty trunk can be stolen. You get the keys, not the garage purchase. The owner can take the car back.",
		ru = "Угнать можно только личное авто с пустым багажником. Вы получите ключи, а не покупку в гараже. Владелец может отбить машину.",
		fr = "Seules les voitures personnelles au coffre vide peuvent être volées. Vous obtenez les clés. Le propriétaire peut reprendre la voiture.",
	},
	vehicle_order_reload = {
		en = "Refresh",
		ru = "Обновить",
		fr = "Actualiser",
	},
	vehicle_order_map = {
		en = "Click a road to choose the drop-off point",
		ru = "Нажмите на дорогу, чтобы выбрать точку пригона",
		fr = "Cliquez sur une route pour choisir le lieu de livraison",
	},
	vehicle_order_drop = {
		en = "Drop-off point",
		ru = "Точка пригона",
		fr = "Lieu de livraison",
	},
	vehicle_order_fee = {
		en = "Reward (%s to %s)",
		ru = "Награда (от %s до %s)",
		fr = "Prime (de %s à %s)",
	},
	vehicle_order_amount = {
		en = "Enter a whole amount within the range",
		ru = "Укажите целое число в пределах диапазона",
		fr = "Saisissez un montant entier dans la plage indiquée",
	},
	vehicle_order_ready = {
		en = "Paid up front. No expiry. Cancel before the car is taken for a refund.",
		ru = "Предоплата без срока действия. До угона можно отменить и вернуть деньги.",
		fr = "Paiement immédiat, sans délai limite. Annulez avant le vol pour être remboursé.",
	},
	vehicle_order_pay = {
		en = "Pay and post",
		ru = "Оплатить заказ",
		fr = "Payer et publier",
	},
	vehicle_order_cancel = {
		en = "Cancel the order for %s and reclaim %s?",
		ru = "Отменить заказ на %s и вернуть %s?",
		fr = "Annuler le contrat pour %s et récupérer %s ?",
	},
	vehicle_order_stale = {
		en = "Car unavailable. Refresh the list and choose again",
		ru = "Машина недоступна. Обновите список и выберите заново",
		fr = "Voiture indisponible. Actualisez la liste et choisissez à nouveau",
	},
	vehicle_order_limit = {
		en = "You can have up to three active vehicle orders",
		ru = "Можно разместить до трёх заказов на авто одновременно",
		fr = "Vous pouvez avoir trois contrats de véhicules à la fois",
	},
	vehicle_order_busy = {
		en = "The car is being taken or delivered. You can no longer cancel",
		ru = "Машину уже вскрывают или везут. Отмена недоступна",
		fr = "Le vol ou la livraison est en cours. Annulation impossible",
	},
	vehicle_order_created = {
		en = "Order posted: %s. Paid: %s",
		ru = "Заказ размещён: %s. Списано: %s",
		fr = "Contrat publié : %s. Montant payé : %s",
	},
	vehicle_order_refunded = {
		en = "Order closed: %s. Refunded: %s",
		ru = "Заказ закрыт: %s. Возвращено: %s",
		fr = "Contrat clos : %s. Montant remboursé : %s",
	},
	vehicle_order_delivered = {
		en = "%s delivered. You now have the keys",
		ru = "Машину пригнали: %s. Ключи у вас",
		fr = "Voiture livrée : %s. Vous avez les clés",
	},
	vehicle_order_returned = {
		en = "%s recovered. Your keys are back",
		ru = "Машину вернули: %s. Ключи снова у вас",
		fr = "Voiture récupérée : %s. Vous avez retrouvé vos clés",
	},
	vehicle_order_keep = {
		en = "The customer left. You keep the keys to %s",
		ru = "Заказчик вышел. Ключи от %s остаются у вас",
		fr = "Le client est parti. Vous gardez les clés de %s",
	},
	vehicle_order_lost = {
		en = "%s stolen. Find it on the map and use it to reclaim it, or order recovery via F",
		ru = "%s угнали. Найдите машину на карте и нажмите «Использовать», чтобы отбить, или закажите возврат через F",
		fr = "%s a été volée. Repérez-la sur la carte et utilisez-la pour la reprendre ou demandez sa récupération via F",
	},
	vehicle_order_taken_back = {
		en = "%s was returned to its owner. You no longer have the keys",
		ru = "%s вернули владельцу. У вас больше нет ключей",
		fr = "%s a été rendue à son propriétaire. Vous n’avez plus les clés",
	},
	vehicle_order_pin = {
		en = "Track",
		ru = "Отметить",
		fr = "Suivre",
	},
	vehicle_order_unpin = {
		en = "Unpin",
		ru = "Снять метку",
		fr = "Ne plus suivre",
	},
	vehicle_order_open = {
		en = "Tracking only changes your markers. The first to deliver gets paid.",
		ru = "Метка только для вас. Награду получит тот, кто первым пригонит машину.",
		fr = "Le suivi ne change que vos repères. Le premier à livrer gagne la prime.",
	},
	vehicle_order_search = {
		en = "Find the car (map: 200 m, world: 65 m), pick the lock and drive it",
		ru = "Найдите авто (карта: 200 м, метка: 65 м), вскройте и сядьте за руль",
		fr = "Repérez la voiture (carte : 200 m, repère : 65 m), crochetez la serrure et prenez le volant",
	},
	vehicle_order_drive = {
		en = "Drop-off: %d m. Stop there for 10 seconds",
		ru = "До точки пригона: %d м. Остановитесь там на 10 секунд",
		fr = "Livraison à %d m. Arrêtez-vous sur place pendant 10 secondes",
	},
	vehicle_order_wait = {
		en = "Stay still in the driver’s seat: %d s",
		ru = "Оставайтесь за рулём, не двигайтесь: %d с",
		fr = "Restez immobile au volant : %d s",
	},
	vehicle_order_exit = {
		en = "Get out now to complete delivery",
		ru = "Выйдите из машины, чтобы завершить заказ",
		fr = "Sortez du véhicule pour terminer la livraison",
	},

	-- Cars
	rented_car_tag = {
		en = "Rent",
		ru = "Аренда",
		fr = "Loyer",
	},
	path = {
		en = "Path: ",
		ru = "Путь: ",
		fr = "Course : ",
	},
	m = {
		en = "%d m",
		ru = "%d м",
		fr = "%d m",
	},
	km = {
		en = "%.1f km",
		ru = "%.1f км",
		fr = "%.1f km",
	},
	speed = {
		en = "Speed: ",
		ru = "Скорость: ",
		fr = "Vitesse : ",
	},
	kmh = {
		en = "%d km/h",
		ru = "%d км/ч",
		fr = "%d km/h",
	},
	vehicle_cannot_afford = {
		en = "You can not afford this vehicle!",
		ru = "Вы не можете позволить себе этот транспорт!",
		fr = "Vous n'avez pas assez d'argent pour vous approprier ce véhicule !",
	},
	vehicle_bought = {
		en = "You've bought this vehicle for %s%s",
		ru = "Вы купили этот транспорт за %s%s",
		fr = "Vous avez acheté ce véhicule pour %s%s",
	},
	gm_spawnvehicle = {
		en = "The spawning of vehicles",
		ru = "The spawning of vehicles",
		fr = "L'apparition de véhicules",
	},
	vehicle = {
		en = "vehicle",
		ru = "транспорт",
		fr = "véhicule",
	},

	-- Car Terminal
	heli_parking_blocked = {
		en = "There is not enough free space for a helicopter at this parking lot. Try another terminal.",
		ru = "На парковке нет свободного места для вертолёта. Попробуйте другой автотерминал.",
		fr = "Il n'y a pas assez de place pour un hélicoptère sur ce parking. Essayez un autre terminal.",
	},
	heli_terminal_required = {
		en = "Use a nearby car terminal to deploy your helicopter",
		ru = "Для выдачи вертолёта воспользуйтесь автотерминалом поблизости",
		fr = "Utilisez un terminal automobile à proximité pour faire apparaître votre hélicoptère",
	},
	heli_spawn_failed = {
		en = "Unable to deploy the helicopter. Please try again later.",
		ru = "Не удалось выдать вертолёт. Попробуйте позже.",
		fr = "Impossible de faire apparaître l'hélicoptère. Réessayez plus tard.",
	},
	heli_remove_airborne = {
		en = "Land your helicopter before returning it to the garage",
		ru = "Посадите вертолёт, прежде чем убирать его в гараж",
		fr = "Posez votre hélicoptère avant de le ranger au garage",
	},
	heli_spawned = {
		en = "Your helicopter has been deployed",
		ru = "Вертолёт выдан",
		fr = "Votre hélicoptère est apparu",
	},
	heli_shop_description = {
		en = "Four-seat H-500 helicopter.\nDeployed at car terminals when there is enough free space.\nNo trunk. Consumes fuel and can be refueled and repaired like a car.",
		ru = "Четырёхместный вертолёт H-500.\nВыдаётся в автотерминалах при наличии свободного места.\nБез багажника. Расходует топливо, заправляется и ремонтируется как автомобиль.",
		fr = "Hélicoptère H-500 à quatre places.\nDisponible aux terminaux automobiles si l'espace le permet.\nSans coffre. Consomme du carburant et peut être ravitaillé et réparé comme une voiture.",
	},
	car_terminal = {
		en = "Car Terminal",
		ru = "Автотерминал",
		fr = "Terminal",
	},
	fuelstation_summary = {
		en = "Refueling finished: %s liters, total cost: %s.",
		ru = "Заправка завершена: %s л, итоговая сумма: %s.",
		fr = "Ravitaillement terminé : %s litres, montant total : %s.",
	},

	-- Cars
	tow_rope_name = {
		en = "Tow Rope",
		ru = "Буксировочный трос",
		fr = "Câble de remorquage",
	},
	tow_rope_attach_control = {
		en = "Select a vehicle / attach rope",
		ru = "Выбрать транспорт / закрепить трос",
		fr = "Choisir un véhicule / attacher le câble",
	},
	tow_rope_detach_control = {
		en = "Cancel selection / detach rope",
		ru = "Отменить выбор / снять трос",
		fr = "Annuler la sélection / détacher le câble",
	},
	tow_rope_first_selected = {
		en = "First vehicle selected. Aim at the second vehicle and press primary attack",
		ru = "Первая цель выбрана. Наведитесь на вторую и нажмите ЛКМ",
		fr = "Premier véhicule sélectionné. Visez le second et utilisez l’attaque principale",
	},
	tow_rope_already_attached = {
		en = "A tow rope is already attached to this vehicle",
		ru = "К этому транспорту уже прикреплён буксировочный трос",
		fr = "Un câble de remorquage est déjà attaché à ce véhicule",
	},
	tow_rope_too_far = {
		en = "Bring the vehicles closer together to attach the tow rope",
		ru = "Подгоните транспорт ближе, чтобы закрепить трос",
		fr = "Rapprochez les véhicules pour attacher le câble de remorquage",
	},
	tow_rope_two_helicopters = {
		en = "You cannot connect two helicopters with a tow rope",
		ru = "Нельзя соединить два вертолёта буксировочным тросом",
		fr = "Impossible de relier deux hélicoptères avec un câble de remorquage",
	},
	tow_rope_sling_too_heavy = {
		en = "This car is too heavy for the helicopter to lift",
		ru = "Эта машина слишком тяжёлая для вертолёта",
		fr = "Cette voiture est trop lourde pour être soulevée par l’hélicoptère",
	},
	tow_rope_failed = {
		en = "Could not attach the tow rope",
		ru = "Не удалось закрепить буксировочный трос",
		fr = "Impossible d’attacher le câble de remorquage",
	},
	tow_rope_attached = {
		en = "Tow rope attached",
		ru = "Буксировочный трос закреплён",
		fr = "Câble de remorquage attaché",
	},
	tow_rope_detached = {
		en = "Tow rope detached",
		ru = "Буксировочный трос снят",
		fr = "Câble de remorquage détaché",
	},
	car_on_fire = {
		en = "Your car is on fire, evacuation is not possible",
		ru = "Ваша машина горит, эвакуация невозможна",
		fr = "Votre véhicule est en feu, vous ne pouvez pas le supprimer",
	},
	car_return_parking = {
		en = "To return the car to the garage, park at a vehicle pickup spot",
		ru = "Чтобы вернуть машину в гараж, припаркуйтесь на место выдачи машин",
		fr = "Pour ranger la voiture au garage, garez-la à un emplacement de retrait des véhicules",
	},
	car_cant_enter_destroyed = {
		en = "This car is completely destroyed, the door cannot be opened.\nContact Car Mechanic for repair.",
		ru = "Машина полностью сломана, невозможно открыть дверь.\nОбратитесь к Автомеханику для починки.",
		fr = "Cette voiture est complètement détruite, la porte ne peut pas être ouverte.\nContactez un Mécanicien pour la réparation.",
	},
	car_bought = {
		en = "Car has been bought",
		ru = "Машина куплена",
		fr = "Le véhicule a bien été acheté",
	},
	cars_not_loaded = {
		en = "Your garage is still loading. Please try again shortly.",
		ru = "Ваш гараж ещё загружается. Повторите попытку чуть позже.",
		fr = "Votre garage est en cours de chargement. Réessayez dans un instant.",
	},
	car_purchase_pending = {
		en = "Your previous vehicle purchase is still being saved.",
		ru = "Предыдущая покупка машины ещё сохраняется.",
		fr = "L'achat précédent de véhicule est en cours d'enregistrement.",
	},
	car_purchase_failed = {
		en = "The vehicle could not be saved. The purchase was not completed.",
		ru = "Не удалось сохранить машину. Покупка не завершена.",
		fr = "Impossible d'enregistrer le véhicule. L'achat n'a pas été finalisé.",
	},
	car_buymsg = {
		en = "You bought %s.\nUse nearest terminal to spawn this car.",
		ru = "Вы приобрели %s.\nИспользуйте ближайший терминал чтобы заспавнить машину.",
		fr = "Vous avez acheté %s.\nUtilisez le terminal le plus proche pour la faire apparaître.",
	},
	car_rentmsg = {
		en = "You rented %s.\nUse nearest terminal to spawn this car.",
		ru = "Вы арендовали %s.\nИспользуйте ближайший терминал чтобы заспавнить машину.",
		fr = "Vous avez loué %s.\nUtilisez le terminal le plus proche pour la faire apparaître.",
	},
	car_nomoney = {
		en = "Insufficient funds",
		ru = "У вас недостаточно денег",
		fr = "Fonds insuffisants",
	},
	car_modified = {
		en = "Car has been modified",
		ru = "Машина изменена",
		fr = "Le véhicule a été modifié",
	},
	car_sold = {
		en = "Car has been sold",
		ru = "Машина продана",
		fr = "La véhicule a été vendu",
	},
	car_hobos = {
		en = "Hobos don't have any cars",
		ru = "У бездомных нет машин",
		fr = "Les clochards n'ont pas de véhicule",
	},
	car_coplimit = {
		en = "Police Car limit reached",
		ru = "Достигнут лимит полицейских машин",
		fr = "La limite de véhicules de police a été atteinte",
	},
	car_stolen = {
		en = "Your car was stolen",
		ru = "Ваша машина украдена",
		fr = "Votre véhicule a été volé",
	},
	car_spawned = {
		en = "Car has been spawned",
		ru = "Машина вызвана",
		fr = "Le véhicule est apparu",
	},
	car_removed = {
		en = "Car has been removed",
		ru = "Машина убрана",
		fr = "Le véhicule a été supprimé",
	},
	car_request = {
		en = "Let %s in your car?",
		ru = "Пустить %s в машину?",
		fr = "Est-ce que %s peut monter dans votre véhicule ?",
	},
	car_request_sent = {
		en = "Request sent",
		ru = "Запрос отправлен",
		fr = "Demande envoyée",
	},
	car_request_sent_already = {
		en = "Request already sent",
		ru = "Запрос уже отправлен",
		fr = "Demande déjà envoyée",
	},
	car_ok_but_distance = {
		en = "Driver has accepted your request, buy you're too far from car now",
		ru = "Водитель одобрил запрос, но вы уже слишком далеко от машины",
		fr = "Le conducteur a accepté que vous montiez dans son véhicule, mais vous êtes maintenant trop loin de lui",
	},
	car_ok_but_distance_owner = {
		en = "Passenger is too far from car now",
		ru = "Пассажир уже слишком далеко от машины",
		fr = "Le passager est maintenant trop loin de vous",
	},
	car_retrieved = {
		en = "Car ownership was returned",
		ru = "Владение машиной восстановлено",
		fr = "Le véhicule a été retourné à son propriétaire avec succès",
	},
	car_alarm = {
		en = "Car Alarm!",
		ru = "Сигнализация!",
		fr = "Alarme du véhicule !",
	},
	car_lockpick_success = {
		en = "Successfully stole car!",
		ru = "Машина украдена!",
		fr = "Véhicule volé avec succès !",
	},
	need_warrant = {
		en = "Warrant required",
		ru = "Нужен ордер",
		fr = "Mandat requis",
	},
	car_rent_broken = {
		en = "This car is damaged, ask Car Mechanic to repair it",
		ru = "Машина повреждена, почините её у Автомастера",
		fr = "Ce véhicule est endommagé, appelez le mécanien automobile pour le réparer",
	},
	car_rent_end = {
		en = "You no longer rent this car",
		ru = "Аренда машины прекращена",
		fr = "Vous ne louez plus ce véhicule",
	},
	car_rent_premium = {
		en = "Only Premium users are able to use rented cars.",
		ru = "Вызов арендованной машины доступен только Премиумам.",
		fr = "Seuls les Premiums peuvent utiliser un véhicule loué.",
	},
	car_rent_need_premium = {
		en = "Only Premium users are able to rent cars.\nYou can get yourself one in Subscriptions tab.",
		ru = "Для аренды машины вам нужен Премиум, который можно найти в разделе Подписки.",
		fr = "Seuls les Premiums peuvent louer des véhicules.\nVous pouvez le devenir en appuyant sur TAB.",
	},
	car_rent_limit = {
		en = "You already have a rented car!",
		ru = "У вас уже есть арендованная машина!",
		fr = "Vous avez déjà loué ce véhicule !",
	},
	car_rent_start = {
		en = "You can start using your rented car",
		ru = "Машина арендована",
		fr = "Vous pouvez commencer à utiliser votre véhicule loué",
	},
	car_return = {
		en = "Return",
		ru = "Сдать",
		fr = "Rendre",
	},
	car_rent_stop = {
		en = "Stop renting this car",
		ru = "Прекратить аренду",
		fr = "Arrêter la location de ce véhicule",
	},
	car_rent_stop_ask = {
		en = "Do you want to return car to lessor?",
		ru = "Сдать машину обратно?",
		fr = "Voulez-vous rendre le véhicule au loueur ?",
	},

	my_cars = {
		en = "My cars",
		ru = "Мои машины",
		fr = "Mes véhicules",
	},
	cars_reorder_hint = {
		en = "Drag to change the order of your cars",
		ru = "Перетащите, чтобы изменить порядок машин",
		fr = "Faites glisser pour changer l'ordre de vos véhicules",
	},
	cars_order_failed = {
		en = "Could not save the car order. Try again.",
		ru = "Не удалось сохранить порядок машин. Попробуйте ещё раз.",
		fr = "Impossible d'enregistrer l'ordre des véhicules. Réessayez.",
	},
	car_spawn = {
		en = "Spawn",
		ru = "Вызвать",
		fr = "Faire apparaître",
	},
	car_modify = {
		en = "Modify",
		ru = "Изменить",
		fr = "Modifier",
	},
	modify_x_for_x = {
		en = "Modify %s for %s?",
		ru = "Изменить %s за %s?",
		fr = "Modifier %s pour %s ? ",
	},
	car_sell = {
		en = "Sell car",
		ru = "Продать машину",
		fr = "Vendre le véhicule",
	},
	car_modification = {
		en = "Modify car",
		ru = "Изменение машины",
		fr = "Modifier le véhicule",
	},
	car_bodygroup = {
		en = "Part",
		ru = "Деталь",
		fr = "Pièce",
	},
	car_bodygroup_variant = {
		en = "Variant",
		ru = "Вариант",
		fr = "Variante",
	},
	car_bodygroup_front_bumper = {
		en = "Front bumper",
		ru = "Передний бампер",
		fr = "Pare-chocs avant",
	},
	car_bodygroup_rear_bumper = {
		en = "Rear bumper",
		ru = "Задний бампер",
		fr = "Pare-chocs arrière",
	},
	car_bodygroup_bumpers = {
		en = "Bumper finish",
		ru = "Отделка бамперов",
		fr = "Finition des pare-chocs",
	},
	car_bodygroup_skirt = {
		en = "Side skirts",
		ru = "Пороги",
		fr = "Bas de caisse",
	},
	car_bodygroup_hood = {
		en = "Hood",
		ru = "Капот",
		fr = "Capot",
	},
	car_bodygroup_wing = {
		en = "Spoiler",
		ru = "Спойлер",
		fr = "Aileron",
	},
	car_bodygroup_wheel = {
		en = "Wheels",
		ru = "Колёса",
		fr = "Roues",
	},
	car_bodygroup_frontwheels = {
		en = "Front wheels",
		ru = "Передние колёса",
		fr = "Roues avant",
	},
	car_bodygroup_rearwheels = {
		en = "Rear wheels",
		ru = "Задние колёса",
		fr = "Roues arrière",
	},
	car_bodygroup_wheel_fl = {
		en = "Front-left wheel",
		ru = "Переднее левое колесо",
		fr = "Roue avant gauche",
	},
	car_bodygroup_wheel_fr = {
		en = "Front-right wheel",
		ru = "Переднее правое колесо",
		fr = "Roue avant droite",
	},
	car_bodygroup_wheel_rl = {
		en = "Rear-left wheel",
		ru = "Заднее левое колесо",
		fr = "Roue arrière gauche",
	},
	car_bodygroup_wheel_rr = {
		en = "Rear-right wheel",
		ru = "Заднее правое колесо",
		fr = "Roue arrière droite",
	},
	car_bodygroup_front_lights = {
		en = "Front lights",
		ru = "Передние фары",
		fr = "Phares avant",
	},
	car_bodygroup_headlight = {
		en = "Headlight position",
		ru = "Положение фар",
		fr = "Position des phares",
	},
	car_bodygroup_light = {
		en = "Headlight covers",
		ru = "Крышки фар",
		fr = "Caches de phares",
	},
	car_bodygroup_interior_panels = {
		en = "Interior trim",
		ru = "Отделка салона",
		fr = "Garnitures intérieures",
	},
	car_bodygroup_cage = {
		en = "Roll cage",
		ru = "Каркас безопасности",
		fr = "Arceau de sécurité",
	},
	car_bodygroup_rack = {
		en = "Luggage rack",
		ru = "Багажная решётка",
		fr = "Porte-bagages",
	},
	car_bodygroup_roof = {
		en = "Roof accessories",
		ru = "Оснащение крыши",
		fr = "Accessoires de toit",
	},
	car_bodygroup_spring = {
		en = "Spring color",
		ru = "Цвет пружин",
		fr = "Couleur des ressorts",
	},
	car_bodygroup_trim = {
		en = "Exterior trim",
		ru = "Наружная отделка",
		fr = "Garnitures extérieures",
	},
	car_bodygroup_rt = {
		en = "Camera screen",
		ru = "Экран камеры",
		fr = "Écran de caméra",
	},
	car_bodygroup_sign = {
		en = "Taxi sign",
		ru = "Шашка такси",
		fr = "Enseigne de taxi",
	},
	car_bodygroup_stuff = {
		en = "Taxi equipment",
		ru = "Оснащение такси",
		fr = "Équipement de taxi",
	},
	car_bodygroup_badges = {
		en = "Livery decals",
		ru = "Наклейки",
		fr = "Autocollants de livrée",
	},
	car_bodygroup_banners = {
		en = "Advertising panels",
		ru = "Рекламные панели",
		fr = "Panneaux publicitaires",
	},
	car_apply = {
		en = "Apply: ",
		ru = "Применить: ",
		fr = "Appliquer : ",
	},
	car_driver = {
		en = "Driver:",
		ru = "Водитель:",
		fr = "Conducteur :",
	},
	car_passenger = {
		en = "Passenger %d:",
		ru = "Пассажир %d:",
		fr = "Passager %d :",
	},
	car = {
		en = "Car",
		ru = "Машина",
		fr = "Véhicule",
	},
	car_kick = {
		en = "Kick",
		ru = "Выгнать",
		fr = "Éjecter",
	},
	car_cruise_control = {
		en = "Cruise control: helps you stay within the speed limit",
		ru = "Круиз-контроль: помогает избежать нарушения скоростного режима",
		fr = "Régulateur de vitesse : aide à respecter la limitation de vitesse",
	},
	car_cruise_speeding = {
		en = "You're speeding now!",
		ru = "Вы превышаете разрешённую скорость!",
		fr = "Vous dépassez la vitesse autorisée !",
	},
	car_cruise_no_longer_speeding = {
		en = "You're no longer speeding",
		ru = "Вы больше не превышаете разрешённую скорость",
		fr = "Vous ne dépassez plus la vitesse autorisée",
	},
	previous_owner = {
		en = "Previous owner: %s",
		ru = "Прежний владелец: %s",
		fr = "Précédent propriétaire : %s",
	},
	taxi_popup = {
		en = "Taxi %s/km",
		ru = "Такси %s/километр",
		fr = "Taxi %s/km",
	},
	car_retrieval = {
		en = "Returning car back",
		ru = "Возвращение машины",
		fr = "Ranger le véhicule",
	},

	car_destroyed_fine = {
		en = "%s fine for destroying vehicle!",
		ru = "Штраф %s за порчу транспорта!",
		fr = "%s d'amende pour avoir détruit le véhicule !",
	},
	car_rent_stopped = {
		en = "Insufficient funds to pay for car rent, rent stopped",
		ru = "Недостаточно средств для оплаты аренды машины, аренда прекращена",
		fr = "Fonds insuffisants pour régler la location, location annulée",
	},
	car_rent_paid = {
		en = "Car rent paid: %s",
		ru = "Оплата аренды машины: %s",
		fr = "Location du véhicule réglée : %s",
	},
	car_rent_paid_fine = {
		en = "Fine has been paid, now you can rent a vehicle again",
		ru = "Штраф оплачен, вы можете арендовать машину снова",
		fr = "L'amende a été réglée, vous pouvez louer un véhicule de nouveau",
	},
	car_rent_cant_pay_fine = {
		en = "Insufficient funds to pay for fine",
		ru = "Недостаточно средств для оплаты штрафа",
		fr = "Fonds insuffisants pour régler l'amende",
	},
	car_rent_banned = {
		en = "You were banned from rent for %s",
		ru = "Вы забанены с аренды на %s",
		fr = "Vous avez été banni de louer des véhicules pendant %s",
	},

	cars_unavail = {
		en = "You have no cars available",
		ru = "У вас нет доступных машин",
		fr = "Vous n'avez pas de véhicule disponible",
	},
	cars_unavail_hint = {
		en = "Cars can be purchased for money or given from some jobs",
		ru = "Авто можно приобрести за деньги или получить от некоторых профессий",
		fr = "Les véhicules peuvent être achetés ou donnés par certains métiers",
	},
	call_taxi = {
		en = "Call a taxi",
		ru = "Вызвать такси",
		fr = "Appeler un taxi",
	},
	cancel_taxi = {
		en = "Cancel taxi call",
		ru = "Отменить вызов такси",
		fr = "Annuler l'appel de taxi",
	},
	remove_car = {
		en = "Remove car",
		ru = "Убрать машину",
		fr = "Supprimer le véhicule",
	},

	repair_paid = {
		en = "Paid for repair: ",
		ru = "Цена ремонта: ",
		fr = "Coût des réparations : ",
	},

	speedmeter_instructions = {
		en = "Order car driver to stop vehicle",
		ru = "Приказать водителю остановиться",
		fr = "Ordonner au conducteur de s'arrêter",
	},
	speedmeter_issue_fine = {
		en = "Issue a speeding ticket",
		ru = "Выписать штраф за скорость",
		fr = "Verbaliser un excès de vitesse",
	},
	speedmeter_exempt_vehicle = {
		en = "This emergency vehicle is exempt from speeding tickets",
		ru = "Машины экстренных служб не штрафуются за скорость",
		fr = "Ce véhicule de secours est exempté des amendes pour excès de vitesse",
	},
	speedmeter_no_violation = {
		en = "No speeding violation detected",
		ru = "Нарушение не зафиксировано",
		fr = "Aucune infraction constatée",
	},
	speedmeter_recent_fine = {
		en = "This vehicle has just been ticketed",
		ru = "На эту машину уже выписывают или недавно выписали штраф",
		fr = "Ce véhicule vient déjà d’être verbalisé",
	},
	speedmeter_issue_failed = {
		en = "Could not record the ticket",
		ru = "Не удалось записать штраф",
		fr = "Impossible d’enregistrer la contravention",
	},
	speedmeter_stopnow = {
		en = "Police Officer orders you to stop",
		ru = "Сотрудник ДПС приказывает остановиться",
		fr = "Le policier vous demande de vous arrêter",
	},
	speedmeter_ordered_x = {
		en = "Driver of %s is ordered to stop",
		ru = "Водителю %s приказано остановиться",
		fr = "Le conducteur de %s est ordonné de s'arrêter",
	},
	speedmeter_ordered = {
		en = "Driver is ordered to stop",
		ru = "Водителю приказано остановиться",
		fr = "Vous avez demandé au conducteur de s'arrêter",
	},
	difm_silence = {
		en = "- Turn off the radio -",
		ru = "- Выключить радио -",
		fr = "- Éteindre la radio -",
	},
	difm_volume = {
		en = "Volume",
		ru = "Громкость",
		fr = "Volume",
	},

	--
	car_hint_coplight = {
		en = "Press Shift+R to turn signal lights on/off",
		ru = "Нажмите Shift+R чтобы включить или выключить мигалки",
		fr = "Appuyer sur SHIFT et R pour activer les gyrophares",
	},

	-- Taxi
	taxi_destination_required = {
		en = "Choose a destination on the map",
		ru = "Выберите место назначения на карте",
		fr = "Choisissez une destination sur la carte",
	},
	taxi_route_unavailable = {
		en = "No GPS route. Choose a point near a road to call a taxi.",
		ru = "Нет GPS-маршрута. Для вызова выберите точку у дороги.",
		fr = "Aucun itinéraire GPS. Choisissez un point près d'une route pour appeler.",
	},
	taxi_quote_unaffordable = {
		en = "You cannot afford this trip. Choose another plan or destination.",
		ru = "Недостаточно денег на поездку. Выберите другой тариф или место назначения.",
		fr = "Fonds insuffisants. Choisissez un autre tarif ou une autre destination.",
	},
	taxi_order_unpaid = {
		en = "The %s taxi fare could not be paid",
		ru = "Не удалось оплатить поездку на такси: %s",
		fr = "Le prix de la course de %s n'a pas pu être payé",
	},
	taxi_nonpayment_reason = {
		en = "non-payment for taxi services",
		ru = "неуплата услуг такси",
		fr = "non-paiement des services de taxi",
	},
	taxi_order_group_end = {
		en = "The customer's taxi trip has ended",
		ru = "Поездка заказчика такси завершена",
		fr = "La course du client est terminée",
	},
	taxi_order_destination = {
		en = "Destination",
		ru = "Место назначения",
		fr = "Destination",
	},
	taxi_order_fixed_price = {
		en = "%s fixed fare",
		ru = "Фиксированная цена: %s",
		fr = "Prix fixe : %s",
	},
	taxi_order_group_free = {
		en = "Guest: the customer pays for this trip",
		ru = "Гость: поездку оплачивает заказчик",
		fr = "Invité : le client paie cette course",
	},
	taxi_popup_fixed = {
		en = "Taxi: %s fixed fare",
		ru = "Такси: фиксированная цена %s",
		fr = "Taxi : prix fixe de %s",
	},
	taxi_popup_group_free = {
		en = "Taxi: guest rides free",
		ru = "Такси: для гостя бесплатно",
		fr = "Taxi : gratuit pour l'invité",
	},
	taxi_order_map_destination = {
		en = "Click your destination",
		ru = "Кликните на место назначения",
		fr = "Cliquez sur votre destination",
	},
	taxi_order_map_hint = {
		en = "Drag with the left mouse button and scroll to zoom",
		ru = "Тяните ЛКМ и масштабируйте колёсиком",
		fr = "Glissez avec le bouton gauche et zoomez avec la molette",
	},
	taxi_order_recenter = {
		en = "My position",
		ru = "Моя позиция",
		fr = "Ma position",
	},
	taxi_order_route_distance = {
		en = "GPS route: %d m",
		ru = "GPS-маршрут: %d м",
		fr = "Itinéraire GPS : %d m",
	},
	taxi_order_quote_pending = {
		en = "...",
		ru = "...",
		fr = "...",
	},
	taxi_order_pickup = {
		en = "Pickup point",
		ru = "Место подачи",
		fr = "Point de prise en charge",
	},
	taxi_order_payer_unaffordable = {
		en = "The customer cannot afford this trip. Boarding is unavailable.",
		ru = "Заказчик не может оплатить поездку. Посадка недоступна.",
		fr = "Le client ne peut pas payer ce trajet. L'embarquement est indisponible.",
	},
	taxi_order_available = {
		en = "Available",
		ru = "Доступно",
		fr = "Disponible",
	},
	taxi_order_unavailable = {
		en = "No drivers",
		ru = "Нет машин",
		fr = "Indisponible",
	},
	taxi_order_cooldown = {
		en = "Please wait before calling again",
		ru = "Подождите перед повторным вызовом",
		fr = "Patientez avant de rappeler",
	},
	taxi_system = {
		en = "Taxi system",
		ru = "Система такси",
		fr = "Service de taxi",
	},
	taxi_tariff_economy = {
		en = "Economy",
		ru = "Эконом",
		fr = "Économique",
	},
	taxi_tariff_comfort = {
		en = "Comfort",
		ru = "Комфорт",
		fr = "Confort",
	},
	taxi_tariff_business = {
		en = "Business",
		ru = "Бизнес",
		fr = "Affaires",
	},
	taxi_tariff_luxury = {
		en = "Luxury",
		ru = "Люкс",
		fr = "Luxe",
	},
	taxi_tariff_rate = {
		en = "%s, %s/km",
		ru = "%s, %s/км",
		fr = "%s, %s/km",
	},
	taxi_tariffs_online = {
		en = "Online: accepting calls for selected plans",
		ru = "На линии: приём вызовов по выбранным тарифам",
		fr = "En service : appels pour les tarifs sélectionnés",
	},
	taxi_tariffs_offline = {
		en = "Offline: select a plan to accept calls",
		ru = "Не на линии: выберите тариф для приёма вызовов",
		fr = "Hors service : sélectionnez un tarif pour recevoir des appels",
	},
	taxi_tariffs_pending = {
		en = "Updating plans...",
		ru = "Обновление тарифов...",
		fr = "Mise à jour des tarifs...",
	},
	taxi_tariffs_hint = {
		en = "Uncheck all plans to go offline.",
		ru = "Снимите все галочки, чтобы уйти с линии.",
		fr = "Décochez tous les tarifs pour quitter le service.",
	},
	taxi_tariff_requirement_economy = {
		en = "Available with any eligible taxi, including the free Crown Victoria.",
		ru = "Доступен на любом подходящем такси, включая бесплатную Crown Victoria.",
		fr = "Disponible avec tout taxi admissible, y compris la Crown Victoria gratuite.",
	},
	taxi_tariff_requirement_comfort = {
		en = "Requires a paid car or a premium car. The free Crown Victoria is Economy only.",
		ru = "Нужна платная машина или премиум-машина. Бесплатная Crown Victoria доступна только в Экономе.",
		fr = "Nécessite une voiture payante ou premium. La Crown Victoria gratuite est limitée au tarif Économique.",
	},
	taxi_tariff_requirement_business = {
		en = "Requires a car with a base price of at least %s or a premium car.",
		ru = "Нужна машина с базовой ценой от %s включительно или премиум-машина.",
		fr = "Nécessite une voiture au prix de base d'au moins %s ou une voiture premium.",
	},
	taxi_tariff_requirement_luxury = {
		en = "Requires a premium car.",
		ru = "Нужна премиум-машина.",
		fr = "Nécessite une voiture premium.",
	},
	taxi_dispatch_question_tariff = {
		en = "%s calls a %s taxi: %s, %d m to pickup",
		ru = "%s вызывает такси %s: %s, до подачи %d м",
		fr = "%s demande un taxi %s : %s, prise en charge à %d m",
	},
	taxi_tariff_invalid = {
		en = "Invalid or unavailable taxi plan",
		ru = "Недопустимый или недоступный тариф такси",
		fr = "Tarif de taxi invalide ou indisponible",
	},
	taxi_no_car = {
		en = "Spawn your taxi vehicle to accept calls",
		ru = "Вызовите свой транспорт такси для приёма вызовов",
		fr = "Faites apparaître votre taxi pour recevoir des appels",
	},
	taxi_trip_busy = {
		en = "You cannot change plans while a call is accepted or passengers are on board",
		ru = "Нельзя менять тарифы при принятом вызове или с пассажирами в машине",
		fr = "Impossible de modifier les tarifs avec un appel accepté ou des passagers à bord",
	},
	taxi_call_no_drivers = {
		en = "No drivers are available for this plan",
		ru = "Нет доступных водителей для этого тарифа",
		fr = "Aucun chauffeur n'est disponible pour ce tarif",
	},
	taxi_trip_cancelled = {
		en = "The trip stopped because the taxi is no longer available",
		ru = "Поездка прекращена: такси больше недоступно",
		fr = "La course est interrompue car le taxi n'est plus disponible",
	},
	taxi_dispatch_accepted = {
		en = "Your taxi driver is %s. Follow their marker on the map.",
		ru = "Таксист %s принял ваш вызов. Следите за его меткой на карте.",
		fr = "%s a accepté votre appel. Suivez son repère sur la carte.",
	},
	taxi_dispatch_cancelled = {
		en = "The taxi order was cancelled",
		ru = "Заказ такси отменён",
		fr = "La commande de taxi a été annulée",
	},
	taxi_driver_cancel_order = {
		en = "Cancel accepted order",
		ru = "Отменить принятый заказ",
		fr = "Annuler la commande acceptée",
	},
	taxi_driver_cancelled_retry = {
		en = "The driver cancelled the order. Finding another taxi.",
		ru = "Водитель отменил заказ. Ищем другое такси.",
		fr = "Le chauffeur a annulé la commande. Recherche d'un autre taxi.",
	},
	taxi_pickup_moved = {
		en = "You moved away from the pickup point. Finding a taxi again.",
		ru = "Вы отошли от места подачи. Ищем такси заново.",
		fr = "Vous vous êtes éloigné du point de prise en charge. Nouvelle recherche de taxi.",
	},
	taxi_pickup_timeout = {
		en = "The taxi did not arrive in time. Finding another taxi.",
		ru = "Такси не прибыло вовремя. Ищем другое такси.",
		fr = "Le taxi n'est pas arrivé à temps. Recherche d'un autre taxi.",
	},
	taxi_dispatch_unavailable = {
		en = "Your taxi is no longer available. Please call another taxi.",
		ru = "Назначенное такси больше недоступно. Вызовите такси повторно.",
		fr = "Votre taxi n'est plus disponible. Veuillez en appeler un autre.",
	},
	taxi_call_already = {
		en = "You have already called a taxi!",
		ru = "Вы уже вызвали такси!",
		fr = "Vous avez déjà appelé un taxi !",
	},
	taxi_call_cancelled = {
		en = "Taxi call cancelled",
		ru = "Вызов такси отменён",
		fr = "Appel de taxi annulé",
	},
	taxi_call_searching = {
		en = "Finding a taxi driver...",
		ru = "Поиск таксиста...",
		fr = "Recherche d'un chauffeur de taxi...",
	},
	taxi_call_timeout = {
		en = "No taxi driver accepted your call in time. The call was cancelled.",
		ru = "Никто из таксистов не принял вызов вовремя. Вызов отменён.",
		fr = "Aucun chauffeur n'a accepté votre appel à temps. L'appel a été annulé.",
	},
	taxi_nomoney = {
		en = "You can't afford to continue this ride!",
		ru = "У вас больше нет денег на оплату дальнейшего пути!",
		fr = "Vous n'avez plus assez d'argent pour payer le chauffeur !",
	},
	taxi_paid = {
		en = "Paid %s for taxi ride",
		ru = "Уплачено %s за поездку на такси",
		fr = "Vous avez payé %s pour avoir fait une course",
	},
	taxi_payment = {
		en = "Received %s for ride",
		ru = "Получено %s за поездку",
		fr = "Vous avez reçu %s pour avoir fait une course",
	},
	call_taxi_fail = {
		en = "Unfortunately, there's no taxi drivers now",
		ru = "К сожалению, сейчас нет ни одного таксиста",
		fr = "Malheureusement il n'y a aucun chauffeur de taxi actuellement",
	},
	gamestate_trunk_saved = {
		en = "Your trunk contents have been saved. Spawn a vehicle to retrieve them.",
		ru = "Содержимое вашего багажника сохранено. Заспавните машину, чтобы получить его.",
		fr = "Le contenu de votre coffre a été sauvegardé. Faites apparaître un véhicule pour le récupérer.",
	},
	gamestate_trunk_restored = {
		en = "Your trunk contents have been restored.",
		ru = "Содержимое багажника восстановлено.",
		fr = "Le contenu de votre coffre a été restauré.",
	},

	-- car trunk
	trunk = {
		en = "Trunk",
		ru = "Багажник",
		fr = "Coffre",
	},
	trunk_inspect = {
		en = "Inspect trunk",
		ru = "Осмотреть багажник",
		fr = "Ouvrir le coffre",
	},
	trunk_ground_cash = {
		en = "Cash and money pots cannot be stored in a trunk",
		ru = "Наличные и копилки нельзя класть в багажник",
		fr = "Les espèces et les cagnottes ne peuvent pas être rangées dans un coffre",
	},
	trunk_instructions = {
		en = "Drop an item with Gravity Gun near car trunk to put it into storage",
		ru = "Чтобы поместить предмет в багажник отпустите его Гравипушкой сзади машины",
		fr = "Lâchez un objet avec le Gravity Gun près du coffre pour le stocker",
	},

	district_main = {
		en = "Financial district",
		ru = "Деловой район",
		fr = "Quartier financier",
	},
	district_second = {
		en = "Residential district",
		ru = "Жилой район",
		fr = "Quartier résidentiel",
	},
	district_industrial = {
		en = "Industrial district",
		ru = "Индустриальный район",
		fr = "Quartier industriel",
	},
	district_elite = {
		en = "Elite district",
		ru = "Элитный район",
		fr = "Quartier riche",
	},
	district_fishing = {
		en = "Coastal district",
		ru = "Прибрежный район",
		fr = "Littoral",
	},
	district_rcar = {
		en = "Rockford Ring Road",
		ru = "РКАД",
		fr = "Périphérique",
	},
	district_mountain = {
		en = "Mountains",
		ru = "Горы",
		fr = "Montagnes",
	},

	can_steal_cars_no = {
		en = "%s doesn't know how to steal cars. Only %s can do this.",
		ru = "%s не умеет взламывать автомобили. Такое могут только %s.",
		fr = "Le %s ne sait pas voler de véhicule. Seuls les %s peuvent faire cela.",
	},

	bus_popup = {
		en = "Take a bus ride: %s",
		ru = "Проезд на автобусе: %s",
		fr = "Faites un tour de bus : %s",
	},
	bus_wait = {
		en = "Wait %d seconds",
		ru = "Ожидайте %d секунд",
		fr = "Patientez %d secondes",
	},
	bus_reward = {
		en = "%s for completing a stop",
		ru = "%s за выполнение остановки",
		fr = "%s pour avoir effectué un arrêt",
	},
	bus_get_back = {
		en = "Get back to the point!",
		ru = "Вернитесь на точку!",
		fr = "Retournez à l'arrêt !",
	},

	bus_stops = {
		pier = {
			en = "Pier",
			ru = "Причал",
			fr = "Jetée",
		},
		village = {
			en = "Village",
			ru = "Деревня",
			fr = "Quartier riche",
		},
		apartments = {
			en = "Apartments",
			ru = "Апартаменты",
			fr = "Appartements",
		},
		supermarket = {
			en = "Supermarket",
			ru = "Супермаркет",
			fr = "Supermarché",
		},
		tavern = {
			en = "Tavern",
			ru = "Таверна",
			fr = "Taverne",
		},
		factories = {
			en = "Industrial Zone",
			ru = "Промзона",
			fr = "Zone industrielle",
		},
		club = {
			en = "Club",
			ru = "Клуб",
			fr = "Club",
		},
		theater = {
			en = "Theater",
			ru = "Театр",
			fr = "Théâtre",
		},
		pd = {
			en = "Police Department",
			ru = "Полицейский Участок",
			fr = "Poste de police",
		},
		medcenter = {
			en = "Medical Center",
			ru = "Медцентр",
			fr = "Centre médical",
		},
		cobsgm = {
			en = "Car Showroom",
			ru = "Автосалон",
			fr = "Concessionnaire",
		},
		shell = {
			en = "Gas Station",
			ru = "АЗС",
			fr = "Station essence",
		},
	},

	bus_lanes = {
		perspective = {
			en = "Perspective",
			ru = "Перспективная",
			fr = "Perspective",
		},
		distant = {
			en = "Distant",
			ru = "Дальняя",
			fr = "Distante",
		},
		ring = {
			en = "Ring Road",
			ru = "РКАД",
			fr = "Périphérique",
		},
		center = {
			en = "City Center",
			ru = "Центр",
			fr = "Centre ville",
		},
	},

	bus_announcer_next = {
		en = "Next stop is",
		ru = "Следующая остановка",
		fr = "Le prochain arrêt est",
	},
}

