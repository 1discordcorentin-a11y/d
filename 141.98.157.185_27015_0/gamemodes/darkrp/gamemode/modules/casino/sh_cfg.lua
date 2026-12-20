-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/casino/sh_cfg.lua
DarkRP.CasinoEnts = {
	["pcasino_blackjack_table"] = true,
	["pcasino_roulette_table"] = true,
	["pcasino_mystery_wheel"] = true,
	["pcasino_wheel_slot_machine"] = true,
	["pcasino_blackjack_panel"] = true
}

DarkRP.StaffCasinoEnts = {
	["pcasino_blackjack_table"] = true,
	["pcasino_roulette_table"] = true
}

DarkRP.BlackJackDefault = util.JSONToTable('{"bet":{"max":"1000000","iteration":"50000","min":"50000","default":"50000"},"turn":{"timeout":30.0},"payout":{"win":"2","blackjack":"2"},"general":{"betPeriod":30.0}}')
DarkRP.RoluetteDefault = util.JSONToTable('{"bet":{"max":100000,"betLimit":"200000","iteration":"10000","min":"10000","default":"10000"},"general":{"betPeriod":30.0}}')
