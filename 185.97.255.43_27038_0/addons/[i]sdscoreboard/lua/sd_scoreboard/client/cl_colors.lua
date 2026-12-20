-- oink.industries
-- lua source: addons/[i]sdscoreboard/lua/sd_scoreboard/client/cl_colors.lua
SD_SCOREBOARD_GMS.Icons = {

	whiteTheme = {

		mute 		= Material("vgui/sd_scoreboard/dark/mutefalse.png"),
		ismute 		= Material("vgui/sd_scoreboard/dark/mutetrue.png"),
	
		players 	= Material("vgui/sd_scoreboard/dark/people.png"),
		staff 		= Material("vgui/sd_scoreboard/dark/staff.png"),
		statistics 	= Material("vgui/sd_scoreboard/dark/stats.png"),
		options 	= Material("vgui/sd_scoreboard/dark/tools.png"),

		arrowBack 	= Material("vgui/sd_scoreboard/dark/arrow_back.png"),
		arrowWhite 	= Material("vgui/sd_scoreboard/white/arrow_back.png"),
		menu 		= Material("vgui/sd_scoreboard/dark/menu.png"),

		blur 		= Material("pp/blurscreen"),

		steam 		= Material("vgui/sd_scoreboard/dark/steam.png"),
		discord 	= Material("vgui/sd_scoreboard/dark/discord.png"),
		bitcoin 	= Material("vgui/sd_scoreboard/dark/bitcoin.png"),
		cloud 		= Material("vgui/sd_scoreboard/dark/cloud.png"),
		email 		= Material("vgui/sd_scoreboard/dark/email.png"),
		facebook 	= Material("vgui/sd_scoreboard/dark/facebook.png"),
		people 		= Material("vgui/sd_scoreboard/dark/people.png"),
		settings 	= Material("vgui/sd_scoreboard/dark/settings.png"),
		staff 		= Material("vgui/sd_scoreboard/dark/staff.png"),
		store 		= Material("vgui/sd_scoreboard/dark/store.png"),
		support 	= Material("vgui/sd_scoreboard/dark/support.png"),
		telegram 	= Material("vgui/sd_scoreboard/dark/telegram.png"),
		tools 		= Material("vgui/sd_scoreboard/dark/tools.png"),
		twitch 		= Material("vgui/sd_scoreboard/dark/twitch.png"),
		vk 			= Material("vgui/sd_scoreboard/dark/vk.png"),
		web 		= Material("vgui/sd_scoreboard/dark/web.png"),
		youtube 	= Material("vgui/sd_scoreboard/dark/youtube.png"),

		search 		= Material("vgui/sd_scoreboard/dark/search.png"),

		likesTrue 		= Material("vgui/sd_scoreboard/white/like.png"), 
		likesFalse 		= Material("vgui/sd_scoreboard/white/like_line.png"),

		remove 		= Material("vgui/sd_scoreboard/white/remove.png"),
		add 		= Material("vgui/sd_scoreboard/white/add.png"), 
		delete 		= Material("vgui/sd_scoreboard/dark/delete.png"), 
		color 		= Material("vgui/sd_scoreboard/dark/color.png"), 
		edit 		= Material("vgui/sd_scoreboard/white/edit.png"),
		up 			= Material("vgui/sd_scoreboard/dark/up.png"), 
		down 		= Material("vgui/sd_scoreboard/dark/down.png"), 
	},

	darkTheme = {

		mute 		= Material("vgui/sd_scoreboard/white/mutefalse.png"),
		ismute 		= Material("vgui/sd_scoreboard/white/mutetrue.png"),
	
		players 	= Material("vgui/sd_scoreboard/white/people.png"),
		staff 		= Material("vgui/sd_scoreboard/white/staff.png"),
		statistics 	= Material("vgui/sd_scoreboard/white/stats.png"),
		options 	= Material("vgui/sd_scoreboard/white/tools.png"),

		arrowBack 	= Material("vgui/sd_scoreboard/white/arrow_back.png"),
		arrowWhite 	= Material("vgui/sd_scoreboard/white/arrow_back.png"),
		menu 		= Material("vgui/sd_scoreboard/white/menu.png"),

		blur 		= Material("pp/blurscreen"),

		steam 		= Material("vgui/sd_scoreboard/white/steam.png"),
		discord 	= Material("vgui/sd_scoreboard/white/discord.png"),
		bitcoin 	= Material("vgui/sd_scoreboard/white/bitcoin.png"),
		cloud 		= Material("vgui/sd_scoreboard/white/cloud.png"),
		email 		= Material("vgui/sd_scoreboard/white/email.png"),
		facebook 	= Material("vgui/sd_scoreboard/white/facebook.png"),
		people 		= Material("vgui/sd_scoreboard/white/people.png"),
		settings 	= Material("vgui/sd_scoreboard/white/settings.png"),
		staff 		= Material("vgui/sd_scoreboard/white/staff.png"),
		store 		= Material("vgui/sd_scoreboard/white/store.png"),
		support 	= Material("vgui/sd_scoreboard/white/support.png"),
		telegram 	= Material("vgui/sd_scoreboard/white/telegram.png"),
		tools 		= Material("vgui/sd_scoreboard/white/tools.png"),
		twitch 		= Material("vgui/sd_scoreboard/white/twitch.png"),
		vk 			= Material("vgui/sd_scoreboard/white/vk.png"),
		web 		= Material("vgui/sd_scoreboard/white/web.png"),
		youtube 	= Material("vgui/sd_scoreboard/white/youtube.png"),

		search 		= Material("vgui/sd_scoreboard/white/search.png"),

		likesTrue 		= Material("vgui/sd_scoreboard/white/like.png"), 
		likesFalse 		= Material("vgui/sd_scoreboard/white/like_line.png"),

		remove 		= Material("vgui/sd_scoreboard/white/remove.png"),
		add 		= Material("vgui/sd_scoreboard/white/add.png"), 
		delete 		= Material("vgui/sd_scoreboard/white/delete.png"), 
		color 		= Material("vgui/sd_scoreboard/white/color.png"), 
		edit 		= Material("vgui/sd_scoreboard/white/edit.png"),
		up 			= Material("vgui/sd_scoreboard/white/up.png"), 
		down 		= Material("vgui/sd_scoreboard/white/down.png"),
	}
}

SD_SCOREBOARD_GMS.ColorSchemes = {
	{	

		name 			= "White theme",

		ShadowMultiplier = 3,

		background 		= Color(230,230,230),
		backgroundBlur 	= Color(230,230,230,180),

		listCategory 	= Color(230,230,230),

		panel 			= Color(240,240,240),
		panel2 			= Color(245,245,245),

		leftSide 		= Color(230,230,230),
		leftSideLine 	= Color(220,220,220),
		tabActive 		= Color(220,220,220),

		line 			= Color(200,200,200),
		line2 			= Color(215,215,215,50),

		playerLine 		= Color(235,235,235),
		headerLine		= Color(235,235,235),

		circleButton 	= Color(120,120,120),
		circleButtonAct	= Color(80,80,80),

		category 		= Color(255,255,255),
		categoryHeader 	= Color(247,247,247),
		playerLine		= Color(247,247,247),

		buttonHovered 	= Color(220,220,220),

		switchButtonBg	= Color(100,100,100),
		switchButtonOut	= Color(150,150,150),
		switchButtonIn 	= Color(50,150,50),

		mainText 		= Color(60,60,60),
		subText 		= Color(120,120,120),
		whiteText 		= Color(230,230,230),

		sliderBg 		= Color(220,220,220),
		slider 			= Color(50,150,50),

		firstChat 		= Color(255,255,255),
		secondChat 		= Color(5,180,255),

		icons = SD_SCOREBOARD_GMS.Icons.whiteTheme
	}, -- end light color scheme
	{	

		name 			= "Dark theme",

		ShadowMultiplier = 5,

		background 		= Color(50,50,50),
		backgroundBlur 	= Color(30,30,30,230),

		listCategory 	= Color(80,80,80),

		panel 			= Color(60,60,60),
		panel2 			= Color(55,55,55),

		leftSide 		= Color(60,60,60),
		leftSideLine 	= Color(52,52,52),
		tabActive 		= Color(52,52,52),

		line 			= Color(55,55,55),
		line2 			= Color(100,100,100,50),

		playerLine 		= Color(50,50,50),
		headerLine		= Color(45,45,45),

		circleButton 	= Color(160,160,160),
		circleButtonAct	= Color(200,200,200),

		category 		= Color(46,46,46),
		categoryHeader 	= Color(55,55,55),
		playerLine		= Color(50,50,50),

		buttonHovered 	= Color(80,80,80),

		switchButtonBg	= Color(100,100,100),
		switchButtonOut	= Color(150,150,150),
		switchButtonIn 	= Color(50,150,50),

		mainText 		= Color(255,255,255),
		subText 		= Color(150,150,150),
		whiteText 		= Color(230,230,230),

		sliderBg 		= Color(100,100,100),
		slider 			= Color(50,150,50),

		firstChat 		= Color(255,255,255),
		secondChat 		= Color(5,180,255),

		icons = SD_SCOREBOARD_GMS.Icons.darkTheme
	},
	{	

		name 			= "Space Green theme",

		ShadowMultiplier = 5,

		background 		= Color(42,60,75),
		backgroundBlur 	= Color(42,60,75,230),

		listCategory 	= Color(58,74,90),

		panel 			= Color(50,68,82),
		panel2 			= Color(46,64,78),

		leftSide 		= Color(42,76,76),
		leftSideLine 	= Color(52,86,86),
		tabActive 		= Color(45,65,80),

		line 			= Color(33,66,66),
		line2 			= Color(100,100,100,50),

		playerLine 		= Color(45,79,79),
		headerLine		= Color(42,76,76),

		circleButton 	= Color(160,160,160),
		circleButtonAct	= Color(200,200,200),

		category 		= Color(42,92,77),
		categoryHeader 	= Color(42,76,76),
		playerLine		= Color(38,88,73),

		buttonHovered 	= Color(58,74,90),

		switchButtonBg	= Color(100,100,100),
		switchButtonOut	= Color(150,150,150),
		switchButtonIn 	= Color(42,92,77),

		mainText 		= Color(255,255,255),
		subText 		= Color(230,230,230),
		whiteText 		= Color(255,255,255),

		sliderBg 		= Color(100,100,100),
		slider 			= Color(42,92,77),

		firstChat 		= Color(255,255,255),
		secondChat 		= Color(5,180,255),

		icons = SD_SCOREBOARD_GMS.Icons.darkTheme
	},
	{	

		name 			= "Red theme",

		ShadowMultiplier = 5,

		background 		= Color(85,21,36),
		backgroundBlur 	= Color(85,21,36,230),

		listCategory 	= Color(160,38,68),

		panel 			= Color(126,31,53),
		panel2 			= Color(120,28,48),

		leftSide 		= Color(105,26,45),
		leftSideLine 	= Color(95,6,25),
		tabActive 		= Color(100,21,40),

		line 			= Color(125,61,86,150),
		line2 			= Color(125,61,86,50),

		playerLine 		= Color(105,26,45),
		headerLine		= Color(105,26,45),

		circleButton 	= Color(150,50,70),
		circleButtonAct	= Color(200,80,100),

		category 		= Color(126,31,53),
		categoryHeader 	= Color(105,26,45),
		playerLine		= Color(121,26,48),

		buttonHovered 	= Color(160,38,68),

		switchButtonBg	= Color(100,100,100),
		switchButtonOut	= Color(150,150,150),
		switchButtonIn 	= Color(200,80,100),

		mainText 		= Color(255,255,255),
		subText 		= Color(215,215,215),
		whiteText 		= Color(230,230,230),

		sliderBg 		= Color(100,100,100),
		slider 			= Color(200,80,100),

		firstChat 		= Color(255,255,255),
		secondChat 		= Color(5,180,255),

		icons = SD_SCOREBOARD_GMS.Icons.darkTheme
	},
	{	

		name 			= "Blue theme",

		ShadowMultiplier = 5,

		background 		= Color(28,44,84),
		backgroundBlur 	= Color(28,44,84,230),

		listCategory 	= Color(71,99,173),

		panel 			= Color(44,67,125),
		panel2 			= Color(40,63,121),

		leftSide 		= Color(44,67,125),
		leftSideLine 	= Color(37,58,117),
		tabActive 		= Color(40,62,120),

		line 			= Color(40,62,120),
		line2 			= Color(100,100,255,50),

		playerLine 		= Color(51,80,153),
		headerLine		= Color(44,67,125),

		circleButton 	= Color(89,133,243),
		circleButtonAct	= Color(100,140,255),

		category 		= Color(57,86,159),
		categoryHeader 	= Color(44,67,125),
		playerLine		= Color(52,81,154),

		buttonHovered 	= Color(71,99,173),

		switchButtonBg	= Color(100,100,100),
		switchButtonOut	= Color(150,150,150),
		switchButtonIn 	= Color(100,140,255),

		mainText 		= Color(255,255,255),
		subText 		= Color(215,215,215),
		whiteText 		= Color(230,230,230),

		sliderBg 		= Color(100,100,100),
		slider 			= Color(100,140,255),

		firstChat 		= Color(255,255,255),
		secondChat 		= Color(5,180,255),

		icons = SD_SCOREBOARD_GMS.Icons.darkTheme
	}
}

-- vk.com/urbanichka
