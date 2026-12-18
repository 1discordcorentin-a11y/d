-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/autorun/re_mayor_events.lua

-- Bad Oil Event
-- No mods required

-- Conflicts With Syria
-- No mods required

--[[ 
THESE EVENTS ARE NOT FINISHED

-- Forest Fire Event
-- FIRE SCRIPT REQUIRED

MAYOR_Events["event_forestfire"] = {
	Name = "High Temperatures",
	Desc = "Due to very high temperatures in the recent days, some parts of the city are exposed to a slight danger of forest fires. This could be catastrophic for your fire department if not solved immediately.",
	Choices = {
		{
			Name = "Water all trees",
			Reward = true,
			Price = 300,
			EcoReward = 2,
			RewardText = "Paying for professional watering of all trees in your town and temperature changes, there should be no chance of a forest fire. Good job!",
		},
		{
			Name = "Prepare fire crew",
			Reward = false,
			EcoLose = 6,
			Price = 300,
			FailText = "Preparing the fire crew was not enough. Temperatures went so high that many trees are now on fire.",
			EventFunction =
				function()
					for k, v in pairs(player.GetAll()) do
						if v:IsValid() then
							DarkRP.notify( v, 1, 5, "[Mayoral Event] Due to recent actions taken by the mayor, temperature have risen and trees are burning because of it." )
							-- Look for tree models and create a custom fire entity inside them (maybe a few around)
						end
					end		
				end,
		},
	},
}

-- Terrorist Attack
-- No mods required

MAYOR_Events["event_war"] = {
	Name = "Conflicts With Rockford City",
	Desc = "Due to recent events and on-going media debate back and fourth between the two cities, the nearby city is threating to start a war. This could cause terrible damages to your city and it's citizens.",
	Choices = {
		{
			Name = "Attack them before they attack you",
			Reward = false,
			EcoLose = 6,
			FailText = "The bomb you dropped on the nearby city has caused major damage. Sadly, it did not hit their military forces, and militants have invaded your city. The citizens are left to a strong battle on the streets!",
			EventFunction =
				function()
					for k, v in pairs(player.GetAll()) do
						if v:IsValid() then
							DarkRP.notify( v, 1, 5, "[Mayoral Event] Due to recent actions taken by the mayor, the city is now at war! Protect yourself and your nearest by any means. Soldiers are coming!" )
							-- Spawn civil protection npcs around the city with guns
						end
					end		
				end,
		},
		{
			Name = "Begin negotiations with Rockford",
			Reward = true,
			EcoReward = 0,
			Price = 300,
			RewardText = "Negotiations went fine, and Rockford are no longer a threat to your city. Your citizens may live in peace!",
		},
	},
}

-- Airbourne (bombing event)
-- No mods required

MAYOR_Events["event_airborne"] = {
	Name = "Threats from North Korea",
	Desc = "The North Korean government has recently said in a press conference that they were not very happy with your city and the economy lately. There has been a few rumors in the media saying they are on the edge of sending a few bombs to your city. Could just be rumors though...",
	Choices = {
		{
			Name = "Attack before it's too late",
			Reward = false,
			EcoLose = 6,
			FailText = "You've launched missiles for North Korea, but failed to hit their artillery. Plenty of bombs will soon drop over your city. Prepare your citizens!",
			EventFunction =
				function()
					for k, v in pairs(player.GetAll()) do
						if v:IsValid() then
							DarkRP.notify( v, 1, 5, "[Mayoral Event] Due to recent actions taken by the mayor, the city is now in danger of being bombed! Seek cover before the bombs drop." )
							-- Randomly bomb the city
						end
					end		
				end,
		},
		{
			Name = "Assassinate Kim Jong-un",
			Reward = true,
			EcoReward = 0,
			Price = 500,
			RewardText = "Killing the leader of North Korea was a success. Your city is no longer at risk, so you can rest safely. Though, you might want to keep these events a secret.",
		},
	},
}

-- Paycheck Bonus
-- No mods required

MAYOR_Events["event_paycheckbonus"] = {
	Name = "Money Overflow",
	Desc = "A recent investigation has shown that the citizens of your city is floating in money. This brings positive energy to your reputation, but could spoil your citizens. Do you want to let it keep going, or take action?",
	Choices = {
		{
			Name = "Lower every paycheck with $5",
			Reward = false,
			EcoLose = 5,
			FailText = "Your citizens are very angry with your latest decision to lower their paychecks. They have begun rioting in the city, and your economy has fallen.",
			EventFunction =
				function()
					for k, v in pairs(player.GetAll()) do
						if v:IsValid() then
							DarkRP.notify( v, 1, 5, "[Mayoral Event] Due to recent actions taken by the mayor, every paycheck has been lowered with $5." )
							-- Do something to lower peoples paycheck for the next coupe of minutes/time etc.
						end
					end		
				end,
		},
		{
			Name = "Leave everything the way it is",
			Reward = true,
			EcoReward = 2,
			RewardText = "Lucky for you, it was the best decision to not touch your overly rich citizens paychecks. Because of this decision, everyone receives higher paychecks over the next couple of payrolls.",
			EventFunction =
				function()
					for k, v in pairs(player.GetAll()) do
						if v:IsValid() then
							DarkRP.notify( v, 1, 5, "[Mayoral Event] Due to recent actions taken by the mayor, your paychecks will be higher the next couple of payrolls." )
							-- Do something to make paychecks higher next couple of times.
						end
					end		
				end,
		},
	},
}
--]]
