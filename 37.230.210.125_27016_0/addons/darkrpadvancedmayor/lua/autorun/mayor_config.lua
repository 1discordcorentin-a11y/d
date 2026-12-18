-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/autorun/mayor_config.lua
ADVMayor = {}
ADVMayor.Config = {}
ADVMayor.Design = {}
ADVMayor.RE_Config = {}

-- TEAMS CONFIG



ADVMayor.Config.UseIntervalTaxes = true -- Should the citizen interval tax be enabled or not? [true or false]
ADVMayor.Config.TimebasedTaxesInterval = 5 -- Amount of MINUTES between taxes are taken from the players total money.
ADVMayor.Config.PercentageToTax = 0.002 -- How many percent should we take of the players total money and add it to the city vault? [Default 0.002%]
ADVMayor.Config.DisableNoMayor = false -- Should the citizen taxes be disabled if there is no mayor online? [true/false]


ADVMayor.Config.MayorMenuKey = KEY_F7 -- The key that opens the mayor menu. You can find all keys here: https://wiki.garrysmod.com/page/Enums/KEY

ADVMayor.Config.StartMoney = 500 -- Amount of money the mayor has when the server starts. [Default 500]
ADVMayor.Config.MaximumTax = 10 -- The maximum amount the mayor can set the tax percentage to. [Default = 10]

-- EVENT CONFIG
ADVMayor.Config.EventTimerMin = 400 -- The least amount of seconds before a random event appears. [Default = 400]
ADVMayor.Config.EventTimerMax = 1000 -- The max amount of seconds before a random event appears. [Default = 1000]

-- ECONOMY & OTHER CONFIG
ADVMayor.Config.ShouldBalanceWithoutMayor = true -- Should the economy automatically balance if there is no mayor? If true it will always balance, if false it will only balance if a mayor is present. [Default = true]
ADVMayor.Config.BalanceEconomy = true -- Should the economy balance automatically? If the economy is in good standing, it will go X down. If it's bad standing, it will go X up. See config below. [Default = true]
ADVMayor.Config.BalanceEconomyTimer = 15 -- How many MINUTES between the balance check. When this time hit's zero it will decide if we add points or not. [Default = 15 min]
ADVMayor.Config.BalanceEconomyPlus = 1 -- How much should the economy go UP if we are in bad standing. [Default = 1]
ADVMayor.Config.BalanceEconomyMinus = 1 -- How much should the economy go DOWN if we are in good standing. [Default = 1]

ADVMayor.Config.DemoteMayorOnDeath = false -- Should the mayor be demoted on death? true/false option. [Default = false]
ADVMayor.Config.EconomyLoss = 15 -- How much should the economy go down when the mayor is killed. [Default = 15]
ADVMayor.Config.DemoteOnLowEconomy = false -- Should the mayor automatically be demoted if the economy goes below x points? [Default = false]
ADVMayor.Config.LowEconomy = 20 -- When do we demote him? Keep in mind this is a MINUS value. So this is if there is -35 points. The minimum economy is -50! [Default = 35]
ADVMayor.Config.TaxResetOnDeath = true -- Should the tax reset when the mayor is killed/leaves the server? true/false option. [Default = true]
ADVMayor.Config.ResetFunds = false -- Should the mayor funds be reset when the mayor is killed/leaves the server? true/false option. [Default = false]


-- ROBBERY CONFIG
timer.Simple( 1, function()  
	ADVMayor.Config.AllowedTeamsRobbery = { -- These are the teams that are allowed to rob the mayors vault.
		TEAM_MOBBOSS,
		TEAM_GANGSTER,
		TEAM_GANGSTERVIP
	}
end )
ADVMayor.Config.PoliceRequiredRobbery = 0 -- The amount of police officers there must be before a person can steal the mayoral funds. [Default = 4]
ADVMayor.Config.PlayerLimitRobbery = 10 -- The amount of players there must be on the server before you can steal the mayoral funds. [Default = 10]
ADVMayor.Config.AliveTimeRobbery = 5 -- The amount of MINUTES the player must stay alive before he will receive the funds. IN MINUTES! [Default = 5]
ADVMayor.Config.KillRewardRobbery = 3000 -- The amount of money a person is rewarded for killing the robber. [Default = 3000]
ADVMayor.Config.DistanceRobbery = 500 -- The amount of space the player can move away from the funds entity, before the robbery fails. [Default = 500]
ADVMayor.Config.CooldownTimeRobbery = 5 -- The amount of MINUTES the bank is on a cool-down after a robbery! (Doesn't matter if the robbery failed or not) [Default = 20]

