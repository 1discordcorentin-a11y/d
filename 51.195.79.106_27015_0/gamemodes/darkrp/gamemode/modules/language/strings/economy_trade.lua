-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/language/strings/economy_trade.lua
return {

	-- Money things:
	ground_cash_limit = {
		en = "There are too many cash bundles on this map. Your money has not been deducted",
		ru = "На карте слишком много пачек денег. Деньги с вашего кошелька не списаны",
		fr = "Il y a trop de liasses sur cette carte. Votre portefeuille n’a pas été débité",
	},
	price = {
		en = "Price: %s%d",
		ru = "Цена: %s%d",
		fr = "Prix : %s%d",
	},
	priceTag = {
		en = "Price: %s",
		ru = "Цена: %s",
		fr = "Prix : %s",
	},
	has_given = {
		en = "%s has given you %s",
		ru = "%s дал вам %s",
		fr = "%s vous a donné %s",
	},
	you_gave_stranger = {
		en = "You gave a stranger %s",
		ru = "Вы передали незнакомцу %s",
		fr = "Vous avez donné %s à un inconnu",
	},
	you_gave = {
		en = "You gave %s %s",
		ru = "Вы дали %s %s",
		fr = "Vous avez donné à %s %s",
	},
	npc_killpay = {
		en = "%s for killing an NPC!",
		ru = "%s за убийство НИПа!",
		fr = "Vous recevez %s pour avoir tué un PNJ !",
	},
	profit = {
		en = "profit",
		ru = " дохода",
		fr = "bénéfice",
	},
	loss = {
		en = "loss",
		ru = "убыток",
		fr = "perte",
	},
	shop_car_resume_color = {
		en = "Retry order (%s)",
		ru = "Повторить заказ (%s)",
		fr = "Réessayer la commande (%s)",
	},
	wallet_transfer_failed = {
		en = "Cannot complete this transfer right now",
		ru = "Сейчас не удаётся выполнить перевод",
		fr = "Impossible d’effectuer ce virement pour le moment",
	},
	wallet_transfer_uncertain = {
		en = "The database did not confirm the transfer. Check both balances before trying again",
		ru = "База не подтвердила перевод. Перед повтором проверьте оба баланса",
		fr = "La base n’a pas confirmé le virement. Vérifiez les deux soldes avant de réessayer",
	},
	wallet_transfer_funds = {
		en = "Not enough money for this transfer",
		ru = "Недостаточно денег для перевода",
		fr = "Solde insuffisant pour ce virement",
	},
	wallet_group_stopped = {
		en = "Group payments stopped. Confirmed: %d of %d. %s",
		ru = "Выплаты группе остановлены. Подтверждено: %d из %d. %s",
		fr = "Virements au groupe interrompus. Confirmés : %d sur %d. %s",
	},

	-- backwards compatibility
	deducted_x = {
		en = "Deducted %s%d",
		ru = "Вычтено %s%d",
		fr = "Déduit %s%d",
	},
	need_x = {
		en = "Need %s%d",
		ru = "Нужно %s%d",
		fr = "Besoin de %s%d",
	},

	deducted_money = {
		en = "Deducted %s",
		ru = "Вычтено %s",
		fr = "Déduit de %s",
	},
	need_money = {
		en = "Need %s",
		ru = "Нужно %s",
		fr = "Besoin de %s",
	},

	payday_message = {
		en = "Payday! You received %s!",
		ru = "Зарплата! Вы получили %s!",
		fr = "Jour de paie ! Vous recevez %s !",
	},
	payday_unemployed = {
		en = "You received no salary because you are unemployed!",
		ru = "Вы безработный и вы не получаете зарплату!",
		fr = "Vous n'avez pas reçu de salaire, car vous êtes au chômage !",
	},
	payday_missed = {
		en = "Pay day missed! (You're Arrested)",
		ru = "Получка пропущена! (Вы под арестом)",
		fr = "Paie non reçue, car vous êtes en prison !",
	},

	property_tax = {
		en = "Property tax! %s",
		ru = "Налог на собственность! %s",
		fr = "Taxes de propriété payées, elles vous ont coûté %s",
	},
	property_tax_cant_afford = {
		en = "You couldn't pay the taxes! Your property has been taken away from you!",
		ru = "Вы не смогли уплатить налоги! Ваша собственность отобрана у вас!",
		fr = "Vous ne pouvez payer les taxes de propriété, votre propriété a été saisie !",
	},
	taxday = {
		en = "Tax Day! %s%% of your income was taken!",
		ru = "День налогов! Вычтено %s%% из вашей прибыли!",
		fr = "Jour de taxes ! %s%% de vos revenus ont été pris",
	},

	found_cheque = {
		en = "You have found %s%s in a cheque made out to you from %s.",
		ru = "Вы нашли %s%s в чеке, выписанном вам от %s.",
		fr = "Vous avez trouvé %s%s d'un chèque à votre nom, de la part de %s.",
	},
	cheque_details = {
		en = "This cheque is made out to %s.",
		ru = "Этот чек выписан %s.",
		fr = "Ce chèque est à l'ordre de %s.",
	},
	cheque_torn = {
		en = "You have torn up the cheque.",
		ru = "Вы разорвали чек.",
		fr = "Vous avez déchiré le chèque.",
	},
	cheque_pay = {
		en = "Pay: %s",
		ru = "Уплата: %s",
		fr = "Montant : %s",
	},
	signed = {
		en = "Signed: %s",
		ru = "Подпись: %s",
		fr = "Signé par : %s",
	},

	found_cash = {
		en = "You have found %s%d!",
		ru = "Вы нашли %s%d!",
		fr = "Vous avez trouvé %s%d !",
	},
	found_money = {
		en = "You have found %s!",
		ru = "Вы нашли %s!",
		fr = "Vous avez trouvé %s !",
	},

	owner_poor = {
		en = "The %s owner is too poor to subsidize this sale!",
		ru = "Владелец %s слишком беден чтобы субсидировать эту продажу!",
		fr = "Le propriétaire %s est trop pauvre pour subventionner cette vente !",
	},
	money_printer = {
		en = "Money Printer",
		ru = "Денежный принтер",
		fr = "Imprimante à argent",
	},
	counterfeit_money = {
		en = "Counterfeit money",
		ru = "Фальшивые деньги",
		fr = "Fausse monnaie",
	},
	dealer_bills_payout = {
		en = "You receive: %s",
		ru = "К получению: %s",
		fr = "Vous recevez : %s",
	},
	printer_bills_collected = {
		en = "Placed %s in counterfeit money in your pocket",
		ru = "В карман помещено %s фальшивыми деньгами",
		fr = "%s en fausse monnaie ont été placés dans votre poche",
	},
	printer_bills_full = {
		en = "No room for counterfeit money in your pocket",
		ru = "В кармане нет места для фальшивых денег",
		fr = "Votre poche n'a pas de place pour la fausse monnaie",
	},
	sold_counterfeit_money = {
		en = "You exchanged counterfeit money for %s!",
		ru = "Вы обменяли фальшивые деньги на %s!",
		fr = "Vous avez échangé de la fausse monnaie contre %s !",
	},

	money_printer_exploded = {
		en = "Your money printer has exploded!",
		ru = "Ваш денежный принтер взорвался!",
		fr = "Votre imprimante à argent a explosé !",
	},
	money_printer_overheating = {
		en = "Your money printer is overheating!",
		ru = "Ваш денежный принтер перегревается!",
		fr = "Votre imprimante à argent est en surchauffe !",
	},
	cant_afford = {
		en = "You cannot afford this %s",
		ru = "Вы не можете позволить себе %s",
		fr = "Vous ne pouvez pas vous permettre de %s",
	},
	you_bought_x = {
		en = "You have bought %s for %s%d.",
		ru = "Вы купили %s за %s%d.",
		fr = "Vous avez acheté %s pour %s%d.",
	},
	you_bought = {
		en = "You have bought %s for %s.",
		ru = "Вы купили %s за %s.",
		fr = "Vous avez acheté %s pour %s.",
	},
	you_received_x = {
		en = "You have received %s for %s.",
		ru = "Вы получили %s за %s.",
		fr = "Vous avez reçu %s pour %s.",
	},

	not_allowed_to_purchase = {
		en = "You are not allowed to purchase this item.",
		ru = "Вам нельзя купить этот предмет.",
		fr = "Vous n'êtes pas autorisé à acheter cet objet.",
	},

	-- The lottery
	lottery_started = {
		en = "There is a lottery! Participate for %s%d?",
		ru = "Проводится лотерея! Участвовать за %s%d?",
		fr = "Une loterie a débuté ! Souhaitez-vous y participer pour %s%d ?",
	},
	lottery_has_started = {
		en = "There is a lottery! Participate for %s?",
		ru = "Проводится лотерея! Участвовать за %s?",
		fr = "Une loterie a débuté ! Souhaitez-vous y participer pour %s ?",
	},
	lottery_entered = {
		en = "You entered the lottery for %s",
		ru = "Вы участвуете в лотерее за %s",
		fr = "Vous avez participé à la loterie pour %s",
	},
	lottery_not_entered = {
		en = "%s did not enter the lottery",
		ru = "%s не участвует в лотерее",
		fr = "%s n'a pas participé à la loterie",
	},
	lottery_noone_entered = {
		en = "No-one has entered the lottery",
		ru = "Никто не участвовал в лотерее",
		fr = "Personne n'a participé à la loterie !",
	},
	lottery_won = {
		en = "%s has won the lottery! He has won %s",
		ru = "%s выиграл %s в лотерее!",
		fr = "%s a remporté la loterie ! Il a gagné %s",
	},
	lottery_you_won = {
		en = "You won the lottery!",
		ru = "Вы победили в лотерее!",
		fr = "Vous avez remporté la loterie !",
	},
	lottery_msg = {
		en = "Lottery %s has started",
		ru = "Запущена лотерея на %s",
		fr = "La loterie %s a été lancée",
	},

	-- Hitmenu
	hit = {
		en = "hit",
		ru = "заказ",
		fr = "cible",
	},
	hitman = {
		en = "Hitman",
		ru = "Заказной убийца",
		fr = "Mercenaire",
	},
	current_hit = {
		en = "Hit: %s",
		ru = "Заказ: %s",
		fr = "Cible : %s",
	},
	cannot_request_hit = {
		en = "Cannot request hit! %s",
		ru = "Невозможно сделать заказ! %s",
		fr = "Impossible de demander un assassinat ! %s",
	},
	hitmenu_request = {
		en = "Request",
		ru = "Заказать",
		fr = "Requête",
	},
	player_not_hitman = {
		en = "This player is not a hitman!",
		ru = "Этот игрок не убийца по заказу!",
		fr = "Cette personne n'est pas un mercenaire !",
	},
	distance_too_big = {
		en = "Distance too big.",
		ru = "Слишком большое расстояние.",
		fr = "La distance est trop élevée.",
	},
	hitman_no_suicide = {
		en = "The hitman won't kill himself.",
		ru = "Убийца не может убить себя.",
		fr = "Le mercenaire ne peut se tuer lui même.",
	},
	hitman_no_self_order = {
		en = "A hitman cannot order a hit for himself.",
		ru = "Убийца не может получить заказ от себя же.",
		fr = "Un mercenaire ne peut accepter une demande d'assassinat contre lui même !",
	},
	hitman_already_has_hit = {
		en = "The hitman already has a hit ongoing.",
		ru = "Убийца уже имеет заказ.",
		fr = "Le mercenaire a déjà une cible.",
	},
	price_too_low = {
		en = "Price too low!",
		ru = "Цена слишком низкая!",
		fr = "Prix trop faible !",
	},
	hit_target_recently_killed_by_hit = {
		en = "The target was recently killed by a hit,",
		ru = "Цель была ранее убита по заказу,",
		fr = "La cible a été tuée par un mercenaire trop récemment.",
	},
	customer_recently_bought_hit = {
		en = "The customer has recently requested a hit.",
		ru = "Заказчик сделал заказ ранее.",
		fr = "Le client a déjà fait une demande d'assassinat récemment.",
	},
	accept_hit_question = {
		en = "Accept hit from %s\nregarding %s for %s%d?",
		ru = "Принять заказ от %s\nв отношении %s за %s%d?",
		fr = "%s vous demande de tuer %s\npour %s%d.",
	},
	accept_hit_request = {
		en = "Accept hit from %s\nregarding %s for %s?",
		ru = "Принять заказ от %s\nв отношении %s for %s?",
		fr = "%s vous demande de tuer %s\npour %s.",
	},
	hit_requested = {
		en = "Hit requested!",
		ru = "Заказ сделан!",
		fr = "Cible demandée !",
	},
	hit_aborted = {
		en = "Hit aborted! %s",
		ru = "Заказ прерван! %s",
		fr = "Cible abandonnée ! %s",
	},
	hit_accepted = {
		en = "Hit accepted!",
		ru = "Заказ принят!",
		fr = "Cible acceptée !",
	},
	hit_declined = {
		en = "The hitman declined the hit!",
		ru = "Убийца отклонил заказ!",
		fr = "Le mercenaire a refusé l'assassinat de cette personne !",
	},
	hitman_left_server = {
		en = "The hitman has left the server!",
		ru = "Убийца покинул сервер!",
		fr = "Le mercenaire a quitté la ville !",
	},
	customer_left_server = {
		en = "The customer has left the server!",
		ru = "Заказчик покинул сервер!",
		fr = "Le client a quitté la ville !",
	},
	target_left_server = {
		en = "The target has left the server!",
		ru = "Цель покинула сервер!",
		fr = "La cible a quitté la ville !",
	},
	hit_price_set_to_x = {
		en = "Hit price set to %s%d.",
		ru = "Цена на заказ установлена в %s%d.",
		fr = "Le prix du mercenaire a été fixé à %s%d.",
	},
	hit_price_set = {
		en = "Hit price set to %s.",
		ru = "Цена на заказ установлена в %s.",
		fr = "Le prix du mercenaire a été fixé à %s.",
	},
	hit_complete = {
		en = "Hit by %s complete!",
		ru = "Заказ у %s выполнен!",
		fr = "La cible de %s a bien été assassinée !",
	},
	hitman_died = {
		en = "The hitman died!",
		ru = "Заказной убийца умер!",
		fr = "Le mercenaire est décédé !",
	},
	target_died = {
		en = "The target has died!",
		ru = "Цель умерла!",
		fr = "La cible est décédée !",
	},
	hitman_arrested = {
		en = "The hitman was arrested!",
		ru = "Заказной убийца был арестован!",
		fr = "Le mercenaire a été arrêté par la police !",
	},
	hitman_changed_team = {
		en = "The hitman changed team!",
		ru = "Заказной убийца сменил команду!",
		fr = "Le mercenaire a changé de métier !",
	},
	x_had_hit_ordered_by_y = {
		en = "%s had an active hit ordered by %s",
		ru = "%s имел действующий заказ от %s",
		fr = "%s a une cible à tuer, requête par %s",
	},

	-- Hits
	hit_errors = {
		no_access = {
			en = "no access",
			ru = "нет доступа",
			fr = "pas d'accès",
		},
		not_found = {
			en = "contract not found",
			ru = "заказ не найден",
			fr = "contrat non trouvé",
		},
		same_request = {
			en = "contract is similar to existing",
			ru = "заказ слишком похож на существующий",
			fr = "contrat similaire à celui existant",
		},
		same_subscribe = {
			en = "you are already tracking this target",
			ru = "вы уже отслеживаете эту цель",
			fr = "vous suivez déjà cette cible",
		},
		cant_subscribe = {
			en = "this target is unavailable",
			ru = "эта цель недоступна",
			fr = "cette cible est indisponible",
		},
		too_many = {
			en = "you are already tracking 3 targets",
			ru = "вы уже отслеживаете 3 цели",
			fr = "vous suivez déjà 3 cibles",
		},
		bad_reward = {
			en = "reward doesn't meet requirements",
			ru = "вознаграждение не прошло проверку",
			fr = "la récompense ne répond pas aux exigences",
		},
		cant_afford = {
			en = "not enough money",
			ru = "недостаточно денег",
			fr = "pas assez d'argent",
		},
		no_clients = {
			en = "clients cancelled contract",
			ru = "клиенты отменили заказ",
			fr = "les clients ont annulé le contrat",
		},
		victim_left = {
			en = "victim left the city",
			ru = "жертва покинула город",
			fr = "la victime a quitté la ville",
		},
		victim_changed_team = {
			en = "victim changed their profession and contract's minimal reward has increased",
			ru = "жертва сменила профессию и минимальная цена заказа повысилась",
			fr = "la victime a changé de métier et la récompense minimale du contrat a été augmentée",
		},
		victim_cooldown = {
			en = "this target has already been eliminated by a recent contract, please wait %s",
			ru = "эта цель уже была устранена недавним заказом, подождите %s",
			fr = "la victime a déjà été éliminée par un contrat récent, veuillez patienter %s",
		},
	},

	sanity_wanted = {
		en = "Repeated violent crime",
		ru = "Систематическое насилие",
		fr = "Violences répétées",
	},
	sanity_government_blocked = {
		en = "Your Insanity must be below %d to join public service",
		ru = "Для поступления на госслужбу уровень безумия должен быть ниже %d",
		fr = "Pour entrer dans la fonction publique, votre niveau de folie doit être inférieur à %d",
	},
	sanity_scores = {
		en = "Insanity: %d\nBad Reputation: %d",
		ru = "Безумие: %d\nДурная репутация: %d",
		fr = "Folie : %d\nMauvaise réputation : %d",
	},
	sanity_officer = {en = "Insanity: %d", ru = "Безумие: %d", fr = "Folie : %d"},
	sanity_revenge = {en = "Revenge: %d min", ru = "Месть: %d мин", fr = "Vengeance : %d min"},
	sanity_board = {
		en = "Top 3 · Open contracts",
		ru = "Топ-3 · Общие заказы",
		fr = "Top 3 · Contrats ouverts",
	},
	sanity_board_hint = {
		en = "The higher the target's Bad Reputation, the larger the reward. Gang members earn for their boss.",
		ru = "Чем больше у цели очков дурной репутации, тем выше награда. За работу сообщников деньги получает глава банды.",
		fr = "Plus la cible cumule de points de mauvaise réputation, plus la prime augmente. Le chef touche les primes de son gang.",
	},
	sanity_board_hobo = {
		en = "As a hobo, only melee kills count for both player contracts and the top 3.",
		ru = "Бомжу засчитываются только убийства в ближнем бою. Это правило действует и для Топ-3, и для заказов игроков.",
		fr = "Pour les SDF, seules les éliminations au corps à corps comptent pour les contrats et le top 3.",
	},
	delivery_bag_name = {en = "Sealed parcel", ru = "Опечатанный мешок", fr = "Colis scellé"},
	delivery_finish_first = {
		en = "Hand over your parcel before changing jobs",
		ru = "Перед сменой профессии сдайте посылку",
		fr = "Remettez le colis avant de changer de métier",
	},
	delivery_unavailable = {
		en = "Action unavailable. Check the order and your distance to the handover point",
		ru = "Действие недоступно. Проверьте статус заказа и расстояние до места передачи",
		fr = "Action indisponible. Vérifiez le statut de la commande et la distance au lieu de remise",
	},
	delivery_one_order = {
		en = "You already have a parcel on order",
		ru = "Вы уже ожидаете одну посылку",
		fr = "Vous attendez déjà un colis",
	},
	delivery_posted = {
		en = "Payment received. Your delivery is on the contract board",
		ru = "Оплата прошла. Доставка появилась на доске заказов",
		fr = "Paiement reçu. La livraison figure au tableau des contrats",
	},
	delivery_reserved = {
		en = "A courier has reserved your parcel",
		ru = "Курьер забронировал вашу посылку",
		fr = "Un coursier a réservé votre colis",
	},
	delivery_in_transit = {
		en = "Meet the courier at the destination. Open the parcel under Criminal Services → My Contracts",
		ru = "Встретьте курьера в точке доставки. Вскройте посылку в разделе «Криминальные услуги» → «Мои заказы»",
		fr = "Rejoignez le livreur à destination. Ouvrez le colis dans Services criminels → Mes contrats",
	},
	delivery_opened = {en = "Goods added to your pocket", ru = "Товар у вас в кармане", fr = "Articles ajoutés à votre poche"},
	delivery_paid = {
		en = "The buyer opened the parcel. You earned the full delivery fee",
		ru = "Покупатель вскрыл посылку. Вам причитается вся стоимость доставки",
		fr = "Le client a ouvert le colis. Vous gagnez la totalité des frais de livraison",
	},
	delivery_lost = {
		en = "Parcel lost. You cannot reserve deliveries for 15 minutes",
		ru = "Посылка потеряна. Следующую доставку можно взять через 15 минут",
		fr = "Colis perdu. Vous ne pourrez pas réserver de livraison pendant 15 minutes",
	},
	delivery_dropped = {
		en = "Your parcel was dropped. A refund is due once it is recycled",
		ru = "Вашу посылку потеряли. После переработки вы получите частичный возврат",
		fr = "Votre colis a été perdu. Vous serez partiellement remboursé après son recyclage",
	},
	delivery_intercepted = {
		en = "Parcel intercepted. Check the contract board for recycling points",
		ru = "Посылка перехвачена. Места переработки указаны на доске заказов",
		fr = "Colis intercepté. Consultez les points de recyclage sur le tableau des contrats",
	},
	delivery_processed = {
		en = "Parcel recycled. You earned half the delivery fee",
		ru = "Мешок переработан. Ваша награда составляет половину стоимости доставки",
		fr = "Colis recyclé. Vous gagnez la moitié des frais de livraison",
	},
	delivery_refunded = {
		en = "Parcel recycled. Refund: 90%% of the goods price plus half the delivery fee",
		ru = "Посылка переработана. Вам вернут 90%% цены товара и половину стоимости доставки",
		fr = "Colis recyclé. Remboursement : 90 %% du prix des articles et la moitié des frais de livraison",
	},
	delivery_cancelled = {
		en = "Delivery cancelled. The buyer gets a full refund",
		ru = "Доставка отменена. Покупателю вернут всю сумму",
		fr = "Livraison annulée. Le client sera intégralement remboursé",
	},
	delivery_buyer_left = {
		en = "Buyer disconnected. Recycle the bag at the police station or the black market for half the fee",
		ru = "Покупатель вышел. Сдайте мешок в участке или нелегальному торговцу за половину стоимости доставки",
		fr = "Client déconnecté. Déposez le colis au commissariat ou au marché noir pour la moitié des frais",
	},
	delivery_illegal = {
		en = "Search: the carrier has contraband in a sealed parcel",
		ru = "Досмотр: у перевозчика обнаружен нелегальный груз в опечатанном мешке",
		fr = "Fouille : le porteur transporte des articles illégaux dans un colis scellé",
	},
	delivery_legal = {
		en = "Search: no contraband found in the sealed parcel",
		ru = "Досмотр: в опечатанном мешке нет запрещённых товаров",
		fr = "Fouille : aucun article illégal dans le colis scellé",
	},
	hits_paid_title = {
		en = "Player contracts",
		ru = "Заказы игроков",
		fr = "Contrats des joueurs",
	},
	hits_menu_subscriptions_title = {
		en = "Contract board",
		ru = "Доска заказов",
		fr = "Tableau des contrats",
	},
	hits_menu_subscriptions_hint = {
		en = "Hit and vehicle contracts are open to all eligible players. The first to finish earns the reward.\nYou can track up to 3 targets. Tracking is optional and does not reserve a contract.",
		ru = "Заказы на убийство и угон общие. Награду получает тот, кто первым выполнит заказ.\nМожно отслеживать до 3 целей. Отслеживание не даёт брони и не влияет на выплату.",
		fr = "Les contrats d’assassinat et de vol de véhicule sont ouverts à tous les exécutants autorisés. Le premier à terminer touche la prime.\nVous pouvez suivre jusqu’à 3 cibles. Le suivi est facultatif et ne réserve pas le contrat.",
	},
	parcel_board_hint = {
		en = "Only one courier can reserve each delivery.",
		ru = "Каждую доставку может забронировать только один курьер.",
		fr = "Un seul coursier peut réserver chaque livraison.",
	},
	hits_menu_subscriptions_empty = {
		en = "There's no contracts yet, watch for notifications.",
		ru = "Сейчас заказов нет, следите за уведомлениями.",
		fr = "Aucun contrat disponible, soyez réactifs à vos notifications.",
	},
	hits_menu_subscriptions_subscribe = {
		en = "Track",
		ru = "Отслеживать",
		fr = "Suivre",
	},
	hits_menu_subscriptions_unsubscribe = {
		en = "Stop tracking",
		ru = "Не отслеживать",
		fr = "Ne plus suivre",
	},

	hits_menu_makehit_title = {
		en = "Order Mercenary Services",
		ru = "Заказать услуги наёмника",
		fr = "Services mercenaires",
	},
	hits_menu_makehit_target = {
		en = "Target",
		ru = "Цель",
		fr = "Cible",
	},
	hits_menu_makehit_reason = {
		en = "Reason",
		ru = "Причина",
		fr = "Raison",
	},
	hits_menu_makehit_reason_hint = {
		en = "Explain the reason for your request.\nA contract kill gives the hitman half the usual Insanity points.",
		ru = "Укажите причину заказа.\nЗа убийство по заказу исполнитель получает вдвое меньше очков безумия.",
		fr = "Précisez le motif du contrat.\nPour un meurtre sous contrat, le tueur reçoit deux fois moins de points de folie.",
	},
	hits_menu_makehit_reward = {
		en = "Reward",
		ru = "Вознаграждение",
		fr = "Récompense",
	},
	hits_menu_makehit_reward_minam = {
		en = "Minimal amount: %s. Higher reward makes your contract more likely to be completed soon.",
		ru = "Минимальная сумма: %s. Чем больше награда, тем охотнее работа будет выполнена.",
		fr = "Montant minimal : %s. Une récompense élevée rend votre contrat plus susceptible d'être effectué.",
	},
	hits_menu_makehit_reward_job = {
		en = " (depends on victim's job)",
		ru = " (обусловлена профессией жертвы)",
		fr = " (varie selon le métier de la victime)",
	},
	hits_menu_makehit_submit = {
		en = "Make a hit!",
		ru = "Заказать!",
		fr = "Commander le meurtre !",
	},

	hits_menu_ctrlhit_title = {
		en = "My Contracts",
		ru = "Мои заказы",
		fr = "Mes contrats",
	},
	hits_menu_ctrlhit_empty = {
		en = "You have no active orders. Request a hit or a vehicle here.",
		ru = "У вас нет активных заказов. Здесь можно нанять исполнителя или заказать авто.",
		fr = "Aucune commande en cours. Engagez un mercenaire ou commandez un véhicule ici.",
	},
	parcel_order_hint = {
		en = "Order deliveries by phone or at a shop.",
		ru = "Доставку можно оформить по телефону или у торговца.",
		fr = "Commandez une livraison par téléphone ou en boutique.",
	},
	parcel_paused = {
		en = "New deliveries are temporarily unavailable",
		ru = "Приём заказов на доставку временно приостановлен",
		fr = "Les nouvelles livraisons sont temporairement suspendues",
	},
	parcel_paused_refund = {
		en = "Deliveries are paused. Cancel this order for a full refund.",
		ru = "Доставка приостановлена. Отмените заказ, чтобы вернуть всю сумму.",
		fr = "Les livraisons sont suspendues. Annulez la commande pour être intégralement remboursé.",
	},
	hits_menu_ctrlhit_empty_makeone = {
		en = "Choose a service",
		ru = "Выбрать услугу",
		fr = "Choisir un service",
	},

	hits_msg_created = {
		en = "%s was created!",
		ru = "%s создан!",
		fr = "%s a été créé !",
	},
	hits_msg_new_available = {
		en = "%s is now available!",
		ru = "Доступен %s",
		fr = "%s est maintenant disponible !",
	},
	hits_msg_create_fail = {
		en = "Couldn't create contract, %s",
		ru = "Не удалось создать заказ, %s",
		fr = "Échec lors de la création du contrat, %s",
	},
	hits_msg_removed = {
		en = "%s was removed!",
		ru = "%s удалён!",
		fr = "%s a été supprimé !",
	},
	hits_msg_remove_fail = {
		en = "Couldn't remove contract, %s",
		ru = "Не удалось удалить заказ, %s",
		fr = "Échec lors de la suppression du contrat, %s",
	},
	hits_msg_subscribed = {
		en = "Now tracking: %s",
		ru = "Вы отслеживаете: %s",
		fr = "Suivi activé : %s",
	},
	hits_msg_subscribed_boss = {
		en = "Your gang boss is tracking: %s",
		ru = "Глава банды отслеживает: %s",
		fr = "Le chef de gang suit désormais : %s",
	},
	hits_msg_subscribe_fail = {
		en = "Could not track the target: %s",
		ru = "Не удалось начать отслеживание: %s",
		fr = "Impossible de suivre la cible : %s",
	},
	hits_msg_unsubbed = {
		en = "Stopped tracking: %s",
		ru = "Вы больше не отслеживаете: %s",
		fr = "Suivi désactivé : %s",
	},
	hits_msg_unsubbed_boss = {
		en = "Your gang boss stopped tracking: %s",
		ru = "Глава банды больше не отслеживает: %s",
		fr = "Le chef de gang ne suit plus : %s",
	},
	hits_msg_unsub_fail = {
		en = "Could not stop tracking the target: %s",
		ru = "Не удалось прекратить отслеживание: %s",
		fr = "Impossible d’arrêter le suivi de la cible : %s",
	},
	hit_msg_completed_client = {
		en = "%s has been completed!",
		ru = "%s выполнен!",
		fr = "%s a été effectué !",
	},
	hit_msg_completed_for = {
		en = "%s completed for %s!",
		ru = "%s выполнен для %s!",
		fr = "%s effectué pour %s !",
	},
	hit_msg_completed_for_boss = {
		en = "%s completed %s! You gain %s",
		ru = "%s выполнил %s! Вы получили %s",
		fr = "%s a effectué %s ! Vous remportez %s",
	},
	hit_msg_completed = {
		en = "%s is complete! You gain %s",
		ru = "%s выполнен! Вы получили %s",
		fr = "%s est effectué ! Vous remportez %s",
	},
	hit_msg_aborted = {
		en = "%s was cancelled, %s",
		ru = "%s отменён, %s",
		fr = "%s a été annulé, %s",
	},
	hit_msg_finished_by_other = {
		en = "%s was finished by other mercenary!",
		ru = "%s был выполнен другим наёмником!",
		fr = "%s a été complété par un autre mercenaire !",
	},
	hits_msg_need_target = {
		en = "Pick a target!",
		ru = "Выберите цель!",
		fr = "Sélectionnez une cible !",
	},
	hits_msg_need_reason = {
		en = "Specify a reason!",
		ru = "Укажите причину!",
		fr = "Précisez une raison !",
	},
	hits_msg_cop_fail = {
		en = "Fail, police killed mercenary with necessary clues",
		ru = "Провал, полиция убила наёмника с уликами",
		fr = "Échec, la police a tué le mercenaire avec les indices nécessaires",
	},
	hits_msg_cop_success = {
		en = "Success! Police has arrested mercenary. Conducting search for clients!",
		ru = "Отлично! Полиция арестовала наёмника. Ведётся поиск заказчиков!",
		fr = "Succès ! La police a arrêté le mercenaire. Recherche des clients en cours !",
	},
	hits_msg_cop_found = {
		en = "Customers of crime were found, arrest them!",
		ru = "Заказчики преступления были обнаружены, арестуйте их!",
		fr = "Les clients du crime ont été trouvés, arrêtez-les !",
	},
	hits_msg_you_dead = {
		en = "You were killed on contract!",
		ru = "Вас убили по заказу!",
		fr = "Vous avez été tué sous contrat !",
	},

	hit_selfdesc_kill = {
		en = "Contract to eliminate %s",
		ru = "Заказ на убийство %s",
		fr = "Contrat pour éliminer %s",
	},
	hit_selfdescobj_kill = {
		en = "Eliminate %s",
		ru = "Убить %s",
		fr = "Éliminer %s",
	},

	hit_letter_title = {
		en = "Hit list",
		ru = "Список заказов",
		fr = "Liste de cibles",
	},

	dealer_title = {
		en = "Criminal Services",
		ru = "Криминальные услуги",
		fr = "Services criminels",
	},
	dealer_buy_printer = {
		en = "Purchase Printer",
		ru = "Купить принтер",
		fr = "Acheter une imprimante",
	},

	hits_hud_target = {
		en = "Targets",
		ru = "Цели",
		fr = "Cibles",
	},
	hits_hud_hint = {
		en = "More targets you can track: %d of %d available",
		ru = "Можно добавить в отслеживание: %d из %d доступных целей",
		fr = "Cibles à ajouter au suivi : %d sur %d disponibles",
	},

	hits_wanted_reason = {
		en = "Customer of crime",
		ru = "Заказчик убийства",
		fr = "Client du crime",
	},

	dealer_sellgoods = {
		en = "Sell Illegal Goods",
		ru = "Сбыть нелегал",
		fr = "Vendre des biens illégaux",
	},
	sold_x_goods = {
		en = "You have sold %d goods for %s!",
		ru = "Вы сбыли %d товаров за %s!",
		fr = "Vous avez vendu %d biens pour %s !",
	},
	goods_onlygang = {
		en = "Only mobsters can sell illegal goods!",
		ru = "Сбывать нелегал могут только бандиты",
		fr = "Only mobsters can sell illegal goods!",
	},

	-- Shops
	shop_warehouse = {
		en = "Shop warehouse",
		ru = "Склад магазина",
		fr = "Entrepôt du magasin",
	},
	shop_warehouse_match_pending = {
		en = "Your warehouse is temporarily inside a minigame arena",
		ru = "Склад временно недоступен: на его территории проходит мини-игра",
		fr = "Votre entrepôt est temporairement dans une arène de mini-jeu",
	},
	shop_warehouse_resources = {
		en = "Resources: %s / %s RES",
		ru = "Ресурсы: %s / %s RES",
		fr = "Ressources : %s / %s RES",
	},
	cargo_stock_weight = {
		en = "Goods in stock: %s / %s kg", ru = "Товары на складе: %s / %s кг", fr = "Marchandises en stock : %s / %s kg",
	},
	stock_shop_unavailable = {
		en = "The seller or their warehouse is unavailable",
		ru = "Продавец или его склад недоступен",
		fr = "Le vendeur ou son entrepôt est indisponible",
	},
	stock_shop_near_shelf = {
		en = "Return to your trading area to change prices",
		ru = "Вернитесь в свою торговую зону, чтобы изменить цены",
		fr = "Retournez dans votre zone de vente pour changer les prix",
	},
	cargo_warehouse_full = {
		en = "Not enough warehouse space, including incoming cargo", ru = "На складе не хватает места с учётом груза в пути", fr = "Place insuffisante en comptant les livraisons en cours",
	},
	cargo_pickup_hint = {
		en = "Lift the pallet with the gravity gun. Touch it to your warehouse shelf to unload.",
		ru = "Возьмите палету гравипушкой. Для разгрузки коснитесь палетой своего стеллажа.",
		fr = "Prenez la palette au pistolet antigravité. Touchez votre étagère avec la palette pour la décharger.",
	},
	cargo_received = {
		en = "%s: received %s, now in stock: %s", ru = "%s: принято %s, теперь на складе: %s", fr = "%s : quantité reçue : %s, en stock : %s",
	},
	preorder_notice_price_changed = {
		en = "The unit price has changed. Request a new quote", ru = "Цена изменилась. Оформите новый запрос", fr = "Le prix unitaire a changé. Faites une nouvelle demande",
	},
	preorder_notice_pending = {
		en = "Preorder #%s (%s × %s) is awaiting acceptance", ru = "Предзаказ №%s (%s × %s) ожидает подтверждения", fr = "Précommande nº %s (%s × %s) en attente de confirmation",
	},
	preorder_notice_accepted = {
		en = "Preorder #%s (%s × %s) accepted", ru = "Предзаказ №%s (%s × %s) принят", fr = "Précommande nº %s (%s × %s) acceptée",
	},
	preorder_notice_ready = {
		en = "Preorder #%s (%s × %s) is ready for pickup", ru = "Предзаказ №%s (%s × %s) готов к выдаче", fr = "Précommande nº %s (%s × %s) prête à retirer",
	},
	preorder_notice_expired = {
		en = "Preorder #%s (%s × %s) expired", ru = "Срок предзаказа №%s (%s × %s) истёк", fr = "Précommande nº %s (%s × %s) expirée",
	},
	preorder_notice_cancelled = {
		en = "Preorder #%s (%s × %s) cancelled", ru = "Предзаказ №%s (%s × %s) отменён", fr = "Précommande nº %s (%s × %s) annulée",
	},
	preorder_notice_collected = {
		en = "Preorder #%s (%s × %s) collected", ru = "Предзаказ №%s (%s × %s) выдан", fr = "Précommande nº %s (%s × %s) retirée",
	},
	cargo_cart_received = {
		en = "Pallet unloaded. Units received: %s; distinct products: %s",
		ru = "Палета разгружена. Принято единиц: %s, наименований: %s",
		fr = "Palette déchargée. Unités reçues : %s ; produits distincts : %s",
	},
	place_warehouse = {
		en = "Place warehouse",
		ru = "Разместить склад",
		fr = "Installer un entrepôt",
	},
	remove_warehouse = {
		en = "Remove warehouse",
		ru = "Убрать склад",
		fr = "Retirer l'entrepôt",
	},
	shop_hint_warehouse = {
		en = "Place a warehouse on property you own or co-own.\nUse the Place warehouse button in the F menu.",
		ru = "Разместите склад на своей или совместной собственности.\nИспользуйте кнопку Разместить склад в меню F.",
		fr = "Installez un entrepôt sur votre propriété ou copropriété.\nUtilisez Installer un entrepôt dans le menu F.",
	},
	shop_hint_return = {
		en = "Return to your shop to start trading.",
		ru = "Вернитесь в свой магазин для начала торговли.",
		fr = "Retournez dans votre magasin pour commencer à vendre.",
	},
	shop_invalid_job = {
		en = "This job cannot trade.",
		ru = "Эта профессия не может торговать.",
		fr = "Ce métier ne permet pas de vendre.",
	},
	shop_warehouse_not_owner = {
		en = "This is not your warehouse.",
		ru = "Это не ваш склад.",
		fr = "Cet entrepôt ne vous appartient pas.",
	},
	shop_warehouse_access_lost = {
		en = "You have lost access to the warehouse property.",
		ru = "Вы потеряли доступ к собственности склада.",
		fr = "Vous avez perdu l'accès à la propriété de l'entrepôt.",
	},
	shop_warehouse_destroyed = {
		en = "The warehouse has been destroyed. Place a new warehouse.",
		ru = "Склад разрушен. Разместите новый склад.",
		fr = "L'entrepôt a été détruit. Installez un nouvel entrepôt.",
	},
	shop_warehouse_robbery_start = {
		en = "Someone is trying to rob your warehouse.",
		ru = "Ваш склад пытаются ограбить.",
		fr = "Quelqu'un tente de cambrioler votre entrepôt.",
	},
	shop_warehouse_robbery_success = {
		en = "Stolen: %s × %d", ru = "Добыча: %s × %d", fr = "Butin : %s × %d",
	},
	shop_warehouse_robbed = {
		en = "Stolen from your warehouse: %s × %d. Place the RFID-tagged goods against your warehouse shelf to return them",
		ru = "С вашего склада украли: %s × %d. Чтобы вернуть товар с RFID-меткой, прислоните его к стеллажу своего склада",
		fr = "Vol dans votre entrepôt : %s × %d. Pour remettre les articles en stock, placez ceux qui portent votre étiquette RFID contre votre étagère",
	},
	stock_rfid_own = {
		en = "RFID: from your warehouse × %d", ru = "RFID: с вашего склада × %d", fr = "RFID : de votre entrepôt × %d",
	},
	stock_rfid_returned = {
		en = "Returned to your warehouse: %d", ru = "Возвращено на ваш склад: %d шт.", fr = "Quantité remise en stock : %d",
	},
	stock_rfid_return_denied = {
		en = "Return refused. The shelf only accepts goods marked ‘RFID: from your warehouse’",
		ru = "Стеллаж не принял товар. Для возврата нужна метка «RFID: с вашего склада»",
		fr = "Retour refusé. L’étagère n’accepte que les articles marqués « RFID : de votre entrepôt »",
	},
	stock_delivery_unavailable = {
		en = "The order could not be saved for the selected destinations. Nothing was issued",
		ru = "Не удалось сохранить заказ для выбранных мест выдачи. Товары не выданы",
		fr = "Impossible de sauvegarder la commande pour les destinations choisies. Aucun article n’a été remis",
	},
	stock_floor_blocked = {
		en = "No clear floor space around the shelf. Clear a spot or choose another destination",
		ru = "Вокруг стеллажа нет свободного места на полу. Освободите место или выберите другое место выдачи",
		fr = "Pas de place au sol autour de l’étagère. Libérez un emplacement ou choisissez une autre destination",
	},
	stock_trunk_not_persistent = {
		en = "Choose another destination: this vehicle has no permanent garage record",
		ru = "Выберите другое место выдачи: эта машина не числится в постоянном гараже",
		fr = "Choisissez une autre destination : ce véhicule n’est pas enregistré dans un garage permanent",
	},
	shop_warehouse_no_loot = {
		en = "There are no unreserved goods to steal", ru = "На складе нет свободного товара", fr = "Aucune marchandise disponible à voler",
	},
	shop_warehouse_exists = {
		en = "You already have a warehouse.",
		ru = "У вас уже есть склад.",
		fr = "Vous avez déjà un entrepôt.",
	},
	shop_warehouse_property_required = {
		en = "Place a warehouse on property you own or co-own. Buy the doors or become a co-owner first.",
		ru = "Разместите склад на территории своей или совместной собственности. Сначала купите двери или станьте совладельцем.",
		fr = "Installez un entrepôt sur une propriété dont vous êtes propriétaire ou copropriétaire. Achetez d'abord les portes ou devenez copropriétaire.",
	},
	shop_warehouse_finish_placement = {
		en = "Finish your current placement first.",
		ru = "Сначала завершите текущее размещение.",
		fr = "Terminez d'abord l'installation en cours.",
	},
	shop_warehouse_placement_hint = {
		en = "Place your warehouse, then order goods from a wholesale supplier.",
		ru = "Разместите склад, затем закажите товары у оптового поставщика.",
		fr = "Installez votre entrepôt puis commandez des marchandises chez le grossiste.",
	},
	shop_warehouse_placed = {
		en = "Warehouse placed. Buy cargo at the wholesale supplier and deliver it here.",
		ru = "Склад размещён. Закупите партию у поставщика и доставьте её сюда.",
		fr = "Entrepôt installé. Achetez des marchandises chez le grossiste et livrez-les ici.",
	},
	shop_warehouse_remove_hint = {
		en = "Remove the warehouse using the C menu.",
		ru = "Уберите склад через меню C.",
		fr = "Retirez l'entrepôt via le menu C.",
	},
	shop_hint_res = {
		en = "You don't have enough resources to sell goods to your customers\nVisit any $ checkpoint on map to get resources",
		ru = "У вас недостаточно ресурсов чтобы продавать товары покупателям\nПроследуйте к метке $ чтобы получить ресурсы",
		fr = "Vous n'avez pas assez de ressources pour vendre des biens à vos clients\nRendez-vous à n'importe quel $ point sur la carte pour en avoir",
	},
	shop_hint_location = {
		en = "You're ready to trade. Attract customers and offer them your goods.",
		ru = "Вы готовы к торговле. Привлеките покупателей и предложите им свои товары.",
		fr = "Vous êtes prêt à vendre. Attirez des clients et proposez-leur vos produits.",
	},
	open_shop_gui = {
		en = "Open shop",
		ru = "Открыть магазин",
		fr = "Ouvrir le magasin",
	},
	shop_staff = {en = "Staff", ru = "Штат", fr = "Équipe"},
	shop_staff_max_share = {en = "Available profit share: %d%%", ru = "Доступная доля прибыли: %d%%", fr = "Part du bénéfice disponible : %d%%"},
	shop_staff_choose = {en = "Choose a role to hire or manage", ru = "Выберите должность для найма или управления", fr = "Choisissez un poste pour recruter ou gérer un contrat"},
	guard_title = {en = "Guard", ru = "Охранник", fr = "Sécurité"},
	guard_hire = {en = "Hire a guard", ru = "Нанять охранника", fr = "Recruter un agent de sécurité"},
	guard_candidate = {en = "Choose a guard in the shop", ru = "Выберите охранника в магазине", fr = "Choisissez un agent de sécurité dans le magasin"},
	guard_none = {en = "No guards available in the shop", ru = "В магазине нет свободных охранников", fr = "Aucun agent disponible dans le magasin"},
	guard_offer = {en = "%s offers you a job as a guard", ru = "%s предлагает вам работу охранником", fr = "%s vous propose un poste d’agent de sécurité"},
	guard_employee = {en = "Guard: %s", ru = "Охранник: %s", fr = "Agent de sécurité : %s"},
	guard_fire = {en = "Dismiss guard", ru = "Уволить охранника", fr = "Licencier l’agent"},
	guard_end_confirm = {
		en = "End the contract with %s? The guard will stop receiving pay and robbery alerts.",
		ru = "Расторгнуть договор с %s? Охранник перестанет получать оплату и уведомления об ограблениях.",
		fr = "Mettre fin au contrat avec %s ? L’agent ne recevra plus de rémunération ni d’alertes de vol.",
	},
	guard_unavailable = {en = "Guard unavailable", ru = "Охранник недоступен", fr = "Agent de sécurité indisponible"},
	guard_invited = {en = "Guard job offer sent", ru = "Предложение работы охранником отправлено", fr = "Offre d’emploi en sécurité envoyée"},
	guard_declined = {en = "Guard job offer declined or expired", ru = "Предложение работы охранником отклонено или истекло", fr = "Offre d’emploi en sécurité refusée ou expirée"},
	guard_hired = {en = "Guard hired. The guard can review the contract in the F menu", ru = "Охранник нанят. Условия договора доступны охраннику в меню F", fr = "Agent recruté. Il peut consulter son contrat dans le menu F"},
	guard_ended = {en = "Guard contract ended", ru = "Договор с охранником расторгнут", fr = "Fin du contrat de sécurité"},
	guard_pay_failed = {en = "Wage payment failed. Guard contract ended", ru = "Не удалось выплатить зарплату. Договор с охранником расторгнут", fr = "Échec du paiement du salaire. Contrat de sécurité résilié"},
	guard_wage_paid = {en = "Guard wages paid: %s", ru = "Охраннику выплачена зарплата: %s", fr = "Salaire de l’agent versé : %s"},
	stock_guard_sale = {en = "Guard commission: %s", ru = "Комиссия охранника: %s", fr = "Commission de l’agent : %s"},
	guard_robbery_start = {en = "The warehouse is being robbed!", ru = "Склад грабят!", fr = "Vol en cours à l’entrepôt !"},
	guard_robbery_loss = {en = "Stolen from the warehouse: %s × %d", ru = "Со склада украдено: %s × %d", fr = "Vol à l’entrepôt : %s × %d"},
	cashier_title = {en = "Cashier", ru = "Кассир", fr = "Caisse"},
	cashier_hire = {en = "Hire a cashier", ru = "Нанять кассира", fr = "Recruter à la caisse"},
	cashier_candidate = {en = "Choose a citizen in the shop", ru = "Выберите гражданина в магазине", fr = "Choisissez un citoyen dans le magasin"},
	cashier_none = {en = "No citizens available in the shop", ru = "В магазине нет свободных граждан", fr = "Aucun citoyen disponible dans le magasin"},
	cashier_wage = {en = "Pay per 5 active minutes", ru = "Оплата за 5 минут активной работы", fr = "Salaire pour 5 minutes d’activité"},
	cashier_share = {en = "Share of positive profit per sale (%%)", ru = "Доля от прибыли с каждой прибыльной продажи (%%)", fr = "Part du bénéfice par vente rentable (%%)"},
	cashier_invite = {en = "Send offer", ru = "Отправить предложение", fr = "Envoyer l’offre"},
	cashier_set_pay = {en = "Set a wage or profit share", ru = "Укажите оплату или долю прибыли", fr = "Indiquez un salaire ou une commission"},
	cashier_offer = {en = "%s offers you a cashier job", ru = "%s предлагает вам работу кассиром", fr = "%s vous propose un poste en caisse"},
	cashier_terms = {
		en = "%s per 5 active minutes\n%d%% of each sale’s profit, only if positive",
		ru = "%s за 5 минут активной работы\n%d%% от прибыли с каждой продажи, если она положительная",
		fr = "%s pour 5 minutes d’activité\n%d%% du bénéfice de chaque vente, uniquement s’il est positif",
	},
	cashier_employer = {en = "Employer: %s", ru = "Работодатель: %s", fr = "Employeur : %s"},
	cashier_employee = {en = "Cashier: %s", ru = "Кассир: %s", fr = "Caisse : %s"},
	cashier_active = {en = "On duty", ru = "На смене", fr = "En service"},
	cashier_paused = {en = "Shift paused", ru = "Смена приостановлена", fr = "Service en pause"},
	cashier_quit = {en = "Quit job", ru = "Уволиться", fr = "Démissionner"},
	cashier_fire = {en = "Dismiss cashier", ru = "Уволить кассира", fr = "Licencier"},
	cashier_end_confirm = {
		en = "End the contract with %s? Cashier access and pay will stop.",
		ru = "Расторгнуть договор с %s? Кассир потеряет доступ к предзаказам и перестанет получать оплату.",
		fr = "Mettre fin au contrat avec %s ? L’accès aux précommandes et la rémunération cesseront.",
	},
	cashier_preorders = {en = "Pending preorders", ru = "Новые предзаказы", fr = "Précommandes en attente"},
	cashier_preorders_empty = {en = "No pending preorders", ru = "Нет новых предзаказов", fr = "Aucune précommande en attente"},
	cashier_unavailable = {en = "Cashier unavailable", ru = "Кассир недоступен", fr = "Caisse indisponible"},
	cashier_invited = {en = "Cashier offer sent", ru = "Предложение работы кассиром отправлено", fr = "Offre d’emploi en caisse envoyée"},
	cashier_declined = {en = "Cashier offer declined or expired", ru = "Предложение работы отклонено или истекло", fr = "Offre d’emploi en caisse refusée ou expirée"},
	cashier_hired = {en = "Cashier hired. Open the F menu for cashier controls", ru = "Кассир нанят. Управление доступно в меню F", fr = "Recrutement confirmé. Accès à la caisse via le menu F"},
	cashier_ended = {en = "Cashier contract ended", ru = "Договор с кассиром расторгнут", fr = "Fin du contrat en caisse"},
	cashier_pay_failed = {en = "Wage payment failed. Cashier contract ended", ru = "Не удалось выплатить зарплату. Договор с кассиром расторгнут", fr = "Échec du paiement du salaire. Contrat en caisse résilié"},
	cashier_wage_paid = {en = "Cashier wages paid: %s", ru = "Кассиру выплачена зарплата: %s", fr = "Salaire versé pour la caisse : %s"},
	stock_cashier_sale = {en = "Sale: %s. Cashier commission: %s", ru = "Продажа: %s. Комиссия кассира: %s", fr = "Vente : %s. Commission de caisse : %s"},
	stock_my_shop = {
		en = "My shop",
		ru = "Мой магазин",
		fr = "Ma boutique",
	},
	stock_withdraw = {en = "Take from stock", ru = "Взять со склада", fr = "Retirer du stock"},
	stock_withdraw_success = {en = "Taken from stock:\n%s", ru = "Взято со склада:\n%s", fr = "Retiré du stock :\n%s"},
	stock_withdraw_uncertain = {
		en = "Withdrawal could not be confirmed. Check your items before trying again",
		ru = "Не удалось подтвердить выдачу. Проверьте полученные товары перед повторной попыткой",
		fr = "Le retrait n’a pas pu être confirmé. Vérifiez les articles reçus avant de réessayer",
	},
	stock_withdraw_quantity = {en = "Quantity (1–%d)", ru = "Количество (1–%d)", fr = "Quantité (1–%d)"},
	stock_withdraw_max_destinations = {en = "Select up to 7 destinations", ru = "Выберите не более 7 мест выдачи", fr = "Choisissez au plus 7 destinations"},
	preorder_ui_unavailable = {en = "Out of stock", ru = "Нет в наличии", fr = "Rupture de stock"},
	preorder_cart_totals = {en = "Pay now: %s   |   On pickup: %s", ru = "Сейчас: %s   |   При получении: %s", fr = "À payer : %s   |   Au retrait : %s"},
	preorder_cart_checkout = {en = "Buy and preorder", ru = "Купить и оформить предзаказ", fr = "Acheter et précommander"},
	preorder_ui_title = {en = "Preorders", ru = "Предзаказы", fr = "Précommandes"},
	preorder_ui_absent = {en = "Request an out-of-stock item", ru = "Заказать отсутствующий товар", fr = "Demander un article en rupture"},
	preorder_ui_empty = {en = "No active preorders", ru = "Нет активных предзаказов", fr = "Aucune précommande en cours"},
	preorder_ui_pending = {en = "Awaiting seller", ru = "Ожидает решения продавца", fr = "En attente du vendeur"},
	preorder_ui_accepted = {en = "Accepted", ru = "Принят", fr = "Acceptée"},
	preorder_ui_ready = {en = "Ready for pickup", ru = "Готов к выдаче", fr = "Prête à retirer"},
	preorder_ui_paying = {en = "Payment in progress", ru = "Идёт оплата", fr = "Paiement en cours"},
	preorder_ui_quote = {en = "Quoted unit price: %s", ru = "Предложенная цена за штуку: %s", fr = "Prix unitaire proposé : %s"},
	preorder_ui_fixed = {en = "Agreed unit price: %s", ru = "Согласованная цена за штуку: %s", fr = "Prix unitaire convenu : %s"},
	preorder_ui_expires = {en = "Time left: %s", ru = "Осталось: %s", fr = "Temps restant : %s"},
	preorder_ui_request = {en = "Request", ru = "Заказать", fr = "Demander"},
	preorder_ui_quantity = {en = "How many units at %s each?", ru = "Сколько штук заказать по цене %s?", fr = "Combien d’unités à %s pièce ?"},
	preorder_ui_accept = {en = "Accept", ru = "Принять", fr = "Accepter"},
	preorder_ui_near_shelf = {en = "Return to your trading area to accept", ru = "Чтобы принять заказ, вернитесь в свою торговую зону", fr = "Retournez dans votre zone de vente pour accepter"},
	preorder_ui_decline = {en = "Decline", ru = "Отклонить", fr = "Refuser"},
	preorder_ui_cancel = {en = "Cancel", ru = "Отменить", fr = "Annuler"},
	preorder_ui_pickup = {en = "Choose destination", ru = "Выбрать место выдачи", fr = "Choisir la destination"},
	preorder_ui_pickup_title = {en = "Collect preorder #%d", ru = "Получение предзаказа №%d", fr = "Retrait de la précommande nº %d"},
	stock_seller_title = {
		en = "Shop: %s",
		ru = "Магазин: %s",
		fr = "Boutique : %s",
	},
	stock_col_product = {en = "Product", ru = "Товар", fr = "Article"},
	supplier_col_price = {en = "Unit price", ru = "Цена за ед.", fr = "Prix unitaire"},
	supplier_col_free = {en = "Available", ru = "Свободно", fr = "Disponible"},
	supplier_col_reserved = {en = "Reserved", ru = "В резерве", fr = "Réservé"},
	supplier_col_incoming = {en = "In transit", ru = "В пути", fr = "En transit"},
	supplier_col_quantity = {en = "To buy", ru = "К закупке", fr = "À acheter"},
	stock_col_free = {en = "Available", ru = "В наличии", fr = "Disponible"},
	stock_col_sold = {en = "Sold this shift", ru = "Продано за смену", fr = "Ventes du service"},
	stock_col_price = {en = "Price", ru = "Цена", fr = "Prix"},
	stock_col_profit = {en = "Unit profit", ru = "Прибыль за ед.", fr = "Bénéfice unitaire"},
	stock_col_markup = {en = "Markup", ru = "Наценка", fr = "Marge"},
	stock_grid_cost = {en = "Cost: %s", ru = "Себест.: %s", fr = "Coût : %s"},
	stock_global_label = {
		en = "Shop markup:",
		ru = "Общая наценка:",
		fr = "Marge globale :",
	},
	stock_range = {
		en = "Enter a markup from %d%% to %d%%",
		ru = "Введите наценку от %d%% до %d%%",
		fr = "Saisissez une marge entre %d %% et %d %%",
	},
	stock_item_markup = {
		en = "Item markup: %d%%",
		ru = "Наценка товара: %d%%",
		fr = "Marge article : %d %%",
	},
	stock_trunk_unavailable = {
		en = "Deselect the unavailable trunk to continue",
		ru = "Снимите отметку с недоступного багажника",
		fr = "Décochez le coffre indisponible pour continuer",
	},
	stock_readonly = {
		en = "Return to your trading area to change prices",
		ru = "Вернитесь в свою торговую зону, чтобы изменить цены",
		fr = "Retournez dans votre zone de vente pour modifier les prix",
	},
	stock_free = {
		en = "Available: %d",
		ru = "Доступно: %d",
		fr = "Disponible : %d",
	},
	stock_avg_cost = {
		en = "Average unit cost: %s",
		ru = "Средняя себестоимость: %s/шт.",
		fr = "Coût unitaire moyen : %s",
	},
	stock_shift_sold = {en = "Sold this shift: %d", ru = "Продано за смену: %d", fr = "Vendu pendant le service : %d"},
	stock_sale_notice = {en = "Sold for %s:\n%s", ru = "Продано на %s:\n%s", fr = "Vente de %s :\n%s"},
	stock_shift_total = {
		en = "This shift: revenue %s · profit %s", ru = "За смену: выручка %s · прибыль %s", fr = "Ce service : recettes %s · bénéfice %s",
	},
	stock_shift_reset = {
		en = "Reset shift revenue, profit and units sold",
		ru = "Сбросить выручку, прибыль и количество проданных товаров за смену",
		fr = "Réinitialiser les recettes, le bénéfice et les quantités vendues du service",
	},
	stock_unit_profit = {
		en = "Profit: %s/unit",
		ru = "Прибыль: %s/шт.",
		fr = "Bénéfice : %s/unité",
	},
	stock_reset = {
		en = "Use shop markup",
		ru = "Вернуть общую",
		fr = "Marge globale",
	},
	stock_empty = {
		en = "No stock available",
		ru = "В наличии нет товаров",
		fr = "Aucun article en stock",
	},
	finish_purchase = {
		en = "Finish purchase",
		ru = "Завершить покупку",
		fr = "Finaliser la commande",
	},
	set_profit_margin_percent = {
		en = "Set profit margin percent",
		ru = "Установить наценку",
		fr = "Définir la marge en pourcentages",
	},
	trading_merchantry = {
		en = "Shop Management",
		ru = "Управление магазином",
		fr = "Gestion du magasin",
	},
	looking_your_shop = {
		en = "Visits your shop",
		ru = "Просматривает ваш магазин",
		fr = "Parcourt votre boutique",
	},

	finish_purchase_hint = {
		en = "Press E on trader again to finish purchase",
		ru = "Снова нажмите на торговца, чтобы завершить заказ",
		fr = "Pressez une nouvelle fois E sur le vendeur pour finaliser la commande",
	},
	purchase_sent = {
		en = "Request sent to trader",
		ru = "Запрос отправлен продавцу",
		fr = "Requête envoyée au vendeur",
	},
	purchase_ques = {
		en = "Do you confirm %s's purchase?",
		ru = "Продать заказ покупателю %s?",
		fr = "Confirmez-vous la commande de %s ?",
	},
	purchase_ques_fail = {
		en = "Trader couldn't confirm your purchase",
		ru = "Продавец не смог одобрить заказ",
		fr = "Le vendeur n'a pas pu confirmer votre commande",
	},
	deal_fail_space = {
		en = "Nowhere to place items!",
		ru = "Некуда сложить товар!",
		fr = "Aucun endroit où placer les objets !",
	},
	deal_fail_res = {
		en = "Shop can not produce these items!",
		ru = "Магазин не может произвести товар!",
		fr = "Le magasin ne peut pas produire ces objets !",
	},

	shops_finish_purchase = {
		en = "Finish purchase",
		ru = "Закончить покупку",
		fr = "Finaliser la commande",
	},
	shops_total_stat = {
		en = "Total: %s",
		ru = "Итого: %s",
		fr = "Total : %s",
	},

	supplier_browse = {
		en = "Browse wholesale goods",
		ru = "Посмотреть оптовые товары",
		fr = "Voir les marchandises en gros",
	},
	supplier_quantity = {
		en = "Quantity",
		ru = "Количество",
		fr = "Quantité",
	},
	supplier_shortfall = {
		en = "Short by %s",
		ru = "Не хватает %s",
		fr = "Il manque %s",
	},
	supplier_demand_need = {en = "Buy for preorders: %d", ru = "Закупить по предзаказам: %d", fr = "À acheter pour les précommandes : %d"},
	supplier_stock_counts = {en = "Free: %d · Reserved: %d · In transit: %d", ru = "Свободно: %d · В резерве: %d · В пути: %d", fr = "Disponible : %d · Réservé : %d · En transit : %d"},
	supplier_demand_pending = {en = "Awaiting acceptance: %d", ru = "Ждут подтверждения: %d", fr = "En attente de confirmation : %d"},
	supplier_recover_cargo = {
		en = "Collect one paid pallet · Available: %d", ru = "Забрать оплаченную палету · К выдаче: %d", fr = "Retirer une palette déjà payée · Disponibles : %d",
	},
	supplier_recovered = {
		en = "Your paid pallet is beside the supplier", ru = "Ваша оплаченная палета рядом с поставщиком", fr = "Votre palette déjà payée est à côté du grossiste",
	},
	supplier_recovery_failed = {
		en = "No pallet available or not enough space beside the supplier", ru = "Нет партии к выдаче или рядом с поставщиком недостаточно места", fr = "Aucune palette à retirer ou pas assez de place près du grossiste",
	},
	supplier_order = {
		en = "Buy cargo",
		ru = "Купить груз",
		fr = "Acheter la cargaison",
	},
	supplier_restock = {en = "Restock warehouse", ru = "Пополнить склад", fr = "Réapprovisionner l’entrepôt"},
	supplier_confirm_delivery = {en = "Pay and order", ru = "Оплатить заказ", fr = "Payer et commander"},
	supplier_courier_unavailable = {en = "Delivery unavailable. Check your warehouse and try again", ru = "Доставка недоступна. Проверьте склад и попробуйте ещё раз", fr = "Livraison indisponible. Vérifiez votre entrepôt et réessayez"},
	supplier_courier_expired = {en = "Delivery quote expired. Reopen the cart for a new quote", ru = "Предложение устарело. Откройте корзину заново для расчёта доставки", fr = "Le devis a expiré. Rouvrez le panier pour obtenir un nouveau devis"},
	supplier_courier_ordered = {en = "Delivery ordered for your warehouse", ru = "Доставка на ваш склад заказана", fr = "La livraison à votre entrepôt a été commandée"},
	supplier_courier_payment_unknown = {en = "Payment not confirmed. Check incoming stock before ordering again", ru = "Оплата не подтверждена. Проверьте ожидаемые поставки, прежде чем заказывать снова", fr = "Paiement non confirmé. Vérifiez les livraisons attendues avant de passer une nouvelle commande"},
	supplier_courier_delayed = {
		en = "The delivery is delayed. Your order is saved; the supplier will retry at no extra charge",
		ru = "Доставка задерживается. Заказ сохранён, поставщик повторит рейс без доплаты",
		fr = "La livraison est retardée. Votre commande est conservée ; le fournisseur réessaiera sans frais",
	},
	supplier_delivery_summary = {
		en = "Goods: %s   |   Weight: %g / %g kg\nDelivery fee: %s\nTotal to pay: %s\nEstimated arrival: in about %d min",
		ru = "Товары: %s   |   Вес: %g / %g кг\nДоставка: %s\nК оплате: %s\nПрибытие: примерно через %d мин",
		fr = "Marchandises : %s   |   Poids : %g / %g kg\nFrais de livraison : %s\nTotal à payer : %s\nArrivée prévue dans environ %d min",
	},
	supplier_savings = {en = "Saved: %s", ru = "Экономия: %s", fr = "Économie : %s"},
	supplier_line_total = {
		en = "Subtotal: %s (%g kg)",
		ru = "За партию: %s (%g кг)",
		fr = "Sous-total : %s (%g kg)",
	},
	supplier_quote = {
		en = "Total: %s   |   Weight: %g / %g kg",
		ru = "Итого: %s   |   Вес: %g / %g кг",
		fr = "Total : %s   |   Poids : %g / %g kg",
	},
	supplier_limit = {
		en = "Choose a valid quantity (limit: %g kg)",
		ru = "Выберите допустимое количество (лимит: %g кг)",
		fr = "Choisissez une quantité valide (limite : %g kg)",
	},
	supplier_empty = {
		en = "No goods available for your shop",
		ru = "Нет товаров для вашего магазина",
		fr = "Aucune marchandise disponible pour votre boutique",
	},
	resdealer_title = {
		en = "Wholesale Supplier",
		ru = "Оптовый поставщик",
		fr = "Grossiste",
	},
	resdealer_subtitle = {
		en = "Cargo for your warehouse",
		ru = "Товары для вашего склада",
		fr = "Marchandises pour votre entrepôt",
	},

	shop_equipment = {
		en = "Equipment",
		ru = "Снаряжение",
		fr = "Équipements",
	},
	shop_foodstuffs = {
		en = "Foodstuffs",
		ru = "Продовольствие",
		fr = "Nourriture",
	},
	sell_x = {
		en = "Sell %s",
		ru = "Продать %s",
		fr = "Vendre %s",
	},
	buy_x = {
		en = "Buy %s",
		ru = "Купить %s",
		fr = "Acheter %s",
	},

	-- Tab 1
	give_money = {
		en = "Give money",
		ru = "Передать деньги",
		fr = "Donner de l'argent",
	},
	drop_money = {
		en = "Drop money",
		ru = "Выбросить пачку денег",
		fr = "Jeter de l'argent",
	},
	start_lottery = {
		en = "Start a lottery",
		ru = "Запустить лотерею",
		fr = "Commencer une loterie",
	},

	-- Entities tab
	buy_a = {
		en = "Buy %s: %s",
		ru = "Купить %s: %s",
		fr = "Acheter %s : %s",
	},

	-- Destroyer
	destroyer_message = {
		en = "Destroyer: Drop here money printers, counterfeit money, drugs or weapons to obtain a reward.",
		ru = "Принесите сюда денежный принтер, фальшивые деньги, наркотики или оружие, чтобы получить награду.",
		fr = "Broyeuse : jetez ici des imprimantes à argent, de la fausse monnaie, des drogues ou des armes pour obtenir une récompense.",
	},
	destroyer_reward = {
		en = "Reward for destroying an illegal item: %s!",
		ru = "Награда за уничтожение нелегального предмета: %s!",
		fr = "Récompense pour avoir broyé un objet illégal : %s.",
	},
	destroyer_bringthis = {
		en = "Bring this to the Destroyer in Police Department to obtain your reward.",
		ru = "Отнесите это в уничтожитель в полицейском участке чтобы получить награду.",
		fr = "Apportez cela à la broyeuse du poste de police pour obtenir une récompense.",
	},
	destroyer_compensated = {
		en = "COMPENSATED:",
		ru = "ВОЗМЕЩЕНО:",
		fr = "REMBOURSÉ :",
	},
	destroyer_reset = {
		en = "Reset counter",
		ru = "Сброс счётчика",
		fr = "Réinitialiser",
	},

	-- Printer
	printer_disabled = {
		en = "Printer is disabled. Bring it to the Destroyer in Police Department to obtain your reward.",
		ru = "Принтер отключен. Отнесите его в уничтожитель в полицейском участке чтобы получить награду.",
		fr = "L'imprimante est désactivée. Apportez-la à la broyeuse du poste de police pour obtenir une récompense.",
	},
	printer_fixed = {
		en = "Police block is withdrawn. Printer is functional now.",
		ru = "Полицейская блокировка снята. Принтер снова функционирует.",
		fr = "Bloc policier retiré. L'imprimante est de nouveau fonctionnelle.",
	},
	printer_warning = {
		en = "Warning!\nCareless use may lead to ignition!",
		ru = "Внимание!\nВозможно самопроизвольное возгорание!",
		fr = "Attention !\nUne utilisation imprudente pourrait faire brûler\nl'imprimante !",
	},
	printer_error = {
		en = "Printing not possible!\nNo space for money ejection.",
		ru = "Печать невозможна!\nНет места для выброса денег.",
		fr = "L'impression n'est pas possible\nIl n'y pas de place pour l'évacuation de l'argent.",
	},
	printer_speed = {
		en = "Speed",
		ru = "Скорость",
		fr = "Vitesse",
	},
	printer_speed_upgrade = {
		en = "Speed Upgrade",
		ru = "апгрейд скорости",
		fr = "Amélioration de vitesse",
	},
	printer_rely = {
		en = "Reliability",
		ru = "Надёжность",
		fr = "Fiabilité",
	},
	printer_rely_upgrade = {
		en = "Reliability Upgrade",
		ru = "апгрейд надёжности",
		fr = "Amélioration de fiabilité",
	},
	printer_start = {
		en = "Start printing",
		ru = "Начать печать",
		fr = "Commencer l'impression",
	},
	printer_stop = {
		en = "Stop printing",
		ru = "Остановить печать",
		fr = "Arrêter l'impression",
	},
	printer_auto = {
		en = "Auto-repeat",
		ru = "Автоповтор",
		fr = "Répétition automatique",
	},
	printer_update = {
		en = "Upgrade for %s",
		ru = "Обновить за %s",
		fr = "Améliorer pour %s",
	},
	printer_collect = {
		en = "Collect money",
		ru = "Собрать деньги",
		fr = "Récupérer l'argent",
	},
	printer_printed = {
		en = "Printed: %s",
		ru = "Напечатано: %s",
		fr = "Imprimé : %s",
	},
	printer_onlygang_use = {
		en = "Only mobsters can use money printers!",
		ru = "Пользоваться денежным принтером могут только бандиты",
		fr = "Only mobsters can use money printers!",
	},
	printer_onlygang_buy = {
		en = "Only mobsters can purchase money printers!",
		ru = "Покупать денежные принтеры могут только бандиты",
		fr = "Only mobsters can purchase money printers!",
	},
	printer_already_x = {
		en = "You already have %d running printers!",
		ru = "У вас уже есть %d запущенных принтеров!",
		fr = "You already have %d running printers!",
	},

	hitman_use = {
		en = "Request a hit",
		ru = "Сделать заказ",
		fr = "Demander un assassinat",
	},
	buy = {
		en = "Buy",
		ru = "Купить",
		fr = "Acheter",
	},
	sell_x_for_x = {
		en = "Sell %s for %s?",
		ru = "Продать %s за %s?",
		fr = "Vendre %s pour %s ?",
	},
	issue_cheque = {
		en = "Issue a cheque",
		ru = "Выписать чек",
		fr = "Faire un chèque",
	},
	buy_printer = {
		en = "Contact Printer Seller",
		ru = "Заказать денежный принтер",
		fr = "Contacter un vendeur d'imprimante",
	},
	set_shop_pos = {
		en = "Set shop position",
		ru = "Установить позицию магазина",
		fr = "Saisir la position de votre magasin",
	},
	shop_pos_set = {
		en = "Your shop position was updated",
		ru = "Позиция для обнаружения торговцев установлена",
		fr = "La position de votre magasin a été mis à jour",
	},
	microwave_setprice = {
		en = "Set price for microwave use",
		ru = "Установить цену на микроволновку",
		fr = "Saisir le prix du micro-ondes",
	},
	hitman_setprice = {
		en = "Set price for hit",
		ru = "Установить цену за заказ",
		fr = "Fixer le prix au meurtre",
	},
	enter_price = {
		en = "Enter price",
		ru = "Введите цену",
		fr = "Saisir le prix",
	},
	enter_entry_cost = {
		en = "Enter entry cost",
		ru = "Введите стоимость участия",
		fr = "Saisir le coût d'entrée",
	},
	phone_printer_hint = {
		en = "Need money? Money printers — easy but criminal way to get money.",
		ru = "Нужны деньги? Денежный принтер — лёгкий, но преступный способ получения денег.",
		fr = "Besoin d'argent ? Imprimantes à argent — méthode facile mais criminelle d'obtenir de l'argent.",
	},
	phone_printer_hint_new = {
		en = "Need money? Money printers — easy but criminal way to get money.\nYou need to be mobster to buy and use printers.",
		ru = "Нужны деньги? Денежный принтер — лёгкий, но преступный способ получения денег.\nВам нужно быть бандитом чтобы приобрести и использовать принтеры.",
		fr = "Besoin d'argent ? Imprimantes à argent — méthode facile mais criminelle d'obtenir de l'argent.\nVous devez être un gangster pour acheter et utiliser une imprimante.",
	},
	phone_printer_hint_full = {
		en = "Need money? Money printers are an easy but illegal way to make money.\nThe Criminal Services Dealer sells printers. You need to meet him to buy them.\nThe Dealer has a separate stock of printers for each citizen.",
		ru = "Нужны деньги? Денежный принтер — лёгкий, но преступный способ получения денег.\nПринтеры продаёт Дилер Криминальных Услуг. Чтобы купить принтеры, вам нужно встретиться с ним.\nДля каждого гражданина у Дилера есть отдельный запас принтеров.",
		fr = "Besoin d'argent ? Les imprimantes à argent sont un moyen facile mais illégal d'en gagner.\nLe vendeur de services criminels vend des imprimantes. Vous devez le rencontrer pour en acheter.\nLe vendeur dispose d'un stock d'imprimantes distinct pour chaque citoyen.",
	},

	phone_business_hint = {
		en = "Various businessmen can satisfy your needs. Some of them aren't so legal.",
		ru = "Воспользуйтесь услугами бизнесменов. Легальных и не очень.",
		fr = "De nombreux vendeurs peuvent satisfaire vos besoins. Certains d'entre-eux sont hors-la-loi.",
	},
	enter_summ = {
		en = "Enter summ",
		ru = "Введите сумму",
		fr = "Saisir le montant",
	},
	split_shipment = {
		en = "Split shipment",
		ru = "Разделить ящик поровну",
		fr = "Fractionner la cargaison",
	},
	make_shipment = {
		en = "Make shipment from weapon",
		ru = "Сделать ящик из оружия",
		fr = "Créer une cargaison",
	},
	money_printers_genitive = {
		en = "money printers",
		ru = "денежных принтеров",
		fr = "imprimante à argent",
	},
	cantpocket_printer = {
		en = "You can't pocket printers!",
		ru = "Нельзя положить принтер в сумку!",
		fr = "Vous ne pouvez pas mettre cette imprimante dans votre poche !",
	},
	hitletter = {
		en = "Hit contract on %s from %s.",
		ru = "Заказ на убийство %s от %s.",
		fr = "Ordre de tuer %s de la part de %s.",
	},
	tradersell_who = {
		en = "Who's going to own this?",
		ru = "Кто станет владельцем?",
		fr = "Qui va être le propriétaire de ceci ?",
	},

	thanks_printers = {
		en = "Take your printers, %s...",
		ru = "Вот твои принтеры, %s...",
		fr = "Prends tes imprimantes, %s...",
	},
	thanks_goods = {
		en = "Nice merchandise, %s...",
		ru = "Хороший товар, %s...",
		fr = "Jolie marchandise, %s...",
	},

	purchase_placement = {
		en = "Choose where to place your purchases.\nYou can also put stuff in nearest cars.",
		ru = "Выберите куда сложить ящики с товаром.\nВы также можете сложить покупки в ближайшую машину.",
		fr = "Choisissez où mettre vos achats.\nVous pouvez mettre vos achats dans le véhicule le plus proche.",
	},
	buy_printer_for = {
		en = "Buy Money Printer for %s",
		ru = "Купить принтер за %s",
		fr = "Acheter une imprimante à argent pour %s",
	},
	my_pocket = {
		en = "My pocket",
		ru = "Моя сумка",
		fr = "Ma poche",
	},
	restock_in = {
		en = "Restocking in %s",
		ru = "Пополнение через %s",
		fr = "Réapprovisionnement dans %s",
	},
	for_you_in_stock = {
		en = "For you in stock: %d/%d\n%s",
		ru = "Для вас в наличии: %d/%d\n%s",
		fr = "Pour vous en stock : %d/%d\n%s",
	},
	printerman_gui_title = {
		en = "PrintService",
		ru = "Принт-сервис",
		fr = "Service d'imprimantes",
	},
	restock_m_s = {
		en = "%02dm%02ds",
		ru = "%02dм%02dс",
		fr = "%02dm%02ds",
	},
	restock_s = {
		en = "%02ds",
		ru = "%02dс",
		fr = "%02ds",
	},

	sellers_gohere = {
		en = "Move out to the beacon to contact the seller",
		ru = "Выдвигайтесь к метке для встречи с продавцом",
		fr = "Allez au point indiqué pour y rencontrer le vendeur",
	},
	sellers_here = {
		en = "Meet seller here",
		ru = "Встреча здесь",
		fr = "Rencontrez le vendeur là-bas",
	},

	printer_new_way = {
		en = [[You can't spawn printer from nowhere anymore.
		You need to call a special trader now.
		Press F > Call an Emergency or Service > Contact Printer Seller]],

		ru = [[Принтеры нельзя купить из воздуха.
		Теперь нужно вызвать специального торговца.
		C > Вызвать службу или сервис > Заказать денежный принтер]],

		fr = [[Vous ne pouvez plus faire apparaître une imprimante n'importe où.
		Vous devez appeler un vendeur spécialisé.
		Maintenez F > Appels d'urgences ou de services > Contacter un vendeur d'imprimante]],
	},
	buyprinter_new_way = {
		en = "You can only buy printers from a special service",
		ru = "Заказать принтеры можно только через сервис",
		fr = "Vous pouvez seulement acheter une imprimante avec un service spécial",
	},

	itemshop = {
		en = "Vending machine",
		ru = "Торговый автомат",
		fr = "Distributeur automatique",
	},
	itemshop_eject = {
		en = "EJECT",
		ru = "ИЗЪЯТЬ",
		fr = "ÉJECTER",
	},
	itemshop_price = {
		en = "PRICE",
		ru = "ЦЕНА",
		fr = "PRIX",
	},
	itemshop_map_spot = {
		en = "Public map spot",
		ru = "Публичная метка",
		fr = "Afficher sur la carte",
	},
	itemshop_wallpaper = {
		en = "Wallpaper",
		ru = "Обои",
		fr = "Fond d'écran",
	},
	itemshop_eject_money = {
		en = "Eject money",
		ru = "Изъять деньги",
		fr = "Éjecter l'argent",
	},
	itemshop_settings = {
		en = "Service",
		ru = "Обслуживание",
		fr = "Service",
	},
	itemshop_on_service = {
		en = "ON SERVICE",
		ru = "В ОБСЛУЖИВАНИИ",
		fr = "EN SERVICE",
	},
	itemshop_put_shipments = {
		en = "Put your shipments directly on screen to add them",
		ru = "Для добавления товара поднесите его к экрану",
		fr = "Placez votre colis sur l'écran pour approvisionner",
	},
	itemshop_restore = {
		en = "Restore kernel",
		ru = "Восстановить ядро",
		fr = "Restorer",
	},
	itemshop_rename = {
		en = "Rename",
		ru = "Переименновать",
		fr = "Renommer",
	},
	itemshop_setprice_title = {
		en = "Change price for %s",
		ru = "Установить цену на %s",
		fr = "Le prix a été fixé à %s",
	},
	itemshop_setprice_text = {
		en = "Enter new price",
		ru = "Введите новую цену",
		fr = "Entrer un nouveau prix",
	},
	itemshop_rename_title = {
		en = "Change vending machine name",
		ru = "Задать имя торговому автомату",
		fr = "Changer le nom du distributeur automatique",
	},
	itemshop_rename_text = {
		en = "Enter new name",
		ru = "Введите новое имя",
		fr = "Entrer un nouveau nom",
	},
	itemshop_buyhint = {
		en = "Buy %s for %s",
		ru = "Купить %s за %s",
		fr = "Acheter %s pour %s",
	},
	itemshop_increase_count = {
		en = "Add more",
		ru = "Добавить",
		fr = "Ajouter",
	},
	itemshop_decrease_count = {
		en = "Remove",
		ru = "Убрать",
		fr = "Enlever",
	},
	itemshop_tap = {
		en = "Tap",
		ru = "Нажать",
		fr = "Utiliser",
	},

	-- Shopkeeper
	npc_trader_title = {
		en = "Shopkeeper",
		ru = "Лавочник",
		fr = "Boutiquier",
	},
	npc_trader_hint = {
		en = "Need something right now? Food, tools and a few supplies are always at hand. My prices bite, but you won't have to wait for anyone.",
		ru = "Нужно что-то прямо сейчас? Еда, инструменты и немного припасов всегда под рукой. Цены кусаются, зато ждать никого не нужно.",
		fr = "Besoin de quelque chose tout de suite ? Nourriture, outils et quelques provisions sont toujours à portée de main. Mes prix piquent, mais vous n'aurez à attendre personne.",
	},
	npc_trader_subtitle = {
		en = "Food, tools and supplies",
		ru = "Еда, инструменты и припасы",
		fr = "Nourriture, outils et provisions",
	},
	npc_trader_quota = {
		en = "In stock: %d of %d",
		ru = "В наличии: %d из %d",
		fr = "En stock : %d sur %d",
	},
	npc_trader_wait = {
		en = "Next purchase in %s",
		ru = "Следующая покупка через %s",
		fr = "Prochain achat dans %s",
	},
	npc_trader_unavailable = {
		en = "Item unavailable",
		ru = "Товар недоступен",
		fr = "Article indisponible",
	},
	npc_trader_pocket_full = {
		en = "Not enough room in your pocket.",
		ru = "В кармане недостаточно места.",
		fr = "Pas assez de place dans votre poche.",
	},
	npc_trader_delivery_failed = {
		en = "Could not deliver the purchase. No money or quota was spent.",
		ru = "Не удалось выдать покупку. Деньги и лимит не потрачены.",
		fr = "Impossible de livrer l'achat. Aucun argent ni quota n'a été consommé.",
	},

	-- Server auction:
	auction_admin_group = {
		en = "Auctions",
		ru = "Аукционы",
		fr = "Enchères",
	},
	auction_admin_list = {
		en = "Active auctions",
		ru = "Активные торги",
		fr = "Enchères en cours",
	},
	auction_admin_start = {
		en = "Auction a vehicle",
		ru = "Выставить транспорт",
		fr = "Mettre un véhicule aux enchères",
	},
	auction_admin_class = {
		en = "Vehicle class (e.g. m3e92tdm)",
		ru = "Класс транспорта (например, m3e92tdm)",
		fr = "Classe du véhicule (ex. m3e92tdm)",
	},
	auction_admin_price = {
		en = "Starting price in crowns (whole number from 1 to 4294967295)",
		ru = "Стартовая цена в кронах (целое число от 1 до 4294967295)",
		fr = "Mise à prix en couronnes (entier de 1 à 4294967295)",
	},
	auction_admin_finish = {
		en = "Finish auction",
		ru = "Завершить торги",
		fr = "Clore les enchères",
	},
	auction_admin_award = {
		en = "Auction ID to close and award to the highest bidder",
		ru = "ID лота для завершения торгов и выдачи приза лидеру",
		fr = "ID du lot à attribuer au plus offrant",
	},
	auction_admin_cancel = {
		en = "Cancel auction",
		ru = "Отменить торги",
		fr = "Annuler les enchères",
	},
	auction_admin_refund = {
		en = "Auction ID to cancel and refund all bids",
		ru = "ID лота для отмены и возврата всех ставок",
		fr = "ID du lot à annuler et à rembourser",
	},
	auction_open = {
		en = "%s starts at %s. Auctions: /auction",
		ru = "%s. Стартовая цена: %s. Список торгов: /auction",
		fr = "%s. Mise à prix : %s. Enchères : /auction",
	},
	auction_available = {
		en = "Active auctions: %s. List: /auction",
		ru = "Активных аукционов: %s. Список: /auction",
		fr = "Enchères en cours : %s. Liste : /auction",
	},
	auction_summary = {
		en = "%s. Minimum: %s. Until %s. Details: /auction %s",
		ru = "%s. Ставка от %s. До %s. Условия: /auction %s",
		fr = "%s. Minimum : %s. Jusqu’au %s. Détails : /auction %s",
	},
	auction_empty = {
		en = "%s closed without bids",
		ru = "%s. Торги завершены без ставок",
		fr = "%s : clôture sans offre",
	},
	auction_none = {
		en = "No active auction",
		ru = "Сейчас нет активного аукциона",
		fr = "Aucune enchère en cours",
	},
	auction_info = {
		en = "%s until %s. Highest bid: %s. Minimum raise: %s. Your hold: %s",
		ru = "%s до %s. Лучшая ставка: %s. Мин. шаг: %s. У вас удержано: %s",
		fr = "%s jusqu’au %s. Meilleure offre : %s. Pas minimal : %s. Fonds bloqués : %s",
	},
	auction_rules = {
		en = "Bid: /auction %s %s or more. Bids are binding. Highest bidder pays, others get a full refund at closing",
		ru = "Ставка: /auction %s %s или выше. Отмены нет. Платит лидер, остальным всё вернётся после торгов",
		fr = "Offre : /auction %s %s ou plus. Offre ferme. Le plus offrant paie, les autres sont intégralement remboursés à la clôture",
	},
	auction_usage = {
		en = "List: /auction. Bid: /auction <ID> <whole crowns>",
		ru = "Список: /auction. Ставка: /auction <ID> <целая сумма в кронах>",
		fr = "Liste : /auction. Offre : /auction <ID> <montant entier en couronnes>",
	},
	auction_leading = {
		en = "You are leading",
		ru = "Ваша ставка лидирует",
		fr = "Votre offre est en tête",
	},
	auction_low = {
		en = "Minimum bid: /auction %s %s",
		ru = "Минимальная ставка: /auction %s %s",
		fr = "Offre minimale : /auction %s %s",
	},
	auction_accepted = {
		en = "%s bid accepted. Total held until closing: %s",
		ru = "%s. Ставка принята. Удержано до конца торгов: %s",
		fr = "%s : offre acceptée. Total bloqué jusqu’à la clôture : %s",
	},
	auction_outbid = {
		en = "%s: outbid at %s. Details: /auction %s",
		ru = "%s. Вашу ставку перебили: %s. Условия: /auction %s",
		fr = "%s : offre dépassée à %s. Détails : /auction %s",
	},
	auction_pending = {
		en = "%s: bidding closed. Settlement pending",
		ru = "%s. Приём ставок завершён. Идёт расчёт",
		fr = "%s : enchères closes. Règlement en cours",
	},
	auction_cancelled = {
		en = "%s cancelled. All bids will be refunded in full",
		ru = "Аукцион %s отменён. Все ставки будут возвращены полностью",
		fr = "%s : enchères annulées. Toutes les offres seront intégralement remboursées",
	},
	auction_result = {
		en = "%s closed. Winning bid: %s",
		ru = "Аукцион %s завершён. Победная ставка: %s",
		fr = "%s : enchères closes. Offre gagnante : %s",
	},
	auction_won = {
		en = "You won! %s is in your garage",
		ru = "Вы победили! %s уже в вашем гараже",
		fr = "Vous avez gagné ! %s est dans votre garage",
	},
	auction_returned = {
		en = "%s bid refunded: %s",
		ru = "%s. Ставка возвращена: %s",
		fr = "%s : offre remboursée : %s",
	},

	-- Parcel checkout and contract board
	parcel_phone_title = {en = "Order delivery", ru = "Заказать доставку", fr = "Commander une livraison"},
	parcel_phone_hint = {
		en = "Shop remotely and choose where to meet the courier.",
		ru = "Выберите товары из магазина и укажите, где встретить курьера.",
		fr = "Choisissez vos articles et le lieu de rendez-vous avec le livreur.",
	},
	parcel_phone_choose = {
		en = "Choose a shop. Delivery starts at 30%% of the item total.",
		ru = "Выберите магазин. Доставка стоит от 30%% суммы покупки.",
		fr = "Choisissez une boutique. La livraison coûte au moins 30 %% du montant des articles.",
	},
	parcel_phone_loading = {en = "Loading…", ru = "Загрузка…", fr = "Chargement…"},
	parcel_phone_refresh = {en = "Refresh shops", ru = "Обновить список магазинов", fr = "Actualiser les boutiques"},
	parcel_phone_empty = {
		en = "No shops have items available for delivery right now.",
		ru = "Сейчас нет открытых магазинов с товарами для доставки.",
		fr = "Aucune boutique ne propose d’articles à livrer pour le moment.",
	},
	parcel_phone_closed = {
		en = "This shop is no longer available for delivery. Choose another shop",
		ru = "Доставка из этого магазина больше недоступна. Выберите другой магазин",
		fr = "Cette boutique ne livre plus. Choisissez une autre boutique",
	},
	parcel_phone_retry = {
		en = "No response from the shop. Refresh the list to try again.",
		ru = "Не удалось получить ответ. Обновите список магазинов.",
		fr = "Aucune réponse. Actualisez la liste des boutiques.",
	},
	parcel_ui_checkout = {
		en = "Set up delivery for this cart",
		ru = "Оформить доставку по чеку",
		fr = "Faire livrer ce panier",
	},
	parcel_ui_select = {
		en = "Add items from the shop to your cart first",
		ru = "Сначала добавьте товары с витрины в корзину",
		fr = "Ajoutez d’abord des articles en stock au panier",
	},
	parcel_ui_preorders = {
		en = "Only items in stock can be delivered. Remove preorders from your cart",
		ru = "Доставить можно только товары в наличии. Уберите предзаказы из корзины",
		fr = "Seuls les articles en stock sont livrables. Retirez les précommandes du panier",
	},
	parcel_ui_changed = {
		en = "Your cart has changed. Go back and check the items and prices",
		ru = "Корзина изменилась. Вернитесь к витрине и проверьте товары и цены",
		fr = "Votre panier a changé. Revenez à la boutique pour vérifier les articles et les prix",
	},
	parcel_ui_counter = {
		en = "Return to the shop counter to pay",
		ru = "Для оплаты вернитесь к прилавку",
		fr = "Revenez au comptoir pour payer",
	},
	parcel_ui_pick = {
		en = "Delivery receipt · Click a road on the map",
		ru = "Чек на доставку · Выберите точку на дороге",
		fr = "Bon de livraison · Cliquez sur une route de la carte",
	},
	parcel_ui_shop = {
		en = "Seller",
		ru = "Торговец",
		fr = "Vendeur",
	},
	parcel_ui_unreachable = {
		en = "No route from the shop. Choose a point closer to a road",
		ru = "Нет маршрута от магазина. Выберите точку ближе к дороге",
		fr = "Aucun itinéraire depuis la boutique. Choisissez un point plus proche d’une route",
	},
	parcel_ui_minimum = {
		en = "Courier fee · minimum 30%% (%s)",
		ru = "Плата курьеру · минимум 30%% (%s)",
		fr = "Frais de livraison · minimum 30 %% (%s)",
	},
	parcel_ui_bad_fee = {
		en = "Enter a whole number at or above the minimum fee",
		ru = "Введите целую сумму не меньше минимальной платы за доставку",
		fr = "Saisissez un montant entier au moins égal au minimum indiqué",
	},
	parcel_ui_limit = {
		en = "Total too high. Reduce the quantity or the courier fee",
		ru = "Слишком большая сумма. Уменьшите количество товаров или плату курьеру",
		fr = "Total trop élevé. Réduisez la quantité ou les frais de livraison",
	},
	parcel_ui_pocket = {
		en = "The items must fit in your pocket. Free up space or change your cart",
		ru = "Товары должны помещаться в карман. Освободите место или измените корзину",
		fr = "Les articles doivent tenir dans votre poche. Libérez de la place ou modifiez le panier",
	},
	parcel_ui_summary = {
		en = "Items: %s   +   Delivery: %s",
		ru = "Товары: %s   +   Доставка: %s",
		fr = "Articles : %s   +   Livraison : %s",
	},
	parcel_ui_terms = {
		en = "Pay once. Open the sealed bag at the destination to receive the items in your pocket. Lost parcels are only partially refunded after recycling.",
		ru = "Один платёж. Вскройте мешок на месте доставки, чтобы получить товары в карман. При потере мешка возврат частичный, после переработки.",
		fr = "Paiement unique. Ouvrez le sac à destination pour remplir votre poche. En cas de perte, remboursement partiel après recyclage.",
	},
	parcel_ui_pay = {
		en = "Pay %s in total",
		ru = "Оплатить всё: %s",
		fr = "Payer le total : %s",
	},
	parcel_ui_job = {
		en = "Sealed parcel #%d · Courier fee: %s",
		ru = "Запечатанная посылка №%d · Курьеру: %s",
		fr = "Colis scellé nº %d · Livraison : %s",
	},
	parcel_ui_mine = {
		en = "Your parcel #%d · Delivery paid: %s",
		ru = "Ваша посылка №%d · За доставку уплачено: %s",
		fr = "Votre colis nº %d · Livraison payée : %s",
	},
	parcel_ui_reward = {
		en = "Parcel #%d · Recycling reward: %s",
		ru = "Посылка №%d · За переработку: %s",
		fr = "Colis nº %d · Prime de recyclage : %s",
	},
	parcel_ui_take = {
		en = "Take job",
		ru = "Взять",
		fr = "Réserver",
	},
	parcel_ui_release = {
		en = "Release booking",
		ru = "Отменить бронь",
		fr = "Annuler la réservation",
	},
	parcel_ui_collect = {
		en = "Pick up",
		ru = "Забрать",
		fr = "Retirer",
	},
	parcel_ui_open = {
		en = "Open",
		ru = "Вскрыть",
		fr = "Ouvrir",
	},
	parcel_ui_recycle = {
		en = "Hand in",
		ru = "Сдать",
		fr = "Remettre",
	},
	parcel_ui_cancel = {
		en = "Cancel delivery",
		ru = "Отменить доставку",
		fr = "Annuler la livraison",
	},
	parcel_ui_refund = {
		en = "Cancel parcel #%d before pickup? You’ll get a full refund for the items and delivery.",
		ru = "Отменить посылку №%d до выдачи курьеру? Деньги за товары и доставку вернутся полностью.",
		fr = "Annuler le colis nº %d avant le retrait ? Les articles et la livraison seront intégralement remboursés.",
	},
	parcel_ui_distance = {
		en = "Seller: %d m away. Delivery: %d m from the seller as the crow flies. You can cancel only before pickup.",
		ru = "До торговца %d м, от него до точки %d м по прямой. Отменить бронь можно только до получения мешка.",
		fr = "Vendeur à %d m. Livraison à %d m du vendeur à vol d’oiseau. Annulation possible avant le retrait uniquement.",
	},
	parcel_ui_cooldown = {
		en = "You can take another delivery in %d s",
		ru = "Взять следующую доставку можно через %d с",
		fr = "Prochaine réservation possible dans %d s",
	},
	parcel_ui_occupied = {
		en = "Finish your current delivery first",
		ru = "Сначала завершите текущую доставку",
		fr = "Terminez d’abord la livraison en cours",
	},
	parcel_ui_task = {
		en = "F · Contract board · #%d: %s",
		ru = "F · Доска заказов · №%d: %s",
		fr = "F · Contrats · Nº %d : %s",
	},
	parcel_ui_buyer_task = {
		en = "F · Criminal Services · My Contracts · #%d: %s",
		ru = "F · Криминальные услуги · Мои заказы · №%d: %s",
		fr = "F · Services criminels · Mes contrats · Nº %d : %s",
	},
	parcel_ui_busy = {
		en = "Processing the receipt",
		ru = "Идёт расчёт по чеку",
		fr = "Traitement du bon en cours",
	},
	parcel_ui_open_buyer = {
		en = "Waiting for a courier. The meeting point is on the map",
		ru = "Ждём курьера. Место встречи отмечено на карте",
		fr = "En attente d’un livreur. Rendez-vous indiqué sur la carte",
	},
	parcel_ui_reserved_buyer = {
		en = "Courier booked. Waiting for pickup at the shop",
		ru = "Курьер найден. Ждём, пока он заберёт мешок у торговца",
		fr = "Livreur trouvé. En attente du retrait en boutique",
	},
	parcel_ui_meet = {
		en = "Meet the courier at the delivery point to open the bag",
		ru = "Встретьте курьера в точке доставки, чтобы вскрыть мешок",
		fr = "Rejoignez le livreur au point de livraison pour ouvrir le sac",
	},
	parcel_ui_ready = {
		en = "Courier nearby. Select Open to receive the items",
		ru = "Курьер рядом. Нажмите «Вскрыть», чтобы получить товары",
		fr = "Livreur à proximité. Cliquez sur Ouvrir pour recevoir les articles",
	},
	parcel_ui_pickup = {
		en = "Go to the seller marked on the map for the sealed bag",
		ru = "Подойдите за мешком к торговцу, отмеченному на карте",
		fr = "Allez chercher le sac chez le vendeur indiqué sur la carte",
	},
	parcel_ui_here = {
		en = "Select Pick up. You cannot cancel after pickup",
		ru = "Нажмите «Забрать». После этого отменить бронь нельзя",
		fr = "Cliquez sur Retirer. Annulation impossible après le retrait",
	},
	parcel_ui_deliver = {
		en = "Bring the sealed bag to the delivery point",
		ru = "Отнесите запечатанный мешок в точку доставки",
		fr = "Apportez le sac scellé au point de livraison",
	},
	parcel_ui_wait = {
		en = "Stay near the buyer until they open the bag",
		ru = "Оставайтесь рядом с покупателем, пока он не вскроет мешок",
		fr = "Restez près du client jusqu’à l’ouverture du sac",
	},
	parcel_ui_dropped = {
		en = "Bag dropped. A gang member or police officer can claim it for recycling",
		ru = "Мешок выпал. Бандит или полицейский может забрать его на переработку",
		fr = "Sac au sol. Un gangster ou un policier peut le récupérer pour recyclage",
	},
	parcel_ui_intercepted = {
		en = "Bag intercepted for recycling",
		ru = "Мешок перехватили для переработки",
		fr = "Sac intercepté pour recyclage",
	},
	parcel_ui_dealer = {
		en = "Hand the bag in to the criminal dealer for half the fee",
		ru = "Сдайте мешок нелегальному торговцу за половину платы за доставку",
		fr = "Remettez le sac au receleur pour la moitié des frais de livraison",
	},
	parcel_ui_destroyer = {
		en = "Hand the bag in at the police destroyer for half the fee",
		ru = "Сдайте мешок у уничтожителя в участке за половину платы за доставку",
		fr = "Remettez le sac au broyeur du commissariat pour la moitié des frais de livraison",
	},
	parcel_ui_abandoned = {
		en = "Buyer left. Hand the bag in to the criminal dealer or at the destroyer",
		ru = "Покупатель вышел. Сдайте мешок в участке или нелегальному торговцу",
		fr = "Client déconnecté. Remettez le sac au receleur ou au broyeur",
	},
}

