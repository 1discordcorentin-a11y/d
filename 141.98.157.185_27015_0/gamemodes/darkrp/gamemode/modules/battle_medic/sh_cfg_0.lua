-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/battle_medic/sh_cfg.lua
hook.Add("DarkRPFinishedLoading", "BattleMedic.Tree", function()
	JobLevels.Register(TEAM_BATTLEMEDIC, "battle_medic", {
		[1] = {name="Heal Speed", id="heal_speed", model="models/cg/medic/field_station.mdl", fov=25, desc="Your Field Station heals 50% faster."},
		[2] = {name="Bigger Ring", id="big_ring", model="models/cg/medic/field_station.mdl", fov=25, desc="The healing ring around your placed Field Station is a third bigger."},
		[3] = {name="More Charge", id="more_charge", model="models/cg/medic/field_station.mdl", fov=25, desc="Your Field Station holds 750 charge instead of 500."},
		[4] = {name="Speed", id="speed", func=JobLevels.Speed(10)},
		[5] = {name="Field Medic", id="field_medic", tree={
			[1] = {name="More Patients", id="more_patients", model="models/cg/medic/field_station.mdl", fov=25, desc="Your Field Station heals you and 3 other people instead of 1."},
			[2] = {name="Longer Deploy", id="long_deploy", model="models/cg/medic/field_station.mdl", fov=25, desc="Your placed Field Station stays down for 150 seconds instead of 90."},
			[3] = {name="Fast Refill", id="fast_refill", model="models/cg/medic/field_station.mdl", fov=25, desc="An empty Field Station refills in 90 seconds instead of 3 minutes."},
			[4] = {name="Tough Station", id="tough_station", model="models/cg/medic/field_station.mdl", fov=25, desc="Your placed Field Station has 350 HP instead of 200."},
			[5] = {name="Station Shield", id="station_shield", model="models/cg/medic/field_station.mdl", fov=25, desc="A small force field around your placed Field Station soaks up the first 500 damage."},
			[6] = {name="Armor Boost", id="armor_boost", model="models/Items/hevsuit.mdl", fov=70, desc="Your Field Station tops armor up to 125 instead of 100."},
		}},
		[6] = {name="Combat Medic", id="combat_medic", tree={
			[1] = {name="Armor", id="combat_armor", func=JobLevels.Armor(25), desc="25 armor boost."},
			[2] = {name="Shield Cooldown", id="shield_cooldown", model="models/cg/medic/shield_projector.mdl", fov=25, desc="Your Shield Projector recharges in 3 minutes instead of 4."},
			[3] = {name="Shield Health", id="shield_health", model="models/cg/medic/shield_projector.mdl", fov=25, desc="Your shield dome has 3000 HP instead of 2000."},
			[4] = {name="Shield Time", id="shield_time", model="models/cg/medic/shield_projector.mdl", fov=25, desc="Your shield dome lasts 90 seconds instead of 30."},
		}},
	}, "Battle Medic", "Medic")
end)

