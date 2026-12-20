-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/grapple/sh_cfg.lua
Cloud.Grapple.Duration = 7 * 24 * 60 * 60

hook.Add("Cloud.Loaded", "Grapple.NotifyType", function()
	DarkRP.AddNotifyType("Grappling", Color(160, 190, 215))
end)

Cloud.Grapple.Upgrades = {
	{
		id = "long_cable",
		bit = 1,
		name = "Long Cable",
		desc = "50% more range",
		tasks = {
			{id = "bhop", name = "Complete BHOP races", goal = 2},
			{id = "deliveries", name = "Complete deliveries", goal = 5},
			{id = "fish", name = "Catch fish", goal = 15},
		},
	},
	{
		id = "sky_hook",
		bit = 2,
		name = "Sky Hook",
		desc = "Hook the sky when you aim up (once per jump)",
		tasks = {
			{id = "package", name = "Deliver the gang package", goal = 1},
			{id = "turf_kills", name = "Get turf war kills", goal = 25},
			{id = "bhop", name = "Complete BHOP races", goal = 10},
		},
	},
	{
		id = "strength",
		bit = 4,
		name = "Strength",
		desc = "Carry a friend on your back (right-click to let them on)",
		requires = {"long_cable", "sky_hook"},
		tasks = {
			{id = "ores", name = "Mine ores", goal = 150},
			{id = "bhop", name = "Complete BHOP races", goal = 5},
			{id = "robbery", name = "Rob the bank or stop a robbery as CP", goal = 1},
		},
	},
}

