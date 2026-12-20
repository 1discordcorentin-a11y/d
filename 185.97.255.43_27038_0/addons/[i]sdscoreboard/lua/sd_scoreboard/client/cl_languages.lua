-- oink.industries
-- lua source: addons/[i]sdscoreboard/lua/sd_scoreboard/client/cl_languages.lua
LANGUAGE = LANGUAGE or {}

SD_SCOREBOARD_GMS.Languages = {
	{
		name 				= "English",

		players 			= "Players",
		options 			= "Settings",

		fadmin 				= "FAdmin",
		ulx 				= "ULX",

		sessionUnderTotal 	= "Session under total play time",
		groupUnderName		= "Group under name",
		jobsUnderName 		= "jobs under name",
		plyName 			= "Player Name",
		plyTime 			= "Play Time",
        voiceMode           = "Voice Mode",
		kills 				= "Kills",
		deaths 				= "Deaths",
		ping 				= "Ping",
		mute 				= "Mute",

		userGroups 			= "User Groups",
		jobs 				= "Jobs",
		UserName 			= "Name",
		Money 				= "Money",

		openSteam 			= "Open Steam profile",
		copySteamID 		= "Copy SteamID",
		copySteamID64 		= "Copy SteamID64",
        toSpectate          = "Spectate",

		bcgBlur 			= "Background Blur",
		fullscreen 			= "Fullscreen",

		job 				= "Job",
		likes 				= "Likes",

		base 				= "Base",

		ok 					= "OK",
		cancel 				= "Cancel",
		enterText 			= "Enter Text",
		reason 				= "Reason",

		settings 			= "Settings",

		theme 				= "Theme",
		selectColor 		= "Select a color schemes",
		language 			= "Languages",
		SelectLanguage		= "Select a language",

		plyNotFound 		= "Player not found!",
		already 	 		= "You already liked this player, please wait one day!",
		youLiked 			= "You liked the player #arg",
		cannotLike 			= "You can't set likes yourself!",
		wait 				= "Wait before reporting the player again!",
		reported 			= "You have reported a player! #arg admin(s) have received your message!",
		reporting 			= "Player #arg reporting #arg reason #arg",

		Search 				= "Search player",
		SearchCmds 			= "Search commands",

		report 				= "Report",
		reason 				= "Reason",
		commands 			= "Commands",

		create 				= "Create",
		update 				= "Update",

		disable 			= "Disable",
		enable 				= "Enable",

		openoverlay 		= "Open in overlay",
		clipboard			= "Copy link to clipboard",

		ByNone 				= "Do not sort",
		ByTeam 				= "Teams (also DarkRP jobs)",
		ByGroup 			= "User Groups",

		tablsLinks			= "Tabs - Links",
		tablsLinksDesc		= "Add your links to the left side panel",
		tablsCmds 			= "Tabs - Cmds",
		tablsCmdsDesc 		= "Add your cmds to the left side panel",
		columnsOnPly 		= "Columns on players",
		columnsOnPlyDesc 	= "Information columns on the player panel",
		adminMods 			= "Admin mods",
		adminModsDesc 		= "Which admin mod commands are displayed in the player profile",
		hidePlayers 		= "Hide players",
		hidePlayersDesc		= "Hides players on the list",
		catUserGroups 		= "Categories - User Groups",
		catUserGroupsDesc	= "Customize colors, names and sort user groups in categories",

		admSettings 		= "Admin Settings",
		selectSettingsTab 	= "Select a settings tab",

		customHostName 		= "Custom host name",
		CategoriesBy 		= "Categories by",
		playerSortBy		= "Players sort by",

		enterGroup 			= "Enter User Group",
		enterName 			= "Enter Name",
		enterSteamid		= "Enter SteamID",
		enterLink			= "Enter Link",
		enterCmd			= "Enter console command",

		teleport 			= "Teleport",
		goto 				= "Goto",
        ["return"]          = "Return",
		spectate 			= "Spectate",
		kick 				= "Kick",
		ban 				= "Ban",

		common 				= "Common"
	},
	{
		name 				= "Russian",

		players 			= "Игроки",
		options 			= "Настройки",

		fadmin 				= "FAdmin",
		ulx 				= "ULX",

		sessionUnderTotal 	= "Текушее время игры под общим",
		groupUnderName		= "Группа игрока под никнеймом",
		jobsUnderName 		= "Профессия под никнеймом",
		plyName 			= "Имя игрока",
		plyTime 			= "Время игры",
        voiceMode           = "Канал связи",
		kills 				= "Убийства",
		deaths 				= "Смерти",
		ping 				= "Пинг",
		mute 				= "Мут",

		userGroups 			= "Группа игрока",
		jobs 				= "Профессия",
		UserName 			= "Имя",
		Money 				= "Деньги",

		openSteam 			= "Открыть Steam профиль",
		copySteamID 		= "Скопировать SteamID",
		copySteamID64 		= "Скопировать SteamID64",
        toSpectate          = "Наблюдать",

		bcgBlur 			= "Размытие фона",
		fullscreen 			= "На весь экран",

		job 				= "Профессия",
		likes 				= "Лайков",

		base 				= "Основные",

		ok 					= "OK",
		cancel 				= "Отмена",
		enterText 			= "Введите текст",
		reason 				= "Причина",

		settings 			= "Настройки",

		theme 				= "Цветовые схемы",
		selectColor 		= "Выберите цветовую схему",
		language 			= "Языки",
		SelectLanguage		= "Выберите язык",

		plyNotFound 		= "Игрок не найден!",
		already 	 		= "Вы уже лайкнули этого игрока, пожалуйста подождите день прежде чем снова делать это!",
		youLiked 			= "Вы лайкнули #arg",
		cannotLike 			= "Вы не можете лайкнуть себя!",
		wait 				= "Подождите прежде чем снова жаловаться на этого игрока!",
		reported 			= "Вы пожаловались на игрока! #arg администратор(ов) увидели вашу жалобу!",
		reporting 			= "Игрок #arg пожаловался на #arg причина #arg",

		Search 				= "Найти игрока",
		SearchCmds 			= "Найти команду",

		report 				= "Жалоба",
		reason 				= "Причина",
		commands 			= "Команды",

		create 				= "Создать",
		update 				= "Обновить",

		disable 			= "Отключить",
		enable 				= "Включить",

		openoverlay 		= "Открыть в оверлее",
		clipboard			= "Скопировать ссылку",

		ByNone 				= "Не сортировать",
		ByTeam 				= "Команды (Также DarkRP професиии)",
		ByGroup 			= "Группы",

		tablsLinks			= "Вкладки - Ссылки",
		tablsLinksDesc		= "Добавьте свою ссылку как новую вкладку",
		tablsCmds 			= "Вкладки - Команды",
		tablsCmdsDesc 		= "Добавьте свою команду как новую вкладку",
		columnsOnPly 		= "Колонки на панелях игроков",
		columnsOnPlyDesc 	= "Информационные колонки на панелях игроков",
		adminMods 			= "Админ моды",
		adminModsDesc 		= "Команды каких админ модов отображать в списке команд игроков",
		hidePlayers 		= "Скрыть игроков",
		hidePlayersDesc		= "Скрывает игроков в списке игроков",
		catUserGroups 		= "Категории - Группы Игроков",
		catUserGroupsDesc	= "Кастоматизация цветов, имён и сортировка групп игроков в категориях",

		admSettings 		= "Адм. Настройки",
		selectSettingsTab 	= "Выберите вкладку",

		customHostName 		= "Кастомное имя сервера",
		CategoriesBy 		= "Создавать категории по",
		playerSortBy		= "Сортировать игроков по",

		enterGroup 			= "Введите группу игрока",
		enterName 			= "Введите имя",
		enterSteamid		= "Введите SteamID",
		enterLink			= "Введите ссылку",
		enterCmd			= "Введите консольную команду",

		teleport 			= "Телепорт игрока к себе",
		goto 				= "Телепорт к игроку",
		spectate 			= "Наблюдать",
		kick 				= "Кик",
		ban 				= "Бан",
        ["return"]              = "Вернуть игрока",

		common 				= "Основные"
	},
	{
		name 				= "Ukrainian",

		players 			= "Гравці",
		options 			= "Налаштування",

		fadmin 				= "FAdmin",
		ulx 				= "ULX",

		sessionUnderTotal 	= "Поточний час гри під загальним",
		groupUnderName		= "Група гравця під ніком",
		jobsUnderName 		= "Професія під ніком",
		plyName 			= "Ім'я гравця",
		plyTime 			= "Час гри",
		kills 				= "Вбивства",
		deaths 				= "Смерті",
		ping 				= "Пінг",
		mute 				= "Мут",

		userGroups 			= "Група гравця",
		jobs 				= "професія",
		UserName 			= "Ім'я",
		Money 				= "Гроші",

		openSteam 			= "Відкрити Steam профіль",
		copySteamID 		= "Скопіювати SteamID",
		copySteamID64 		= "Скопіювати SteamID64",

		bcgBlur 			= "Розмиття фону",
		fullscreen 			= "На весь екран",

		job 				= "Професія",
		likes 				= "Лайків",

		base 				= "Основні",

		ok 					= "OK",
		cancel 				= "Скасування",
		enterText 			= "Введіть текст",
		reason 				= "Причина",

		settings 			= "Налаштування",

		theme 				= "Колірні схеми",
		selectColor 		= "Виберіть колірну схему",
		language 			= "Мови",
		SelectLanguage		= "Виберіть мову",

		plyNotFound 		= "Гравця не знайдено!",
		already 	 		= "Ви вже лайкнули цього гравця, будь ласка почекайте день перш ніж знову робити це!",
		youLiked 			= "Ви лайкнули #arg",
		cannotLike 			= "Ви не можете лайкнути себе!",
		wait 				= "Зачекайте перш ніж знову скаржитися на цього гравця!",
		reported 			= "Ви поскаржилися на гравця! #arg адміністратор(ів) побачили вашу скаргу!",
		reporting 			= "Гравець #arg поскаржився на #arg причина #arg",

		Search 				= "Знайти гравця",
		SearchCmds 			= "Знайти команду",

		report 				= "Скарга",
		reason 				= "Причина",
		commands 			= "Команди",

		create 				= "Створити",
		update 				= "Оновити",

		disable 			= "Відключити",
		enable 				= "Увімкнути",

		openoverlay 		= "Відкрити в оверлее",
		clipboard			= "Копіювати",

		ByNone 				= "Не сортувати",
		ByTeam 				= "Команди (Також DarkRP професії)",
		ByGroup 			= "Групи",

		tablsLinks			= "Вкладки - Посилання",
		tablsLinksDesc		= "Додайте своє посилання як нову вкладку",
		tablsCmds 			= "Вкладки - Команди",
		tablsCmdsDesc 		= "Додайте свою команду як нову вкладку",
		columnsOnPly 		= "Колонки на панелях гравців",
		columnsOnPlyDesc 	= "Інформаційні колонки на панелях гравців",
		adminMods 			= "Адмін моди",
		adminModsDesc 		= "Команди яких адмін модов відображати в списку команд гравців",
		hidePlayers 		= "Приховати гравців",
		hidePlayersDesc		= "Приховати гравців в списку гравців",
		catUserGroups 		= "Категорії - Групи Гравців",
		catUserGroupsDesc	= "Кастоматізація кольорів, імен та сортування груп гравців в категоріях",

		admSettings 		= "Адм. налаштування",
		selectSettingsTab 	= "Виберіть вкладку",

		customHostName 		= "Своє ім'я сервера",
		CategoriesBy 		= "Створювати категорії по",
		playerSortBy		= "Сортувати гравців по",

		enterGroup 			= "Введіть групу гравця",
		enterName 			= "Введіть ім'я",
		enterSteamid		= "Введіть SteamID",
		enterLink			= "Введіть посилання",
		enterCmd			= "Введіть консольну команду",

		teleport 			= "Телепорт гравця до себе",
		goto 				= "Телепорт к гравцю",
		spectate 			= "Спостерігати",
		kick 				= "Кик",
		ban 				= "Бан",

		common 				= "Основні"
	},
	{
        name                = "French", -- by Down

        players             = "Joueurs",
        options             = "Paramètres",

        fadmin              = "FAdmin",
        ulx                 = "ULX",

        sessionUnderTotal   = "Temps jouer sur le serveur",
        groupUnderName      = "Groupe sous nom",
        jobsUnderName       = "Métier sous nom",
        plyName             = "Nom du joueur",
        plyTime             = "Temps jouer",
        kills               = "Tué(s)",
        deaths              = "Mort(s)",
        ping                = "Ping",
        mute                = "Muté",

        userGroups          = "Groupes d'utilisateurs",
        jobs                = "Métier",
        UserName            = "Nom",
        Money               = "Argent",

        openSteam           = "Ouvrir le profil Steam",
        copySteamID         = "Copier le SteamID",
        copySteamID64       = "Copier le SteamID64",

        bcgBlur             = "Flou d'arrière plan",
        fullscreen          = "Plein écran",

        job                 = "Métier",
        likes               = "J'aime",

        base                = "Base",

        ok                  = "OK",
        cancel              = "Retour",
        enterText           = "Entrer un texte",
        reason              = "Raison",

        settings            = "Paramètres",

        theme               = "Thème",
        selectColor         = "Sélectionnez un jeu de couleurs",
        language            = "Langue",
        SelectLanguage      = "Sélectionnez une langue",

        plyNotFound         = "Joueur non trouvé!",
        already             = "Vous avez déjà aimé ce joueur, veuillez patienter un jour!",
        youLiked            = "Vous avez aimé ce joueur #arg",
        cannotLike          = "Vous ne pouvez pas vous aimé!",
        wait                = "Attendez avant de signaler à nouveau le joueur!",
        reported            = "Vous avez signalé le joueur! #arg admin(s) ont reçu votre signalement!",
        reporting           = "Joueur #arg a signalé #arg raison #arg",

        Search              = "Cherchez Joueur",
        SearchCmds          = "Cherchez Commandes",

        report              = "Signalez",
        reason              = "Raison",
        commands            = "Commandes",

        create              = "Créer",
        update              = "Mise à jour",

        disable             = "Désactivé",
        enable              = "Activé",

        openoverlay         = "Ouvrir l'overlay",
        clipboard           = "Copier le lien dans le presse-papier",

        ByNone              = "Ne pas trier",
        ByTeam              = "Team (Métier du darkrp)",
        ByGroup             = "Groupes d'utilisateurs",

        tablsLinks          = "Onglet - Liens",
        tablsLinksDesc      = "Ajoutez vos liens dans le panneau latéral gauche",
        tablsCmds           = "Onglet - Cmds",
        tablsCmdsDesc       = "Ajoutez vos commandes dans le panneau latéral gauche",
        columnsOnPly        = "Colonnes sur les joueurs",
        columnsOnPlyDesc    = "Colonnes d'informations sur le panneau du joueur",
        adminMods           = "Panneau Admin",
        adminModsDesc       = "Quelles commandes d'administration sont affichées dans le profil du joueur",
        hidePlayers         = "Cacher joueurs",
        hidePlayersDesc     = "Cacher joueurs de la listes",
        catUserGroups       = "Catégories - Groupes d'utilisateurs",
        catUserGroupsDesc   = "Personnalisez les couleurs, les noms et triez les groupes d'utilisateurs par catégories",

        admSettings         = "Paramètres Admin",
        selectSettingsTab   = "Sélectionnez un onglet de paramètres",

        customHostName      = "Customiser le nom",
        CategoriesBy        = "Catégories par",
        playerSortBy        = "Joueurs trier par",

        enterGroup          = "entrer un groupes d'utilisateurs",
        enterName           = "Entrer un nom",
        enterSteamid        = "Enter un SteamID",
        enterLink           = "Enter un lien",
        enterCmd            = "Enter une commande console",

        teleport            = "Teleporter",
        goto                = "Aller à",
        spectate            = "Regarder",
        kick                = "Expulser",
        ban                 = "Bannir",

        common              = "Commun"
    },
    {
        name                = "Polskie", -- by Down

        players             = "Gracze",
        options             = "Opcje",

        fadmin              = "FAdmin",
        ulx                 = "ULX",

        sessionUnderTotal   = "Czas gry na serwerze",
        groupUnderName      = "Grupy według nazwy",
        jobsUnderName       = "Zawód według nazwy",
        plyName             = "Nazwa gracza",
        plyTime             = "Czas gry",
        kills               = "Morderstwo",
        deaths              = "Śmierć",
        ping                = "Świst",
        mute                = "Wylinka",

        userGroups          = "Grupy użytkowników",
        jobs                = "Praca",
        UserName            = "Nazwisko",
        Money               = "Srebro",

        openSteam           = "Otwórz Steam",
        copySteamID         = "Kopiować SteamID",
        copySteamID64       = "Kopiować SteamID64",

        bcgBlur             = "Rozmyty ekran",
        fullscreen          = "Pełny ekran",

        job                 = "Praca",
        likes               = "podoba mi się",

        base                = "Na podstawie",

        ok                  = "TAK",
        cancel              = "Powrót",
        enterText           = "Wprowadź tekst",
        reason              = "Powód",

        settings            = "Ustawienia",

        theme               = "Motyw",
        selectColor         = "Wybierz różne kolory",
        language            = "Język",
        SelectLanguage      = "Wybierz swój język",

        plyNotFound         = "Gracz nieodnaleziony!",
        already             = "Już polubiłeś tego gracza, poczekaj dzień!",
        youLiked            = "Podobał Ci się ten gracz #arg",
        cannotLike          = "Nie możesz siebie kochać!",
        wait                = "Poczekaj, zanim ponownie zgłosisz gracza!",
        reported            = "Zgłosiłeś gracza! #arg admin (y) otrzymali Twoje zgłoszenie!",
        reporting           = "Gracz #arg zgłosił #arg powód #arg",

        Search              = "Szukaj",
        SearchCmds          = "Szukaj zamówień",

        report              = "Zgłoszono",
        reason              = "Powód",
        commands            = "Zamówienia",

        create              = "Stwórz",
        update              = "Aktualizacja",

        disable             = "Dezaktywowane",
        enable              = "Włączone",

        openoverlay         = "Otwórz nakładkę",
        clipboard           = "Skopiuj do schowka",

        ByNone              = "Nie sortuj",
        ByTeam              = "Zespół (zawód Darkrp)",
        ByGroup             = "Grupy użytkowników",

        tablsLinks          = "Zakładka - Linki",
        tablsLinksDesc      = "Dodaj swoje linki w lewym panelu bocznym",
        tablsCmds           = "Zakładki - Cmds",
        tablsCmdsDesc       = "Dodaj elementy sterujące w panelu po lewej stronie",
        columnsOnPly        = "Kolumna o graczach",
        columnsOnPlyDesc    = "Kolumny informacyjne na panelu gracza",
        adminMods           = "Panel administratora",
        adminModsDesc       = "Jakie elementy sterujące administratora są wyświetlane w profilu gracza",
        hidePlayers         = "Ukryj graczy",
        hidePlayersDesc     = "Ukryj listy graczy",
        catUserGroups       = "Kategorie - grupy użytkowników",
        catUserGroupsDesc   = "Dostosuj kolory, nazwy i sortuj grupy użytkowników według kategorii",

        admSettings         = "Ustawienia administratora",
        selectSettingsTab   = "wybierz kartę",

        customHostName      = "Dostosuj nazwę",
        CategoriesBy        = "Kategorie wg",
        playerSortBy        = "Gracze wg",

        enterGroup          = "Wprowadź grupę",
        enterName           = "Wpisz imię",
        enterSteamid        = "Wpisz SteamID",
        enterLink           = "Wpisz link",
        enterCmd            = "Wprowadź zamówienie",

        teleport            = "Teleport",
        goto                = "Iść do",
        spectate            = "Zegarek",
        kick                = "Usunąć",
        ban                 = "Wygnać",

        common              = "Wspólny"
    },
    {
		name 				= "Turkish", -- By Wolflix

		players 			= "Oyuncular",
		options 			= "Ayarlar",

		fadmin 				= "FAdmin",
		ulx 				= "ULX",

		sessionUnderTotal 	= "Toplam oynama süresinin altındaki mevcut süre",
		groupUnderName		= "İsim altında grup",
		jobsUnderName 		= "İsmin altında meslek",
		plyName 			= "Oyuncu İsmi",
		plyTime 			= "Oynama Süresi",
		kills 				= "Öldürmeler",
		deaths 				= "Ölümler",
		ping 				= "Gecikme",
		mute 				= "Sustur",

		userGroups 			= "Kullanıcı Grupları",
		jobs 				= "Meslekler",
		UserName 			= "İsim",
		Money 				= "Para",

		openSteam 			= "Steam Profilini Aç",
		copySteamID 		= "SteamID Kopyala",
		copySteamID64 		= "SteamID64 Kopyala",

		bcgBlur 			= "Arkaplan Bulanıklaştırması",
		fullscreen 			= "Tam Ekran",

		job 				= "Meslek",
		likes 				= "Beğeniler",

		base 				= "Ana Menü",

		ok 					= "OK",
		cancel 				= "İptal",
		enterText 			= "Metin yaz",
		reason 				= "Sebep",

		settings 			= "Ayarlar",

		theme 				= "Tema",
		selectColor 		= "Renk şeması seçiniz",
		language 			= "Diller",
		SelectLanguage		= "Bir dil seçiniz",

		plyNotFound 		= "Oyuncu bulunamadı!",
		already 	 		= "Bu oyuncuyu zaten beğendiniz, lütfen bir gün bekleyiniz!",
		youLiked 			= "Şu oyuncuyu beğendiniz #arg",
		cannotLike 			= "Kendini beğenemezsin!",
		wait 				= "Oyuncuyu şikayet etmeden önce bekleyiniz!",
		reported 			= "Şikayete dilmiş bir oyuncu var! #arg yetkililer mesajınızı almıştır!",
		reporting 			= "#arg şu oyuncuyu #arg şu sebeple şikayet etti #arg",

		Search 				= "Oyuncu ara",
		SearchCmds 			= "Komut ara",

		report 				= "Rapor",
		reason 				= "Sebep",
		commands 			= "Komutlar",

		create 				= "Yarat",
		update 				= "Güncelle",

		disable 			= "Devre Dışı Bırak",
		enable 				= "Aktif Et",

		openoverlay 		= "Yer paylaşımında aç",
		clipboard			= "Bağlantıyı panoya kopyala",

		ByNone 				= "Sıralama",
		ByTeam 				= "Takımlar (ve DarkRP meslekleri)",
		ByGroup 			= "Kullanıcı Grupları",

		tablsLinks			= "Sekmeler - Bağlantılar",
		tablsLinksDesc		= "Bağlantıları panelin sol kısmına ekleyiniz",
		tablsCmds 			= "Sekmeler - Komutlar",
		tablsCmdsDesc 		= "Panelin sol kısmına komutları ekleyiniz",
		columnsOnPly 		= "Oyunculardaki sütunlar",
		columnsOnPlyDesc 	= "Oyucu panelinde, oyuncuların bilgi sütunları",
		adminMods 			= "Yetkili modları",
		adminModsDesc 		= "Oyuncu profilinde hangi yetkili modu gözüksün",
		hidePlayers 		= "Oyuncuları Gizle",
		hidePlayersDesc		= "Listedeki oyuncuları gizle",
		catUserGroups 		= "Kategoriler - Kullanıcı Grupları",
		catUserGroupsDesc	= "Kategorilerdeki, renkleri, isimleri ve kullanıcı gruplarını özelleştir",

		admSettings 		= "Admin Ayarları",
		selectSettingsTab 	= "Bir ayar sekmesi seçin",

		customHostName 		= "Özel host ismi",
		CategoriesBy 		= "Kategorilere göre sırala",
		playerSortBy		= "Oyuncular göre sırala",

		enterGroup 			= "Oyuncu grubu giriniz",
		enterName 			= "İsim Giriniz",
		enterSteamid		= "SteamID Giriniz",
		enterLink			= "Bağlantı Giriniz",
		enterCmd			= "Konsol komutu giriniz",

		teleport 			= "Işınlan",
		goto 				= "Git",
		spectate 			= "İzle",
		kick 				= "At",
		ban 				= "Yasakla",

		common 				= "Yaygın"
	},
	{
        name                = "Spanish", -- by Goran

        players             = "Jugadores",
        options             = "Ajustes",

        fadmin              = "FAdmin",
        ulx                 = "ULX",

        sessionUnderTotal   = "Sesión debajo del tiempo total de juego",
        groupUnderName      = "Grupo debajo del nombre",
        jobsUnderName       = "trabajos debajo del nombre",
        plyName             = "Nombre del jugador",
        plyTime             = "Tiempo de juego",
        kills               = "Asesinatos",
        deaths              = "Muertes",
        ping                = "Latencia",
        mute                = "Silenciar",

        userGroups          = "Grupos de usuarios",
        jobs                = "Trabajos",
        UserName            = "Nombre",
        Money               = "Dinero",

        openSteam           = "Abrir perfil de Steam",
        copySteamID         = "Copiar SteamID",
        copySteamID64       = "Copiar SteamID64",

        bcgBlur             = "Difuminado del fondo",
        fullscreen          = "Pantalla completa",

        job                 = "Trabajo",
        likes               = "Me Gustas",

        base                = "Base",

        ok                  = "OK",
        cancel              = "Cancelar",
        enterText           = "Ingresar texto",
        reason              = "Razón",

        settings            = "Ajustes",

        theme               = "Tema",
        selectColor         = "Selecciona un esquema de colores",
        language            = "Lenguajes",
        SelectLanguage      = "Selecciona un lenguaje",

        plyNotFound         = "¡Jugador no encontrado!",
        already             = "¡Ya le has dado Me Gusta a esta jugador, espera un día!",
        youLiked            = "Le has dado Me Gusta a #arg",
        cannotLike          = "¡No puedes darte Me Gusta a ti mismo!",
        wait                = "¡Espera antes de reportar al mismo jugador!",
        reported            = "¡Has reportado a un jugador! ¡#arg administrador(es) han recibido tu mensaje!",
        reporting           = "El jugador #arg está reportando a #arg con la razón #arg",

        Search              = "Buscar jugador",
        SearchCmds          = "Buscar comandos",

        report              = "Reportar",
        reason              = "Razón",
        commands            = "Comandos",

        create              = "Crear",
        update              = "Actualizar",

        disable             = "Deshabilitar",
        enable              = "Habilitar",

        openoverlay         = "Abrir en emergente",
        clipboard           = "Copiar enlace al portapapeles",

        ByNone              = "No ordenar",
        ByTeam              = "Equipos (incluye trabajos de DarkRP)",
        ByGroup             = "Grupos de Usuarios",

        tablsLinks          = "Pestañas - Enlaces",
        tablsLinksDesc      = "Añade enlaces a la parte izquierda del panel",
        tablsCmds           = "Pestañas - Comandos",
        tablsCmdsDesc       = "Añade tus comandos a la parte izquierda del panel",
        columnsOnPly        = "Columnas en jugadores",
        columnsOnPlyDesc    = "Columnas de información en el panel para jugadores",
        adminMods           = "Modificaciones de admin",
        adminModsDesc       = "Qué comandos serán mostrados en el perfil del jugador",
        hidePlayers         = "Ocultar jugadores",
        hidePlayersDesc     = "Oculta a los jugadores de la lista",
        catUserGroups       = "Categorías - Grupos de Usuarios",
        catUserGroupsDesc   = "Personaliza los colores, nombres y el orden de los Grupos de Usuarios en categorías",

        admSettings         = "Ajustes de Administración",
        selectSettingsTab   = "Selecciona una pestaña de ajustes",

        customHostName      = "Nombre personalizado",
        CategoriesBy        = "Categorías por",
        playerSortBy        = "Ordenar jugadores por",

        enterGroup          = "Ingresa el Grupo de Usuarios",
        enterName           = "Ingresa el Nombre",
        enterSteamid        = "Ingresa la SteamID",
        enterLink           = "Ingresa el Enlace",
        enterCmd            = "Ingresa el Comando de Consola",

        teleport            = "Teletransportarse",
        goto                = "Ir a",
        spectate            = "Espectador",
        kick                = "Expulsar",
        ban                 = "Suspender",

        common              = "Común"
    }
}

-- vk.com/urbanichka
