-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/police/sh_cfg.lua
CP = CP or {}

function CP.EnoughOnline()
	return (player.GetCount() >= 10 && #Cloud.GetCPs() >= 1) || (Cloud.QAMode || Cloud.DevMode)
end

DarkRP.AddNotifyType("CP", Color(50, 50, 200))

CP.MayorVoteID = Votes.Register('Mayor Vote')
CP.MayorDemoteVoteID = Votes.Register('Demote the Mayor')

-- Mayor votes (see `sv_mayor_vote.lua` + cloud-gaming `votes/sv_votes.lua`)
CP.MAYOR_ELECTION_CP_VOTE_WEIGHT = 2
-- Minimum fraction of non-AFK players who must vote (mayor demotion only; candidate elections use no turnout floor).
CP.MAYOR_ELECTION_MIN_PARTICIPATION_RATIO = 0.30
CP.MAYOR_ELECTION_MIN_WIN_RATIO = 0.65
CP.MAYOR_REELECT_VAULT_BONUS = 10000

local function Jugg(ply) 
	ply:SetArmor(ply:Armor() + 50)
	GAMEMODE:SetPlayerSpeed(ply, 140, 210)
end

hook.Add("DarkRPFinishedLoading", "CP.Trees", function()
	CP.JobLevels = {
		[TEAM_SWAT] = {id="swat", name="S.W.A.T", tree={
			[1] = {name="Pistol", id="pistol", swep="m9k_m92beretta"},
			[2] = {name="Armor", id="armor", hook="PlayerLoadout", func=JobLevels.Armor(25), desc="25 armor boost."},
			[3] = {name="Salary", id="salary", salary=600},
			[4] = {name="G36", id="ar", swep="m9k_g36"},
			[5] = {name="Heavy", id="heavy", tree={
				[1] = {name="Armor", id="heavy_armor", func=JobLevels.Armor(25), desc="25 armor boost."},
				[2] = {name="Salary", id="heavy_salary", salary=800},
				[3] = {name="Shield", id="heavy_shield", swep="weapon_policeshield"},
				[4] = {name="M249", id="heavy_lmg", swep="m9k_m249lmg"},
				[5] = {name="Sniper", id="heavy_sniper", tree={
					[1] = {name="Model", id="sniper_model", model="models/player/swat.mdl", is_player_model=true},
					[2] = {name="AW50", id="sniper_aw50", swep="m9k_aw50"},
					[3] = {name="Salary", id="sniper_salary", salary=1000},
					[4] = {name="Dragunov", id="sniper_dragunov", swep="m9k_dragunov"},
					[5] = {name="Scope HUD", id="sniper_tracker", scope_hud=true, desc="Shows above head HUD from any distance while scoped."},
				}},
				[6] = {name="Juggernaut", id="heavy_raider", tree={
					[1] = {name="Model", id="raider_model", model="models/player/gasmask.mdl", is_player_model=true},
					[2] = {name="Striker", id="raider_striker", swep="m9k_striker12"},
					[3] = {name="Armor", id="raider_armor", func=Jugg, desc="200 total armor. Run/walk speed reduced."},
					[4] = {name="Ithaca", id="raider_ithaca", swep="m9k_ithacam37"},
					[5] = {name="Chainsaw", id="raider_chainsaw", swep="unclen8_chainsaw"},
				}},
			}},	
			[6] = {name="Light", id="light", tree={
				[1] = {name="Speed", id="light_speed", func=JobLevels.Speed(10)},
				[2] = {name="Salary", id="light_salary", salary=700},
				[3] = {name="Camo", id="light_bhop", swep="weapon_camo"},
				[4] = {name="BO2 MSMC", id="light_smg", swep="mac_bo2_msmc"},
				[5] = {name="Movement", id="light_movement", tree={
					[1] = {name="Model", id="movement_model", model="models/player/barney.mdl", is_player_model=true},
					[2] = {name="Climb Swep", id="movement_climb", swep="climb_swep2"},
					[3] = {name="Salary", id="movement_salary", salary=1000},
					[4] = {name="Speed", id="movement_speed", func=JobLevels.Speed(10)},
					[5] = {name="Magic Sword", id="movement_sword", swep="weapon_lightsaber"},
				}},
				[6] = {name="Hunter", id="light_hunter", tree={
					[1] = {name="Model", id="hunter_model", model="models/player/riot.mdl", is_player_model=true},
					[2] = {name="Huntsman", id="hunter_huntsman", swep="csgo_huntsman"},
					[3] = {name="Salary", id="hunter_salary", salary=800},
					[4] = {name="SL8", id="hunter_sniper", swep="m9k_sl8"},
					[5] = {name="Bounties", id="hunter_bounties", desc="Automatically receive criminal targets to go and kill."},
				}},
			}}	
		}
		},
		[TEAM_SWATM] = {id="swat_medic", name="Medic", tree={
			[1] = {name="USP45", id="pistol", swep="m9k_usp"},
			[2] = {name="Speed", id="speed", func=JobLevels.Speed(10)},
			[3] = {name="Salary", id="salary", salary=600},
			[4] = {name="MP7", id="smg", swep="m9k_mp7"},
			[5] = {name="Shield", id="shield", swep="weapon_policeshield"},
			[6] = {name="CP ESP", id="cp_esp", esp=true, fov=15, model="models/Items/combine_rifle_ammo01.mdl", desc="See other CPs and their health through walls."},
			[7] = {name="Combat", id="combat", tree={
				[1] = {name="Armor", id="combat_armor", func=JobLevels.Armor(50), desc="50 armor boost."},
				[2] = {name="Salary", id="combat_salary", salary=1000},
				[3] = {name="M4A1", id="combat_m4a1", swep="m9k_m4a1"},
				[4] = {name="Mass Heal", id="combat_mass_heal", model="models/weapons/w_medkit.mdl", desc="Press reload on medkit to heal a radius around a given player."},
				[5] = {name="Adrenaline V12", id="combat_adernaline", swep="adrenaline_tree"},
			}},	
			[8] = {name="Passive", id="passive", tree={
				[1] = {name="Armor", id="passive_armor", func=JobLevels.Armor(25), desc="25 armor boost."},
				[2] = {name="Salary", id="passive_salary", salary=800},
				[3] = {name="Chargers", id="passive_chargers", model="models/props_c17/consolebox05a.mdl", fov=30, desc="Spawn entities that restore armor and health."},
				[4] = {name="Deagle", id="passive_pistol", swep="m9k_deagle"},
				[5] = {name="Heal Speed", id="passive_heal_speed", model="models/weapons/w_medkit.mdl", desc="Heal people faster."},
			}},	
		}
		},
		[TEAM_POLICE] = {id="police", name="Police", tree={
			[1] = {name="Glock", id="pistol", swep="m9k_glock"},
			[2] = {name="Speed", id="speed", func=JobLevels.Speed(10)},
			[3] = {name="Salary", id="salary", salary=300},
			[4] = {name="BO2 MSMC", id="smg", swep="mac_bo2_msmc"},
			[5] = {name="Detective", id="detective", tree={
				[1] = {name="Speed", id="detective_armor", func=JobLevels.Speed(10)},
				[2] = {name="Salary", id="detective_salary", salary=500},
				[3] = {name="Deagle", id="detective_pistol", swep="m9k_deagle"},
				[4] = {name="Undercover", id="detective_undercover", tree={
					[1] = {name="Model", id="undercover_model", model="models/player/Group03/male_09.mdl", is_player_model=true},
					[2] = {name="Camo", id="undercover_camo", swep="weapon_camo"},
					[3] = {name="Disguise", id="undercover_disguise", swep="diguisekit"},
					[4] = {name="Tracker", id="undercover_tracker", swep="tracker"},
				}},
				[5] = {name="Forensics", id="detective_forensics", tree={
					[1] = {name="Model", id="foresnics_model", model="models/player/police_fem.mdl", is_player_model=true},
					[2] = {name="Salary", id="forensics_salary", salary=600},
					[3] = {name="Bull", id="forensics_pistol", swep="m9k_ragingbull"},
					[4] = {name="DNA Kit", id="forensics_dna_kit", swep="dna_kit"},
				}}
			}},	
			[6] = {name="Frontline", id="frontline", tree={
				[1] = {name="Scar", id="frontline_rifle", swep="m9k_scar"},
				[2] = {name="Salary", id="frontline_salary", salary=500},
				[3] = {name="Armor", id="frontline_speed", func=JobLevels.Armor(25), desc="25 armor boost."},
				[4] = {name="Raider", id="frontline_raider", tree={
					[1] = {name="Model", id="raider_model", model="models/player/combine_soldier.mdl", skin=2, is_player_model=true},
					[2] = {name="Salary", id="raider_salary", salary=800},
					[3] = {name="Vector", id="raider_pdw", swep="m9k_vector"},
					[4] = {name="Scanner", id="raider_scanner", swep="entity_scanner"},
				}},
				[5] = {name="Patroller", id="frontline_patroller", tree={
					[1] = {name="Model", id="patroller_model", model="models/player/combine_soldier.mdl", is_player_model=true},
					[2] = {name="Salary", id="patroller_salary", salary=600},
					[3] = {name="Magic Sword", id="patroller_sword", swep="weapon_lightsaber"},
					[4] = {name="Taser", id="patroller_taser", swep="taser"},
				}}
			}}
		}
		}
	}
	for k, v in pairs(CP.JobLevels) do
		JobLevels.Register(k, v.id, v.tree, v.name, "CP")
	end
	JobLevels.AddJob(TEAM_CHIEF, "police")
	JobLevels.AddJob(TEAM_VANGUARD, "swat")

	local pd_gadgets = {
		{name="CCTV", id="gadget_cctv", swep="weapon_cctv_monitor", desc="Monitor tablet to watch every CCTV camera feed."},
		{name="Stun Charge", id="gadget_stun_charge", swep="weapon_stuncharge"},
		{name="Flashbang", id="gadget_flashbang", swep="weapon_flashbang"},
		{name="Smoke", id="gadget_smoke", swep="weapon_smoke"},
		{name="Decoy", id="gadget_decoy", swep="weapon_decoy_grenade"},
		{name="Heartbeat", id="gadget_heartbeat", swep="weapon_heartbeat"},
		{name="Drone", id="gadget_drone", swep="weapon_drone_controller"},
	}

	JobLevels.RegisterGadgets("police", pd_gadgets)
	JobLevels.RegisterGadgets("swat", pd_gadgets)
	JobLevels.RegisterGadgets("swat_medic", pd_gadgets)
end)
