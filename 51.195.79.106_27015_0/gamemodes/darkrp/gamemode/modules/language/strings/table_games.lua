-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/language/strings/table_games.lua
return {

	-- Gametables
	gametable_title = {
		en = "Game table",
		ru = "Игровой стол",
		fr = "Table de jeu",
	},
	gametable_game_chess = {
		en = "Chess", ru = "Шахматы", fr = "Échecs",
	},
	gametable_game_durak = {
		en = "Durak", ru = "Дурак", fr = "Dourak",
	},
	gametable_game_holdem = {
		en = "Texas Hold'em",
		ru = "Техасский холдем",
		fr = "Texas Hold'em",
	},

	-- Gametables: Texas Hold'em
	holdem_waiting = {
		en = "Waiting for at least two players",
		ru = "Ожидание минимум двух игроков",
		fr = "En attente d'au moins deux joueurs",
	},
	holdem_preflop = {en = "Preflop", ru = "Префлоп", fr = "Préflop"},
	holdem_flop = {en = "Flop", ru = "Флоп", fr = "Flop"},
	holdem_turn = {en = "Turn", ru = "Тёрн", fr = "Turn"},
	holdem_river = {en = "River", ru = "Ривер", fr = "River"},
	holdem_showdown = {en = "Showdown", ru = "Вскрытие", fr = "Abattage"},
	holdem_fold = {
		en = "Fold",
		ru = "Пас",
		fr = "Se coucher",
	},
	holdem_check = {en = "Check", ru = "Чек", fr = "Parole"},
	holdem_call = {
		en = "Call %d",
		ru = "Уравнять: %d",
		fr = "Suivre : %d",
	},
	holdem_raise = {en = "Raise", ru = "Повысить", fr = "Relancer"},
	holdem_allin = {en = "All-in", ru = "Олл-ин", fr = "Tapis"},
	holdem_out = {
		en = "Out: no chips left",
		ru = "Выбыли: фишки закончились",
		fr = "Éliminé : plus de jetons",
	},
	holdem_return_wait = {
		en = "Back at the table. You will join the next hand.",
		ru = "Вы вернулись за стол. Участие со следующей раздачи.",
		fr = "De retour à la table. Vous jouerez la prochaine main.",
	},
	holdem_confirm = {
		en = "Place bet",
		ru = "Сделать ставку",
		fr = "Miser",
	},
	holdem_less = {en = "Less", ru = "Меньше", fr = "Moins"},
	holdem_more = {en = "More", ru = "Больше", fr = "Plus"},
	holdem_raise_choice = {
		en = "Raise to %d | Range: %d–%d",
		ru = "Повышение до %d | Допустимо: %d–%d",
		fr = "Relancer à %d | Limites : %d–%d",
	},
	holdem_raise_controls = {
		en = "A/D: amount   G: place bet   R: cancel",
		ru = "A/D: сумма   G: сделать ставку   R: отмена",
		fr = "A/D : montant   G : miser   R : annuler",
	},
	holdem_view_controls = {
		en = "Shift: overhead view",
		ru = "Shift: вид сверху",
		fr = "Maj : vue du dessus",
	},
	holdem_cancel = {en = "Cancel", ru = "Отмена", fr = "Annuler"},
	holdem_pot = {
		en = "Pot: %d",
		ru = "Банк: %d",
		fr = "Pot : %d",
	},
	holdem_sidepot = {
		en = "Side pot %d: %d",
		ru = "Побочный банк %d: %d",
		fr = "Pot annexe %d : %d",
	},
	holdem_stack = {
		en = "Chips: %d",
		ru = "Фишки: %d",
		fr = "Jetons : %d",
	},
	holdem_bot = {
		en = "Bot %d",
		ru = "Бот %d",
		fr = "Bot %d",
	},
	holdem_empty = {
		en = "Empty seat",
		ru = "Свободное место",
		fr = "Place libre",
	},
	holdem_your_turn = {
		en = "Your turn · %d s",
		ru = "Ваш ход · %d с",
		fr = "À vous · %d s",
	},
	holdem_player_turn = {
		en = "%s to act · %d s",
		ru = "Ходит %s · %d с",
		fr = "À %s de jouer · %d s",
	},
	holdem_next_hand = {
		en = "Next hand in %d s",
		ru = "Следующая раздача через %d с",
		fr = "Prochaine main dans %d s",
	},
	holdem_wins = {
		en = "%s wins %d",
		ru = "%s получает %d",
		fr = "%s remporte %d",
	},
	holdem_virtual = {
		en = "Practice chips only. RP money is not used.",
		ru = "Учебные фишки. RP-деньги не используются.",
		fr = "Jetons d'entraînement. Aucun argent RP utilisé.",
	},
	holdem_controls = {
		en = "Press the keys shown on the action buttons. Shift: overhead view",
		ru = "Действия: клавиши, указанные на кнопках. Shift: вид сверху",
		fr = "Utilisez les touches indiquées sur les boutons. Maj : vue du dessus",
	},
	holdem_hand_high_card = {
		en = "High card",
		ru = "Старшая карта",
		fr = "Carte haute",
	},
	holdem_hand_pair = {
		en = "One pair",
		ru = "Пара",
		fr = "Paire",
	},
	holdem_hand_two_pair = {
		en = "Two pair",
		ru = "Две пары",
		fr = "Deux paires",
	},
	holdem_hand_three_kind = {
		en = "Three of a kind",
		ru = "Тройка",
		fr = "Brelan",
	},
	holdem_hand_straight = {en = "Straight", ru = "Стрит", fr = "Quinte"},
	holdem_hand_flush = {en = "Flush", ru = "Флеш", fr = "Couleur"},
	holdem_hand_full_house = {
		en = "Full house",
		ru = "Фулл-хаус",
		fr = "Full",
	},
	holdem_hand_four_kind = {
		en = "Four of a kind",
		ru = "Каре",
		fr = "Carré",
	},
	holdem_hand_straight_flush = {
		en = "Straight flush",
		ru = "Стрит-флеш",
		fr = "Quinte flush",
	},

	-- Gametables: Durak
	durak_waiting = {
		en = "Waiting for both players",
		ru = "Ожидание двух игроков",
		fr = "En attente des deux joueurs",
	},
	durak_attack = {
		en = "Attack or throw in a matching rank",
		ru = "Ходите или подкидывайте карты того же достоинства",
		fr = "Attaquez ou ajoutez une carte de même valeur",
	},
	durak_defend = {
		en = "Select a card, then the attack to cover",
		ru = "Выберите карту, затем карту на столе, которую хотите побить",
		fr = "Choisissez une carte puis l'attaque à couvrir",
	},
	durak_defend_hand = {
		en = "Defense 1/2: select a card IN YOUR HAND",
		ru = "Защита 1/2: выберите свою карту В РУКЕ",
		fr = "Défense 1/2 : choisissez une carte DANS VOTRE MAIN",
	},
	durak_defend_target = {
		en = "Defense 2/2: now click a card ON THE TABLE",
		ru = "Защита 2/2: теперь нажмите карту НА СТОЛЕ",
		fr = "Défense 2/2 : cliquez maintenant sur une carte SUR LA TABLE",
	},
	durak_cover_here = {
		en = "LMB: cover",
		ru = "ЛКМ: побить",
		fr = "Clic gauche : couvrir",
	},
	durak_taking = {
		en = "Defender takes; attacker may still throw in",
		ru = "Защитник берёт; атакующий ещё может подкинуть",
		fr = "Le défenseur prend ; l'attaquant peut encore ajouter",
	},
	durak_opponent = {
		en = "Opponent's move",
		ru = "Ход соперника",
		fr = "Tour de l'adversaire",
	},
	durak_win = {
		en = "You win",
		ru = "Вы победили",
		fr = "Vous avez gagné",
	},
	durak_lose = {
		en = "You are the durak",
		ru = "Вы остались в дураках",
		fr = "Vous êtes le dourak",
	},
	durak_draw = {
		en = "Draw", ru = "Ничья", fr = "Égalité",
	},
	durak_take = {
		en = "Take", ru = "Беру", fr = "Prendre",
	},
	durak_done = {
		en = "Done",
		ru = "Бито / больше не подкидываю",
		fr = "Terminer",
	},
	durak_restart = {
		en = "New game",
		ru = "Новая партия",
		fr = "Nouvelle partie",
	},
	durak_deck = {
		en = "Deck: %d   Discard: %d",
		ru = "Колода: %d   Отбой: %d",
		fr = "Pioche : %d   Défausse : %d",
	},
	durak_bot = {
		en = "Random bot",
		ru = "Случайный бот",
		fr = "Bot aléatoire",
	},
	durak_seat = {
		en = "Seat %d",
		ru = "Место %d",
		fr = "Place %d",
	},
	durak_hand_count = {
		en = "Cards: %d",
		ru = "Карты: %d",
		fr = "Cartes : %d",
	},
	durak_controls = {
		en = "LMB: select / play   RMB: cancel   R: take   D: done   Enter: new game   Shift: overhead view",
		ru = "ЛКМ: выбрать / сыграть   ПКМ: отмена   R: беру   D: бито   Enter: новая партия   Shift: вид сверху",
		fr = "Clic gauche : choisir / jouer   Clic droit : annuler   R : prendre   D : terminer   Entrée : rejouer   Maj : vue du dessus",
	},
	gametable_game_riichi = {
		en = "Riichi mahjong",
		ru = "Риичи-маджонг",
		fr = "Mahjong riichi",
	},
	gametable_new_game = {
		en = "Choose a game",
		ru = "Выбор игры",
		fr = "Choisir un jeu",
	},
	gametable_players = {
		en = "%d players",
		ru = "Игроков: %d",
		fr = "%d joueurs",
	},
	gametable_bots = {
		en = "Play with bots",
		ru = "Играть с ботами",
		fr = "Jouer avec des robots",
	},
	gametable_choose_hint = {
		en = "Choose a game to set up a new match.",
		ru = "Выберите игру для новой партии.",
		fr = "Choisissez un jeu pour préparer une partie.",
	},
	gametable_bots_hint = {
		en = "Bots will take the seats reserved by this game.",
		ru = "Боты займут выделенные игрой места.",
		fr = "Les robots occuperont les places prévues par ce jeu.",
	},
	gametable_no_bots = {
		en = "This game does not support bots yet.",
		ru = "В этой игре боты пока не поддерживаются.",
		fr = "Ce jeu ne prend pas encore en charge les robots.",
	},
	gametable_reset_hint = {
		en = "Starting a new match resets the current game. All seats must be empty. Only the owner and administrators can change these settings.",
		ru = "Новая партия сбросит текущую игру. Все места должны быть свободны. Настройки доступны владельцу и администраторам.",
		fr = "Une nouvelle partie réinitialise le jeu en cours. Toutes les places doivent être libres. Seuls le propriétaire et les administrateurs peuvent modifier ces réglages.",
	},
	gametable_start = {
		en = "Start a new match",
		ru = "Начать новую партию",
		fr = "Lancer une nouvelle partie",
	},
	gametable_occupied = {
		en = "Wait for all players to leave their seats",
		ru = "Дождитесь освобождения всех мест",
		fr = "Attendez que toutes les places soient libres",
	},

	-- Gametables: Riichi
	riichi_title = {
		en = "RIICHI MAHJONG",
		ru = "РИИЧИ-МАДЖОНГ",
		fr = "MAHJONG RIICHI",
	},
	riichi_empty_seat = {
		en = "Empty seat %d",
		ru = "Свободное место %d",
		fr = "Place libre %d",
	},
	riichi_bot_name = {
		en = "Bot %d",
		ru = "Бот %d",
		fr = "Robot %d",
	},
	riichi_phase_waiting = {
		en = "Waiting for four players",
		ru = "Ожидание четырёх игроков",
		fr = "En attente de quatre joueurs",
	},
	riichi_phase_discard = {
		en = "Choose a discard",
		ru = "Выбор сброса",
		fr = "Choisissez une défausse",
	},
	riichi_phase_response = {
		en = "Waiting for calls",
		ru = "Ожидание объявлений",
		fr = "En attente des annonces",
	},
	riichi_phase_result = {
		en = "Hand result",
		ru = "Итоги раздачи",
		fr = "Résultat de la manche",
	},
	riichi_phase_finished = {
		en = "Match finished",
		ru = "Партия завершена",
		fr = "Partie terminée",
	},
	riichi_turn = {
		en = "%s's turn",
		ru = "Ход: %s",
		fr = "Au tour de %s",
	},
	riichi_deadline = {
		en = "%s | %d s",
		ru = "%s | %d с",
		fr = "%s | %d s",
	},
	riichi_sending = {
		en = "Waiting for the server",
		ru = "Ожидание сервера",
		fr = "En attente du serveur",
	},
	riichi_paused = {
		en = "Paused: waiting for players to return",
		ru = "Пауза: ожидаем возвращения игроков",
		fr = "Pause : retour des joueurs attendu",
	},
	riichi_round = {
		en = "East %d | Honba %d | Sticks %d",
		ru = "Восток %d | Хонба %d | Палочки %d",
		fr = "Est %d | Honba %d | Bâtons %d",
	},
	riichi_south_round = {
		en = "South %d | Honba %d | Sticks %d",
		ru = "Юг %d | Хонба %d | Палочки %d",
		fr = "Sud %d | Honba %d | Bâtons %d",
	},
	riichi_wall = {
		en = "Live wall: %d",
		ru = "В живой стене: %d",
		fr = "Mur vivant : %d",
	},
	riichi_result_points = {
		en = "%d points",
		ru = "%d очков",
		fr = "%d points",
	},
	riichi_shanten = {
		en = "To tenpai: %d",
		ru = "До тенпая: %d",
		fr = "Avant tenpai : %d",
	},
	riichi_tenpai = {
		en = "Tenpai", ru = "Тенпай", fr = "Tenpai",
	},
	riichi_hand_complete = {
		en = "Complete hand",
		ru = "Рука собрана",
		fr = "Main complète",
	},
	riichi_no_yaku = {
		en = "NO YAKU",
		ru = "НЕТ ЯКУ",
		fr = "SANS YAKU",
	},
	riichi_players = {
		en = "Players: %d / 4",
		ru = "Игроки: %d / 4",
		fr = "Joueurs : %d / 4",
	},
	riichi_ura = {
		en = "Ura indicators: %s",
		ru = "Ура-дора: %s",
		fr = "Indicateurs ura : %s",
	},
	riichi_aim_hint = {
		en = "Aim at a tile or table button and click | F3: cursor",
		ru = "Наведи на кость или кнопку стола и нажми ЛКМ | F3: курсор",
		fr = "Visez une tuile ou un bouton et cliquez | F3 : curseur",
	},
	riichi_cursor_hint = {
		en = "Click tiles and buttons directly on the table | F3: look around",
		ru = "Выбирай кости и кнопки прямо на столе | F3: осмотреться",
		fr = "Cliquez les tuiles et boutons sur la table | F3 : regarder autour",
	},
	riichi_rules = {
		en = "Rules", ru = "Правила", fr = "Règles",
	},
	riichi_back = {
		en = "Back", ru = "Назад", fr = "Retour",
	},
	riichi_previous = {
		en = "Previous", ru = "Ранее", fr = "Précédent",
	},
	riichi_next = {
		en = "Next", ru = "Далее", fr = "Suivant",
	},
	riichi_cancel_riichi = {
		en = "Cancel riichi selection",
		ru = "Отменить выбор риичи",
		fr = "Annuler le choix riichi",
	},
	riichi_action_discard = {
		en = "Discard", ru = "Сбросить", fr = "Défausser",
	},
	riichi_action_riichi = {
		en = "Riichi", ru = "Риичи", fr = "Riichi",
	},
	riichi_action_tsumo = {
		en = "Tsumo", ru = "Цумо", fr = "Tsumo",
	},
	riichi_action_ron = {
		en = "Ron", ru = "Рон", fr = "Ron",
	},
	riichi_action_chi = {
		en = "Chi", ru = "Чи", fr = "Chi",
	},
	riichi_action_pon = {
		en = "Pon", ru = "Пон", fr = "Pon",
	},
	riichi_action_kan = {
		en = "Kan", ru = "Кан", fr = "Kan",
	},
	riichi_action_ankan = {
		en = "Closed kan",
		ru = "Закрытый кан",
		fr = "Kan fermé",
	},
	riichi_action_kakan = {
		en = "Added kan",
		ru = "Добавленный кан",
		fr = "Kan ajouté",
	},
	riichi_action_pass = {
		en = "Pass", ru = "Пас", fr = "Passer",
	},
	riichi_action_ready = {
		en = "Ready", ru = "Готов", fr = "Prêt",
	},
	riichi_action_abort = {
		en = "Nine terminals draw",
		ru = "Ничья: девять терминалов",
		fr = "Nulle : neuf terminales",
	},
	riichi_rules_text = {
		en = "Four players, 25,000 points, East round with dealer repeats. With bots enabled, seats 2-4 make random legal moves and ready automatically. A turn takes 30 seconds; calls have 8 seconds. A missing player pauses the match for up to 120 seconds. Open tanyao and multiple ron are allowed. No red fives, nagashi mangan, pao, double yakuman, dealer stop, uma or oka. Points are not character money. Aim at your highlighted tile and click to discard. Select Riichi first, then its discard. F3 toggles the cursor without opening a window. After each hand all human players must choose Ready.",
		ru = "Четыре игрока, 25 000 очков, восточный раунд с повторами дилера. При включённых ботах места 2-4 делают случайные допустимые ходы и автоматически выбирают «Готов». Ход: 30 секунд, ответ на сброс: 8 секунд. При выходе игрока пауза до 120 секунд. Открытый танъяо и несколько рон разрешены. Без красных пятёрок, нагаси манган, пао, удвоенных якуманов, досрочного окончания дилером, ума и ока. Очки не связаны с деньгами персонажа. Для сброса наведи на подсвеченную кость и нажми ЛКМ. Для риичи сначала выбери Риичи, затем кость. F3 включает курсор без открытия окна. После раздачи живые игроки выбирают «Готов».",
		fr = "Quatre joueurs, 25 000 points, tour Est avec répétitions du donneur. Si les robots sont activés, les places 2-4 jouent au hasard parmi les actions légales et choisissent Prêt automatiquement. Un tour dure 30 secondes ; les annonces ont 8 secondes. Un joueur absent met la partie en pause jusqu'à 120 secondes. Tanyao ouvert et ron multiples autorisés. Sans cinq rouges, nagashi mangan, pao, double yakuman, arrêt du donneur, uma ni oka. Les points ne sont pas l'argent du personnage. Visez votre tuile en surbrillance et cliquez pour défausser. Choisissez Riichi avant sa défausse. F3 active le curseur sans fenêtre. Après chaque manche, les joueurs humains choisissent Prêt.",
	},

	-- Gametables: Chess
		gametable_chess_checkmate_white = {
		en = "Checkmate! White wins!",
		ru = "Шах и мат! Победа белых!",
		fr = "Echec et mat ! Les blancs gagnent !",
	},
	gametable_chess_checkmate_black = {
		en = "Checkmate! Black wins!",
		ru = "Шах и мат! Победа чёрных!",
		fr = "Echec et mat ! Les noirs gagnent !",
	},
	gametable_chess_stalemate = {
		en = "Stalemate. Draw!",
		ru = "Пат. Ничья!",
		fr = "Pat. Partie nulle !",
	},
	gametable_chess_dead = {
		en = "Draw: checkmate is impossible with the remaining material.",
		ru = "Ничья: оставшимися фигурами невозможно поставить мат.",
		fr = "Partie nulle : le materiel restant ne permet aucun mat.",
	},
	gametable_chess_fivefold = {
		en = "Draw by fivefold repetition.",
		ru = "Ничья: пятикратное повторение позиции.",
		fr = "Partie nulle par repetition de la position cinq fois.",
	},
	gametable_chess_seventyfive = {
		en = "Draw: 75 moves per side without a pawn move or capture.",
		ru = "Ничья: 75 ходов каждой стороны без хода пешкой и взятия.",
		fr = "Partie nulle : 75 coups par camp sans mouvement de pion ni prise.",
	},
	gametable_chess_check_white = {
		en = "White is in check!",
		ru = "У белых шах!",
		fr = "Les blancs sont en echec !",
	},
	gametable_chess_check_black = {
		en = "Black is in check!",
		ru = "У чёрных шах!",
		fr = "Les noirs sont en echec !",
	},
	gametable_chess_promotion = {
		en = "Choose a promotion piece",
		ru = "Выберите фигуру для превращения",
		fr = "Choisissez une piece de promotion",
	},
	gametable_chess_your_turn = {
		en = "Your turn",
		ru = "Ваш ход",
		fr = "A vous de jouer",
	},
	gametable_chess_opponent_turn = {
		en = "Opponent's turn",
		ru = "Ход соперника",
		fr = "Tour de l'adversaire",
	},
	gametable_chess_white_turn = {
		en = "White to move",
		ru = "Ход белых",
		fr = "Aux blancs de jouer",
	},
	gametable_chess_black_turn = {
		en = "Black to move",
		ru = "Ход чёрных",
		fr = "Aux noirs de jouer",
	},
	gametable_chess_controls = {
		en = "Hold Shift: top view and cursor | LMB: select / move | RMB: cancel",
		ru = "Удерживайте Shift: вид сверху и курсор | ЛКМ: выбрать / ходить | ПКМ: отмена",
		fr = "Maintenir Maj : vue du dessus et curseur | Clic gauche : choisir / jouer | Clic droit : annuler",
	},
}

