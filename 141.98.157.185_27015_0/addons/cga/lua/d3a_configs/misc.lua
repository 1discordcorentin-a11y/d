-- oink.industries
-- lua source: addons/cga/lua/d3a_configs/misc.lua
D3A.Config.MoTD = "https://wiki.cloud-gaming.co.uk/books/administration-and-staff/page/rules" -- Set to blank for no motd

-- These are used to determine what ranks IsAdmin and IsAdmin IsSuperAdmin return true on
D3A.Config.IsAdmin 			= "a"
D3A.Config.IsSuperAdmin 	= "*"
D3A.Config.IsSeniorAdmin 	= "s"
D3A.Config.IsAdminPlus = "+"

Incidents = {}
Incidents.Kill = 1
Incidents.Arrest = 2
Incidents.Types = {
	[Incidents.Kill] = {write=net.WritePlayer, read=net.ReadPlayer, name="Kills", report_option=1},
	[Incidents.Arrest] = {write=net.WritePlayer, read=net.ReadPlayer, name="Arrests", report_option=2},
}


-- Misc
D3A.Config.PlayerNoClip 	= "m"
D3A.Config.PlayerPhysgun 	= "m"
D3A.Config.StaffChat	 	= "m"

--[[
	Use this to make D3A pass certain commands through without parsing or blocking them
	i.e. for !logs to work from an external logging addon, add "logs" to this table
]]
D3A.Config.IgnoreChatCommands = {
	["plogs"] = true
}

CGA.ShopItems = {
	["tkn_1_10"] = {model="models/props_junk/watermelon01.mdl", price=10*60, name="10 Tokens", category="Instant Rewards", save=false, func=function(ply) Tokens.Give(ply, 10) end},
	["tkn_2_50"] = {model="models/props_junk/watermelon01.mdl", price=25*60, name="50 Tokens", category="Instant Rewards", save=false, func=function(ply) Tokens.Give(ply, 50) end},
	["tkn_3_100"] = {model="models/props_junk/watermelon01.mdl", price=40*60, name="100 Tokens", category="Instant Rewards", save=false, func=function(ply) Tokens.Give(ply, 100) end},
	-- ["5m"] = {model="models/props/cs_assault/money.mdl", price=15*60, name="5M RP Cash", category="Instant Rewards", save=false, func=function(ply) ply:addMoney(5000000) end},
	-- ["10m"] = {model="models/props/cs_assault/money.mdl", price=20*60, name="10M RP Cash", category="Instant Rewards", save=false, func=function(ply) ply:addMoney(10000000) end},
	-- ["20m"] = {model="models/props/cs_assault/money.mdl", price=30*60, name="20M RP Cash", category="Instant Rewards", save=false, func=function(ply) ply:addMoney(20000000) end},
	["tiger_daggers"] = {model="models/weapons/w_csgo_push.mdl", skin=9, zoom=0.1, price=25*60, name="Shadow Daggers | Tiger Tooth", category="Knives", save=true, swep = "csgo_daggers_tiger"},
	["karambit_fade"] = {model="models/weapons/w_csgo_karambit.mdl", skin=6, zoom=0.1, price=30*60, name="Karambit | Fade", category="Knives", save=true, swep = "csgo_karambit_fade"},
	["bayonet_marblefade"] = {model="models/weapons/w_csgo_bayonet.mdl", skin=13, zoom=0.1, price=30*60, name="Bayonet | Marble Fade", category="Knives", save=true, swep = "csgo_m9_marblefade"},
	["aug"] = {model="models/weapons/w_auga3.mdl", price=60*60, name="AUG", category="_Season One Items", save=true, swep = "m9k_auga3"},
	["striker"] = {model="models/weapons/w_striker_12g.mdl", price=75*60, name="Striker", category="_Season One Items", save=true, swep = "m9k_striker12"},
	["mp5sd"] = {model="models/weapons/w_hk_mp5sd.mdl", price=60*60, name="MP5SD", category="_Season One Items", save=true, swep = "m9k_mp5sd"},
	["svu"] = {model="models/weapons/w_dragunov_svu.mdl", price=60*60, name="SVU", category="_Season One Items", save=true, swep = "m9k_svu"},
	["sig"] = {model="models/weapons/w_sig_229r.mdl", price=60*60, name="Sig Sauer", category="_Season One Items", save=true, swep = "m9k_sig_p229r"},
	["fists"] = {model="models/weapons/v_punchy.mdl", price=35*60, name="M9K Fists", category="Sweps", save=true, swep = "m9k_fists"},
	["hammer"] = {model="models/weapons/w_hammer.mdl", price=20*60, name="Hammer", category="Sweps", save=true, swep = "wp_hammer"},
	["ares"] = {model="models/weapons/w_ares_shrike.mdl", price=75*60, name="Ares Shrike", category="_Season One Items", save=true, swep = "m9k_ares_shrike"},
	["m4a1"] = {model="models/weapons/w_rif_m4a1.mdl", price=60*60, name="CSS M4A1", category="Weapons", save=true, swep = "bb_m4a1"},
	
	["robotnik_bo1_mp5"] = {model="models/weapons/w_hk_mp5sd.mdl", price=45*60, name="MP5 | Robotnik (BO1)", category="Weapons", save=true, swep = "robotnik_bo1_mp5"},
	["robotnik_bo1_ki"] = {model="models/weapons/w_bo1_kiparis.mdl", price=75*60, name="Kiparis", category="Weapons", save=true, swep = "robotnik_bo1_ki"},
	["pkm"] = {model="models/weapons/w_mach_russ_pkm.mdl", price=60*60, name="PKM", category="Weapons", save=true, swep = "m9k_pkm"},
	["m29satan"] = {model="models/weapons/w_m29_satan.mdl", price=35*60, name="M29 Satan", category="Weapons", save=true, swep = "m9k_m29satan"},
	["ballista"] = {model="models/weapons/w_bo2_ballista.mdl", price=65*60, name="Ballista", category="Weapons", save=true, swep = "mac_bo2_ballista"},
	["skrp"] = {model="models/weapons/w_bo1_skorpion.mdl", price=80*60, name="Skorpion", category="Weapons", save=true, swep = "robotnik_bo1_skrp"},

	["grappling_hook"] = {model="models/cg/grapple/w_grapple.mdl", zoom=3, price=50*60, name="Grapple Hook", category="Sweps", save=true, swep = "grappling_hook"},
	["medkit"] = {model="models/weapons/w_medkit.mdl", price=30*60, name="Medkit", category="Sweps", save=true, swep = "weapon_medkit"},
	["magic_sword"] = {model="models/weapons/w_damascus_sword.mdl", price=50*60, name="Magic Sword", category="Sweps", save=true, swep = "weapon_lightsaber"},
	["breakable_shield"] = {model="models/drover/2w_shield.mdl", zoom=3, price=45*60, name="Breakable Shield", category="Sweps", save=true, swep = "weapon_shield_breakable"},
	["fishingrod"] = {model="models/oldprops/fishing_rod.mdl", price=70*60, name="Fishing Rod", category="Sweps", save=true, swep = "fishing_rod"},
	["jackhammer"] = {model="models/props_sd/w_jackhammer.mdl", price=70*60, name="Jackhammer", category="Sweps", save=true, swep = "weapon_jackhammer_sd"},
	
	["sp_1_20"] = {model="models/maxofs2d/hover_rings.mdl", price=15*60, name="20 Skill Points", category="Instant Rewards", save=false, func=function(ply) Cloud.Skills.AddPoints(ply, 20, function() Cloud.Skills.UpdateClientSP(ply) end) end},
	["sp_2_50"] = {model="models/maxofs2d/hover_rings.mdl", price=35*60, name="50 Skill Points", category="Instant Rewards", save=false, func=function(ply) Cloud.Skills.AddPoints(ply, 50, function() Cloud.Skills.UpdateClientSP(ply) end) end},
	["sp_3_100"] = {model="models/maxofs2d/hover_rings.mdl", price=65*60, name="100 Skill Points", category="Instant Rewards", save=false, func=function(ply) Cloud.Skills.AddPoints(ply, 100, function() Cloud.Skills.UpdateClientSP(ply) end) end},
	["printer_event_1"] = {model="models/props_c17/consolebox01a.mdl", zoom=3, price=10*60, name="Printer Event 50% 30 mins", category="Instant Rewards", save=false, func=function(ply) Tokens.Events.Printer(0.5, 1800)(ply) end},
	["printer_event_2"] = {model="models/props_c17/consolebox01a.mdl", zoom=3, price=1000, name="Printer Event 50% 1 hour", category="Instant Rewards", save=false, func=function(ply) Tokens.Events.Printer(0.5, 3600)(ply) end},

	-- Staff Exclusives, really expensive & taken off the store items.
	["disguise"] = {model="models/weapons/v_hands.mdl", price=150*60, name="Disguise", category="Staff Exclusives", save=true, swep = "diguisekit"},
	["snowball"] = {model="models/weapons/w_snowball.mdl", price=150*60, name="Snowball", category="Staff Exclusives", save=true, swep = "snowball_thrower_nodamage"},
	["candy_cane"] = {model="models/griim/foodpack/candycane.mdl", price=150*60, name="Candy Cane", category="Staff Exclusives", save=true, swep = "candycane"},

	-- Staff Unlockables/Achievements
	["model_admin_1"] = {model="models/player/combine_super_soldier_armored.mdl", skin=0, unlock=50, name="Admin OD Model - Super Soldier", category="Achievables", func=function(ply) ply.CustomAdminModel = {"models/player/combine_super_soldier_armored.mdl", 0, nil} end, funcoff=function(ply) ply.CustomAdminModel = nil end},
	["model_admin_2"] = {model="models/player/combine_hunter_armored.mdl", skin=0, unlock=100, name="Admin OD Model - Hunter", category="Achievables", func=function(ply) ply.CustomAdminModel = {"models/player/combine_hunter_armored.mdl", 0, nil} end, funcoff=function(ply) ply.CustomAdminModel = nil end},
	["model_admin_3"] = {model="models/player/combine_super_shotgunner_armored.mdl", skin=0, unlock=150, name="Admin OD Model - Super Shotgunner", category="Achievables", func=function(ply) ply.CustomAdminModel = {"models/player/combine_super_shotgunner_armored.mdl", 0, nil} end, funcoff=function(ply) ply.CustomAdminModel = nil end},
	["model_admin_4"] = {model="models/player/combine_heavy.mdl", skin=0, unlock=200, name="Admin OD Model - Heavy", category="Achievables", func=function(ply) ply.CustomAdminModel = {"models/player/combine_heavy.mdl", 0, nil} end, funcoff=function(ply) ply.CustomAdminModel = nil end},
	["model_admin_5"] = {model="models/player/police_elite.mdl", skin=0, unlock=250, name="Admin OD Model - Elite Police", category="Achievables", func=function(ply) ply.CustomAdminModel = {"models/player/police_elite.mdl", 0, nil} end, funcoff=function(ply) ply.CustomAdminModel = nil end}
}

--[[
	Use this to override the flags required for commands without having to edit the command file. NOTE: All stock d3a commands can be set below.
]]
D3A.Config.OverrideCommandFlags = {
	-- customcmd = "m",
}


--[[
	Use this to set the flag for any stock d3a commands
]]
D3A.Config.Commands = {
	Adminmode 	= "m",
	Ban 		= "a",
	BanRequest 	= "m",
	Perma 		= "+",
	Bring 		= "m",
	ClearDecals	= "m",
	EntityRemove = "s",
	ForceMoTD 	= "m",
	Freeze 		= "m",
	Give        = "s",
	Goto 		= "m",
	Jail 		= "m",
	CGA 		= "m",
	JailTP 		= "m",
	Kick 		= "m",
	MoTD 		= "", -- Empty will just let anyone use it
	MuteChat 	= "m",
	MuteVoice 	= "m",
	NoLag 		= "+",
	PlayTime 	= "",
	PB 		= "a",
	PropRemove	= "a",
	Reconnect 	= "s",
	Reload 		= "*",
	Respawn 	= "m",
	Return 		= "m",
	Send 		= "+",
	SetArmor 	= "+",
	SetGroup 	= "s",
	SetHealth 	= "a",
	SetJob 		= "a",
	Slay 		= "+",
	Spectate 	= "a",
	StopSounds 	= "m",
	StripWeps 	= "a",
	Tele 		= "m",
	Unban 		= "+",
	Unjail 		= "m",
	Unmute 		= "m",
	UnSpectate 	= "a",
}
